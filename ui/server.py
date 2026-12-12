import ctypes
import json
import os
import subprocess
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlparse
from urllib.request import Request, urlopen

ROOT_DIR = Path(__file__).resolve().parent.parent
UI_DIR = Path(__file__).resolve().parent
CONFIG_PATH = ROOT_DIR / "config.json"
SCRIPT_PATH = ROOT_DIR / "SmartRamGuard.ps1"

guard_process = None
guard_lock = threading.Lock()


class MEMORYSTATUSEX(ctypes.Structure):
    _fields_ = [
        ("dwLength", ctypes.c_ulong),
        ("dwMemoryLoad", ctypes.c_ulong),
        ("ullTotalPhys", ctypes.c_ulonglong),
        ("ullAvailPhys", ctypes.c_ulonglong),
        ("ullTotalPageFile", ctypes.c_ulonglong),
        ("ullAvailPageFile", ctypes.c_ulonglong),
        ("ullTotalVirtual", ctypes.c_ulonglong),
        ("ullAvailVirtual", ctypes.c_ulonglong),
        ("sullAvailExtendedVirtual", ctypes.c_ulonglong),
    ]


def get_memory_stats():
    stat = MEMORYSTATUSEX()
    stat.dwLength = ctypes.sizeof(MEMORYSTATUSEX)
    ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(stat))
    total_gb = round(stat.ullTotalPhys / (1024 ** 3), 2)
    avail_gb = round(stat.ullAvailPhys / (1024 ** 3), 2)
    used_gb = round(total_gb - avail_gb, 2)
    return {
        "total_gb": total_gb,
        "used_gb": used_gb,
        "avail_gb": avail_gb,
        "percent": int(stat.dwMemoryLoad),
    }


def load_config():
    if not CONFIG_PATH.exists():
        return {}
    with open(CONFIG_PATH, "r", encoding="utf-8-sig") as f:
        return json.load(f)


def save_config(new_cfg):
    current = load_config()
    allowed_keys = [
        "SoftLimitPercent",
        "EmergencyLimitPercent",
        "CheckIntervalSeconds",
        "AiCheckIntervalHours",
        "GeminiApiKey",
        "GeminiModel",
        "AiAutoKillEnabled",
        "EnableNotifications",
        "EnableWorkingSetTrim",
    ]
    for key in allowed_keys:
        if key in new_cfg:
            current[key] = new_cfg[key]

    soft = int(current.get("SoftLimitPercent", 90))
    emerg = int(current.get("EmergencyLimitPercent", 97))
    if not (50 <= soft < emerg <= 99):
        raise ValueError("SoftLimitPercent must be between 50 and EmergencyLimitPercent (max 99).")

    with open(CONFIG_PATH, "w", encoding="utf-8") as f:
        json.dump(current, f, indent=2, ensure_ascii=False)
    return current


def get_top_processes(limit=15):
    ps_cmd = (
        f"Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First {limit} "
        "| Select-Object Name, Id, @{Name='MemoryMB';Expression={[math]::Round($_.WorkingSet64 / 1MB, 1)}} "
        "| ConvertTo-Json -Compress"
    )
    try:
        res = subprocess.run(
            ["pwsh", "-NoProfile", "-Command", ps_cmd],
            capture_output=True,
            text=True,
            timeout=6,
            creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
        )
        if res.returncode == 0 and res.stdout.strip():
            data = json.loads(res.stdout.strip())
            if isinstance(data, dict):
                data = [data]
            return data
    except Exception:
        pass
    return []


def is_guard_running():
    global guard_process
    with guard_lock:
        if guard_process is not None and guard_process.poll() is None:
            return True
        guard_process = None
        return False


def start_guard():
    global guard_process
    with guard_lock:
        if guard_process is not None and guard_process.poll() is None:
            return True, "Already running"
        guard_process = subprocess.Popen(
            ["pwsh", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(SCRIPT_PATH)],
            cwd=str(ROOT_DIR),
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
        )
        return True, f"Started (PID {guard_process.pid})"


def stop_guard():
    global guard_process
    with guard_lock:
        if guard_process is not None and guard_process.poll() is None:
            guard_process.terminate()
            try:
                guard_process.wait(timeout=3)
            except subprocess.TimeoutExpired:
                guard_process.kill()
            guard_process = None
            return True, "Stopped"
        return False, "Not running"


def run_dry_run():
    res = subprocess.run(
        ["pwsh", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(SCRIPT_PATH), "-RunOnce", "-DryRun"],
        cwd=str(ROOT_DIR),
        capture_output=True,
        text=True,
        timeout=15,
        creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
    )
    return {
        "exit_code": res.returncode,
        "output": (res.stdout or "") + (res.stderr or ""),
    }


def read_logs(lines=80):
    cfg = load_config()
    log_rel = cfg.get("LogPath", "logs\\SmartRamGuard.log")
    log_path = ROOT_DIR / log_rel
    if not log_path.exists():
        return []
    with open(log_path, "r", encoding="utf-8-sig", errors="replace") as f:
        all_lines = f.read().splitlines()
    return all_lines[-lines:]


def _resolve_api_key(api_key: str) -> str:
    key = (api_key or "").strip()
    if not key:
        key = str(load_config().get("GeminiApiKey", "")).strip()
    return key


def fetch_gemini_models(api_key: str = ""):
    key = _resolve_api_key(api_key)
    if not key:
        return {
            "ok": False,
            "error_en": "Gemini API key is missing.",
            "error_fa": "کلید API جمنای وارد نشده است.",
        }

    url = f"https://generativelanguage.googleapis.com/v1beta/models?key={key}"
    req = Request(url, method="GET")
    try:
        with urlopen(req, timeout=12) as resp:
            data = json.loads(resp.read().decode("utf-8"))
        models = []
        for m in data.get("models", []):
            methods = m.get("supportedGenerationMethods", [])
            if "generateContent" in methods:
                name = str(m.get("name", "")).replace("models/", "")
                if name:
                    models.append({
                        "id": name,
                        "displayName": m.get("displayName", name),
                    })
        return {"ok": True, "models": models}
    except HTTPError as e:
        err_body = ""
        try:
            err_body = e.read().decode("utf-8")
            err_json = json.loads(err_body)
            detail = err_json.get("error", {}).get("message", str(e))
        except Exception:
            detail = str(e)
        return {
            "ok": False,
            "error_en": f"HTTP {e.code}: {detail}",
            "error_fa": f"خطای سرور ({e.code}): {detail}",
        }
    except URLError as e:
        return {
            "ok": False,
            "error_en": f"Network error: {e.reason}",
            "error_fa": f"خطای شبکه: {e.reason}",
        }
    except Exception as e:
        return {
            "ok": False,
            "error_en": str(e),
            "error_fa": f"خطای غیرمنتظره: {e}",
        }


def test_gemini_connection(api_key: str = "", model: str = ""):
    res = fetch_gemini_models(api_key)
    if not res.get("ok"):
        return res
    models = res.get("models", [])
    model_ids = [m["id"] for m in models]
    target_model = (model or "").strip() or str(load_config().get("GeminiModel", "")).strip()
    if target_model and target_model not in model_ids:
        return {
            "ok": True,
            "warning": True,
            "count": len(models),
            "message_en": f"Connected! Found {len(models)} models, but '{target_model}' was not in the list.",
            "message_fa": f"اتصال برقرار شد! {len(models)} مدل یافت شد، اما مدل «{target_model}» در لیست نبود.",
        }
    return {
        "ok": True,
        "count": len(models),
        "message_en": f"Connection successful! {len(models)} Gemini models available.",
        "message_fa": f"اتصال موفقیت‌آمیز بود! {len(models)} مدل جمنای در دسترس است.",
    }


class RequestHandler(BaseHTTPRequestHandler):
    def log_message(self, format, *args):
        pass

    def _send_json(self, status, payload):
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def _send_file(self, file_path: Path, content_type: str):
        if not file_path.exists():
            self.send_error(404)
            return
        data = file_path.read_bytes()
        self.send_response(200)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        parsed = urlparse(self.path)
        path = parsed.path

        if path == "/" or path == "/index.html":
            self._send_file(UI_DIR / "index.html", "text/html; charset=utf-8")
        elif path == "/styles.css":
            self._send_file(UI_DIR / "styles.css", "text/css; charset=utf-8")
        elif path == "/app.js":
            self._send_file(UI_DIR / "app.js", "application/javascript; charset=utf-8")
        elif path == "/assets/logo.png":
            self._send_file(ROOT_DIR / "assets" / "logo.png", "image/png")
        elif path == "/assets/logo.ico":
            self._send_file(ROOT_DIR / "assets" / "logo.ico", "image/x-icon")
        elif path == "/api/status":
            cfg = load_config()
            mem = get_memory_stats()
            procs = get_top_processes(15)
            protected = set(p.lower() for p in cfg.get("ProtectedProcesses", []))
            system_crit = set(p.lower() for p in cfg.get("SystemCriticalProcesses", []))
            bloatware = set(p.lower() for p in cfg.get("BloatwareProcesses", []))

            for p in procs:
                name_low = str(p.get("Name", "")).lower()
                if name_low in system_crit:
                    p["Category"] = "system"
                elif name_low in protected:
                    p["Category"] = "protected"
                elif name_low in bloatware:
                    p["Category"] = "bloatware"
                else:
                    p["Category"] = "normal"

            self._send_json(
                200,
                {
                    "memory": mem,
                    "guard_running": is_guard_running(),
                    "processes": procs,
                    "thresholds": {
                        "soft": cfg.get("SoftLimitPercent", 90),
                        "emergency": cfg.get("EmergencyLimitPercent", 97),
                    },
                },
            )
        elif path == "/api/config":
            self._send_json(200, load_config())
        elif path == "/api/logs":
            self._send_json(200, {"lines": read_logs(100)})
        else:
            self.send_error(404)

    def do_POST(self):
        parsed = urlparse(self.path)
        path = parsed.path
        length = int(self.headers.get("Content-Length", 0))
        raw = self.rfile.read(length) if length > 0 else b"{}"

        try:
            body = json.loads(raw.decode("utf-8"))
        except Exception:
            body = {}

        if path == "/api/config":
            try:
                updated = save_config(body)
                self._send_json(200, {"ok": True, "config": updated})
            except Exception as e:
                self._send_json(400, {"ok": False, "error": str(e)})
        elif path == "/api/guard/start":
            ok, msg = start_guard()
            self._send_json(200, {"ok": ok, "message": msg})
        elif path == "/api/guard/stop":
            ok, msg = stop_guard()
            self._send_json(200, {"ok": ok, "message": msg})
        elif path == "/api/guard/dry-run":
            res = run_dry_run()
            self._send_json(200, res)
        elif path == "/api/gemini/test":
            res = test_gemini_connection(body.get("apiKey", ""), body.get("model", ""))
            self._send_json(200 if res.get("ok") else 400, res)
        elif path == "/api/gemini/models":
            res = fetch_gemini_models(body.get("apiKey", ""))
            self._send_json(200 if res.get("ok") else 400, res)
        else:
            self.send_error(404)


def main():
    port = int(os.environ.get("SRG_UI_PORT", "8765"))
    server = ThreadingHTTPServer(("127.0.0.1", port), RequestHandler)
    print(f"SmartRamGuard UI server running at http://127.0.0.1:{port}", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        stop_guard()
        server.server_close()


if __name__ == "__main__":
    main()
