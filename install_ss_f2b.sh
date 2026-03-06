#!/bin/bash

set -e

echo "=== 更新系统 ==="
apt update

echo "=== 安装 Shadowsocks-libev 和 Fail2Ban ==="
apt install -y shadowsocks-libev fail2ban

echo "=== 写入 Shadowsocks 配置 ==="

cat > /etc/shadowsocks-libev/config.json <<EOF
{
    "server":"0.0.0.0",
    "server_port":443,
    "password":"114514",
    "timeout":300,
    "method":"chacha20-ietf-poly1305",
    "mode":"tcp_and_udp",
    "fast_open":false
}
EOF

echo "⚠ 请手动修改密码: /etc/shadowsocks-libev/config.json"

echo "=== 启动 Shadowsocks ==="
systemctl restart shadowsocks-libev
systemctl enable shadowsocks-libev

echo "=== 创建 Fail2Ban filter ==="

cat > /etc/fail2ban/filter.d/shadowsocks.conf <<EOF
[Definition]
failregex = ^.*ss-server.*ERROR: failed to handshake with <HOST>: authentication error
ignoreregex =
EOF

echo "=== 创建 jail.local ==="

cat > /etc/fail2ban/jail.local <<EOF
[DEFAULT]
backend = auto
bantime = 86400
findtime = 300
maxretry = 3

[shadowsocks]
enabled = true
filter = shadowsocks
logpath = /var/log/syslog
action = iptables[name=Shadowsocks, port=443, protocol=tcp]
EOF

echo "=== 重启 Fail2Ban ==="
systemctl restart fail2ban
systemctl enable fail2ban

echo "=== 当前状态 ==="
fail2ban-client status
systemctl status shadowsocks-libev --no-pager

echo "=== 安装完成 ==="
echo "记得修改 Shadowsocks 密码后重启服务："
echo "sudo systemctl restart shadowsocks-libev"