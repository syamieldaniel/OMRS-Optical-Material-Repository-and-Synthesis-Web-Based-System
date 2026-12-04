package com.omrs.servlet;

import com.omrs.dao.BookmarkDAO;
import com.omrs.dao.RepositoryDAO;
import com.omrs.model.Experiment;
import com.omrs.model.User;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Handles Saved Studies ("Bookmarks") page and JSON toggle endpoint.
 */
@WebServlet(name = "BookmarkServlet", urlPatterns = {
    "/saved-studies",
    "/api/bookmarks/*"
})
public class BookmarkServlet extends HttpServlet {
    private final BookmarkDAO bookmarkDAO = new BookmarkDAO();
    private final RepositoryDAO repositoryDAO = new RepositoryDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("user");
        List<Experiment> saved = bookmarkDAO.getSavedExperiments(user.getUserId());
        req.setAttribute("savedExperiments", saved);
        req.getRequestDispatcher("/pages/repository/saved.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        boolean isApi = "/api/bookmarks".equals(req.getServletPath());

        if (session == null || !(session.getAttribute("user") instanceof User)) {
            if (isApi) {
                writeJson(resp, HttpServletResponse.SC_UNAUTHORIZED, "{\"success\":false,\"message\":\"Login required\"}");
            } else {
                resp.sendRedirect(req.getContextPath() + "/login");
            }
            return;
        }

        User user = (User) session.getAttribute("user");
        String experimentId = req.getParameter("experimentId");
        if (experimentId == null || experimentId.trim().isEmpty()) {
            if (isApi) {
                writeJson(resp, HttpServletResponse.SC_BAD_REQUEST, "{\"success\":false,\"message\":\"experimentId required\"}");
            } else {
                resp.sendRedirect(req.getContextPath() + "/saved-studies");
            }
            return;
        }
        experimentId = experimentId.trim();

        if (isApi) {
            Experiment approved = repositoryDAO.getApprovedById(experimentId);
            if (approved == null) {
                writeJson(resp, HttpServletResponse.SC_NOT_FOUND, "{\"success\":false,\"message\":\"Approved study not found\"}");
                return;
            }
            boolean bookmarked = bookmarkDAO.toggleBookmark(user.getUserId(), experimentId);
            int count = bookmarkDAO.countBookmarks(user.getUserId());
            writeJson(resp, HttpServletResponse.SC_OK,
                    "{\"success\":true,\"bookmarked\":" + bookmarked + ",\"count\":" + count + "}");
            return;
        }

        String action = req.getParameter("action");
        if ("remove".equals(action)) {
            bookmarkDAO.removeBookmark(user.getUserId(), experimentId);
        } else {
            bookmarkDAO.toggleBookmark(user.getUserId(), experimentId);
        }
        resp.sendRedirect(req.getContextPath() + "/saved-studies");
    }

    private void writeJson(HttpServletResponse resp, int status, String json) throws IOException {
        resp.setStatus(status);
        resp.setContentType("application/json;charset=UTF-8");
        try (PrintWriter out = resp.getWriter()) {
            out.print(json);
        }
    }
}
