"""Run the Onyx regression checks through the local Matcha MCP server."""

import json
from pathlib import Path
import sys
import time
import uuid
from urllib.error import URLError
from urllib.request import Request, urlopen


root = Path(__file__).resolve().parent.parent
run_id = uuid.uuid4().hex
start_marker = "ONYX_RUN_START " + run_id
end_marker = "ONYX_RUN_END " + run_id
source = (root / "Library.lua").read_text(encoding="utf-8")
tests = (root / "tests" / "matcha-regressions.luau").read_text(encoding="utf-8")
save_manager = (root / "addons" / "SaveManager.lua").read_text(encoding="utf-8")
theme_manager = (root / "addons" / "ThemeManager.lua").read_text(encoding="utf-8")
theme_manager = theme_manager.rsplit("return ThemeManager", 1)[0] + "return ThemeManager, _G.community\n"
if "]===]" in source:
    raise SystemExit("Library.lua contains the test harness delimiter!")

save_manager_mock = """
local function buildFakeSaveManager(state)
    local http = game:GetService("HttpService")
    local _G = {}
    local game = {
        GetService = function(_, name) assert(name == "HttpService"); return http end,
        HttpGet = function() return state.download end,
    }
    local function isfile(path) return state.files[path] ~= nil end
    local function isfolder() return true end
    local function listfiles(path)
        local result = {}
        for name in pairs(state.files) do
            if name:sub(1, #path + 1) == path .. "/" then result[#result + 1] = name end
        end
        return result
    end
    local function makefolder() end
    local function readfile(path) return state.files[path] end
    local function writefile(path, data)
        assert(not state.failWrite, "write denied")
        state.files[path] = data
        state.writes = state.writes + 1
    end
    local function delfile(path)
        assert(not state.failDelete, "delete denied")
        state.files[path] = nil
    end
"""
hotkey_start = source.index("function Window:_visitSections(")
hotkey_end = source.index("local function makeColorPickerAddon(", hotkey_start)
hotkey_mock = """
local function buildFakeHotkeyProcessor()
    local Window = {}
    local function isrbxactive() return true end
    local function iskeypressed() return true end
    local function keyCodeFromName() return 70 end
    local function _isToggle(widget) return widget.type == "toggle" or widget.type == "checkbox" end
    local function safeCall(callback, ...) if callback then callback(...) end end
    local function _fire(widget, ...) if not widget.disabled and widget.callback then widget.callback(...) end end
"""
payload = {
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/call",
    "params": {
        "name": "matcha_exec",
        "arguments": {
            "code": "local SOURCE=[===[\n" + source + "\n]===]\n"
            + save_manager_mock + save_manager + "\nend\n"
            + save_manager_mock.replace("buildFakeSaveManager", "buildFakeThemeManager")
            + 'local task = { spawn = function(fn) fn() end }\nlocal function warn(message) state.warning = message end\n'
            + theme_manager + "\nend\n"
            + hotkey_mock + source[hotkey_start:hotkey_end] + "\nreturn Window\nend\n"
            + 'print("' + start_marker + '")\n' + tests + '\nprint("' + end_marker + '")\n',
        },
    },
}
request = Request(
    "http://127.0.0.1:8765/mcp",
    data=json.dumps(payload).encode("utf-8"),
    headers={"Content-Type": "application/json", "Accept": "application/json, text/event-stream"},
)
try:
    with urlopen(request, timeout=30) as response:
        result = json.load(response)
    content = result["result"]["content"]
    execution = json.loads(next(item["text"] for item in content if item["type"] == "text"))
except (URLError, TimeoutError, KeyError, StopIteration, ValueError) as error:
    raise SystemExit(f"Matcha MCP test request failed: {error}") from error

logs = execution.get("logs", [])
if end_marker not in logs:
    deadline = time.monotonic() + 15
    while time.monotonic() < deadline:
        time.sleep(0.2)
        poll = {"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "matcha_logs", "arguments": {"count": 200}}}
        request = Request("http://127.0.0.1:8765/mcp", data=json.dumps(poll).encode(), headers={"Content-Type": "application/json", "Accept": "application/json, text/event-stream"})
        try:
            with urlopen(request, timeout=10) as response:
                content = json.load(response)["result"]["content"]
            recent = json.loads(next(item["text"] for item in content if item["type"] == "text"))["logs"]
        except (URLError, TimeoutError, KeyError, StopIteration, ValueError) as error:
            raise SystemExit(f"Matcha MCP log request failed: {error}") from error
        if start_marker in recent and end_marker in recent:
            logs = recent[recent.index(start_marker):recent.index(end_marker) + 1]
            break
for line in logs:
    print(line)
if not execution.get("ok"):
    print("Matcha execution error:", execution.get("error", "No error details returned"))
if end_marker not in logs or "ONYX_REGRESSIONS failures=0" not in logs:
    print("Matcha execution details:", {key: value for key, value in execution.items() if key != "logs"})
if not execution.get("ok") or end_marker not in logs or "ONYX_REGRESSIONS failures=0" not in logs:
    sys.exit(1)
