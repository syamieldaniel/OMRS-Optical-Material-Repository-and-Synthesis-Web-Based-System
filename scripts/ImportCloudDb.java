import java.io.BufferedReader;
import java.io.Console;
import java.io.InputStreamReader;
import java.net.URI;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Interactive cloud MySQL importer for OMRS (works with Aiven, Railway, TiDB Cloud, etc.).
 * Run with:
 *   java -cp "web\WEB-INF\lib\mysql-connector-j-9.2.0.jar" scripts\ImportCloudDb.java
 */
public class ImportCloudDb {
    public static void main(String[] args) throws Exception {
        String sqlPath = "database.sql";
        boolean dryRun = args.length > 0 && "--dry-run".equals(args[0]);

        String sqlText = new String(Files.readAllBytes(Paths.get(sqlPath)), StandardCharsets.UTF_8);
        List<String> statements = parseSqlStatements(sqlText);

        if (dryRun) {
            System.out.println("Dry run OK! Parsed " + statements.size() + " SQL statements from " + sqlPath);
            for (int i = 0; i < statements.size(); i++) {
                String preview = statements.get(i).replaceAll("\\s+", " ");
                if (preview.length() > 75) preview = preview.substring(0, 75) + "...";
                System.out.println("  [" + (i + 1) + "] " + preview);
            }
            return;
        }

        BufferedReader in = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8));
        Console console = System.console();

        System.out.println("====================================================");
        System.out.println("  OMRS Cloud MySQL Importer (Aiven / Railway / TiDB)");
        System.out.println("====================================================");
        System.out.println("Paste your Service URI (e.g. mysql://user:pass@host:port/defaultdb?ssl-mode=REQUIRED)");
        System.out.println("OR press Enter to type Host, Port, Database, User, Password manually:");
        System.out.print("> ");
        String uriInput = readLineSafe(in);

        String host;
        String port;
        String dbName;
        String user;
        String password;
        String sslParam = "sslMode=REQUIRED";

        if (!uriInput.isEmpty()) {
            String normalized = uriInput.trim();
            if (normalized.startsWith("jdbc:")) {
                normalized = normalized.substring(5);
            }
            URI uri = new URI(normalized);
            host = uri.getHost();
            port = uri.getPort() > 0 ? String.valueOf(uri.getPort()) : "3306";
            String path = uri.getPath() != null ? uri.getPath().replaceFirst("^/", "") : "";
            dbName = path.isEmpty() ? "defaultdb" : path;

            String userInfo = uri.getRawUserInfo();
            if (userInfo != null && userInfo.contains(":")) {
                int idx = userInfo.indexOf(':');
                user = URLDecoder.decode(userInfo.substring(0, idx), "UTF-8");
                password = URLDecoder.decode(userInfo.substring(idx + 1), "UTF-8");
            } else if (userInfo != null && !userInfo.isEmpty()) {
                user = URLDecoder.decode(userInfo, "UTF-8");
                password = promptSecret(console, in, "MySQL Password: ");
            } else {
                System.out.print("MySQL Username [avnadmin]: ");
                user = defaultIfEmpty(readLineSafe(in), "avnadmin");
                password = promptSecret(console, in, "MySQL Password: ");
            }

            String query = uri.getQuery();
            if (query != null && query.toLowerCase().contains("ssl-mode=disabled")) {
                sslParam = "useSSL=false&allowPublicKeyRetrieval=true";
            }
        } else {
            System.out.print("Host (e.g. mysql-xxx.aivencloud.com): ");
            host = readLineSafe(in);
            System.out.print("Port [3306]: ");
            port = defaultIfEmpty(readLineSafe(in), "3306");
            System.out.print("Database Name [defaultdb]: ");
            dbName = defaultIfEmpty(readLineSafe(in), "defaultdb");
            System.out.print("Username [avnadmin]: ");
            user = defaultIfEmpty(readLineSafe(in), "avnadmin");
            password = promptSecret(console, in, "Password: ");
            System.out.print("Use SSL? (Y/n) [Y]: ");
            String sslChoice = readLineSafe(in);
            if ("n".equalsIgnoreCase(sslChoice) || "no".equalsIgnoreCase(sslChoice)) {
                sslParam = "useSSL=false&allowPublicKeyRetrieval=true";
            }
        }

        if (host == null || host.trim().isEmpty()) {
            System.err.println("ERROR: Host cannot be empty.");
            System.exit(1);
        }

        String jdbcUrl = "jdbc:mysql://" + host.trim() + ":" + port.trim() + "/" + dbName.trim()
                + "?" + sslParam + "&connectTimeout=10000&socketTimeout=30000";

        System.out.println();
        System.out.println("Connecting to: " + jdbcUrl);
        Class.forName("com.mysql.cj.jdbc.Driver");

        try (Connection conn = DriverManager.getConnection(jdbcUrl, user, password);
             Statement stmt = conn.createStatement()) {

            System.out.println("Connected successfully! Importing " + statements.size() + " statements from " + sqlPath + "...");
            int executed = 0;
            for (String sql : statements) {
                stmt.execute(sql);
                executed++;
            }
            System.out.println("Imported " + executed + " statements successfully!");

            System.out.println();
            System.out.println("Tables now in '" + dbName + "':");
            try (ResultSet rs = stmt.executeQuery("SHOW TABLES")) {
                int count = 0;
                while (rs.next()) {
                    System.out.println("  - " + rs.getString(1));
                    count++;
                }
                System.out.println("Total tables: " + count);
            }
        }

        String renderUrl = "jdbc:mysql://" + host.trim() + ":" + port.trim() + "/" + dbName.trim()
                + "?" + sslParam + "&connectTimeout=5000&socketTimeout=10000";

        System.out.println();
        System.out.println("====================================================");
        System.out.println("  COPY THESE EXACT VALUES INTO RENDER ENVIRONMENT");
        System.out.println("====================================================");
        System.out.println("OMRS_DB_URL      = " + renderUrl);
        System.out.println("OMRS_DB_USER     = " + user);
        System.out.println("OMRS_DB_PASSWORD = (your MySQL password)");
        System.out.println("OMRS_UPLOAD_DIR  = /data/uploads");
        System.out.println("====================================================");
    }

    private static List<String> parseSqlStatements(String sqlText) {
        List<String> result = new ArrayList<>();
        StringBuilder current = new StringBuilder();
        boolean inSingleQuote = false;
        boolean inDoubleQuote = false;
        boolean inLineComment = false;
        boolean inBlockComment = false;

        int len = sqlText.length();
        for (int i = 0; i < len; i++) {
            char c = sqlText.charAt(i);
            char next = (i + 1 < len) ? sqlText.charAt(i + 1) : '\0';

            if (inLineComment) {
                if (c == '\n') {
                    inLineComment = false;
                    current.append('\n');
                }
                continue;
            }
            if (inBlockComment) {
                if (c == '*' && next == '/') {
                    inBlockComment = false;
                    i++;
                }
                continue;
            }
            if (inSingleQuote) {
                current.append(c);
                if (c == '\\' && i + 1 < len) {
                    current.append(next);
                    i++;
                } else if (c == '\'' && next == '\'') {
                    current.append(next);
                    i++;
                } else if (c == '\'') {
                    inSingleQuote = false;
                }
                continue;
            }
            if (inDoubleQuote) {
                current.append(c);
                if (c == '\\' && i + 1 < len) {
                    current.append(next);
                    i++;
                } else if (c == '"') {
                    inDoubleQuote = false;
                }
                continue;
            }

            if (c == '-' && next == '-') {
                inLineComment = true;
                i++;
                continue;
            }
            if (c == '/' && next == '*') {
                inBlockComment = true;
                i++;
                continue;
            }
            if (c == '\'') {
                inSingleQuote = true;
                current.append(c);
                continue;
            }
            if (c == '"') {
                inDoubleQuote = true;
                current.append(c);
                continue;
            }
            if (c == ';') {
                addIfCloudSafe(result, current.toString());
                current.setLength(0);
                continue;
            }
            current.append(c);
        }
        addIfCloudSafe(result, current.toString());
        return result;
    }

    private static void addIfCloudSafe(List<String> list, String raw) {
        String trimmed = raw.trim();
        if (trimmed.isEmpty()) return;
        String upper = trimmed.toUpperCase();
        if (upper.startsWith("DROP DATABASE") || upper.startsWith("CREATE DATABASE") || upper.startsWith("USE ")) {
            return;
        }
        list.add(trimmed);
    }

    private static String readLineSafe(BufferedReader in) throws Exception {
        String line = in.readLine();
        return line == null ? "" : line.trim();
    }

    private static String promptSecret(Console console, BufferedReader in, String prompt) throws Exception {
        if (console != null) {
            char[] chars = console.readPassword(prompt);
            return chars == null ? "" : new String(chars);
        }
        System.out.print(prompt);
        return readLineSafe(in);
    }

    private static String defaultIfEmpty(String value, String fallback) {
        return (value == null || value.trim().isEmpty()) ? fallback : value.trim();
    }
}
