# Deploying OMRS with Docker (Railway / Render)

OMRS is a Java JSP/Servlet + Apache Tomcat 9 + MySQL web application. Because Vercel only hosts Node.js / frontend apps and serverless functions (not Tomcat WAR servers), use **Railway** or **Render** with the included `Dockerfile`.

---

## Option 1: Deploy on Railway (Easiest — Includes Built-In MySQL)

1. Push your latest branch (`main` or `syamiel-dev`) to GitHub.
2. Go to [railway.app](https://railway.app/) and click **New Project → Deploy from GitHub repo**, then select your OMRS repository.
   - Railway automatically detects `Dockerfile`, builds Tomcat 9 + OMRS, and binds to Railway's dynamic `PORT`.
3. In the same Railway project, click **+ New → Database → Add MySQL**.
4. Import the schema into Railway MySQL:
   - Open the MySQL service → **Connect** tab to get the public connection details (or use Railway's **Data / Query** tab).
   - Import `database.sql` into the `railway` database (skip lines 8–10 `DROP DATABASE / CREATE DATABASE / USE omrs_db` if importing into the existing `railway` database).
5. In your **OMRS web service → Variables**, add references to the MySQL service:
   - `MYSQLHOST` = `${{MySQL.MYSQLHOST}}`
   - `MYSQLPORT` = `${{MySQL.MYSQLPORT}}`
   - `MYSQLDATABASE` = `${{MySQL.MYSQLDATABASE}}`
   - `MYSQLUSER` = `${{MySQL.MYSQLUSER}}`
   - `MYSQLPASSWORD` = `${{MySQL.MYSQLPASSWORD}}`
   - *(Optional)* `GEMINI_API_KEY` = your Gemini API key
   - *(Optional)* Attach a Railway **Volume** mounted at `/data/uploads` so uploaded experiment files persist across redeploys.
6. In **Settings → Networking**, click **Generate Domain** to get your live HTTPS URL!

> `docker-entrypoint.sh` automatically builds `OMRS_DB_URL` from `MYSQLHOST` / `MYSQLPORT` / `MYSQLDATABASE` / `MYSQLUSER` / `MYSQLPASSWORD`, so no manual JDBC URL formatting is required on Railway.

---

## Option 2: Deploy on Render (+ Cloud MySQL)

Render does not include managed MySQL on its free tier, so pair it with a free managed MySQL (such as **Aiven** or **TiDB Cloud**):

1. Create a free MySQL database on Aiven or TiDB Cloud and import `database.sql` (skip lines 8–10 if using your provider's default database name).
2. Go to [render.com](https://render.com/) → **New + → Blueprint** (or **Web Service**), connect your GitHub repo, and Render will pick up `render.yaml` and `Dockerfile`.
3. Set these Environment Variables in Render:
   - `OMRS_DB_URL` = `jdbc:mysql://<HOST>:<PORT>/<DATABASE>?useSSL=true&requireSSL=true&connectTimeout=5000&socketTimeout=10000`
   - `OMRS_DB_USER` = your MySQL username
   - `OMRS_DB_PASSWORD` = your MySQL password
   - `OMRS_UPLOAD_DIR` = `/data/uploads`
   - *(Optional)* `GEMINI_API_KEY` = your Gemini API key
4. Deploy! Render runs a health check against `/` and serves OMRS on your `.onrender.com` URL.

---

## Local Test with Docker Compose

Run both MySQL 8 (auto-seeded with `database.sql`) and Tomcat 9 locally:

```bash
docker compose up --build
```

Then open http://localhost:8080/.
