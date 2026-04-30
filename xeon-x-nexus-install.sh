#!/bin/bash

# ============================================
#  XEON x NEXUS - 3X-UI FULL AUTO INSTALLER
#  Version: 3.0.0 | One-Click Edition
#  Features: Auto Install + Auto Config + VLESS Link Ready
# ============================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
NC='\033[0m'

clear

# ============================================
#  BANNER
# ============================================
echo -e "${CYAN}"
cat <<'EOF'
    ██╗  ██╗███████╗ ██████╗ ███╗   ██╗    ██╗  ██╗███╗   ██╗███████╗██╗   ██╗███████╗
    ╚██╗██╔╝██╔════╝██╔═══██╗████╗  ██║    ╚██╗██╔╝████╗  ██║██╔════╝██║   ██║██╔════╝
     ╚███╔╝ █████╗  ██║   ██║██╔██╗ ██║     ╚███╔╝ ██╔██╗ ██║███████╗██║   ██║███████╗
     ██╔██╗ ██╔══╝  ██║   ██║██║╚██╗██║     ██╔██╗ ██║╚██╗██║╚════██║██║   ██║╚════██║
    ██╔╝ ██╗███████╗╚██████╔╝██║ ╚████║    ██╔╝ ██╗██║ ╚████║███████║╚██████╔╝███████║
    ╚═╝  ╚═╝╚══════╝ ╚═════╝ ╚═╝  ╚═══╝    ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝ ╚═════╝ ╚══════╝
EOF
echo -e "${NC}"

echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${WHITE}${BOLD}                    ⚡ XEON x NEXUS - ONE CLICK INSTALLER ⚡${NC}"
echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${CYAN}                      Version: 3.0.0 | Full Auto Mode${NC}"
echo -e "${CYAN}                      VLESS + WebSocket | No SSL (Bypass Ready)${NC}"
echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# ============================================
#  CHECK ROOT
# ============================================
echo -e "${YELLOW}[+] กำลังตรวจสอบสิทธิ์ ROOT...${NC}"
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}[✗] กรุณารันด้วยสิทธิ์ ROOT (sudo su)${NC}"
   exit 1
fi
echo -e "${GREEN}[✓] สิทธิ์ ROOT ผ่าน${NC}"
echo ""

# ============================================
#  CHECK OS
# ============================================
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$NAME
else
    OS=$(uname -s)
fi
echo -e "${GREEN}[✓] OS: ${OS}${NC}"
echo ""

# ============================================
#  INSTALL 3X-UI (IF NOT EXISTS)
# ============================================
DB_PATH="/etc/x-ui/x-ui.db"

if [ ! -f "/usr/local/x-ui/x-ui" ]; then
    echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${WHITE}${BOLD}                    🚀 กำลังติดตั้ง 3X-UI...${NC}"
    echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    apt-get update -qq
    apt-get install -y -qq curl wget ca-certificates sqlite3
    
    # Run installer with auto-enter for all defaults (accept everything)
    # This installs x-ui but SSL might fail if port 80 is taken - that's OK
    yes "" | head -n 50 | bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh) || true
    
    echo -e "${GREEN}[✓] 3X-UI ติดตั้งเสร็จสิ้น${NC}"
    echo ""
else
    echo -e "${GREEN}[✓] พบ 3X-UI ติดตั้งอยู่แล้ว กำลังดำเนินการต่อ...${NC}"
    echo ""
fi

# ============================================
#  WAIT FOR DB
# ============================================
echo -e "${YELLOW}[+] กำลังรอฐานข้อมูล...${NC}"
for i in {1..10}; do
    if [ -f "$DB_PATH" ]; then
        break
    fi
    sleep 1
done

if [ ! -f "$DB_PATH" ]; then
    systemctl restart x-ui
    sleep 3
fi

if [ ! -f "$DB_PATH" ]; then
    echo -e "${RED}[✗] ไม่พบฐานข้อมูล 3X-UI${NC}"
    exit 1
fi
echo -e "${GREEN}[✓] พบฐานข้อมูล${NC}"
echo ""

# ============================================
#  GENERATE CREDENTIALS
# ============================================
ADMIN_USER="xeonadmin"
ADMIN_PASS=$(tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 16)
UUID=$(cat /proc/sys/kernel/random/uuid)
SUB_ID=$(tr -dc 'a-z0-9' < /dev/urandom | head -c 8)
EMAIL="trial-${SUB_ID}@xeonx.com"
REMARK="AIS-TRIAL_${SUB_ID}"
WS_PATH="/"
HOST="speedtest.net"

# ============================================
#  FIND FREE PORT (Prefer 443, fallback to random)
# ============================================
echo -e "${YELLOW}[+] กำลังหา Port ที่ว่าง...${NC}"

find_free_port() {
    local port=$1
    while ss -tuln | grep -q ":$port "; do
        port=$((port + 1))
        if [ $port -gt 65535 ]; then
            port=10000
        fi
    done
    echo $port
}

# Try 443 first, if taken find next free
if ss -tuln | grep -q ":443 "; then
    PORT=$(find_free_port 8443)
    echo -e "${YELLOW}[!] Port 443 ถูกใช้งานแล้ว ใช้ Port ${PORT} แทน${NC}"
else
    PORT=443
fi

echo -e "${GREEN}[✓] ใช้ Port: ${PORT}${NC}"
echo ""

# ============================================
#  CONFIGURE PANEL LOGIN
# ============================================
echo -e "${YELLOW}[+] กำลังตั้งค่า Web Panel...${NC}"

# Use x-ui official command to set credentials (proper way)
/usr/local/x-ui/x-ui setting -username "${ADMIN_USER}" -password "${ADMIN_PASS}" >/dev/null 2>&1

echo -e "${GREEN}[✓] ตั้งค่า Web Panel เสร็จสิ้น${NC}"
echo ""

# ============================================
#  CREATE VLESS + WS INBOUND
# ============================================
echo -e "${YELLOW}[+] กำลังสร้าง Inbound VLESS+WS...${NC}"

SETTINGS_JSON=$(cat <<SETJSON
{
  "clients": [{
    "id": "${UUID}",
    "flow": "",
    "email": "${EMAIL}",
    "limitIp": 0,
    "totalGB": 0,
    "expiryTime": 0,
    "enable": true,
    "tgId": "",
    "subId": "${SUB_ID}",
    "reset": 0
  }],
  "decryption": "none",
  "fallbacks": []
}
SETJSON
)

STREAM_JSON=$(cat <<STREAMJSON
{
  "network": "ws",
  "security": "none",
  "externalProxy": [],
  "wsSettings": {
    "path": "${WS_PATH}",
    "headers": {
      "Host": "${HOST}"
    }
  }
}
STREAMJSON
)

SNIFFING_JSON=$(cat <<SNIFFJSON
{
  "enabled": true,
  "destOverride": ["http", "tls", "quic", "fakedns"],
  "metadataOnly": false,
  "routeOnly": false
}
SNIFFJSON
)

# Clear old inbounds and create new one
sqlite3 "$DB_PATH" <<EOF
DELETE FROM inbounds;
DELETE FROM client_traffics;
DELETE FROM inbound_client_ips;

INSERT INTO inbounds (
  user_id, up, down, total, remark, enable, expiry_time, listen, port, protocol, settings, stream_settings, tag, sniffing
) VALUES (
  1, 0, 0, 0, '${REMARK}', 1, 0, '', ${PORT}, 'vless',
  '${SETTINGS_JSON}',
  '${STREAM_JSON}',
  'inbound-${PORT}',
  '${SNIFFING_JSON}'
);
EOF

# Get the inbound ID we just created
INBOUND_ID=$(sqlite3 "$DB_PATH" "SELECT id FROM inbounds WHERE port=${PORT} LIMIT 1;")

# Insert client traffic record
sqlite3 "$DB_PATH" <<EOF
INSERT INTO client_traffics (
  inbound_id, enable, email, up, down, all_time, expiry_time, total, reset
) VALUES (
  ${INBOUND_ID}, 1, '${EMAIL}', 0, 0, 0, 0, 0, 0
);
EOF

echo -e "${GREEN}[✓] สร้าง Inbound & Client เสร็จสิ้น${NC}"
echo ""

# ============================================
#  RESTART X-UI
# ============================================
echo -e "${YELLOW}[+] กำลังรีสตาร์ท 3X-UI...${NC}"
systemctl restart x-ui
sleep 2

# Ensure it's running
if ! systemctl is-active --quiet x-ui; then
    systemctl start x-ui
    sleep 2
fi

echo -e "${GREEN}[✓] 3X-UI กำลังทำงาน${NC}"
echo ""

# ============================================
#  OPEN FIREWALL PORTS
# ============================================
echo -e "${YELLOW}[+] กำลังเปิด Firewall Ports...${NC}"

# Open in iptables
iptables -I INPUT -p tcp --dport 2053 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p tcp --dport 2096 -j ACCEPT 2>/dev/null || true
iptables -I INPUT -p tcp --dport ${PORT} -j ACCEPT 2>/dev/null || true

# Also try ufw if available
if command -v ufw &> /dev/null; then
    ufw allow 2053/tcp > /dev/null 2>&1 || true
    ufw allow 2096/tcp > /dev/null 2>&1 || true
    ufw allow ${PORT}/tcp > /dev/null 2>&1 || true
fi

echo -e "${GREEN}[✓] Ports 2053, 2096, ${PORT} เปิดแล้ว${NC}"
echo ""

# ============================================
#  BUILD OUTPUT
# ============================================
SERVER_IP=$(curl -s -4 ifconfig.me 2>/dev/null || hostname -I | awk '{print $1}')
WEB_PORT=2053

# Get webBasePath from DB (or default)
WEB_PATH=$(sqlite3 "$DB_PATH" "SELECT value FROM settings WHERE key='webBasePath' LIMIT 1;" 2>/dev/null || echo "")
if [ -z "$WEB_PATH" ]; then
    WEB_PATH="/"
fi

# Build VLESS Link
VLESS_LINK="vless://${UUID}@${SERVER_IP}:${PORT}?path=%2F&security=&encryption=none&host=${HOST}&type=ws#${REMARK}"

# ============================================
#  FINAL DISPLAY
# ============================================
echo ""
echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}${BOLD}                    ✓ ติดตั้งเสร็จสิ้น - XEON x NEXUS ✓${NC}"
echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

echo -e "${CYAN}${BOLD}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}${BOLD}║                         🌐 ข้อมูลเข้าใช้งาน Web Panel                         ║${NC}"
echo -e "${CYAN}${BOLD}╠══════════════════════════════════════════════════════════════════════════════╣${NC}"
printf "${CYAN}${BOLD}║${NC}  ${WHITE}%-12s${NC} ${GREEN}%s${NC}\n" "URL:" "http://${SERVER_IP}:${WEB_PORT}${WEB_PATH}"
printf "${CYAN}${BOLD}║${NC}  ${WHITE}%-12s${NC} ${GREEN}%s${NC}\n" "Username:" "${ADMIN_USER}"
printf "${CYAN}${BOLD}║${NC}  ${WHITE}%-12s${NC} ${GREEN}%s${NC}\n" "Password:" "${ADMIN_PASS}"
echo -e "${CYAN}${BOLD}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${YELLOW}${BOLD}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${YELLOW}${BOLD}║                         🔥 VLESS LINK (พร้อมใช้งาน) 🔥                       ║${NC}"
echo -e "${YELLOW}${BOLD}╠══════════════════════════════════════════════════════════════════════════════╣${NC}"
echo -e "${YELLOW}${BOLD}║${NC}"
printf "${YELLOW}${BOLD}║${NC}  ${CYAN}%s${NC}\n" "${VLESS_LINK}"
echo -e "${YELLOW}${BOLD}║${NC}"
echo -e "${YELLOW}${BOLD}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${CYAN}[+] รายละเอียด Inbound:${NC}"
echo -e "    ${WHITE}Protocol:${NC}  VLESS"
echo -e "    ${WHITE}Network:${NC}   WebSocket (WS)"
echo -e "    ${WHITE}Port:${NC}      ${PORT}"
echo -e "    ${WHITE}Host:${NC}      ${HOST}"
echo -e "    ${WHITE}Path:${NC}      ${WS_PATH}"
echo -e "    ${WHITE}Security:${NC}  None (No TLS)"
echo -e "    ${WHITE}Remark:${NC}    ${REMARK}"
echo -e "    ${WHITE}UUID:${NC}      ${UUID}"
echo ""

echo -e "${CYAN}[+] คำสั่งจัดการ:${NC}"
echo -e "    ${WHITE}x-ui              ${NC}- ${CYAN}เปิดเมนูจัดการ${NC}"
echo -e "    ${WHITE}x-ui restart      ${NC}- ${CYAN}รีสตาร์ทบริการ${NC}"
echo -e "    ${WHITE}x-ui status       ${NC}- ${CYAN}ตรวจสอบสถานะ${NC}"
echo -e "    ${WHITE}x-ui log          ${NC}- ${CYAN}ดูบันทึก${NC}"
echo ""

echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}${BOLD}              ⚡ ENJOY YOUR PRIVATE TUNNEL - XEON x NEXUS ⚡${NC}"
echo -e "${MAGENTA}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Save to file for easy copy
INFO_FILE="/root/xeon-x-nexus-info.txt"
cat > "$INFO_FILE" <<EOF
=== XEON x NEXUS - CONNECTION INFO ===
Generated: $(date)

[Web Panel]
URL:      http://${SERVER_IP}:${WEB_PORT}${WEB_PATH}
Username: ${ADMIN_USER}
Password: ${ADMIN_PASS}

[VLESS Link]
${VLESS_LINK}

[Details]
Protocol: VLESS
Network:  WebSocket (WS)
Port:     ${PORT}
Host:     ${HOST}
Path:     ${WS_PATH}
UUID:     ${UUID}
Remark:   ${REMARK}
EOF

echo -e "${CYAN}[+] บันทึกข้อมูลไว้ที่: ${WHITE}${INFO_FILE}${NC}"
echo ""
