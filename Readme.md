# Totolink A3700R Hardening Script

針對 Totolink A3700R 路由器的安全強化腳本，移除已知後門。

## 研究背景

本專案源自對 Totolink A3700R 韌體（V9.1.2u.6322_20220609）的安全研究，
透過 binwalk 解包韌體後發現多個原廠預裝的可疑元件。

## 發現的問題

### 已知 CVE（公開資料）
- cstecgi.cgi 多個 command injection（NTPSyncWithHost、setOpModeCfg 等）
- infostat.cgi popen 問題

### 獨立發現（本研究）
- **xframe 後門**：開機自動啟動，連回 `carystudio.com`
- **owdpts daemon**：對外傳送設備遙測資料至 `ionewu.com`（域名已過期）
- **ppppp 隧道**：由 xframe 下載，建立反向隧道至 `165.22.167.113:7072`
- **TR-069**：連回 `116.196.125.154:7547`，帳密明文 admin/admin

## 使用方式

### 前置條件
1. 路由器型號：Totolink A3700R
2. 韌體版本：V9.1.2u.6322_20220609
3. 需要 Telnet 存取（見下方說明）

### 開啟 Telnet
```bash
# 先登入取得 session
curl -c /tmp/cookie.txt -X POST http://192.168.0.1/cgi-bin/cstecgi.cgi \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin","topicurl":"login"}'

# 取得 cookie 後開啟 Telnet
curl -b /tmp/cookie.txt \
  -X POST http://192.168.0.1/cgi-bin/cstecgi.cgi \
  -H "Content-Type: application/json" \
  -d '{"telnet_enabled":"1","topicurl":"setTelnetCfg"}'

# 連線（預設密碼為帳號: root 密碼: KL@UHeZ0）
telnet 192.168.0.1
```

### 執行強化腳本
```bash
# 在路由器 shell 內執行
wget -O /tmp/harden.sh http://你的伺服器/harden.sh
sh /tmp/harden.sh
```

## 強化內容

| 項目 | 方式 | 重開機後有效 |
|---|---|---|
| 移除 xframe 後門 | 修改 start_script.sh | ✅ |
| 關閉 CaryStudio 遙測 | nvram commit | ✅ |
| 封鎖遙測域名 | dnsmasq | ✅ |
| 封鎖 WAN 側 Web UI | iptables | ✅ |
| 封鎖隧道伺服器 | iptables | ✅ |
| cstecgi.cgi command injection | ❌ 需刷韌體 | ❌ |

## 未修補項目

以下問題需要刷修改版韌體才能根治：
- cstecgi.cgi 的所有 command injection 漏洞
- infostat.cgi 的 popen 問題
- lighttpd 允許 .sh 作為 CGI 執行

由於作者無法進行刷韌體嘗試，故採取bash修復

## 免責聲明

本腳本僅供在**自己擁有的設備**上使用。

作者不對任何設備損壞或資料遺失負責。

使用後可能會對某些功能缺失，請自行評估。

## 授權

MIT License
