package com.omrs.servlet;

import com.omrs.dao.ExperimentDAO;
import com.omrs.dao.RepositoryDAO;
import com.omrs.dao.UserDAO;
import com.omrs.model.Experiment;
import com.omrs.model.User;
import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Side-by-Side Experiment Comparison Workbench (/compare).
 * Allows comparing 2-3 accessible experiments across materials, conditions, methods, and findings.
 */
@WebServlet("/compare")
public class ExperimentCompareServlet extends HttpServlet {
    private final ExperimentDAO experimentDAO = new ExperimentDAO();
    private final RepositoryDAO repositoryDAO = new RepositoryDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("user");
        List<Experiment> available = collectAccessibleExperiments(user, session);

        String exp1 = trimParam(req.getParameter("exp1"));
        String exp2 = trimParam(req.getParameter("exp2"));
        String exp3 = trimParam(req.getParameter("exp3"));

        // Auto-select first 2 studies if user opened /compare directly without parameters
        if (exp1.isEmpty() && exp2.isEmpty() && exp3.isEmpty() && available.size() >= 2) {
            exp1 = available.get(0).getExperimentId();
            exp2 = available.get(1).getExperimentId();
        } else if (!exp1.isEmpty() && exp2.isEmpty() && available.size() >= 2) {
            // If user clicked "Compare" from a single study, pre-fill a second study for instant comparison
            for (Experiment candidate : available) {
                if (!exp1.equals(candidate.getExperimentId())) {
                    exp2 = candidate.getExperimentId();
                    break;
                }
            }
        }

        Set<String> requestedIds = new LinkedHashSet<>();
        if (!exp1.isEmpty()) requestedIds.add(exp1);
        if (!exp2.isEmpty()) requestedIds.add(exp2);
        if (!exp3.isEmpty()) requestedIds.add(exp3);

        List<Experiment> selected = new ArrayList<>();
        for (String id : requestedIds) {
            Experiment full = experimentDAO.getById(id);
            if (full != null && canAccess(user, session, full)) {
                selected.add(full);
            }
        }

        req.setAttribute("availableExperiments", available);
        req.setAttribute("selectedExperiments", selected);
        req.setAttribute("selectedExp1", exp1);
        req.setAttribute("selectedExp2", exp2);
        req.setAttribute("selectedExp3", exp3);

        req.getRequestDispatcher("/pages/repository/compare.jsp").forward(req, resp);
    }

    private List<Experiment> collectAccessibleExperiments(User user, HttpSession session) {
        Map<String, Experiment> byId = new LinkedHashMap<>();

        if ("STUDENT".equals(user.getRole())) {
            String studentId = (String) session.getAttribute("studentId");
            if (studentId == null) studentId = userDAO.getStudentId(user.getUserId());
            if (studentId != null) {
                for (Experiment e : experimentDAO.getByStudent(studentId)) {
                    if (e != null && e.getExperimentId() != null) byId.put(e.getExperimentId(), e);
                }
            }
        } else if ("SUPERVISOR".equals(user.getRole())) {
            String supervisorId = (String) session.getAttribute("supervisorId");
            if (supervisorId == null) supervisorId = userDAO.getSupervisorId(user.getUserId());
            if (supervisorId != null) {
                for (Experiment e : experimentDAO.getBySupervisor(supervisorId)) {
                    if (e != null && e.getExperimentId() != null) byId.put(e.getExperimentId(), e);
                }
            }
        }

        List<Experiment> approved = repositoryDAO.getAllApproved();
        if (approved != null) {
            for (Experiment e : approved) {
                if (e != null && e.getExperimentId() != null && !byId.containsKey(e.getExperimentId())) {
                    byId.put(e.getExperimentId(), e);
                }
            }
        }

        return new ArrayList<>(byId.values());
    }

    private boolean canAccess(User user, HttpSession session, Experiment exp) {
        if (exp == null) return false;
        if ("APPROVED".equalsIgnoreCase(exp.getStatus())) return true;
        if ("STUDENT".equals(user.getRole())) {
            String studentId = (String) session.getAttribute("studentId");
            if (studentId == null) studentId = userDAO.getStudentId(user.getUserId());
            return studentId != null && studentId.equals(exp.getStudentId());
        }
        if ("SUPERVISOR".equals(user.getRole())) {
            Integer assignedSupervisorUserId = userDAO.getSupervisorUserIdByStudent(exp.getStudentId());
            return assignedSupervisorUserId != null && assignedSupervisorUserId == user.getUserId();
        }
        return false;
    }

    private String trimParam(String value) {
        return value == null ? "" : value.trim();
    }
}
