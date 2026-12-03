#!/bin/sh
set -e

APP_PORT="${PORT:-8080}"

# Update Tomcat HTTP connector port for Railway / Render dynamic PORT
sed -i "s/Connector port=\"[0-9]*\" protocol=\"HTTP\/1.1\"/Connector port=\"${APP_PORT}\" protocol=\"HTTP\/1.1\"/" \
    /usr/local/tomcat/conf/server.xml

# Auto-configure JDBC from Railway MySQL variables when OMRS_DB_URL is not set
if [ -z "${OMRS_DB_URL}" ] && [ -n "${MYSQLHOST}" ]; then
    DB_PORT="${MYSQLPORT:-3306}"
    DB_NAME="${MYSQLDATABASE:-railway}"
    DB_SSL_MODE="${OMRS_DB_SSL:-false}"
    export OMRS_DB_URL="jdbc:mysql://${MYSQLHOST}:${DB_PORT}/${DB_NAME}?useSSL=${DB_SSL_MODE}&allowPublicKeyRetrieval=true&connectTimeout=5000&socketTimeout=10000"
    export OMRS_DB_USER="${OMRS_DB_USER:-${MYSQLUSER:-root}}"
    export OMRS_DB_PASSWORD="${OMRS_DB_PASSWORD:-${MYSQLPASSWORD:-}}"
    echo "[OMRS] Configured database from MYSQLHOST (${MYSQLHOST}:${DB_PORT}/${DB_NAME})"
fi

# Ensure upload directory exists
UPLOAD_DIR="${OMRS_UPLOAD_DIR:-/data/uploads}"
mkdir -p "${UPLOAD_DIR}"

echo "[OMRS] Starting Apache Tomcat on port ${APP_PORT}..."
exec catalina.sh run
