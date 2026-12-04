package com.omrs.servlet;

import com.omrs.dao.ExperimentDAO;
import com.omrs.dao.RepositoryDAO;
import com.omrs.dao.UserDAO;
import com.omrs.model.Experiment;
import com.omrs.model.TestData;
import com.omrs.model.User;
import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Interactive Spectrum Plotter & Optical Band-Gap (Tauc) Analyzer workbench.
 */
@WebServlet(name = "SpectrumAnalyzerServlet", urlPatterns = {
    "/spectrum-analyzer",
    "/spectrum-analyzer/*"
})
public class SpectrumAnalyzerServlet extends HttpServlet {
    private final ExperimentDAO experimentDAO = new ExperimentDAO();
    private final RepositoryDAO repositoryDAO = new RepositoryDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("user");

        // Optional pre-loaded testDataId from an Experiment / Review / Repository page
        String testDataId = request.getParameter("testDataId");
        String pathInfo = request.getPathInfo();
        if ((testDataId == null || testDataId.trim().isEmpty()) && pathInfo != null && pathInfo.length() > 1) {
            testDataId = pathInfo.substring(1);
        }

        if (testDataId != null && !testDataId.trim().isEmpty()) {
            TestData td = repositoryDAO.getTestDataById(testDataId.trim());
            if (td != null) {
                Experiment exp = experimentDAO.getById(td.getExperimentId());
                if (canAccessExperiment(user, session, exp)) {
                    request.setAttribute("selectedTestData", td);
                    request.setAttribute("selectedExperiment", exp);
                } else {
                    request.setAttribute("loadWarning", "You do not have permission to load that experiment file.");
                }
            } else {
                request.setAttribute("loadWarning", "Requested spectrum file was not found.");
            }
        }

        // Gather accessible CSV/TXT/DAT experiment attachments for the quick file picker
        List<Map<String, String>> availableFiles = collectAccessibleSpectralFiles(user, session);
        request.setAttribute("availableFiles", availableFiles);

        request.getRequestDispatcher("/pages/optical/spectrum-analyzer.jsp").forward(request, response);
    }

    private List<Map<String, String>> collectAccessibleSpectralFiles(User user, HttpSession session) {
        Map<String, Map<String, String>> byTestDataId = new LinkedHashMap<>();
        List<Experiment> sourceExperiments = new ArrayList<>();

        if ("STUDENT".equals(user.getRole())) {
            String studentId = (String) session.getAttribute("studentId");
            if (studentId == null) {
                studentId = userDAO.getStudentId(user.getUserId());
            }
            if (studentId != null) {
                sourceExperiments.addAll(experimentDAO.getByStudent(studentId));
            }
        } else if ("SUPERVISOR".equals(user.getRole())) {
            String supervisorId = (String) session.getAttribute("supervisorId");
            if (supervisorId == null) {
                supervisorId = userDAO.getSupervisorId(user.getUserId());
            }
            if (supervisorId != null) {
                sourceExperiments.addAll(experimentDAO.getBySupervisor(supervisorId));
            }
        }

        // Also include approved repository experiments so every role can inspect published datasets
        List<Experiment> approved = repositoryDAO.getAllApproved();
        if (approved != null) {
            sourceExperiments.addAll(approved);
        }

        for (Experiment exp : sourceExperiments) {
            if (exp == null || exp.getExperimentId() == null) continue;
            List<TestData> files = experimentDAO.getTestData(exp.getExperimentId());
            if (files == null) continue;
            for (TestData td : files) {
                if (td == null || td.getFileName() == null || byTestDataId.containsKey(td.getTestDataId())) continue;
                String lower = td.getFileName().toLowerCase();
                if (lower.endsWith(".csv") || lower.endsWith(".txt") || lower.endsWith(".dat")) {
                    Map<String, String> entry = new LinkedHashMap<>();
                    entry.put("testDataId", td.getTestDataId());
                    entry.put("fileName", td.getFileName());
                    entry.put("testType", td.getTestType() != null ? td.getTestType() : "DATA");
                    entry.put("experimentId", exp.getExperimentId());
                    entry.put("experimentTitle", exp.getTitle() != null ? exp.getTitle() : exp.getExperimentId());
                    entry.put("materialType", exp.getMaterialType() != null ? exp.getMaterialType() : "");
                    byTestDataId.put(td.getTestDataId(), entry);
                }
            }
        }

        return new ArrayList<>(byTestDataId.values());
    }

    private boolean canAccessExperiment(User user, HttpSession session, Experiment experiment) {
        if (experiment == null) return false;
        if ("APPROVED".equalsIgnoreCase(experiment.getStatus())) return true;

        if ("STUDENT".equals(user.getRole())) {
            String studentId = (String) session.getAttribute("studentId");
            if (studentId == null) {
                studentId = userDAO.getStudentId(user.getUserId());
            }
            return studentId != null && studentId.equals(experiment.getStudentId());
        }

        if ("SUPERVISOR".equals(user.getRole())) {
            Integer assignedSupervisorUserId = userDAO.getSupervisorUserIdByStudent(experiment.getStudentId());
            return assignedSupervisorUserId != null && assignedSupervisorUserId == user.getUserId();
        }

        return false;
    }
}
