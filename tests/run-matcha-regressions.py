"""Run the Onyx regression checks through the local Matcha MCP server."""

import json
from pathlib import Path
import sys
from urllib.error import URLError
from urllib.request import Request, urlopen


root = Path(__file__).resolve().parent.parent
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
            + hotkey_mock + source[hotkey_start:hotkey_end] + "\nreturn Window\nend\n" + tests,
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

for line in execution.get("logs", []):
    print(line)
if not execution.get("ok"):
    print("Matcha execution error:", execution.get("error", "No error details returned"))
if not execution.get("ok") or "ONYX_REGRESSIONS failures=0" not in execution.get("logs", []):
    sys.exit(1)
