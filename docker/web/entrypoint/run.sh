#!/usr/bin/env bash
set -euo pipefail

# 初回ビルド（workspaceにGradle プロジェクトがある前提。無ければ雛形を作る）
if [ ! -f "settings.gradle" ]; then
  echo "[init] Gradle Webアプリ雛形を作成します..."
  mkdir -p src/main/java/com/example src/main/webapp/WEB-INF
  cat > settings.gradle <<'EOF'
rootProject.name = 'app'
EOF
  cat > build.gradle <<'EOF'
plugins {
    id 'java'
    id 'war'
}
group = 'com.example'
version = '1.0-SNAPSHOT'
repositories { mavenCentral() }
dependencies {
    providedCompile 'jakarta.servlet:jakarta.servlet-api:5.0.0'
}
tasks.named('war') { archiveFileName = 'ROOT.war' }
EOF
  cat > src/main/java/com/example/HelloServlet.java <<'EOF'
package com.example;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;

public class HelloServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
        throws ServletException, IOException {
        resp.setContentType("text/html; charset=UTF-8");
        resp.getWriter().println("<h1>こんにちは、Docker + Gradle + JSP/Servlet!</h1>");
    }
}
EOF
  cat > src/main/webapp/index.jsp <<'EOF'
<%@ page contentType="text/html; charset=UTF-8" %>
<html>
<head><title>Sample JSP</title></head>
<body>
<h2>ようこそ JSP</h2>
<p>日本語入力テスト：あいうえお 漢字 😊</p>
<a href="hello">HelloServlet へ</a>
</body>
</html>
EOF
  cat > src/main/webapp/WEB-INF/web.xml <<'EOF'
<web-app xmlns="https://jakarta.ee/xml/ns/jakartaee"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="https://jakarta.ee/xml/ns/jakartaee
                             https://jakarta.ee/xml/ns/jakartaee/web-app_5_0.xsd"
         version="5.0">
  <servlet>
    <servlet-name>HelloServlet</servlet-name>
    <servlet-class>com.example.HelloServlet</servlet-class>
  </servlet>
  <servlet-mapping>
    <servlet-name>HelloServlet</servlet-name>
    <url-pattern>/hello</url-pattern>
  </servlet-mapping>
</web-app>
EOF
fi

echo "[build] Gradle WAR をビルドします..."
# Gradle がideコンテナに入っている想定なので、軽量にローカル実行できるように gradle-wrapper を使う
if [ ! -f "gradlew" ]; then
  curl -s https://raw.githubusercontent.com/gradle/gradle/master/gradlew -o gradlew
  chmod +x gradlew
  ./gradlew wrapper --gradle-version 8.10
fi
./gradlew clean war --no-daemon

echo "[deploy] WAR を Tomcat へ配置します..."
rm -rf /usr/local/tomcat/webapps/*
cp build/libs/ROOT.war /usr/local/tomcat/webapps/ROOT.war

echo "[start] Tomcat 起動"
exec catalina.sh run
