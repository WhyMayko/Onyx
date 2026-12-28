local window = setmetatable({ SearchText = "beta", Mouse1Clicked = false }, { __index = Window })
local drawn, closed = {}, {}
function window:_square() end
function window:_line() end
function window:_textCenter() end
function window:_click() return false end
function window:_renderWidget(widget, _, y) drawn[#drawn + 1] = { widget = widget, y = y } end
function window:_closeClippedWidget(widget) closed[#closed + 1] = widget end

local alpha = { type = "label", text = "alpha", doesWrap = false }
local beta = { type = "label", text = "beta", doesWrap = false }
local gamma = { type = "label", text = "gamma", doesWrap = false }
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
assert(#drawn == 1 and drawn[1].widget == beta and #closed == 1 and closed[1] == gamma)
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
assert(window:_widgetHeight(box) == 67 and box.active == 1)
print("PASS matching active subtab remains selected")
