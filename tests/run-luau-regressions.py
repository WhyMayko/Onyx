"""Run isolated tests of the real Onyx handle logic with a local Luau CLI."""

from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


root = Path(__file__).resolve().parent.parent
source = (root / "Library.lua").read_text(encoding="utf-8")
tests = (root / "tests" / "dropdown-regressions.luau").read_text(encoding="utf-8")
search_tests = (root / "tests" / "search-regressions.luau").read_text(encoding="utf-8")
hotkey_tests = (root / "tests" / "hotkey-regressions.luau").read_text(encoding="utf-8")
special_tests = (root / "tests" / "special-dropdown-regressions.luau").read_text(encoding="utf-8")
color_tests = (root / "tests" / "colorpicker-regressions.luau").read_text(encoding="utf-8")
icon_tests = (root / "tests" / "icon-regressions.luau").read_text(encoding="utf-8")
image_tests = (root / "tests" / "image-loading-regressions.luau").read_text(encoding="utf-8")
luau = sys.argv[1] if len(sys.argv) > 1 else shutil.which("luau")
if not luau:
    raise SystemExit("Provide the path to the Luau CLI as the first argument!")


def section(start, end):
    begin = source.index(start)
    return source[begin : source.index(end, begin)]


prelude = """
local Onyx={}
local function safeCall(f, ...) if f then f(...) end end
local Color3 = {
    new = function(r, g, b) return { _auditColor3 = true, R = r, G = g, B = b } end,
    fromRGB = function(r, g, b) return { _auditColor3 = true, R = r / 255, G = g / 255, B = b / 255 } end,
    fromHSV = function() return { _auditColor3 = true, R = 0, G = 0, B = 0 } end,
}
local function typeof(value)
    if type(value) == "table" and value._auditColor3 then return "Color3" end
    return type(value)
end
"""
constructor_context = """
local Section = {}
local function register(widget) return widget end
local function specialDropdownValues() return nil end
local function refreshSpecialDropdown() end
local function resolveWidgetId(label, info)
    local explicit = info and (info.Index or info.Idx)
    if explicit ~= nil then return explicit end
    if type(label) == "string" or type(label) == "number" then return label end
    return nil
end
local Window = {}
function Window:_widgetHandle(widget) return makeHandle(widget) end
"""
search_context = """
local Window = {}
function Window:GetScale() return 1 end
local function dependencyVisible(widget) return widget.dependencyHidden ~= true end
local function fitTextToWidth(text) return text end
local Theme = {}
local mouse = { X = 0, Y = 0 }
"""
special_context = """
local Section, Window = {}, { Running = true, SearchText = "Other" }
local Players, Teams = {}, {}
function Players:GetPlayers() return self.list end
function Teams:GetChildren() return self.list end
local game = { GetService = function(_, name) assert(name == "Teams"); return Teams end }
local tasks = {}
local task = {}
function task.spawn(fn) local co = coroutine.create(fn); tasks[#tasks + 1] = co; assert(coroutine.resume(co)) end
function task.wait() coroutine.yield() end
local function stepTasks() for _, co in ipairs(tasks) do if coroutine.status(co) ~= "dead" then assert(coroutine.resume(co)) end end end
local function allTasksStopped() for _, co in ipairs(tasks) do if coroutine.status(co) ~= "dead" then return false end end return true end
local function register(widget) return widget end
local function resolveWidgetId(label, info)
    local explicit = info and (info.Index or info.Idx)
    if explicit ~= nil then return explicit end
    if type(label) == "string" or type(label) == "number" then return label end
    return nil
end
function Window:_widgetHandle(widget) widget._window = self; return makeHandle(widget) end
"""
color_context = """
local function infoArgs(label, info) return label, info end
local function rgbToHsv() return 0, 0, 0 end
local windowHelpers = { normalizeTransparency = normalizeTransparency }
"""
icon_context = """
local IconAliases, IconData, IconDataDark, TextChars = {}, {}, {}, {}
local Onyx = { ImageCache = {} }
local _G = { Onyx = { Assets = {} } }
local function isLightTheme() return false end
local function applyChromeOffsets() end
local function applyTextOffsets() end
local function getMouse() return { X = 0, Y = 0 } end
local function syncThemeScheme() end
local function thumbnailImageUrl() return nil end
local function robloxThumbnailUrl() return nil end
local Window = { _iconRequests = {} }
"""
image_context = """
local Window = {}
local pendingImageTasks = {}
local task = { spawn = function(fn) pendingImageTasks[#pendingImageTasks + 1] = fn end }
local game = { HttpGet = function() return "test-png" end }
local Onyx = { ImageCache = {} }
local windowHelpers = { thumbnailImageUrl = function() return nil end }
local function isImageData(data) return data == "test-png" end
"""
code = (
    prelude
    + section("local function clamp(", "Onyx.Version =")
    + section("local function roundNumber(", "local function formatNumber(")
    + section("local function _isToggle(", "local function setDrawingValue(")
    + section("local function normalizeColorInput(", "local function estimateTextWidth(")
    + constructor_context
    + section("function Section:AddDropdown(", "function Section:AddKeybind(")
    + tests
    + "\ndo\n"
    + color_context
    + section("function Section:AddColorPicker(", "function Section:AddTextbox(")
    + color_tests
    + "\nend\n"
    + "\ndo\n"
    + icon_context
    + section("local windowHelpers = {", "function Onyx:CreateWindow(")
    + section("function Window:_drawIcon(", "function Window:_hotInteraction(")
    + icon_tests
    + "\nend\n"
    + "\ndo\n"
    + image_context
    + section("local ImageLoading = {}", "function Window:_imageRetryReady(")
    + image_tests
    + "\nend\n"
    + "\ndo\n"
    + special_context
    + section("local function listPlayers(", "function Section:AddDropdown(")
    + section("function Section:AddDropdown(", "function Section:AddKeybind(")
    + special_tests
    + "\nend\n"
    + "\ndo\n"
    + search_context
    + section("local function isPairChildActive(", "function Window:_labelAddonMetrics(")
    + section("function Window:_tabboxContentHeight(", "function Window:_sectionHeight(")
    + section("function Window:_renderBoundedScrollbar(", "function Window:_renderWidget(")
    + search_tests
    + "\nend\n"
    + "\ndo\n"
    + "local Window={}\nlocal function isrbxactive() return true end\n"
    + "local function iskeypressed() return true end\nlocal function keyCodeFromName() return 70 end\n"
    + section("function Window:_visitSections(", "local function makeColorPickerAddon(")
    + hotkey_tests
    + "\nend\n"
)
with tempfile.TemporaryDirectory(prefix="onyx-luau-") as directory:
    script = Path(directory) / "regressions.luau"
    script.write_text(code, encoding="utf-8")
    result = subprocess.run([luau, str(script)], check=False)
sys.exit(result.returncode)
