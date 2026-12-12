<div align="center" dir="rtl">

# 🛡️ SmartRamGuard

**نگهبان هوشمند حافظه رم ویندوز با داشبورد دسکتاپ دوزبانه**

[![Windows](https://img.shields.io/badge/Platform-Windows%2010%2F11-0078D6?style=flat-square&logo=windows)](https://www.microsoft.com/windows)
[![PowerShell](https://img.shields.io/badge/Core-PowerShell%207+-5391FE?style=flat-square&logo=powershell)](https://github.com/PowerShell/PowerShell)
[![Python](https://img.shields.io/badge/UI%20Server-Python%203.10+-3776AB?style=flat-square&logo=python)](https://www.python.org/)
[![Gemini AI](https://img.shields.io/badge/AI%20Audit-Google%20Gemini-8E75B2?style=flat-square)](https://ai.google.dev/)

[🇺🇸 English](README.md) • [🇮🇷 فارسی (Persian)](README.fa.md)

</div>

---

<div dir="rtl">

## ✨ معرفی

**SmartRamGuard** یک ابزار سبک و هوشمند برای مدیریت و محافظت از حافظه رم (RAM) در ویندوز است که برای برنامه‌نویسان، مهندسان هوش مصنوعی و کاربران حرفه‌ای طراحی شده است. این ابزار با پایش مداوم رم، در آستانه هشدار (**۹۰٪**) حافظه پردازش‌های غیرضروری را بهینه‌سازی (Trim) می‌کند و در وضعیت اضطراری (**۹۷٪**) برنامه‌های اضافی (Bloatware) را متوقف می‌سازد؛ بدون آنکه به پردازش‌های حیاتی ویندوز یا ابزارهای توسعه آسیبی برساند.

---

## 📸 تصاویر برنامه

### نمای فارسی (RTL)
![داشبورد فارسی SmartRamGuard](assets/dashboard-fa.png)

### نمای انگلیسی (LTR)
![داشبورد انگلیسی SmartRamGuard](assets/dashboard-en.png)

---

## 🚀 ویژگی‌های کلیدی

- **محافظت دو مرحله‌ای رم**:
  - **حد نرم (۹۰٪)**: آزادسازی حافظه اضافی (Working-Set Trim) بدون بستن برنامه‌ها.
  - **حد اضطراری (۹۷٪)**: توقف ایمن برنامه‌های اضافی (`OneDrive`، `Teams`، `Widgets` و ...) برای جلوگیری از هنگ کردن سیستم.
- **لیست سفید هوشمند**: محافظت کامل از `python`، `node`، `ollama`، `code`، `Cursor`، `Antigravity`، `pwsh` و پردازش‌های سیستمی ویندوز.
- **تحلیل دوره‌ای با هوش مصنوعی Gemini**: بررسی هوشمند پردازش‌های پرمصرف و شناسایی نشت حافظه.
- **رابط کاربری دوزبانه (فارسی راست‌به‌چپ / انگلیسی چپ‌به‌راست)**: نمایش زنده مصرف رم، لیست پردازش‌ها، ویرایشگر تنظیمات و نمایشگر گزارش‌ها.
- **بدون نیاز به نصب پکیج اضافی**: اجرا با PowerShell، کتابخانه استاندارد Python و Microsoft Edge.

---

## 📦 نصب و راه‌اندازی

### پیش‌نیازها
- **ویندوز ۱۰ یا ۱۱**
- **PowerShell 7+** (`pwsh`)
- **Python 3.10+** (برای اجرای رابط کاربری دسکتاپ)

### ۱. نصب سریع (پیشنهادی)
فایل `SmartRamGuard.exe` را از بخش [Releases](https://github.com/neeM4c/SmartRamGuard/releases) دانلود کنید (یا مخزن را کلون کنید) و روی `SmartRamGuard.exe` دابل‌کلیک کنید. داشبورد دوزبانه باز می‌شود و آیکون برنامه کنار ساعت ویندوز (System Tray) قرار می‌گیرد.

### ۲. دریافت پروژه (کلون)
```bash
git clone https://github.com/neeM4c/SmartRamGuard.git
cd SmartRamGuard
```

### ۳. اجرای رابط کاربری دسکتاپ
روی `SmartRamGuard.exe` دابل‌کلیک کنید یا در PowerShell بزنید:
```powershell
.\Launch-SmartRamGuard-UI.ps1
```
یا اجرای مستقیم موتور محافظت در ترمینال:
```powershell
# اجرای تست آزمایشی (Dry-Run)
pwsh -NoProfile -ExecutionPolicy Bypass -File .\SmartRamGuard.ps1 -RunOnce -DryRun

# شروع محافظت مداوم
pwsh -NoProfile -ExecutionPolicy Bypass -File .\SmartRamGuard.ps1
```

### ۳. اجرای تست‌ها
```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\Tests\SmartRamGuard.Tests.ps1
```

---

## 💖 حمایت از پروژه (Donate)

اگر **SmartRamGuard** به پایداری سیستم شما کمک کرده است، می‌توانید از طریق آدرس زیر (شبکه BEP20) از توسعه آن حمایت کنید:

- **تتر (USDT - شبکه BEP20 / BNB Smart Chain)**:
  ```
  0x9212739D586dA664E89857561a7aF9A163E610dA
  ```

</div>
