package com.omrs.servlet;

import com.omrs.dao.ExperimentDAO;
import com.omrs.dao.RepositoryDAO;
import com.omrs.dao.UserDAO;
import com.omrs.model.Experiment;
import com.omrs.model.TestData;
import com.omrs.model.User;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Servlet for downloading test data files from experiments.
 */
@WebServlet(name = "DownloadServlet", urlPatterns = {"/download/*"})
public class DownloadServlet extends HttpServlet {
    private final RepositoryDAO repositoryDAO = new RepositoryDAO();
    private final ExperimentDAO experimentDAO = new ExperimentDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String pathInfo = request.getPathInfo();
        String testDataId = null;

        if (pathInfo != null && !pathInfo.equals("/")) {
            testDataId = pathInfo.substring(1);
        } else {
            testDataId = request.getParameter("testDataId");
            if (testDataId == null) {
                testDataId = request.getParameter("file");
            }
        }

        if (testDataId == null || testDataId.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Test data ID is required");
            return;
        }
        testDataId = testDataId.trim();

        TestData testData = repositoryDAO.getTestDataById(testDataId);
        if (testData == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Test data not found");
            return;
        }

        Experiment experiment = experimentDAO.getById(testData.getExperimentId());
        if (!canAccessExperimentFile(request, experiment)) {
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("user") == null) {
                response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Authentication required to access this file.");
            } else {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "You do not have permission to access this file.");
            }
            return;
        }

        String filePath = testData.getFilePath();
        File file = resolveUploadedFile(request, filePath);

        if (file == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Uploaded file is missing. Ask the student to re-upload the file.");
            return;
        }

        try {
            String safeFileName = sanitizeFileName(testData.getFileName());
            String lowerName = safeFileName.toLowerCase();
            String contentType = "application/octet-stream";
            boolean isViewable = false;

            if (lowerName.endsWith(".jpg") || lowerName.endsWith(".jpeg")) {
                contentType = "image/jpeg";
                isViewable = true;
            } else if (lowerName.endsWith(".png")) {
                contentType = "image/png";
                isViewable = true;
            } else if (lowerName.endsWith(".gif")) {
                contentType = "image/gif";
                isViewable = true;
            } else if (lowerName.endsWith(".svg")) {
                contentType = "image/svg+xml";
                isViewable = true;
            } else if (lowerName.endsWith(".tif") || lowerName.endsWith(".tiff")) {
                contentType = "image/tiff";
                isViewable = true;
            } else if (lowerName.endsWith(".txt")) {
                contentType = "text/plain";
                isViewable = true;
            } else if (lowerName.endsWith(".csv")) {
                contentType = "text/csv";
                isViewable = true;
            } else if (lowerName.endsWith(".dat")) {
                contentType = "text/plain";
                isViewable = true;
            } else if (lowerName.endsWith(".pdf")) {
                contentType = "application/pdf";
                isViewable = true;
            }

            response.setContentType(contentType);
            response.setHeader("X-Content-Type-Options", "nosniff");

            String action = request.getParameter("action");
            if ("view".equals(action) && isViewable) {
                response.setHeader("Content-Disposition", "inline; filename=\"" + safeFileName + "\"");
            } else {
                response.setHeader("Content-Disposition", "attachment; filename=\"" + safeFileName + "\"");
            }

            response.setContentLengthLong(file.length());

            try (FileInputStream fis = new FileInputStream(file);
                 OutputStream out = response.getOutputStream()) {
                byte[] buffer = new byte[4096];
                int bytesRead;
                while ((bytesRead = fis.read(buffer)) != -1) {
                    out.write(buffer, 0, bytesRead);
                }
                out.flush();
            }
        } catch (IOException e) {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Error downloading file: " + e.getMessage());
        }
    }

    private boolean canAccessExperimentFile(HttpServletRequest request, Experiment experiment) {
        if (experiment == null) {
            return false;
        }
        if ("APPROVED".equalsIgnoreCase(experiment.getStatus())) {
            return true;
        }

        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User)) {
            return false;
        }

        User user = (User) session.getAttribute("user");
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

    private String sanitizeFileName(String rawName) {
        if (rawName == null || rawName.trim().isEmpty()) {
            return "download";
        }
        String cleaned = rawName.replaceAll("[\\r\\n\"\\\\/]+", "_").trim();
        return cleaned.isEmpty() ? "download" : cleaned;
    }

    private File resolveUploadedFile(HttpServletRequest request, String storedPath) {
        if (storedPath == null || storedPath.trim().isEmpty()) {
            return null;
        }

        String normalized = storedPath.replace("\\", "/").trim();
        if (normalized.contains("..")) {
            return null;
        }
        String relative = normalized.startsWith("/") ? normalized.substring(1) : normalized;
        List<File> candidates = new ArrayList<>();

        String realPath = request.getServletContext().getRealPath(normalized);
        if (realPath != null) {
            candidates.add(new File(realPath));
        }

        String appRoot = request.getServletContext().getRealPath("/");
        if (appRoot != null) {
            candidates.add(new File(appRoot, relative));
        }

        String uploadBase = firstNonBlank(
                System.getenv("OMRS_UPLOAD_DIR"),
                System.getProperty("omrs.upload.dir"),
                getServletContext().getInitParameter("OMRS_UPLOAD_DIR"));
        if (uploadBase != null) {
            candidates.add(new File(uploadBase, relative.replaceFirst("^uploads/", "")));
            candidates.add(new File(uploadBase, relative));
        }

        String userDir = System.getProperty("user.dir");
        if (userDir != null) {
            candidates.add(new File(userDir, "web/" + relative));
            candidates.add(new File(userDir, "build/web/" + relative));
        }

        String userHome = System.getProperty("user.home");
        if (userHome != null) {
            candidates.add(new File(userHome + File.separator + ".omrs" + File.separator + "uploads",
                    relative.replaceFirst("^uploads/", "")));
        }

        for (File candidate : candidates) {
            if (candidate != null && candidate.exists() && candidate.isFile() && candidate.canRead()) {
                return candidate;
            }
        }

        return null;
    }

    private String firstNonBlank(String... values) {
        if (values == null) {
            return null;
        }
        for (String value : values) {
            if (value != null && !value.trim().isEmpty()) {
                return value.trim();
            }
        }
        return null;
    }
}
