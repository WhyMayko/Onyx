"""Run the Onyx regression checks through the local Matcha MCP server."""

import json
from pathlib import Path
import sys
from urllib.error import URLError
from urllib.request import Request, urlopen


root = Path(__file__).resolve().parent.parent
source = (root / "Library.lua").read_text(encoding="utf-8")
tests = (root / "tests" / "matcha-regressions.luau").read_text(encoding="utf-8")
if "]===]" in source:
    raise SystemExit("Library.lua contains the test harness delimiter!")

payload = {
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/call",
    "params": {
        "name": "matcha_exec",
        "arguments": {"code": "local SOURCE=[===[\n" + source + "\n]===]\n" + tests},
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
if not execution.get("ok") or "ONYX_REGRESSIONS failures=0" not in execution.get("logs", []):
    sys.exit(1)
