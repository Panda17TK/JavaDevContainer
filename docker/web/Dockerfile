# docker/web/Dockerfile
FROM tomcat:10.1-jdk17-temurin-jammy

ARG TIMEZONE=Asia/Tokyo
ENV DEBIAN_FRONTEND=noninteractive

# 日本語ロケール/フォント
RUN apt-get update && apt-get install -y \
    tzdata locales fontconfig fonts-noto-cjk \
 && ln -snf /usr/share/zoneinfo/$TIMEZONE /etc/localtime \
 && echo $TIMEZONE > /etc/timezone \
 && sed -i 's/# ja_JP.UTF-8/ja_JP.UTF-8/' /etc/locale.gen \
 && locale-gen

ENV LANG=ja_JP.UTF-8 LC_ALL=ja_JP.UTF-8

# 公式イメージは /usr/local/tomcat が CATALINA_HOME
RUN rm -rf /usr/local/tomcat/webapps/*

COPY entrypoint /entrypoint
RUN chmod +x /entrypoint/*.sh

WORKDIR /home/dev/workspace
EXPOSE 8080
