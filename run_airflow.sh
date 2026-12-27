#!/usr/bin/env bash
# Build and start Airflow for this project (local Docker or GitHub Codespaces).
set -e
cd "$(dirname "$0")"

docker build -t delivery-airflow - < Dockerfile.airflow
docker rm -f airflow >/dev/null 2>&1 || true

args=()
if [ -n "$CODESPACE_NAME" ]; then
  args+=(-e "AIRFLOW__API__BASE_URL=https://${CODESPACE_NAME}-8080.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}")
  args+=(-e AIRFLOW__CORE__EXECUTION_API_SERVER_URL=http://localhost:8080/execution/)
  args+=(-e "FORWARDED_ALLOW_IPS=*")
fi

docker run -d --name airflow -p 8080:8080 --user "$(id -u):0" -v "$PWD":/opt/project \
  -e AIRFLOW__CORE__DAGS_FOLDER=/opt/project/airflow_project/dags \
  -e AIRFLOW__CORE__LOAD_EXAMPLES=false \
  "${args[@]}" delivery-airflow standalone

echo "Wait about a minute, then get the password with:"
echo "docker exec airflow cat /opt/airflow/simple_auth_manager_passwords.json.generated"
