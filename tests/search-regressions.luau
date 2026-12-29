local window = setmetatable({ SearchText = "beta", Mouse1Clicked = false }, { __index = Window })
local drawn, closed = {}, {}
function window:_square() end
function window:_line() end
function window:_textCenter() end
function window:_click() return false end
function window:_renderWidget(widget, _, y) drawn[#drawn + 1] = { widget = widget, y = y } end
function window:_closeClippedWidget(widget) closed[#closed + 1] = widget end

do
    local w = setmetatable({ SearchText = "", Mouse1Held = true }, { __index = Window })
    function w:_square() end
    function w:_line() end
    function w:_textCenter() end
    function w:_click() return false end
    function w:_focusClick() local click = self.wantClick; self.wantClick = false; return click end
    function w:_claimInteraction(owner) self.InputFocus = owner end
    function w:_releaseInteraction(owner) if self.InputFocus == owner then self.InputFocus = nil end end
    function w:_renderWidget() end
    function w:_closeClippedWidget() end
    local sub = { name = "Overflow", widgets = {} }
    for i = 1, 10 do sub.widgets[i] = { type = "label", text = "Row", doesWrap = false } end
    local bounded = { type = "sectiontabs", active = 1, tabs = { sub }, maxHeight = 100, _section = { Name = "Main" } }
    mouse.Y, w.wantClick = 40, true
    w:_renderSectionTabs(bounded, 0, 0, 200, 1)
    assert(w.ScrollTarget == sub and w.InputFocus == sub)
    mouse.Y = 95
    w:_renderSectionTabs(bounded, 0, 0, 200, 1)
    assert(sub._scroll > 0)
    local bottom = sub._scroll
    mouse.Y = 500
    w:_renderSectionTabs(bounded, 0, 0, 200, 1)
    assert(sub._scroll >= bottom and sub._scroll == w:_tabboxContentHeight(bounded, sub, 186, 1) - 66)
    w.Mouse1Held = false
    w:_renderSectionTabs(bounded, 0, 0, 200, 1)
    assert(w.ScrollTarget == nil and w.InputFocus == nil)
    print("PASS bounded tabbox scrollbar drag and release")

    local rects, hit = {}, nil
    w._clipTop, w._clipBottom, w._maskTop, w._maskBottom = 50, 80, 55, 75
    w._square = function(_, x, y, width, height) rects[#rects + 1] = { y = y, height = height } end
    w._focusClick = function(_, x, y, width, height) hit = { y = y, height = height }; return false end
    w:_renderBoundedScrollbar({}, 0, 34, 8, 66, 200, 0, 1)
    assert(rects[1].y == 55 and rects[1].height == 20 and hit.y == 55 and hit.height == 20)
    print("PASS scrollbar remains usable when partially clipped")
end

local alpha = { type = "label", text = "alpha", doesWrap = false }
local beta = { type = "label", text = "beta", doesWrap = false }
local gamma = { type = "label", text = "gamma", doesWrap = false }
local dictionaryDropdown = { type = "dropdown", label = "Choice", options = { "a" }, optionLabels = { a = "Visible Name" } }
window.SearchText = "visible name"
assert(window:_matchesSearch(dictionaryDropdown, { Name = "Main" }))
window.SearchText = "beta"
print("PASS dropdown dictionary labels participate in global search")
local ignoredDivider = { type = "dropdown", label = "Choice", options = { Onyx:DropdownDivider("HiddenGroup"), "Plain" } }
window.SearchText = "hiddengroup"
assert(not window:_matchesSearch(ignoredDivider, { Name = "Main" }))
window.SearchText = "beta"
print("PASS dropdown dividers do not match global search")
local box = {
    type = "sectiontabs", active = 1, _section = { Name = "Main" },
    tabs = {
        { name = "First", widgets = { alpha } },
        { name = "Second", widgets = { beta, gamma } },
    },
}

assert(window:_matchesSearch(box, box._section))
assert(window:_widgetHeight(box) == 67 and box.active == 2)
window:_renderSectionTabs(box, 0, 0, 200, 1)
assert(#drawn == 1 and drawn[1].widget == beta and #closed == 2 and closed[1] == alpha and closed[2] == gamma)
print("PASS search selects matching subtab and filters content")

window.SearchText = "second"
assert(window:_widgetHeight(box) == 93 and box.active == 2)
drawn = {}
window:_renderSectionTabs(box, 0, 0, 200, 1)
assert(#drawn == 2 and drawn[2].y - drawn[1].y == 26)
print("PASS subtab name reveals all active children with correct spacing")

window.SearchText = "main"
box.active = 1
assert(window:_widgetHeight(box) == 67 and box.active == 1)
window.SearchText = ""
box.active = 2
assert(window:_widgetHeight(box) == 93 and box.active == 2)
print("PASS section-name search and search clear preserve active subtab")

local hidden = { type = "colorpicker", label = "secret", visible = false }
local visible = { type = "colorpicker", label = "pear" }
box.tabs[1].widgets = { { type = "colorpair", left = hidden, right = visible } }
window.SearchText = "secret"
box.active = 1
assert(not window:_matchesSearch(box, box._section))
print("PASS hidden pair children do not match search")

box.tabs[1].widgets = { { type = "label", text = "beta first", doesWrap = false } }
box.active = 1
window.SearchText = "beta"
assert(window:_widgetHeight(box) == 67 and box.active == 2)
box.tabs[1].widgets[1].text = "beta"
invalidateWindowSearch(window)
box.active = 1
assert(window:_widgetHeight(box) == 67 and box.active == 1)
print("PASS exact subtab match outranks partial match and ties preserve selection")

local emptyBox = {
    type = "sectiontabs", active = 1, _section = { Name = "Controls" },
    tabs = {
        { name = "NeedleEmpty", widgets = {} },
        { name = "Other", widgets = { { type = "label", text = "NeedleEmpty", doesWrap = false } } },
    },
}
window.SearchText = "needleempty"
assert(window:_widgetHeight(emptyBox) == 67 and emptyBox.active == 2)
emptyBox.tabs[2].widgets[1].visible = false
window.SearchText = "controls"
assert(not window:_matchesSearch(emptyBox, emptyBox._section))
print("PASS empty matching subtabs do not capture search")

local first = { Name = "First", Sections = {} }
local second = { Name = "TargetGlobal", Sections = {} }
local firstSection = { Name = "Controls", widgets = { alpha }, _tab = first }
local secondSection = { Name = "Network", widgets = { beta }, _tab = second }
first.Sections = { firstSection }
second.Sections = { secondSection }
function first:Select(preserve) assert(preserve); window.ActiveTab = self end
function second:Select(preserve) assert(preserve); window.ActiveTab = self end
window.Tabs = { first, second }
window.ActiveTab = first
window.SearchText = "beta"
window:_selectSearchTab()
assert(window.ActiveTab == second)
print("PASS global search selects a matching tab")

window.ActiveTab = first
window.SearchText = "targetglobal"
window:_selectSearchTab()
assert(window.ActiveTab == second and window:_matchesSearch(beta, secondSection))
print("PASS tab-name search reveals its controls")

window.ActiveTab = first
window.SearchText = "alpha"
window:_selectSearchTab()
assert(window.ActiveTab == first)
window.ActiveTab = { IsKeyTab = true }
window.SearchText = "beta"
window:_selectSearchTab()
assert(window.ActiveTab.IsKeyTab)
print("PASS active result and key tab are preserved")

local parent = { Name = "Parent", HasSubTabs = true, SubTabs = { second } }
window.Tabs = { first, parent }
window.ActiveTab = first
window.SearchText = "beta"
window:_selectSearchTab()
assert(window.ActiveTab == second)
print("PASS global search finds nested main subtabs")

firstSection.widgets = { { type = "label", text = "Automatic Aim", doesWrap = false } }
secondSection.widgets = { { type = "label", text = "Aim", doesWrap = false } }
window.Tabs = { first, second }
window.ActiveTab = first
window.SearchText = "aim"
window:_selectSearchTab()
assert(window.ActiveTab == second)
print("PASS global search prioritizes the strongest match")

firstSection.widgets = { { type = "label", text = "beta", doesWrap = false, visible = false } }
secondSection.widgets = { beta }
window.Tabs = { first, second }
window.ActiveTab = first
window.SearchText = "beta"
window:_selectSearchTab()
assert(window.ActiveTab == second)
firstSection.visible = false
firstSection.widgets[1].visible = true
window.ActiveTab = first
window:_selectSearchTab()
assert(window.ActiveTab == second)
print("PASS hidden controls and sections do not capture global search")

local dropdown = { type = "dropdown", label = "Mode", tooltip = "Choose carefully", disabledTooltip = "Requires Beta", options = { "Crimson", "Azure" } }
window.SearchText = "crimson"
assert(window:_matchesSearch(dropdown))
window.SearchText = "carefully"
assert(window:_matchesSearch(dropdown))
window.SearchText = "requires beta"
assert(window:_matchesSearch(dropdown))
window.SearchText = "missing"
assert(not window:_matchesSearch(dropdown))
dropdown.options = {}
for i = 1, 200 do dropdown.options[i] = "Entry" .. i end
dropdown.options[201] = "BeyondLimit"
window.SearchText = "beyondlimit"
assert(not window:_matchesSearch(dropdown))
print("PASS dropdown values and tooltip search with bounded option scan")

local nested = { type = "sectiontabs", tabs = { { name = "Nested", widgets = { dropdown } } } }
dropdown.options[1] = "Crimson"
window.SearchText = "crimson"
assert(window:_matchesSearch(nested))
dropdown.visible = false
invalidateWindowSearch(window)
assert(not window:_matchesSearch(nested))
print("PASS nested search excludes hidden controls")

local label = { type = "label", text = "Auto Aim Assist" }
window.SearchText = "aam"
assert(window:_matchesSearch(label))
window.SearchText = "a a m"
assert(window:_matchesSearch(label))
window.SearchText = "zzq"
assert(not window:_matchesSearch(label))
window.SearchText = "   "
assert(window:_matchesSearch(label))
print("PASS fuzzy search and whitespace normalization")

label.text = "AÇÃO ΔΕΛΤΑ ДАННЫЕ"
for _, query in ipairs({ "ação", "δελτα", "данные" }) do
    window.SearchText = query
    assert(window:_matchesSearch(label), query)
end
print("PASS case-insensitive Latin, Greek and Cyrillic search")

dropdown.visible = true
dropdown.options = { false, true }
window.SearchText = "false"
assert(window:_matchesSearch(dropdown))
print("PASS boolean dropdown values remain searchable")

Onyx.ActiveWindow = window
window.SearchText = "needlecache"
local child = { type = "label", text = "before" }
local parent = { type = "sectiontabs", tabs = { { name = "Nested", widgets = { child } } } }
assert(not window:_matchesSearch(parent))
local childHandle = makeHandle(child)
childHandle:SetText("NeedleCache")
assert(window:_matchesSearch(parent))
childHandle:SetVisible(false)
assert(not window:_matchesSearch(parent))
local changing = dropdown
changing.options = { "NeedleCache" }
invalidateWindowSearch(window)
assert(window:_matchesSearch(changing))
makeHandle(changing):SetValues({ "Other" })
assert(not window:_matchesSearch(changing))
Onyx.ActiveWindow = nil
print("PASS cached nested and option searches invalidate on mutation")
