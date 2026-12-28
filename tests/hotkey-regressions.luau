local window = setmetatable({ Tabs = {}, Open = false }, { __index = Window })
function window:_syncToggleKeypickerAddons() end
function window:_flipWidget(widget) widget.value = not widget.value end

local parent = { type = "toggle", id = "disabled", value = false, disabled = true }
local keybind = {
    type = "keybind", parent = parent, syncToggleState = true,
    value = "F", mode = "Toggle", _state = false,
}
parent.addons = { keybind }
window.Tabs = { { Sections = { { widgets = { parent } } } } }
window:_processHotkeys()
assert(parent.value == false and keybind._state == false)
parent.disabled = false
window:_processHotkeys()
assert(parent.value == true and keybind._state == true)
print("PASS disabled parent blocks its keybind")

local calls = 0
local always = { type = "keybind", mode = "Always", callback = function() calls += 1 end }
local label = { type = "label", addons = { always } }
window.Tabs = { { Sections = {}, SubTabs = { { Sections = { { widgets = { label } } } } } } }
window:_processHotkeys()
assert(calls == 1)
print("PASS hotkeys in main subtabs")

calls = 0
local deadKey = { type = "keybind", mode = "Always", callback = function() calls += 1 end }
local deadSection = { destroyed = true, widgets = { { type = "label", addons = { deadKey } } } }
window.Tabs = { { Sections = { deadSection } } }
window:_processHotkeys()
assert(calls == 0)
deadSection.destroyed = false
deadSection.widgets[1].destroyed = true
window:_processHotkeys()
assert(calls == 0)
print("PASS destroyed controls and sections stop processing hotkeys")
