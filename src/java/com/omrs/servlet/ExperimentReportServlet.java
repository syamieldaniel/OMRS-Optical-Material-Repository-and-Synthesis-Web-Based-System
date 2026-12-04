package com.omrs.servlet;

import com.omrs.dao.ExperimentDAO;
import com.omrs.dao.UserDAO;
import com.omrs.model.Experiment;
import com.omrs.model.User;
import java.io.IOException;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Generates a formal, print/PDF-ready academic lab report for an experiment.
 */
@WebServlet("/experiment/report/*")
public class ExperimentReportServlet extends HttpServlet {
    private final ExperimentDAO experimentDAO = new ExperimentDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String path = req.getPathInfo();
        if (path == null || path.length() <= 1) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Experiment ID is required.");
            return;
        }

        User user = (User) session.getAttribute("user");
        String experimentId = path.substring(1).trim();
        Experiment experiment = experimentDAO.getById(experimentId);
        if (experiment == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Experiment not found.");
            return;
        }

        if (!canViewReport(user, experiment, session)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "You do not have permission to view this lab report.");
            return;
        }

        Map<String, String> supervisorInfo = userDAO.getSupervisorByStudent(experiment.getStudentId());
        String supervisorName = supervisorInfo != null && supervisorInfo.get("name") != null
                ? supervisorInfo.get("name") : "Not assigned";

        req.setAttribute("experiment", experiment);
        req.setAttribute("supervisorName", supervisorName);
        req.getRequestDispatcher("/pages/common/lab-report.jsp").forward(req, resp);
    }

    private boolean canViewReport(User user, Experiment experiment, HttpSession session) {
        if ("APPROVED".equalsIgnoreCase(experiment.getStatus())) {
            return true;
        }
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
