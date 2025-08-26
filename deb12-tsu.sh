#!/bin/bash

# 定义新源的内容
NEW_SOURCE_CONTENT="Types: deb\nURIs: https://mirrors.tuna.tsinghua.edu.cn/debian/\nSuites: bookworm bookworm-updates bookworm-backports\nComponents: main contrib non-free non-free-firmware\nSigned-By: /usr/share/keyrings/debian-archive-keyring.gpg\n\nTypes: deb\nURIs: https://security.debian.org/debian-security\nSuites: bookworm-security\nComponents: main contrib non-free non-free-firmware\nSigned-By: /usr/share/keyrings/debian-archive-keyring.gpg\n"

# 检查当前用户是否为 root
if [ "$EUID" -ne 0 ]; then
  echo "请使用 sudo 运行此脚本！"
  exit 1
fi

echo "---"
echo "开始更换 Debian 12 软件源..."

# 检查并处理新格式的配置文件
if [ -f "/etc/apt/sources.list.d/debian.sources" ]; then
  TARGET_FILE="/etc/apt/sources.list.d/debian.sources"
  echo "检测到文件: /etc/apt/sources.list.d/debian.sources"
  echo "正在备份原有软件源文件到 ${TARGET_FILE}.bak"
  cp "$TARGET_FILE" "${TARGET_FILE}.bak"
  
  echo "正在写入清华大学镜像站的软件源..."
  echo -e "$NEW_SOURCE_CONTENT" > "$TARGET_FILE"

# 检查并处理旧格式的配置文件
elif [ -f "/etc/apt/sources.list" ]; then
  TARGET_FILE="/etc/apt/sources.list"
  echo "检测到文件: /etc/apt/sources.list"
  echo "正在备份原有软件源文件到 ${TARGET_FILE}.bak"
  cp "$TARGET_FILE" "${TARGET_FILE}.bak"
  
  echo "正在写入清华大学镜像站的软件源..."
  echo -e "$NEW_SOURCE_CONTENT" > "$TARGET_FILE"

else
  echo "未找到任何软件源配置文件，请检查您的系统。"
  exit 1
fi

# 更新软件包列表
echo "正在更新软件包列表..."
apt update

echo "---"
echo "软件源已成功更换！"
echo "旧的配置文件已备份至 ${TARGET_FILE}.bak"
echo "为了确保没有残留源，建议检查 /etc/apt/sources.list.d/ 目录。"
