package com.omrs.dao;

import com.omrs.config.DBConnection;
import com.omrs.model.Experiment;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data access for Repository Bookmarks ("Saved Studies").
 * Auto-creates the saved_studies table on first use (Aiven MySQL 8 compatible).
 */
public class BookmarkDAO {
    private static volatile boolean schemaChecked = false;

    private void ensureSchema() {
        if (schemaChecked) return;
        synchronized (BookmarkDAO.class) {
            if (schemaChecked) return;
            String ddl = "CREATE TABLE IF NOT EXISTS saved_studies ("
                    + "bookmark_id INT PRIMARY KEY AUTO_INCREMENT, "
                    + "user_id INT NOT NULL, "
                    + "experiment_id VARCHAR(20) NOT NULL, "
                    + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, "
                    + "UNIQUE KEY unique_user_experiment (user_id, experiment_id), "
                    + "FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE, "
                    + "FOREIGN KEY (experiment_id) REFERENCES experiments(experiment_id) ON DELETE CASCADE"
                    + ")";
            try (Connection conn = DBConnection.getConnection();
                 Statement st = conn.createStatement()) {
                st.execute(ddl);
                schemaChecked = true;
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    public boolean isBookmarked(int userId, String experimentId) {
        ensureSchema();
        String sql = "SELECT 1 FROM saved_studies WHERE user_id = ? AND experiment_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, experimentId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean toggleBookmark(int userId, String experimentId) {
        ensureSchema();
        if (isBookmarked(userId, experimentId)) {
            removeBookmark(userId, experimentId);
            return false;
        }
        String sql = "INSERT IGNORE INTO saved_studies (user_id, experiment_id) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, experimentId);
            ps.executeUpdate();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean removeBookmark(int userId, String experimentId) {
        ensureSchema();
        String sql = "DELETE FROM saved_studies WHERE user_id = ? AND experiment_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, experimentId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public int countBookmarks(int userId) {
        ensureSchema();
        String sql = "SELECT COUNT(*) FROM saved_studies WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public List<Experiment> getSavedExperiments(int userId) {
        ensureSchema();
        List<Experiment> list = new ArrayList<>();
        String sql = "SELECT e.experiment_id, e.student_id, e.title, e.experiment_date, e.material_type, "
                + "e.concentration, e.characterization_methods, e.study_objective, e.status, "
                + "u.username AS student_username, u.full_name AS student_full_name, ss.created_at AS saved_at "
                + "FROM saved_studies ss "
                + "JOIN experiments e ON ss.experiment_id = e.experiment_id "
                + "JOIN students s ON e.student_id = s.student_id "
                + "JOIN users u ON s.user_id = u.user_id "
                + "WHERE ss.user_id = ? AND e.status = 'APPROVED' "
                + "ORDER BY ss.created_at DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Experiment e = new Experiment();
                    e.setExperimentId(rs.getString("experiment_id"));
                    e.setStudentId(rs.getString("student_id"));
                    e.setTitle(rs.getString("title"));
                    e.setExperimentDate(rs.getDate("experiment_date"));
                    e.setMaterialType(rs.getString("material_type"));
                    e.setConcentration(rs.getString("concentration"));
                    e.setCharacterizationMethods(rs.getString("characterization_methods"));
                    e.setStudyObjective(rs.getString("study_objective"));
                    e.setStatus(rs.getString("status"));
                    String fullName = rs.getString("student_full_name");
                    e.setStudentName(fullName != null && !fullName.trim().isEmpty() ? fullName : rs.getString("student_username"));
                    list.add(e);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
