#!/bin/sh
# Totolink A3700R Security Hardening Script
# 用途：修補 Totolink A3700R 已知安全問題
# 測試韌體版本：V9.1.2u.6322_20220609
#
# 使用方式：
# 1. Telnet 進路由器（見 README）
# 2. 執行此 script
# 3. 重開機

echo "[*] 開始修補 Totolink A3700R..."

# 1. 移除 xframe 後門
echo "[*] 移除 xframe 後門..."
sed -i '/xframe/d' /etc/storage/start_script.sh

# 2. 關掉 CaryStudio 遙測
echo "[*] 關閉遙測..."
nvram set crpc_enable=0
nvram set statistics_domain=
nvram set tnt_host_url=
nvram commit

# 3. 封鎖遙測伺服器
echo "[*] 封鎖遙測域名..."
cat >> /etc/storage/dnsmasq/dnsmasq.conf << 'EOF'
address=/carystudio.com/0.0.0.0
address=/ionewu.com/0.0.0.0
address=/totolinkc.com/0.0.0.0
EOF

# 4. 封鎖 WAN 側管理介面和隧道伺服器
echo "[*] 設定 iptables..."
cat >> /etc/storage/post_iptables_script.sh << 'EOF'
iptables -I INPUT -i eth2 -p tcp --dport 80 -j DROP
iptables -I OUTPUT -d 165.22.167.113 -j DROP
EOF

# 5. 寫入 flash
echo "[*] 寫入 flash..."
mtd_storage.sh save

echo "[+] 完成！請重開機。"
echo "[!] 注意：cstecgi.cgi 的 command injection 洞需要刷韌體才能根治。"
