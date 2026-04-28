#!/bin/bash
# 安装postgresql的最新版
set -e

echo "====================================="
echo "  Ubuntu24 安装 PostgreSQL 最新版(18)"
echo "====================================="

# 1. 安装依赖 & 导入官方源
sudo apt update -y
sudo apt install -y ca-certificates curl gnupg postgresql-common

# 自动添加PGDG官方源
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y
sudo apt update -y

# 2. 卸载系统自带旧版(避免冲突)
sudo apt remove -y postgresql* || true
sudo apt autoremove -y

# 3. 安装最新 PostgreSQL 18
sudo apt install -y postgresql-18 postgresql-contrib-18

# 4. 开机自启 & 启动服务
sudo systemctl enable postgresql@18-main
sudo systemctl restart postgresql@18-main

# 5. 手动输入密码 交互式设置
read -p "请输入 postgres 超级管理员密码: " PG_PWD

# 执行修改密码
sudo -u postgres psql -c "ALTER USER postgres WITH PASSWORD '$PG_PWD';"

# 6. 配置远程连接
CONF_FILE="/etc/postgresql/18/main/postgresql.conf"
HBA_FILE="/etc/postgresql/18/main/pg_hba.conf"

# 监听所有IP
sudo sed -i "s/^#listen_addresses = 'localhost'/listen_addresses = '*'/" $CONF_FILE

# 允许所有IP密码登录
sudo sed -i '/^host    all             all             127.0.0.1\/32/c\host    all             all             0.0.0.0/0               scram-sha-256' $HBA_FILE

# 7. 放行防火墙5432端口
sudo ufw allow 5432/tcp || true

# 8. 重启生效
sudo systemctl restart postgresql@18-main

echo -e "\n====================================="
echo "✅ PostgreSQL 18 安装配置完成！"
echo "端口: 5432"
echo "账号: postgres"
echo "远程连接: 已开启全网访问"
echo "====================================="