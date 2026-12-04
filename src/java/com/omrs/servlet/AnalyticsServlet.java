package com.omrs.servlet;

import com.omrs.config.DBConnection;
import com.omrs.dao.ExperimentDAO;
import com.omrs.dao.RepositoryDAO;
import com.omrs.dao.UserDAO;
import com.omrs.model.Experiment;
import com.omrs.model.User;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Role-aware Research Analytics dashboard with Chart.js visualizations.
 */
@WebServlet("/analytics")
public class AnalyticsServlet extends HttpServlet {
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
        String role = user.getRole();
        List<Experiment> experiments = new ArrayList<>();
        String scopeTitle;
        String scopeSubtitle;

        if ("STUDENT".equals(role)) {
            String studentId = (String) session.getAttribute("studentId");
            if (studentId == null) studentId = userDAO.getStudentId(user.getUserId());
            if (studentId != null) experiments = experimentDAO.getByStudent(studentId);
            scopeTitle = "My Research Analytics";
            scopeSubtitle = "Visual summary of your experiment submissions, optical materials, characterization methods, and quiz performance.";
        } else if ("SUPERVISOR".equals(role)) {
            String supervisorId = (String) session.getAttribute("supervisorId");
            if (supervisorId == null) supervisorId = userDAO.getSupervisorId(user.getUserId());
            if (supervisorId != null) experiments = experimentDAO.getBySupervisor(supervisorId);
            scopeTitle = "Supervisor Lab Analytics";
            scopeSubtitle = "Overview of experiment progress, material focus, and characterization activity across your supervised students.";
        } else {
            experiments = repositoryDAO.getAllApproved();
            scopeTitle = "Repository Optical Research Analytics";
            scopeSubtitle = "Published optical materials distribution, characterization methods, and monthly research trends across OMRS.";
        }

        if (experiments == null) experiments = new ArrayList<>();

        int approved = 0, pending = 0, draft = 0, rejected = 0;
        Map<String, Integer> byMaterial = new LinkedHashMap<>();
        Map<String, Integer> byMonth = new TreeMap<>();
        Map<String, Integer> byMethod = new LinkedHashMap<>();
        Map<String, Integer> byStudent = new LinkedHashMap<>();
        SimpleDateFormat monthFmt = new SimpleDateFormat("yyyy-MM");

        for (Experiment e : experiments) {
            if (e == null) continue;
            String status = e.getStatus() != null ? e.getStatus().toUpperCase() : "DRAFT";
            if ("APPROVED".equals(status)) approved++;
            else if ("PENDING".equals(status)) pending++;
            else if ("REJECTED".equals(status)) rejected++;
            else draft++;

            String mat = e.getMaterialType() != null && !e.getMaterialType().trim().isEmpty()
                    ? e.getMaterialType().trim() : "Unspecified";
            byMaterial.put(mat, byMaterial.getOrDefault(mat, 0) + 1);

            if (e.getExperimentDate() != null) {
                String m = monthFmt.format(e.getExperimentDate());
                byMonth.put(m, byMonth.getOrDefault(m, 0) + 1);
            }

            if (e.getCharacterizationMethods() != null && !e.getCharacterizationMethods().trim().isEmpty()) {
                String[] parts = e.getCharacterizationMethods().split("[,;/]+");
                for (String rawMethod : parts) {
                    String method = rawMethod.trim();
                    if (!method.isEmpty()) {
                        byMethod.put(method, byMethod.getOrDefault(method, 0) + 1);
                    }
                }
            }

            if ("SUPERVISOR".equals(role)) {
                String sName = e.getStudentName() != null && !e.getStudentName().trim().isEmpty()
                        ? e.getStudentName().trim()
                        : (e.getStudentId() != null ? e.getStudentId() : "Student");
                byStudent.put(sName, byStudent.getOrDefault(sName, 0) + 1);
            }
        }

        List<Map.Entry<String, Integer>> topMaterials = sortDescending(byMaterial, 8);
        List<Map.Entry<String, Integer>> topMethods = sortDescending(byMethod, 8);
        List<Map.Entry<String, Integer>> topStudents = sortDescending(byStudent, 8);

        int total = experiments.size();
        int approvalRate = total > 0 ? Math.round((approved * 100.0f) / total) : 0;

        double[] quizStats = fetchQuizStats(user);
        int quizAttempts = (int) quizStats[0];
        int avgQuizPct = (int) Math.round(quizStats[1]);

        req.setAttribute("scopeTitle", scopeTitle);
        req.setAttribute("scopeSubtitle", scopeSubtitle);
        req.setAttribute("totalExperiments", total);
        req.setAttribute("approvedCount", approved);
        req.setAttribute("pendingCount", pending);
        req.setAttribute("draftCount", draft);
        req.setAttribute("rejectedCount", rejected);
        req.setAttribute("approvalRate", approvalRate);
        req.setAttribute("uniqueMaterials", byMaterial.size());
        req.setAttribute("quizAttempts", quizAttempts);
        req.setAttribute("avgQuizPct", avgQuizPct);

        req.setAttribute("materialLabelsJson", toJsonStrings(topMaterials));
        req.setAttribute("materialValuesJson", toJsonInts(topMaterials));
        req.setAttribute("monthLabelsJson", toJsonStringsFromMap(byMonth));
        req.setAttribute("monthValuesJson", toJsonIntsFromMap(byMonth));
        req.setAttribute("methodLabelsJson", toJsonStrings(topMethods));
        req.setAttribute("methodValuesJson", toJsonInts(topMethods));
        req.setAttribute("studentLabelsJson", toJsonStrings(topStudents));
        req.setAttribute("studentValuesJson", toJsonInts(topStudents));
        req.setAttribute("isSupervisorAnalytics", "SUPERVISOR".equals(role));

        req.getRequestDispatcher("/pages/common/analytics.jsp").forward(req, resp);
    }

    private double[] fetchQuizStats(User user) {
        String sql = "STUDENT".equals(user.getRole())
                ? "SELECT COUNT(*) AS cnt, COALESCE(AVG(CASE WHEN total_questions > 0 THEN (score * 100.0 / total_questions) ELSE 0 END), 0) AS avg_pct FROM learning_quiz_attempts WHERE user_id = ?"
                : "SELECT COUNT(*) AS cnt, COALESCE(AVG(CASE WHEN total_questions > 0 THEN (score * 100.0 / total_questions) ELSE 0 END), 0) AS avg_pct FROM learning_quiz_attempts";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if ("STUDENT".equals(user.getRole())) {
                ps.setInt(1, user.getUserId());
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new double[]{rs.getInt("cnt"), rs.getDouble("avg_pct")};
                }
            }
        } catch (Exception ignored) {
            // Table may not exist yet in minimal DB setups
        }
        return new double[]{0, 0};
    }

    private List<Map.Entry<String, Integer>> sortDescending(Map<String, Integer> map, int limit) {
        List<Map.Entry<String, Integer>> list = new ArrayList<>(map.entrySet());
        Collections.sort(list, new Comparator<Map.Entry<String, Integer>>() {
            @Override
            public int compare(Map.Entry<String, Integer> a, Map.Entry<String, Integer> b) {
                return b.getValue().compareTo(a.getValue());
            }
        });
        return list.size() > limit ? list.subList(0, limit) : list;
    }

    private String toJsonStrings(List<Map.Entry<String, Integer>> entries) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < entries.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append("\"").append(escapeJson(entries.get(i).getKey())).append("\"");
        }
        sb.append("]");
        return sb.toString();
    }

    private String toJsonInts(List<Map.Entry<String, Integer>> entries) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < entries.size(); i++) {
            if (i > 0) sb.append(",");
            sb.append(entries.get(i).getValue());
        }
        sb.append("]");
        return sb.toString();
    }

    private String toJsonStringsFromMap(Map<String, Integer> map) {
        StringBuilder sb = new StringBuilder("[");
        int i = 0;
        for (String key : map.keySet()) {
            if (i++ > 0) sb.append(",");
            sb.append("\"").append(escapeJson(key)).append("\"");
        }
        sb.append("]");
        return sb.toString();
    }

    private String toJsonIntsFromMap(Map<String, Integer> map) {
        StringBuilder sb = new StringBuilder("[");
        int i = 0;
        for (Integer val : map.values()) {
            if (i++ > 0) sb.append(",");
            sb.append(val);
        }
        sb.append("]");
        return sb.toString();
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\r", "").replace("\n", " ");
    }
}
