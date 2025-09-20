set -euo pipefail

# ---- 設定（必要なら変更） ----
SERVICE_WEB=${SERVICE_WEB:-java-web}     # web サービス名
SERVICE_IDE=${SERVICE_IDE:-java-ide}     # ide サービス名
SERVICE_DB=${SERVICE_DB:-java-mysql}     # mysql サービス名
APP_DIR=/home/dev/workspace              # コンテナ内ワークスペース
WAR_NAME=ROOT.war
TOMCAT_HOME=/usr/local/tomcat            # 公式 tomcat イメージの場合
SQL_FILE=${SQL_FILE:-db/start.sql}       # 流す SQL のパス（ホスト側）
# ----------------------------------

echo "[mysql] 起動します..."
docker compose up -d "$SERVICE_DB"

echo "[mysql] 起動完了を待機中 (health=healthy)..."
until [ "$(docker inspect --format='{{if .State.Health}}{{.State.Health.Status}}{{end}}' "$SERVICE_DB")" = "healthy" ]; do
  sleep 2
done

if [ -f "$SQL_FILE" ]; then
  echo "[mysql] $SQL_FILE を適用します..."
  # コンテナ内の DB 名を取得（未設定なら mysql を使う）
  DB_NAME=$(docker compose exec -T "$SERVICE_DB" bash -lc 'echo -n ${MYSQL_DATABASE:-}')
  [ -z "$DB_NAME" ] && DB_NAME="mysql"

  # ローカルの start.sql をそのまま標準入力で流し込み
  docker compose exec -T "$SERVICE_DB" bash -lc \
    'mysql --protocol=TCP -u root -p"$MYSQL_ROOT_PASSWORD" --default-character-set=utf8mb4 --force '"$DB_NAME" \
    < "$SQL_FILE"
else
  echo "[mysql] $SQL_FILE が見つからないためスキップします。"
fi

echo "[build] IDE/WEB を起動..."
docker compose up -d "$SERVICE_IDE" "$SERVICE_WEB"

echo "[build] WAR をビルドします..."
docker compose exec -T "$SERVICE_IDE" bash -lc "
  cd $APP_DIR &&
  if [ ! -f gradlew ]; then
    curl -s https://raw.githubusercontent.com/gradle/gradle/master/gradlew -o gradlew && chmod +x gradlew && ./gradlew wrapper --gradle-version 8.10
  fi &&
  ./gradlew clean war --no-daemon
"

echo "[deploy] WAR を Tomcat へ配置します..."
docker compose exec -T "$SERVICE_WEB" bash -lc "
  rm -rf $TOMCAT_HOME/webapps/ROOT $TOMCAT_HOME/webapps/$WAR_NAME &&
  cp $APP_DIR/build/libs/$WAR_NAME $TOMCAT_HOME/webapps/$WAR_NAME
"

echo "[ok] デプロイ完了 → http://localhost:8080/"
