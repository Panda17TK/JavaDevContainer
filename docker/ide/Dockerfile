FROM ubuntu:22.04

ARG TIMEZONE=Asia/Tokyo
ENV DEBIAN_FRONTEND=noninteractive

# 基本ツール & 日本語ロケール/フォント
RUN apt-get update && apt-get install -y \
    curl wget git unzip tzdata locales ca-certificates \
    fontconfig \
    fonts-noto-cjk \
    && ln -snf /usr/share/zoneinfo/$TIMEZONE /etc/localtime \
    && echo $TIMEZONE > /etc/timezone \
    && sed -i 's/# ja_JP.UTF-8/ja_JP.UTF-8/' /etc/locale.gen \
    && locale-gen

ENV LANG=ja_JP.UTF-8 LC_ALL=ja_JP.UTF-8

# JDK 17
RUN apt-get update && apt-get install -y openjdk-17-jdk

# Gradle（公式バイナリ）
ENV GRADLE_VERSION=8.10
RUN curl -fsSL https://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-bin.zip -o /tmp/gradle.zip \
    && unzip -q /tmp/gradle.zip -d /opt \
    && ln -s /opt/gradle-${GRADLE_VERSION}/bin/gradle /usr/local/bin/gradle \
    && rm /tmp/gradle.zip

# code-server
RUN curl -fsSL https://code-server.dev/install.sh | sh

# 開発ユーザ
RUN useradd -ms /bin/bash dev
USER dev
WORKDIR /home/dev

# 初期ワークスペース
RUN mkdir -p /home/dev/workspace
EXPOSE 8443

# code-server 起動（パスワードは環境変数 PASSWORD）
CMD ["bash", "-lc", "code-server --bind-addr 0.0.0.0:8443 --auth password /home/dev/workspace"]
