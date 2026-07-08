# MTProxyMax — Railway One-Click Deploy

پروکسی شخصی تلگرام روی Railway — بدون نیاز به سرور

---

## ⚡ Deploy در ۵ دقیقه

### مرحله ۱ — Secret بساز

یه secret 32 کاراکتری hex لازم داری.
**یکی از این روش‌ها را انتخاب کن:**

**روش آنلاین (ساده‌ترین):**
به این سایت برو و یه UUID بگیر، فقط خط‌تیره‌ها را حذف کن:
→ https://www.uuidgenerator.net/
مثال: `550e8400e29b41d4a716446655440000`

**یا با terminal (اگه داری):**
```bash
openssl rand -hex 16
```

**برای FakeTLS** (اختیاری — ترافیک شبیه HTTPS می‌شه):
Secret باید با `dd` شروع شه:
```
dd0102030405060708090a0b0c0d0e
```

---

### مرحله ۲ — Fork این Repo

1. بالای این صفحه روی **Fork** کلیک کن
2. در GitHub account خودت ذخیره می‌شه

---

### مرحله ۳ — Railway Deploy

1. به **[railway.app](https://railway.app)** برو
2. با GitHub login کن
3. روی **New Project** کلیک کن
4. گزینه **"Deploy from GitHub repo"** را انتخاب کن
5. Repo فورک‌شده را انتخاب کن
6. روی **Deploy Now** کلیک کن

---

### مرحله ۴ — Variables تنظیم کن

بعد از deploy، روی Service کلیک کن → تب **Variables**:

| Variable | مقدار | توضیح |
|----------|-------|-------|
| `PROXY_SECRET` | `ee0102...` | **اجباری** — secret 32 hex char |
| `PROXY_PORT` | `8443` | پورت داخلی (تغییر نده) |
| `MAX_CONNECTIONS` | `256` | برای شخصی کافیه |
| `FAKE_TLS_DOMAIN` | `www.google.com` | اگه FakeTLS می‌خوای |

---

### مرحله ۵ — TCP Proxy فعال کن

1. روی Service کلیک کن
2. تب **Settings** → بخش **Networking**
3. روی **"Add TCP Proxy"** کلیک کن
4. Port بنویس: `8443`
5. Railway یه آدرس می‌ده مثل:
   ```
   metro.proxy.rlwy.net:23456
   ```
   این را یادداشت کن ✍️

---

### مرحله ۶ — لینک پروکسی بساز

```
tg://proxy?server=metro.proxy.rlwy.net&port=23456&secret=YOUR_SECRET
```

یا در مرورگر باز کن:
```
https://t.me/proxy?server=metro.proxy.rlwy.net&port=23456&secret=YOUR_SECRET
```

روی لینک کلیک کن → تلگرام باز می‌شه → "Connect" را بزن ✅

---

## ⚠️ محدودیت‌های Railway

| قابلیت | وضعیت |
|--------|--------|
| پروکسی کار کردن | ✅ |
| FakeTLS (پورت غیر 443) | ✅ |
| FakeTLS روی پورت 443 | ❌ Railway نمی‌دهد |
| iptables / scanner block | ❌ |
| TUI مدیریتی | ❌ |
| Telegram Bot مدیریت | ⚠️ محدود |

برای قابلیت کامل → یک VPS لینوکس بگیر و `install.sh` اصلی را اجرا کن.

---

## 🆘 مشکل داری؟

**پروکسی وصل نمی‌شه:**
- مطمئن شو TCP Proxy در Railway فعال است
- پورت داخلی باید `8443` باشه
- Secret را دوباره بررسی کن (باید 32 hex char باشه)

**Container crash می‌کنه:**
- در Logs بگرد دنبال خطا
- اگه `PROXY_SECRET is not set` دیدی → Variable را اضافه کن
- Deploy را Redeploy کن

---

## 📌 نکته مهم

Railway در **Free Plan** بعد از ۵۰۰ ساعت/ماه متوقف می‌شه.
برای ۲۴/۷ کار کردن → **Hobby Plan ($5/ماه)** نیاز داری.

