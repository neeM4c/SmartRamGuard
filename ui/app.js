const i18n = {
  en: {
    brandSub: "AI-Assisted Memory Guardian",
    tabOverview: "Overview",
    tabProcesses: "Processes",
    tabSettings: "Settings",
    tabLogs: "Logs",
    statusRunning: "Active",
    statusStopped: "Stopped",
    donate: "Donate",
    ramTitle: "Physical Memory",
    usedLabel: "Used",
    freeLabel: "Available",
    totalLabel: "Total",
    engineTitle: "Guardian Engine",
    engineMode: "PowerShell Core",
    engineDesc: "Monitors RAM every few seconds, trims working sets at soft limit, and isolates bloatware before system freeze.",
    startGuard: "Start Guardian",
    stopGuard: "Stop",
    dryRun: "Run Dry-Run Check",
    dryRunResult: "Dry-Run Output",
    policyTitle: "Active Protection Policy",
    softLimit: "Soft Trim Threshold",
    emergLimit: "Emergency Threshold",
    aiInterval: "Gemini AI Audit Interval",
    aiAutoKill: "AI Auto-Kill",
    procTitle: "Top Memory Consumers",
    procLive: "Live • 2s",
    colProcess: "Process",
    colPid: "PID",
    colCategory: "Category",
    colMemory: "Memory",
    settingsTitle: "Configuration",
    saveChanges: "Save Changes",
    lblSoft: "Soft Limit (%)",
    lblEmerg: "Emergency Limit (%)",
    lblCheckSec: "Check Interval (Seconds)",
    lblAiHours: "AI Audit Interval (Hours)",
    lblApiKey: "Gemini API Key",
    show: "Show",
    hide: "Hide",
    testConnection: "Test Connection",
    testing: "Testing...",
    fetchModels: "Fetch Models",
    testModel: "Test Model",
    saveModel: "Save",
    fetchingModels: "Fetching...",
    modelsFetched: "Models list updated",
    lblModel: "Gemini Model",
    lblAutoKill: "Enable AI Auto-Kill",
    lblTrim: "Enable Working-Set Trim",
    lblNotify: "Enable Windows Notifications",
    logsTitle: "Activity Logs",
    refresh: "Refresh",
    donateTitle: "Support SmartRamGuard",
    donateDesc: "If SmartRamGuard keeps your workflow smooth, you can support development with USDT (BEP20 / BSC):",
    copy: "Copy",
    copied: "Address copied to clipboard",
    saved: "Configuration saved",
    guardStarted: "Guardian started",
    guardStopped: "Guardian stopped",
    cat_protected: "Protected",
    cat_system: "System",
    cat_bloatware: "Bloatware",
    cat_normal: "Standard"
  },
  fa: {
    brandSub: "نگهبان هوشمند حافظه رم با هوش مصنوعی",
    tabOverview: "نمای کلی",
    tabProcesses: "پردازش‌ها",
    tabSettings: "تنظیمات",
    tabLogs: "گزارش‌ها",
    statusRunning: "فعال",
    statusStopped: "متوقف",
    donate: "حمایت",
    ramTitle: "حافظه فیزیکی (RAM)",
    usedLabel: "مصرف‌شده",
    freeLabel: "آزاد",
    totalLabel: "کل حافظه",
    engineTitle: "موتور محافظت",
    engineMode: "هسته PowerShell",
    engineDesc: "مصرف رم را هر چند ثانیه پایش می‌کند، در آستانه هشدار حافظه را بهینه‌سازی کرده و از هنگ کردن سیستم جلوگیری می‌کند.",
    startGuard: "شروع محافظت",
    stopGuard: "توقف",
    dryRun: "اجرای تست (Dry-Run)",
    dryRunResult: "خروجی تست آزمایشی",
    policyTitle: "سیاست‌های فعال محافظت",
    softLimit: "آستانه بهینه‌سازی نرم",
    emergLimit: "آستانه اضطراری",
    aiInterval: "دوره بررسی هوش مصنوعی",
    aiAutoKill: "توقف خودکار با AI",
    procTitle: "پرمصرف‌ترین پردازش‌ها",
    procLive: "زنده • ۲ ثانیه",
    colProcess: "نام پردازش",
    colPid: "شناسه (PID)",
    colCategory: "دسته‌بندی",
    colMemory: "حافظه",
    settingsTitle: "پیکربندی",
    saveChanges: "ذخیره تغییرات",
    lblSoft: "حد نرم (%)",
    lblEmerg: "حد اضطراری (%)",
    lblCheckSec: "بازه بررسی (ثانیه)",
    lblAiHours: "بازه تحلیل AI (ساعت)",
    lblApiKey: "کلید API جمنای (Gemini)",
    show: "نمایش",
    hide: "مخفی",
    testConnection: "تست ارتباط",
    testing: "در حال تست...",
    fetchModels: "دریافت مدل‌ها",
    testModel: "تست مدل",
    saveModel: "ذخیره",
    fetchingModels: "در حال دریافت...",
    modelsFetched: "لیست مدل‌ها بروزرسانی شد",
    lblModel: "مدل جمنای",
    lblAutoKill: "فعال‌سازی توقف خودکار با AI",
    lblTrim: "بهینه‌سازی حافظه پردازش‌ها (Trim)",
    lblNotify: "اعلان‌های ویندوز",
    logsTitle: "گزارش فعالیت‌ها",
    refresh: "بروزرسانی",
    donateTitle: "حمایت از SmartRamGuard",
    donateDesc: "اگر این ابزار به پایداری سیستم شما کمک کرده، می‌توانید با تتر (شبکه BEP20) از توسعه آن حمایت کنید:",
    copy: "کپی",
    copied: "آدرس کیف پول کپی شد",
    saved: "تنظیمات با موفقیت ذخیره شد",
    guardStarted: "موتور محافظت فعال شد",
    guardStopped: "موتور محافظت متوقف شد",
    cat_protected: "محافظت‌شده",
    cat_system: "سیستمی",
    cat_bloatware: "اضافی (Bloatware)",
    cat_normal: "عادی"
  }
};

const urlParams = new URLSearchParams(window.location.search);
let currentLang = urlParams.get("lang") === "fa" ? "fa" : (localStorage.getItem("srg_lang") || "en");

function applyLanguage(lang) {
  currentLang = lang;
  localStorage.setItem("srg_lang", lang);
  document.documentElement.lang = lang;
  document.documentElement.dir = lang === "fa" ? "rtl" : "ltr";
  document.getElementById("langLabel").textContent = lang === "fa" ? "EN" : "FA";

  const dict = i18n[lang];
  document.querySelectorAll("[data-i18n]").forEach((el) => {
    const key = el.getAttribute("data-i18n");
    if (dict[key]) el.textContent = dict[key];
  });
}

function showToast(msg) {
  const toast = document.getElementById("toast");
  toast.textContent = msg;
  toast.classList.add("show");
  setTimeout(() => toast.classList.remove("show"), 2600);
}

// Tabs
document.querySelectorAll(".nav-tab").forEach((btn) => {
  btn.addEventListener("click", () => {
    document.querySelectorAll(".nav-tab").forEach((b) => b.classList.remove("active"));
    document.querySelectorAll(".tab-panel").forEach((p) => p.classList.remove("active"));
    btn.classList.add("active");
    document.getElementById(`tab-${btn.dataset.tab}`).classList.add("active");
    if (btn.dataset.tab === "logs") fetchLogs();
  });
});

document.getElementById("langToggle").addEventListener("click", () => {
  applyLanguage(currentLang === "en" ? "fa" : "en");
  fetchStatus();
});

// Status & Gauge
const CIRCUMFERENCE = 2 * Math.PI * 74;
async function fetchStatus() {
  try {
    const res = await fetch("/api/status");
    const data = await res.json();
    const mem = data.memory;
    const dict = i18n[currentLang];

    document.getElementById("ramPercent").textContent = `${mem.percent}%`;
    document.getElementById("ramUsedTotal").textContent = `${mem.used_gb} / ${mem.total_gb} GB`;
    document.getElementById("ramUsedVal").textContent = `${mem.used_gb} GB`;
    document.getElementById("ramFreeVal").textContent = `${mem.avail_gb} GB`;
    document.getElementById("ramTotalVal").textContent = `${mem.total_gb} GB`;

    const fill = document.getElementById("gaugeFill");
    const offset = CIRCUMFERENCE - (mem.percent / 100) * CIRCUMFERENCE;
    fill.style.strokeDashoffset = offset;
    if (mem.percent >= data.thresholds.emergency) {
      fill.style.stroke = "var(--danger)";
    } else if (mem.percent >= data.thresholds.soft) {
      fill.style.stroke = "var(--warning)";
    } else {
      fill.style.stroke = "var(--accent)";
    }

    document.getElementById("ramThresholdBadge").textContent = `${data.thresholds.soft}% / ${data.thresholds.emergency}%`;
    document.getElementById("polSoft").textContent = `${data.thresholds.soft}%`;
    document.getElementById("polEmerg").textContent = `${data.thresholds.emergency}%`;

    const pill = document.getElementById("guardStatusPill");
    const statusText = document.getElementById("guardStatusText");
    const startBtn = document.getElementById("startGuardBtn");
    const stopBtn = document.getElementById("stopGuardBtn");

    if (data.guard_running) {
      pill.classList.add("running");
      statusText.textContent = dict.statusRunning;
      startBtn.disabled = true;
      stopBtn.disabled = false;
    } else {
      pill.classList.remove("running");
      statusText.textContent = dict.statusStopped;
      startBtn.disabled = false;
      stopBtn.disabled = true;
    }

    const tbody = document.getElementById("procTableBody");
    tbody.innerHTML = data.processes.map((p) => {
      const catKey = `cat_${p.Category || "normal"}`;
      return `
        <tr>
          <td><strong>${p.Name}</strong></td>
          <td class="mono">${p.Id}</td>
          <td><span class="cat-badge cat-${p.Category}">${dict[catKey] || p.Category}</span></td>
          <td class="mono">${p.MemoryMB} MB</td>
        </tr>
      `;
    }).join("");
  } catch (e) {
    console.error(e);
  }
}

async function fetchConfig() {
  const res = await fetch("/api/config");
  const cfg = await res.json();
  document.getElementById("SoftLimitPercent").value = cfg.SoftLimitPercent ?? 90;
  document.getElementById("EmergencyLimitPercent").value = cfg.EmergencyLimitPercent ?? 97;
  document.getElementById("CheckIntervalSeconds").value = cfg.CheckIntervalSeconds ?? 5;
  document.getElementById("AiCheckIntervalHours").value = cfg.AiCheckIntervalHours ?? 4;
  document.getElementById("GeminiApiKey").value = cfg.GeminiApiKey ?? "";
  document.getElementById("GeminiModel").value = cfg.GeminiModel ?? "gemini-2.5-flash";
  document.getElementById("AiAutoKillEnabled").checked = Boolean(cfg.AiAutoKillEnabled);
  document.getElementById("EnableWorkingSetTrim").checked = Boolean(cfg.EnableWorkingSetTrim);
  document.getElementById("EnableNotifications").checked = Boolean(cfg.EnableNotifications);

  document.getElementById("polAiHours").textContent = `${cfg.AiCheckIntervalHours ?? 4}h`;
  document.getElementById("polAiKill").textContent = cfg.AiAutoKillEnabled ? "ON" : "OFF";
}

document.getElementById("saveConfigBtn").addEventListener("click", async () => {
  const payload = {
    SoftLimitPercent: Number(document.getElementById("SoftLimitPercent").value),
    EmergencyLimitPercent: Number(document.getElementById("EmergencyLimitPercent").value),
    CheckIntervalSeconds: Number(document.getElementById("CheckIntervalSeconds").value),
    AiCheckIntervalHours: Number(document.getElementById("AiCheckIntervalHours").value),
    GeminiApiKey: document.getElementById("GeminiApiKey").value.trim(),
    GeminiModel: document.getElementById("GeminiModel").value.trim(),
    AiAutoKillEnabled: document.getElementById("AiAutoKillEnabled").checked,
    EnableWorkingSetTrim: document.getElementById("EnableWorkingSetTrim").checked,
    EnableNotifications: document.getElementById("EnableNotifications").checked
  };
  const res = await fetch("/api/config", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload)
  });
  const data = await res.json();
  if (data.ok) {
    showToast(i18n[currentLang].saved);
    fetchConfig();
    fetchStatus();
  } else {
    showToast(data.error || "Error");
  }
});

document.getElementById("toggleKeyBtn").addEventListener("click", () => {
  const inp = document.getElementById("GeminiApiKey");
  const btn = document.getElementById("toggleKeyBtn");
  if (inp.type === "password") {
    inp.type = "text";
    btn.textContent = i18n[currentLang].hide;
  } else {
    inp.type = "password";
    btn.textContent = i18n[currentLang].show;
  }
});

document.getElementById("startGuardBtn").addEventListener("click", async () => {
  await fetch("/api/guard/start", { method: "POST" });
  showToast(i18n[currentLang].guardStarted);
  fetchStatus();
});

document.getElementById("stopGuardBtn").addEventListener("click", async () => {
  await fetch("/api/guard/stop", { method: "POST" });
  showToast(i18n[currentLang].guardStopped);
  fetchStatus();
});

document.getElementById("dryRunBtn").addEventListener("click", async () => {
  const box = document.getElementById("dryRunBox");
  const out = document.getElementById("dryRunOutput");
  box.hidden = false;
  out.textContent = "Running...";
  const res = await fetch("/api/guard/dry-run", { method: "POST" });
  const data = await res.json();
  out.textContent = data.output || `Exit code: ${data.exit_code}`;
});

document.getElementById("closeDryRun").addEventListener("click", () => {
  document.getElementById("dryRunBox").hidden = true;
});

async function fetchLogs() {
  const res = await fetch("/api/logs");
  const data = await res.json();
  const viewer = document.getElementById("logViewer");
  viewer.innerHTML = (data.lines || []).map((line) => {
    let cls = "info";
    if (line.includes("[WARN]")) cls = "warn";
    else if (line.includes("[ERROR]")) cls = "error";
    return `<div class="log-line ${cls}">${line.replace(/</g, "&lt;")}</div>`;
  }).join("");
  viewer.scrollTop = viewer.scrollHeight;
}

document.getElementById("refreshLogsBtn").addEventListener("click", fetchLogs);

// Donate Modal
document.getElementById("donateBtn").addEventListener("click", () => {
  document.getElementById("donateModal").hidden = false;
});
document.getElementById("closeDonateModal").addEventListener("click", () => {
  document.getElementById("donateModal").hidden = true;
});
document.getElementById("copyWalletBtn").addEventListener("click", () => {
  const addr = document.getElementById("walletAddr").textContent;
  navigator.clipboard.writeText(addr);
  showToast(i18n[currentLang].copied);
});

// Gemini Test Connection & Fetch Models
document.getElementById("testGeminiBtn").addEventListener("click", async () => {
  const btn = document.getElementById("testGeminiBtn");
  const statusEl = document.getElementById("geminiTestStatus");
  const apiKey = document.getElementById("GeminiApiKey").value.trim();
  const model = document.getElementById("GeminiModel").value.trim();

  btn.disabled = true;
  btn.textContent = i18n[currentLang].testing;
  statusEl.hidden = false;
  statusEl.className = "gemini-status";
  statusEl.textContent = i18n[currentLang].testing;

  try {
    const res = await fetch("/api/gemini/test", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ apiKey, model }),
    });
    const data = await res.json();
    if (data.ok) {
      statusEl.className = data.warning ? "gemini-status warn" : "gemini-status ok";
      statusEl.textContent = currentLang === "fa" ? data.message_fa : data.message_en;
    } else {
      statusEl.className = "gemini-status err";
      statusEl.textContent = currentLang === "fa" ? data.error_fa : data.error_en;
    }
  } catch (err) {
    statusEl.className = "gemini-status err";
    statusEl.textContent = String(err);
  } finally {
    btn.disabled = false;
    btn.textContent = i18n[currentLang].testConnection;
  }
});

document.getElementById("fetchModelsBtn").addEventListener("click", async () => {
  const btn = document.getElementById("fetchModelsBtn");
  const statusEl = document.getElementById("geminiTestStatus");
  const apiKey = document.getElementById("GeminiApiKey").value.trim();
  const datalist = document.getElementById("geminiModelsList");

  btn.disabled = true;
  btn.textContent = i18n[currentLang].fetchingModels;

  try {
    const res = await fetch("/api/gemini/models", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ apiKey }),
    });
    const data = await res.json();
    if (data.ok && Array.isArray(data.models)) {
      const optionsHtml = data.models
        .map((m) => `<option value="${m.id}">${m.displayName ? `${m.displayName} (${m.id})` : m.id}</option>`)
        .join("");
      datalist.innerHTML = optionsHtml;

      const selectEl = document.getElementById("geminiModelsSelect");
      const inputEl = document.getElementById("GeminiModel");
      selectEl.innerHTML = optionsHtml;
      if (data.models.length > 0) {
        inputEl.hidden = true;
        selectEl.hidden = false;
      }
      if (inputEl.value && data.models.some((m) => m.id === inputEl.value)) {
        selectEl.value = inputEl.value;
      } else if (data.models.length > 0 && !inputEl.value) {
        inputEl.value = data.models[0].id;
        selectEl.value = data.models[0].id;
      }
      selectEl.onchange = () => {
        inputEl.value = selectEl.value;
      };

      statusEl.hidden = false;
      statusEl.className = "gemini-status ok";
      statusEl.textContent = `${i18n[currentLang].modelsFetched} (${data.models.length})`;
      showToast(`${i18n[currentLang].modelsFetched} (${data.models.length})`);
    } else {
      statusEl.hidden = false;
      statusEl.className = "gemini-status err";
      statusEl.textContent = currentLang === "fa" ? data.error_fa : data.error_en;
    }
  } catch (err) {
    statusEl.hidden = false;
    statusEl.className = "gemini-status err";
    statusEl.textContent = String(err);
  } finally {
    btn.disabled = false;
    btn.textContent = i18n[currentLang].fetchModels;
  }
});

// Init
document.getElementById("testSelectedModelBtn").addEventListener("click", () => {
  document.getElementById("testGeminiBtn").click();
});
document.getElementById("saveModelBtn").addEventListener("click", () => {
  document.getElementById("saveConfigBtn").click();
});
applyLanguage(currentLang);
fetchConfig();
fetchStatus();
setInterval(fetchStatus, 2500);
