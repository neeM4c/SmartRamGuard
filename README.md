<div align="center">

# 🛡️ SmartRamGuard

**AI-Assisted Windows Memory Guardian & Bilingual Desktop Dashboard**

[![Windows](https://img.shields.io/badge/Platform-Windows%2010%2F11-0078D6?style=flat-square&logo=windows)](https://www.microsoft.com/windows)
[![PowerShell](https://img.shields.io/badge/Core-PowerShell%207+-5391FE?style=flat-square&logo=powershell)](https://github.com/PowerShell/PowerShell)
[![Python](https://img.shields.io/badge/UI%20Server-Python%203.10+-3776AB?style=flat-square&logo=python)](https://www.python.org/)
[![Gemini AI](https://img.shields.io/badge/AI%20Audit-Google%20Gemini-8E75B2?style=flat-square)](https://ai.google.dev/)

[🇺🇸 English](README.md) • [🇮🇷 فارسی (Persian)](README.fa.md)

</div>

---

## ✨ Overview

**SmartRamGuard** is a lightweight, zero-dependency Windows memory guardian designed for developers, AI engineers, and power users running heavy local workloads (IDEs, Docker, local LLMs, browsers). It prevents sudden system freezes by proactively trimming working sets at a soft threshold (**90%**) and isolating non-critical bloatware at an emergency threshold (**97%**), while keeping critical developer and system processes **100% protected**.

Includes a modern, bilingual (**English LTR / Persian RTL**) desktop dashboard with live RAM telemetry, process categorization, configuration editor, and activity logs.

---

## 📸 Screenshots

### English Dashboard (LTR)
![SmartRamGuard English Dashboard](assets/dashboard-en.png)

### Persian Dashboard (RTL)
![SmartRamGuard Persian Dashboard](assets/dashboard-fa.png)

---

## 🚀 Key Features

- **Two-Tier Memory Protection**:
  - **Soft Limit (90%)**: Gently trims working-set memory of non-critical background apps.
  - **Emergency Limit (97%)**: Safely terminates configured bloatware (`OneDrive`, `Teams`, `Widgets`, etc.) to prevent OS lockups.
- **Developer & System Whitelist**: Never touches `python`, `node`, `ollama`, `code`, `Cursor`, `Antigravity`, `pwsh`, or Windows critical processes.
- **Optional Gemini AI Audit**: Periodically inspects top memory consumers using Google Gemini and recommends (or optionally cleans) memory leaks.
- **Bilingual Desktop UI (EN / FA)**: Instant RTL/LTR switching, live radial RAM gauge, process table, settings editor, and log viewer.
- **Zero External Dependencies**: Uses native PowerShell + Python standard library + Microsoft Edge App Mode.

---

## 📦 Installation & Setup

### Prerequisites
- **Windows 10 / 11**
- **PowerShell 7+** (`pwsh`)
- **Python 3.10+** (for the Desktop UI)

### 1. Quick Install (Recommended)
Download `SmartRamGuard.exe` from the [Releases](https://github.com/neeM4c/SmartRamGuard/releases) page (or clone the repository) and double-click `SmartRamGuard.exe`. It launches the bilingual dashboard and stays in your Windows System Tray next to the clock.

### 2. Clone the Repository
```bash
git clone https://github.com/neeM4c/SmartRamGuard.git
cd SmartRamGuard
```

### 3. Launch the Desktop UI
Double-click `SmartRamGuard.exe` or run:
```powershell
.\Launch-SmartRamGuard-UI.ps1
```
Or run the guardian engine directly in CLI:
```powershell
# Safe dry-run test
pwsh -NoProfile -ExecutionPolicy Bypass -File .\SmartRamGuard.ps1 -RunOnce -DryRun

# Start continuous protection
pwsh -NoProfile -ExecutionPolicy Bypass -File .\SmartRamGuard.ps1
```

### 3. Run Tests
```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File .\Tests\SmartRamGuard.Tests.ps1
```

---

## ⚙️ Configuration (`config.json`)

| Key | Default | Description |
| :--- | :--- | :--- |
| `SoftLimitPercent` | `90` | RAM % to trigger working-set trimming |
| `EmergencyLimitPercent` | `97` | RAM % to terminate bloatware processes |
| `CheckIntervalSeconds` | `5` | Polling interval for RAM monitoring |
| `AiCheckIntervalHours` | `4` | Interval for Gemini AI process audit |
| `GeminiApiKey` | `""` | Optional Google Gemini API key |
| `AiAutoKillEnabled` | `false` | Allow AI to auto-terminate flagged apps |

---

## 💖 Support & Donate

If **SmartRamGuard** keeps your workflow smooth and crash-free, consider supporting its development:

- **USDT (BEP20 / BNB Smart Chain)**:
  ```
  0x9212739D586dA664E89857561a7aF9A163E610dA
  ```
