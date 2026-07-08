#!/bin/bash
##############################################################
#  MTProxyMax Railway Setup Helper
#  فقط این اسکریپت را اجرا کن — همه چیز آماده می‌شه
##############################################################

set -e

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

echo ""
echo -e "${CYAN}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${CYAN}${BOLD}   MTProxyMax — Railway Setup Helper          ${NC}"
echo -e "${CYAN}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# ── Step 1: FakeTLS? ──────────────────────────────────────
echo -e "${BOLD}آیا FakeTLS می‌خوای؟ (ترافیک شبیه HTTPS می‌شه)${NC}"
echo -e "  ${GREEN}y${NC} = بله (توصیه می‌شه)"
echo -e "  ${YELLOW}n${NC} = نه (ساده‌تر)"
read -rp "انتخاب (y/n): " faketls_choice

if [[ "$faketls_choice" =~ ^[Yy]$ ]]; then
  FAKETLS=true
  PREFIX="dd"
  echo -e "${GREEN}✅ FakeTLS فعال${NC}"
else
  FAKETLS=false
  PREFIX=""
  echo -e "${YELLOW}ℹ️  بدون FakeTLS${NC}"
fi

# ── Step 2: Generate Secret ───────────────────────────────
echo ""
echo -e "${BOLD}در حال ساخت secret...${NC}"

if command -v openssl &>/dev/null; then
  if [ "$FAKETLS" = true ]; then
    SECRET="dd$(openssl rand -hex 15)"
  else
    SECRET="$(openssl rand -hex 16)"
  fi
elif command -v python3 &>/dev/null; then
  if [ "$FAKETLS" = true ]; then
    SECRET="dd$(python3 -c 'import secrets; print(secrets.token_hex(15))')"
  else
    SECRET="$(python3 -c 'import secrets; print(secrets.token_hex(16))')"
  fi
else
  # Fallback — manual
  echo -e "${RED}openssl یا python3 پیدا نشد.${NC}"
  echo -e "یه secret دستی وارد کن (32 کاراکتر hex):"
  if [ "$FAKETLS" = true ]; then
    echo -e "(باید با 'dd' شروع شه)"
  fi
  read -rp "Secret: " SECRET
fi

echo -e "${GREEN}✅ Secret ساخته شد:${NC}"
echo -e "${BOLD}   $SECRET${NC}"

# ── Step 3: Get Railway TCP address ──────────────────────
echo ""
echo -e "${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BOLD}آدرس TCP Proxy را از Railway وارد کن:${NC}"
echo ""
echo -e "${YELLOW}  کجا پیداش کنی:${NC}"
echo -e "  Railway Dashboard → Service → Settings → Networking → TCP Proxy"
echo -e "  مثال: metro.proxy.rlwy.net:23456"
echo ""
read -rp "آدرس TCP Proxy (host:port): " tcp_address

if [ -z "$tcp_address" ]; then
  echo -e "${YELLOW}⚠️  آدرس وارد نشد — بعداً می‌تونی لینک را خودت بسازی${NC}"
  RAILWAY_HOST="YOUR_RAILWAY_HOST"
  RAILWAY_PORT="YOUR_PORT"
else
  RAILWAY_HOST=$(echo "$tcp_address" | cut -d: -f1)
  RAILWAY_PORT=$(echo "$tcp_address" | cut -d: -f2)
fi

# ── Step 4: Generate proxy link ───────────────────────────
echo ""
echo -e "${CYAN}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${CYAN}${BOLD}   نتیجه — همه چیز آماده است!              ${NC}"
echo -e "${CYAN}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

echo -e "${BOLD}1️⃣  این Variable را در Railway اضافه کن:${NC}"
echo ""
echo -e "   ${YELLOW}PROXY_SECRET${NC} = ${GREEN}${SECRET}${NC}"
echo -e "   ${YELLOW}PROXY_PORT${NC}   = ${GREEN}8443${NC}"
if [ "$FAKETLS" = true ]; then
  echo -e "   ${YELLOW}FAKE_TLS_DOMAIN${NC} = ${GREEN}www.google.com${NC}"
fi
echo ""

echo -e "${BOLD}2️⃣  لینک پروکسی تو:${NC}"
echo ""
PROXY_LINK="tg://proxy?server=${RAILWAY_HOST}&port=${RAILWAY_PORT}&secret=${SECRET}"
echo -e "   ${GREEN}${PROXY_LINK}${NC}"
echo ""

echo -e "${BOLD}3️⃣  لینک مرورگر (برای share کردن):${NC}"
echo ""
WEB_LINK="https://t.me/proxy?server=${RAILWAY_HOST}&port=${RAILWAY_PORT}&secret=${SECRET}"
echo -e "   ${GREEN}${WEB_LINK}${NC}"
echo ""

echo -e "${BOLD}4️⃣  ذخیره کن:${NC}"

# Save to file
OUTPUT_FILE="proxy-info.txt"
{
  echo "MTProxyMax Railway Proxy Info"
  echo "=============================="
  echo "Generated: $(date)"
  echo ""
  echo "PROXY_SECRET=$SECRET"
  echo "PROXY_PORT=8443"
  [ "$FAKETLS" = true ] && echo "FAKE_TLS_DOMAIN=www.google.com"
  echo ""
  echo "Railway TCP Address: $tcp_address"
  echo ""
  echo "Proxy Link:"
  echo "$PROXY_LINK"
  echo ""
  echo "Web Link:"
  echo "$WEB_LINK"
} > "$OUTPUT_FILE"

echo -e "   اطلاعات در ${YELLOW}${OUTPUT_FILE}${NC} ذخیره شد ✅"
echo ""
echo -e "${CYAN}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${BOLD}مراحل بعدی:${NC}"
echo -e "  ${GREEN}1.${NC} Variable ها را در Railway Dashboard اضافه کن"
echo -e "  ${GREEN}2.${NC} Service را Redeploy کن"
echo -e "  ${GREEN}3.${NC} لینک پروکسی را در تلگرام باز کن و Connect بزن"
echo ""
