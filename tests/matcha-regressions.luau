local previousOnyx = _G.Onyx
local previousEntry = type(previousOnyx) == "table" and previousOnyx["Library.lua"] or nil
local environment = type(getgenv) == "function" and getgenv() or nil
local previousLibrary = environment and environment.Library or nil
local previousState = UI.GetValue("onyx_ui_state")
local library, window
local failures = 0

local function test(name, callback)
    local ok, result = pcall(callback)
    if ok then
        print("PASS " .. name)
    else
        failures = failures + 1
        print("FAIL " .. name .. ": " .. tostring(result))
    end
end

local ok, result = pcall(function()
    assert(_G.OnyxActiveWindow == nil, "An Onyx window is already active!")
    assert(previousState == nil or previousState == "", "Onyx UI state is already in use!")
    if type(previousOnyx) == "table" then previousOnyx["Library.lua"] = nil end
    assert(loadstring(SOURCE))()
    library = _G.Onyx["Library.lua"]
    assert(library, "Onyx did not register its library!")
    local initialBackground = string.char(137, 80, 78, 71, 13, 10, 26, 10) .. "test"
    window = library:CreateWindow({ AutoShow = false, BlockRobloxInput = false, EnableImages = false, BackgroundImage = initialBackground, GlobalSearch = true })
    test("global search window option is honored", function()
        assert(library.GlobalSearch == true)
        library.GlobalSearch = false
    end)
    test("background image can be provided at window creation", function()
        assert(window.BackgroundImageData == initialBackground)
        window:SetBackgroundImage("")
    end)
    local tab = window:AddTab("Regression")
    local section = tab:AddLeftGroupbox("Regression")

    test("wrapped text retains long words", function()
        local lines = {}
        local oldText, oldTooltip = window._text, window._tooltip
        window._text = function(_, value) lines[#lines + 1] = value end
        window._tooltip = function() end
        for _, scale in ipairs({ 0.75, 1, 1.25, 1.5, 1.75, 2 }) do
            window.DPIScale = scale * 100
            local content = "Supercalifragilisticexpialidocious tail"
            local width = math.floor(90 * scale)
            local label = section:AddLabel({ Text = content, DoesWrap = true })
            label.Widget._calcWidth = width
            lines = {}
            window:_renderWidget(label.Widget, 0, 0, width, 1)
            assert(table.concat(lines, ""):gsub("%s", "") == content:gsub("%s", ""))
            label:Destroy()
        end
        window.DPIScale = 100
        local label = section:AddLabel({ Text = "ABCDEFGHIJKLMNO", DoesWrap = true })
        label.Widget._calcWidth = 35
        lines = {}
        window:_renderWidget(label.Widget, 0, 0, 35, 1)
        assert(table.concat(lines, "") == "ABCDEFGHIJKLMNO")
        assert(window:_widgetHeight(label.Widget) == #lines * 14 + 4)
        label:Destroy()
        local content = "one\naçãoaçãoaçãoação final"
        label = section:AddLabel({ Text = content, DoesWrap = true })
        label.Widget._calcWidth = 70
        lines = {}
        window:_renderWidget(label.Widget, 0, 0, 70, 1)
        assert(table.concat(lines, ""):gsub("%s", "") == content:gsub("%s", ""))
        label:Destroy()
        window._text, window._tooltip = oldText, oldTooltip
    end)

    test("wrapped labels retain more than eight lines", function()
        local source, rendered = {}, {}
        for i = 1, 200 do source[i] = "Line " .. i end
        local label = section:AddLabel({ Text = table.concat(source, "\n"), DoesWrap = true })
        label.Widget._calcWidth = 200
        local oldText, oldTooltip = window._text, window._tooltip
        local ok, reason = pcall(function()
            window._text = function(_, value) rendered[#rendered + 1] = value end
            window._tooltip = function() end
            for _, dpi in ipairs({ 75, 100, 150 }) do
                window.DPIScale = dpi
                label.Widget._calcWidth = 200 * dpi / 100
                rendered = {}
                assert(window:_widgetHeight(label.Widget) == math.floor((200 * 14 + 4) * dpi / 100 + 0.5))
                window:_renderWidget(label.Widget, 0, 0, 200 * dpi / 100, 1)
                assert(#rendered == 200 and rendered[1] == source[1] and rendered[200] == source[200])
            end
            window.DPIScale = 100
            local _, _, _, _, baseY = window:_rowMetrics(0, 1, 14)
            for _, clip in ipairs({ { 0, 60 }, { 700, 760 }, { 2750, 2810 } }) do
                rendered = {}
                window:_renderWidget(label.Widget, 0, 0, 200, 1, clip[1], clip[2])
                assert(#rendered <= 8)
                for i = 1, #source do
                    local lineY = baseY + (i - 1) * 14
                    if lineY >= clip[1] and lineY + 14 <= clip[2] then assert(table.find(rendered, source[i])) end
                end
            end
            for _, dpi in ipairs({ 75, 125, 150, 200 }) do
                local scale = dpi / 100
                window.DPIScale, rendered = dpi, {}
                local _, _, _, textHeight, textY = window:_rowMetrics(0, scale, 14)
                local step = math.floor(14 * scale)
                local top, bottom = 50 * step, 55 * step
                window:_renderWidget(label.Widget, 0, 0, 200 * scale, 1, top, bottom)
                assert(#rendered <= 8)
                for i = 1, #source do
                    local lineY = textY + (i - 1) * step
                    if lineY >= top and lineY + textHeight <= bottom then assert(table.find(rendered, source[i])) end
                end
            end
        end)
        window.DPIScale = 100
        window._text, window._tooltip = oldText, oldTooltip
        label:Destroy()
        assert(ok, tostring(reason))
    end)

    test("dropdown values remain valid", function()
        local calls = 0
        local single = section:AddDropdown("single", {
            Values = { "A", "B" }, Default = 1,
            Callback = function() calls = calls + 1 end,
        })
        single:SetValue("missing")
        assert(single.Value == "A" and calls == 0)
        single:SetValues({ "B" })
        assert(single.Value == nil and calls == 1)
        local multi = section:AddDropdown("multi", {
            Values = { "A", "B" }, Multi = true, Default = { "A", "B" },
        })
        multi:SetValues({ "B" })
        assert(multi.Value.A == nil and multi.Value.B == true)
        multi:SetValue({ B = true, missing = true })
        assert(multi.Value.B == true and multi.Value.missing == nil)
        single:Destroy()
        multi:Destroy()
    end)

    test("player dropdowns accept minimal special type configuration", function()
        local players = game:GetService("Players"):GetPlayers()
        local single = section:AddDropdown("MinimalPlayers", { SpecialType = "Player", RefreshInterval = 0.25 })
        local multi = section:AddMultiDropdown("MinimalMultiPlayers", { SpecialType = "Player", RefreshInterval = 0.25 })
        local excluded = section:AddDropdown("OtherPlayers", { SpecialType = "Player", ExcludeLocalPlayer = true })
        local oldSearch, oldRevision, oldLastSearch = window.SearchText, window._searchRevision, window._lastSearchText
        local ok, reason = pcall(function()
            assert(#single.Widget.options == #players and #multi.Widget.options == #players)
            assert(not table.find(excluded.Widget.options, game:GetService("Players").LocalPlayer.Name))
            for _, player in ipairs(players) do
                assert(table.find(single.Widget.options, player.Name) and table.find(multi.Widget.options, player.Name))
            end
            window.SearchText = "audit"
            local sameSingle, sameMulti, revision = single.Widget.options, multi.Widget.options, window._searchRevision
            task.wait(0.4)
            assert(single.Widget.options == sameSingle and multi.Widget.options == sameMulti and window._searchRevision == revision)
            single:SetValues({ "Temporary" }); multi:SetValues({ "Temporary" })
            single:SetValue("Temporary"); multi:SetValue({ Temporary = true })
            task.wait(0.7)
            assert(not table.find(single.Widget.options, "Temporary") and not table.find(multi.Widget.options, "Temporary"))
            assert(single.Value == nil and not multi.Value.Temporary)
        end)
        window.SearchText, window._searchRevision, window._lastSearchText = oldSearch, oldRevision, oldLastSearch
        single:Destroy(); multi:Destroy(); excluded:Destroy()
        assert(ok, tostring(reason))
    end)

    test("dropdown accepts individual added values", function()
        local single = section:AddDropdown("AddedValues", { Values = { "A", "B" } })
        local multi = section:AddDropdown("AddedMultiValues", { Values = { "A" }, Multi = true })
        local ok, reason = pcall(function()
            single:AddValues("C")
            single:AddDisabledValues("C")
            single:AddValues({ "D", "E" }); single:AddDisabledValues({ "D", "E" })
            for _, value in ipairs({ "C", "D", "E" }) do
                assert(table.find(single.Widget.options, value) and table.find(single.Widget.disabledValues, value))
            end
            multi:AddValues("C"); multi:AddDisabledValues("A"); multi:SetValue({ C = true })
            assert(multi.Value.C and table.find(multi.Widget.disabledValues, "A"))
        end)
        single:Destroy(); multi:Destroy()
        assert(ok, tostring(reason))
    end)

    test("dropdown dictionaries retain keys and display labels", function()
        local changes = 0
        local single = section:AddDropdown("Dictionary", { Values = { a = "Alpha", b = "Beta" }, Default = "a", Callback = function() changes = changes + 1 end })
        local multi = section:AddDropdown("DictionaryMulti", { Values = { a = "Alpha", b = "Beta" }, Multi = true, Default = { "b" }, FormatDisplayValue = function(value) return "[" .. value .. "]" end })
        local oldText, oldSquare, oldTooltip, oldIcon, oldFocus, oldInput = window._text, window._square, window._tooltip, window._drawIcon, window._focusClick, window._renderTextInputValue
        local ok, reason = pcall(function()
            assert(single.Value == "a" and multi.Value.b and #single.Widget.options == 2 and single.Values.a == "Alpha")
            local displayed
            window._text, window._square, window._tooltip, window._drawIcon, window._focusClick = function() end, function() end, function() end, function() end, function() return false end
            window._renderTextInputValue = function(_, value) displayed = value end
            window:_renderDropdown(single.Widget, 0, 0, 200, 1, false)
            assert(displayed == "Alpha")
            window:_renderDropdown(multi.Widget, 0, 0, 200, 1, true)
            assert(displayed == "[Beta]")
            single:AddValues({ c = "Gamma" }); single:AddValues("d")
            single:SetValue("c")
            window:_renderDropdown(single.Widget, 0, 0, 200, 1, false)
            assert(single.Value == "c" and displayed == "Gamma" and changes == 1)
            single.Values = { b = "New Beta", c = "New Gamma" }
            assert(single.Value == "c")
            window:_renderDropdown(single.Widget, 0, 0, 200, 1, false)
            assert(displayed == "New Gamma")
            single:SetValues({ b = "New Beta" })
            assert(single.Value == nil and changes == 2)
            multi:SetValues({ a = "Alpha" })
            assert(not multi.Value.b)
            multi:SetValues({ a = "Alpha", b = "Beta" }); multi:Reset()
            assert(multi.Value.b)
            single:SetValues({ [-1] = "Negative", [0] = "Zero" })
            single:SetValue(-1)
            assert(single.Value == -1)
            window:_renderDropdown(single.Widget, 0, 0, 200, 1, false)
            assert(displayed == "Negative")
            single:Refresh({ x = "Refreshed" }, "x")
            assert(single.Value == "x")
            window:_renderDropdown(single.Widget, 0, 0, 200, 1, false)
            assert(displayed == "Refreshed")
            single:SetValues({ [false] = "No", yes = "Yes" }); single:SetValue(false)
            window:_renderDropdown(single.Widget, 0, 0, 200, 1, false)
            assert(single.Value == false and displayed == "No")
            multi:SetValues({ [false] = "No", yes = "Yes" }); multi:SetValue({ [false] = true })
            window:_renderDropdown(multi.Widget, 0, 0, 200, 1, true)
            assert(multi.Value[false] and displayed == "[No]")
        end)
        window._text, window._square, window._tooltip, window._drawIcon, window._focusClick, window._renderTextInputValue = oldText, oldSquare, oldTooltip, oldIcon, oldFocus, oldInput
        single:Destroy(); multi:Destroy()
        assert(ok, tostring(reason))
    end)

    test("dictionary dropdown searches labels and respects disabled labels", function()
        local calls, formatCalls = 0, 0
        local single = section:AddDropdown("DictionarySearch", { Values = { a = "Alpha", b = "Beta" }, Searchable = true, DisabledValues = { "Alpha" }, ValueImages = { Alpha = "star" }, FormatListValue = function(value) formatCalls = formatCalls + 1; return "item " .. value end, Callback = function() calls = calls + 1 end })
        local oldText, oldSquare, oldClick, oldShadow, oldOver, oldIcon = window._text, window._square, window._clickFor, window._drawDropShadow, window._over, window._drawIcon
        local oldTarget, oldInput, oldClick1, oldHeld = window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held
        local ok, reason = pcall(function()
            local lines, icon = {}, nil
            window._text = function(_, value) lines[#lines + 1] = value end
            window._drawIcon = function(_, value) icon = value end
            window._square, window._drawDropShadow = function() end, function() end
            window._clickFor, window._over = function() return true end, function() return false end
            window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = single.Widget, nil, false, false
            single.Widget.popup = { x = 0, y = 0, w = 200, z = 1, multi = false }
            single.Widget._searchText = "item alpha"
            window:_renderDropdownPopup()
            assert(#lines == 1 and lines[1] == "item Alpha" and icon == "star" and single.Value == nil and calls == 0 and formatCalls == 2)
            single:SetDisabledValues({})
            lines = {}
            window:_renderDropdownPopup()
            assert(#lines == 1 and lines[1] == "item Alpha" and single.Value == "a" and calls == 1)
            lines = {}; single.Widget._searchText = "beta"
            window:_renderDropdownPopup()
            assert(#lines == 1 and lines[1] == "item Beta" and single.Value == "b" and calls == 2)
        end)
        window._text, window._square, window._clickFor, window._drawDropShadow, window._over, window._drawIcon = oldText, oldSquare, oldClick, oldShadow, oldOver, oldIcon
        window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = oldTarget, oldInput, oldClick1, oldHeld
        single:Destroy()
        assert(ok, tostring(reason))
    end)

    test("sparse numeric dropdown values preserve ordering and defaults", function()
        local sparse = { [2] = "Beta", [5] = "Echo" }
        local single = section:AddDropdown("Sparse", { Values = sparse, Default = 5 })
        local multi = section:AddDropdown("SparseMulti", { Values = sparse, Multi = true, Default = { 2 } })
        local oldText, oldSquare, oldClick, oldShadow = window._text, window._square, window._clickFor, window._drawDropShadow
        local oldTarget, oldInput = window.DropdownTarget, window.InputFocus
        local ok, reason = pcall(function()
            assert(single.Value == "Echo" and multi.Value.Beta)
            assert(#single.Widget.options == 2 and single.Widget.options[1] == "Beta" and single.Widget.options[2] == "Echo")
            assert(single.Values[2] == "Beta" and single.Values[5] == "Echo")
            single:SetValues({ [3] = "Echo", [9] = "New" })
            assert(single.Value == "Echo" and #single.Widget.options == 2 and single.Values[9] == "New")
            local rows = {}
            window._text = function(_, value) rows[#rows + 1] = value end
            window._square, window._clickFor, window._drawDropShadow = function() end, function() return false end, function() end
            window.DropdownTarget, window.InputFocus = single.Widget, nil
            single.Widget.popup = { x = 0, y = 0, w = 200, z = 1, multi = false }
            window:_renderDropdownPopup()
            assert(#rows == 2 and rows[1] == "Echo" and rows[2] == "New")
            multi:SetValues({ [2] = "Beta", [7] = "Other" }); multi:SetValue({ Other = true }); multi:Reset()
            assert(multi.Value.Beta and not multi.Value.Other)
            single:AddValues("Last")
            assert(table.find(single.Widget.options, "Last"))
            single:AddValues({ [2] = "Second", [7] = "Seventh" })
            assert(table.find(single.Widget.options, "Second") and table.find(single.Widget.options, "Seventh"))
            single:SetValues({ [2] = "A", [5] = "B", [9] = "A" }); single:SetValue("B")
            single:RemoveOption("A")
            assert(single.Values[2] == "A" and single.Values[9] == nil and single.Value == "B")
            single:RemoveOption("B")
            assert(single.Value == "A" and table.find(single.Widget.options, "A"))
        end)
        window._text, window._square, window._clickFor, window._drawDropShadow = oldText, oldSquare, oldClick, oldShadow
        window.DropdownTarget, window.InputFocus = oldTarget, oldInput
        single:Destroy(); multi:Destroy()
        assert(ok, tostring(reason))
    end)

    test("numeric multi defaults prefer actual option values", function()
        local multi = section:AddDropdown("NumericDefaults", { Values = { 2, 9 }, Multi = true, Default = { 2 } })
        local indexed = section:AddDropdown("NumericIndexFallback", { Values = { "A", "B" }, Multi = true, Default = { 2 } })
        local ok, reason = pcall(function()
            assert(multi.Value[2] and not multi.Value[9] and indexed.Value.B)
            multi:SetValue({ [9] = true }); multi:Reset()
            assert(multi.Value[2] and not multi.Value[9])
        end)
        multi:Destroy(); indexed:Destroy()
        assert(ok, tostring(reason))
    end)

    test("multi dropdown applies list and display formatters", function()
        local multi = section:AddDropdown("FormattedMulti", { Values = { a = "Alpha" }, Multi = true, Default = { "a" }, Searchable = true, FormatValue = function(value) return "value:" .. value end, FormatListValue = function(value) return "list:" .. value end })
        local slider = section:AddSlider("FormatIsolation", { Min = 0, Max = 10, FormatValue = function() return "ignored" end })
        local oldText, oldSquare, oldTooltip, oldIcon, oldFocus, oldInput, oldClick, oldShadow = window._text, window._square, window._tooltip, window._drawIcon, window._focusClick, window._renderTextInputValue, window._clickFor, window._drawDropShadow
        local oldTarget, oldInputFocus = window.DropdownTarget, window.InputFocus
        local ok, reason = pcall(function()
            local displayed, rows = nil, {}
            window._text = function(_, value) rows[#rows + 1] = value end
            window._square, window._tooltip, window._drawIcon, window._drawDropShadow = function() end, function() end, function() end, function() end
            window._focusClick, window._clickFor = function() return false end, function() return false end
            window._renderTextInputValue = function(_, value) displayed = value end
            window:_renderDropdown(multi.Widget, 0, 0, 200, 1, true)
            assert(displayed == "value:Alpha" and slider.Widget.formatDisplayValue == nil)
            rows = {}; window.DropdownTarget, window.InputFocus = multi.Widget, nil
            multi.Widget._searchText = "list:alpha"
            window:_renderDropdownPopup()
            assert(#rows == 1 and rows[1] == "list:Alpha")
        end)
        window._text, window._square, window._tooltip, window._drawIcon, window._focusClick, window._renderTextInputValue, window._clickFor, window._drawDropShadow = oldText, oldSquare, oldTooltip, oldIcon, oldFocus, oldInput, oldClick, oldShadow
        window.DropdownTarget, window.InputFocus = oldTarget, oldInputFocus
        multi:Destroy(); slider:Destroy()
        assert(ok, tostring(reason))
    end)

    test("dropdown dividers group options without becoming selectable", function()
        local divider = library:DropdownDivider("Group")
        local calls = 0
        local single = section:AddDropdown("Dividers", { Values = { "A", divider, "B" }, Default = 1, Searchable = true, Callback = function() calls = calls + 1 end })
        local noDefault = section:AddDropdown("DividerDefault", { Values = { "A", divider, "B" }, Default = 2 })
        local multi = section:AddDropdown("DividerMulti", { Values = { "A", divider, "B" }, Multi = true, Default = { "A", divider, "B" } })
        local dictionary = section:AddDropdown("DividerDictionary", { Values = { skip = divider, b = "B" } })
        local oldText, oldSquare, oldLine, oldClick, oldShadow = window._text, window._square, window._line, window._clickFor, window._drawDropShadow
        local oldTarget, oldInput, oldClick1, oldHeld = window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held
        local ok, reason = pcall(function()
            assert(single.Value == "A")
            assert(noDefault.Value == nil and multi.Value.A and multi.Value.B and not multi.Value[divider])
            assert(dictionary.Values.skip == divider and #dictionary.Widget.options == 1)
            dictionary:SetValue("skip"); assert(dictionary.Value == nil)
            single:SetValue(divider)
            assert(single.Value == "A")
            local previousCalls, rows, lineCount = calls, {}, 0
            window._text = function(_, value) rows[#rows + 1] = value end
            window._square, window._drawDropShadow = function() end, function() end
            window._line = function() lineCount = lineCount + 1 end
            window._clickFor = function(_, owner, x, y) return y == single.Widget.popup.y + 23 end
            window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = single.Widget, nil, false, false
            single.Widget.popup = { x = 0, y = 0, w = 200, z = 1, multi = false }
            window:_renderDropdownPopup()
            assert(#rows == 3 and rows[1] == "A" and rows[2] == "Group" and rows[3] == "B")
            assert(single.Value == "A" and calls == previousCalls)
            rows = {}; single.Widget._searchText = "b"
            window:_renderDropdownPopup()
            assert(#rows == 2 and rows[1] == "Group" and rows[2] == "B")
            rows = {}; single.Widget._searchText = "a"
            window:_renderDropdownPopup()
            assert(#rows == 1 and rows[1] == "A")
            single:SetValues({ "A", library:DropdownDivider(), "B" })
            rows, lineCount, single.Widget._searchText = {}, 0, ""
            window:_renderDropdownPopup()
            assert(#rows == 2 and rows[1] == "A" and rows[2] == "B" and lineCount == 1)
        end)
        window._text, window._square, window._line, window._clickFor, window._drawDropShadow = oldText, oldSquare, oldLine, oldClick, oldShadow
        window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = oldTarget, oldInput, oldClick1, oldHeld
        single:Destroy(); noDefault:Destroy(); multi:Destroy(); dictionary:Destroy()
        assert(ok, tostring(reason))
    end)

    test("dropdown search ranks fuzzy results and groups disabled options", function()
        local values = { "Cold", "Clear", library:DropdownDivider("Group"), "Electric", "Cold Clear", "Close" }
        local normal = section:AddDropdown("RankedOptions", { Values = values, Searchable = true, DisabledValues = { "Cold", "Close" } })
        local keep = section:AddDropdown("KeepOptions", { Values = values, Searchable = true, DisabledValues = { "Cold", "Close" }, KeepDisabledValuePosition = true })
        local oldText, oldSquare, oldLine, oldClick, oldShadow = window._text, window._square, window._line, window._clickFor, window._drawDropShadow
        local oldTarget, oldInput, oldClick1, oldHeld = window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held
        local ok, reason = pcall(function()
            local rows = {}
            window._text = function(_, value) rows[#rows + 1] = value end
            window._square, window._line, window._drawDropShadow, window._clickFor = function() end, function() end, function() end, function() return false end
            window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = nil, false, false
            for _, handle in ipairs({ normal, keep }) do handle.Widget.popup = { x = 0, y = 0, w = 240, z = 1, multi = false } end
            window.DropdownTarget = normal.Widget
            window:_renderDropdownPopup()
            assert(table.concat(rows, "|") == "Clear|Cold|Group|Electric|Cold Clear|Close")
            rows = {}; window.DropdownTarget = keep.Widget
            window:_renderDropdownPopup()
            assert(table.concat(rows, "|") == "Cold|Clear|Group|Electric|Cold Clear|Close")
            keep.KeepDisabledValuePosition = false
            assert(not keep.KeepDisabledValuePosition)
            rows = {}; window:_renderDropdownPopup()
            assert(table.concat(rows, "|") == "Clear|Cold|Group|Electric|Cold Clear|Close")
            rows = {}; window.DropdownTarget = normal.Widget; normal.Widget._searchText = " C L R "
            window:_renderDropdownPopup()
            assert(table.concat(rows, "|") == "Clear|Group|Cold Clear")
            normal:SetValues({ "Scare", "Cargo", "Car", "Far" })
            rows = {}; normal.Widget._searchText = "car"
            window:_renderDropdownPopup()
            assert(table.concat(rows, "|") == "Car|Cargo|Scare")
            normal:SetValues({ "Café", "Caixa", "Cafe" })
            rows = {}; normal.Widget._searchText = "CAFÉ"
            window:_renderDropdownPopup()
            assert(#rows == 1 and rows[1] == "Café")
        end)
        window._text, window._square, window._line, window._clickFor, window._drawDropShadow = oldText, oldSquare, oldLine, oldClick, oldShadow
        window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = oldTarget, oldInput, oldClick1, oldHeld
        normal:Destroy(); keep:Destroy()
        assert(ok, tostring(reason))
    end)

    test("multi dropdown click can deselect and respects limits", function()
        local calls = 0
        local multi = section:AddDropdown("ClickMulti", { Values = { "A", "B" }, Multi = true, Default = { "A" }, AllowNull = true, Max = 1, Callback = function() calls = calls + 1 end })
        local oldText, oldSquare, oldClick, oldShadow = window._text, window._square, window._clickFor, window._drawDropShadow
        local oldTarget, oldInput, oldClick1, oldHeld = window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held
        local ok, reason = pcall(function()
            window._text, window._square, window._drawDropShadow = function() end, function() end, function() end
            local chosen = 1
            window._clickFor = function(_, owner, x, y) return y == multi.Widget.popup.y + 2 + (chosen - 1) * 21 end
            window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = multi.Widget, nil, false, false
            multi.Widget.popup = { x = 0, y = 0, w = 200, z = 1, multi = true }
            window:_renderDropdownPopup()
            assert(not multi.Value.A and calls == 1)
            window:_renderDropdownPopup()
            assert(multi.Value.A and calls == 2)
            chosen = 2; window:_renderDropdownPopup()
            assert(multi.Value.A and not multi.Value.B and calls == 2)
            multi.Widget.min = 1; chosen = 1; window:_renderDropdownPopup()
            assert(multi.Value.A and calls == 2)
        end)
        window._text, window._square, window._clickFor, window._drawDropShadow = oldText, oldSquare, oldClick, oldShadow
        window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = oldTarget, oldInput, oldClick1, oldHeld
        multi:Destroy()
        assert(ok, tostring(reason))
    end)

    test("multi drag starts on click and restores items outside its range", function()
        local calls = 0
        local multi = section:AddDropdown("DragMulti", { Values = { "A", "B", "C" }, Multi = true, Default = { "C" }, AllowNull = true, AllowDragSelect = true, Callback = function() calls = calls + 1 end })
        local oldText, oldSquare, oldClick, oldShadow, oldOver = window._text, window._square, window._clickFor, window._drawDropShadow, window._over
        local oldTarget, oldInput, oldClick1, oldHeld = window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held
        local ok, reason = pcall(function()
            local hovered, clicked = 1, false
            window._text, window._square, window._drawDropShadow = function() end, function() end, function() end
            window._over = function(_, x, y) return y == multi.Widget.popup.y + 2 + (hovered - 1) * 21 end
            window._clickFor = function(_, owner, x, y) return clicked and y == multi.Widget.popup.y + 2 + (hovered - 1) * 21 end
            window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = multi.Widget, nil, false, true
            multi.Widget.popup = { x = 0, y = 0, w = 200, z = 1, multi = true }
            window:_renderDropdownPopup()
            assert(not multi.Value.A and multi.Value.C and calls == 0)
            clicked = true; window:_renderDropdownPopup(); clicked = false
            assert(multi.Value.A and multi.Value.C and calls == 0)
            hovered = 3; window:_renderDropdownPopup()
            assert(multi.Value.A and multi.Value.B and not multi.Value.C and calls == 0)
            hovered = 2; window:_renderDropdownPopup()
            assert(multi.Value.A and multi.Value.B and multi.Value.C and calls == 0)
            hovered = 1; window:_renderDropdownPopup()
            assert(multi.Value.A and not multi.Value.B and multi.Value.C and calls == 0)
            window.Mouse1Held = false; window:_renderDropdownPopup()
            assert(calls == 1)
            window.Mouse1Held, clicked = true, true
            window:_renderDropdownPopup()
            assert(not multi.Value.A and multi.Widget._dragSelect ~= nil)
            window:_closeClippedWidget(multi.Widget)
            assert(window.DropdownTarget == nil and multi.Widget._dragSelect == nil and calls == 2)
            window.DropdownTarget, window.InputFocus, window.Mouse1Held, clicked = multi.Widget, nil, true, true
            window:_renderDropdownPopup()
            assert(multi.Value.A and multi.Widget._dragSelect ~= nil)
            multi:SetValues({ "C" })
            assert(multi.Value.C and not multi.Value.A and multi.Widget._dragSelect == nil and calls == 3)
            window.InputFocus, window.Mouse1Held, clicked, hovered = nil, true, true, 1
            window:_renderDropdownPopup()
            assert(not multi.Value.C and multi.Widget._dragSelect ~= nil)
            multi:Refresh({ "B" }, { B = true })
            assert(multi.Value.B and multi.Widget._dragSelect == nil and calls == 4)
        end)
        window._text, window._square, window._clickFor, window._drawDropShadow, window._over = oldText, oldSquare, oldClick, oldShadow, oldOver
        window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = oldTarget, oldInput, oldClick1, oldHeld
        multi:Destroy()
        assert(ok, tostring(reason))
    end)

    test("multi drag can replace a selection at the minimum and maximum", function()
        local multi = section:AddDropdown("DragLimited", { Values = { "A", "B", "C" }, Multi = true, Default = { "C" }, AllowDragSelect = true, Min = 1, Max = 1 })
        local oldText, oldSquare, oldClick, oldShadow, oldOver = window._text, window._square, window._clickFor, window._drawDropShadow, window._over
        local oldTarget, oldInput, oldClick1, oldHeld = window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held
        local ok, reason = pcall(function()
            local hovered, clicked = 1, true
            window._text, window._square, window._drawDropShadow = function() end, function() end, function() end
            window._over = function(_, x, y) return y == multi.Widget.popup.y + 2 + (hovered - 1) * 21 end
            window._clickFor = function(_, owner, x, y) return clicked and y == multi.Widget.popup.y + 2 + (hovered - 1) * 21 end
            window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = multi.Widget, nil, false, true
            multi.Widget.popup = { x = 0, y = 0, w = 200, z = 1, multi = true }
            window:_renderDropdownPopup(); clicked = false
            assert(multi.Value.C and not multi.Value.A)
            hovered = 3; window:_renderDropdownPopup()
            assert(multi.Value.A and not multi.Value.C and multi:GetActiveValues(true) == 1)
        end)
        window._text, window._square, window._clickFor, window._drawDropShadow, window._over = oldText, oldSquare, oldClick, oldShadow, oldOver
        window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = oldTarget, oldInput, oldClick1, oldHeld
        multi:Destroy()
        assert(ok, tostring(reason))
    end)

    test("multi drag counts repeated option values once", function()
        local multi = section:AddDropdown("DragDuplicates", { Values = { "A", "A", "B", "C" }, Multi = true, AllowNull = true, AllowDragSelect = true, Max = 3 })
        local oldText, oldSquare, oldClick, oldShadow, oldOver = window._text, window._square, window._clickFor, window._drawDropShadow, window._over
        local oldTarget, oldInput, oldClick1, oldHeld = window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held
        local ok, reason = pcall(function()
            local hovered, clicked = 4, true
            window._text, window._square, window._drawDropShadow = function() end, function() end, function() end
            window._over = function(_, x, y) return y == multi.Widget.popup.y + 2 + (hovered - 1) * 21 end
            window._clickFor = function(_, owner, x, y) return clicked and y == multi.Widget.popup.y + 2 + (hovered - 1) * 21 end
            window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = multi.Widget, nil, false, true
            multi.Widget.popup = { x = 0, y = 0, w = 200, z = 1, multi = true }
            window:_renderDropdownPopup(); clicked = false
            hovered = 1; window:_renderDropdownPopup()
            assert(multi.Value.A and multi.Value.B and multi.Value.C)
        end)
        window._text, window._square, window._clickFor, window._drawDropShadow, window._over = oldText, oldSquare, oldClick, oldShadow, oldOver
        window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = oldTarget, oldInput, oldClick1, oldHeld
        multi:Destroy()
        assert(ok, tostring(reason))
    end)

    test("multi drag uses absolute positions in a scrolled popup", function()
        local calls = 0
        local multi = section:AddDropdown("DragScrolled", { Values = { "A", "B", "C", "D", "E", "F", "G", "H" }, Multi = true, AllowNull = true, AllowDragSelect = true, MaxVisible = 3, Callback = function() calls = calls + 1 end })
        local oldText, oldSquare, oldClick, oldShadow, oldOver = window._text, window._square, window._clickFor, window._drawDropShadow, window._over
        local oldTarget, oldInput, oldClick1, oldHeld, oldScroll = window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held, window.ScrollTarget
        local ok, reason = pcall(function()
            local hovered, clicked = 1, true
            window._text, window._square, window._drawDropShadow = function() end, function() end, function() end
            window._over = function(_, x, y) return x < multi.Widget.popup.x + 20 and y == multi.Widget.popup.y + 2 + (hovered - 1) * 21 end
            window._clickFor = function(_, owner, x, y) return clicked and x < multi.Widget.popup.x + 20 and y == multi.Widget.popup.y + 2 + (hovered - 1) * 21 end
            window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held, window.ScrollTarget = multi.Widget, nil, false, true, nil
            multi.Widget.popup = { x = 0, y = 0, w = 200, z = 1, multi = true }
            multi.Widget._dropdownScroll = 2
            window:_renderDropdownPopup(); clicked = false
            assert(multi.Value.C and not multi.Value.A)
            hovered = 3; window:_renderDropdownPopup()
            assert(multi.Value.C and multi.Value.D and multi.Value.E and not multi.Value.A)
            window.Mouse1Held = false; window:_renderDropdownPopup()
            assert(calls == 1)
        end)
        window._text, window._square, window._clickFor, window._drawDropShadow, window._over = oldText, oldSquare, oldClick, oldShadow, oldOver
        window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held, window.ScrollTarget = oldTarget, oldInput, oldClick1, oldHeld, oldScroll
        multi:Destroy()
        assert(ok, tostring(reason))
    end)

    test("multi drag skips disabled options and clears cancelled gestures", function()
        local calls = 0
        local multi = section:AddDropdown("DragDisabled", { Values = { "A", library:DropdownDivider("Group"), "B", "C" }, Multi = true, Default = { "C" }, AllowNull = true, AllowDragSelect = true, KeepDisabledValuePosition = true, DisabledValues = { "B" }, Callback = function() calls = calls + 1 end })
        local oldText, oldSquare, oldLine, oldClick, oldShadow, oldOver = window._text, window._square, window._line, window._clickFor, window._drawDropShadow, window._over
        local oldTarget, oldInput, oldClick1, oldHeld = window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held
        local ok, reason = pcall(function()
            local hovered, clicked = 1, true
            window._text, window._square, window._line, window._drawDropShadow = function() end, function() end, function() end, function() end
            window._over = function(_, x, y) return y == multi.Widget.popup.y + 2 + (hovered - 1) * 21 end
            window._clickFor = function(_, owner, x, y) return clicked and y == multi.Widget.popup.y + 2 + (hovered - 1) * 21 end
            window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = multi.Widget, nil, false, true
            multi.Widget.popup = { x = 0, y = 0, w = 200, z = 1, multi = true }
            window:_renderDropdownPopup(); clicked = false
            hovered = 4; window:_renderDropdownPopup()
            assert(multi.Value.A and not multi.Value.B and not multi.Value.C)
            hovered = 2; window:_renderDropdownPopup()
            assert(multi.Value.A and not multi.Value.B and multi.Value.C)
            multi:SetDragSelect(false)
            assert(multi.Widget._dragSelect == nil and calls == 1)
            window.Mouse1Held = false; window:_renderDropdownPopup()
            assert(calls == 1)
            multi:SetDragSelect(true)
            hovered, clicked, window.Mouse1Held = 3, true, true
            window:_renderDropdownPopup()
            assert(multi.Widget._dragSelect == nil and not multi.Value.B and calls == 1)
        end)
        window._text, window._square, window._line, window._clickFor, window._drawDropShadow, window._over = oldText, oldSquare, oldLine, oldClick, oldShadow, oldOver
        window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = oldTarget, oldInput, oldClick1, oldHeld
        multi:Destroy()
        assert(ok, tostring(reason))
    end)

    test("multi dropdown respects AllowNull when clicking its last selection", function()
        local required = section:AddDropdown("RequiredMulti", { Values = { "A" }, Multi = true, Default = { "A" } })
        local optional = section:AddDropdown("OptionalMulti", { Values = { "A" }, Multi = true, Default = { "A" }, AllowNull = true })
        local oldText, oldSquare, oldClick, oldShadow = window._text, window._square, window._clickFor, window._drawDropShadow
        local oldTarget, oldInput, oldClick1, oldHeld = window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held
        local ok, reason = pcall(function()
            window._text, window._square, window._drawDropShadow, window._clickFor = function() end, function() end, function() end, function() return true end
            window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = nil, false, false
            for _, handle in ipairs({ required, optional }) do
                handle.Widget.popup = { x = 0, y = 0, w = 200, z = 1, multi = true }
                window.DropdownTarget = handle.Widget
                window:_renderDropdownPopup()
            end
            assert(required.Value.A and not optional.Value.A)
        end)
        window._text, window._square, window._clickFor, window._drawDropShadow = oldText, oldSquare, oldClick, oldShadow
        window.DropdownTarget, window.InputFocus, window.Mouse1Clicked, window.Mouse1Held = oldTarget, oldInput, oldClick1, oldHeld
        required:Destroy(); optional:Destroy()
        assert(ok, tostring(reason))
    end)

    test("color swatch closes its own popup on a second click", function()
        local picker = section:AddColorPicker("TogglePicker", { Default = Color3.new(1, 1, 1) })
        local oldSquare, oldHover, oldFocus = window._square, window._hover, window._focusClick
        local oldTarget, oldDrag, oldInput = window.ColorPickerTarget, window.ColorPickerDrag, window.InputFocus
        local ok, reason = pcall(function()
            window._square, window._hover, window._focusClick = function() end, function() return false end, function() return true end
            window.ColorPickerTarget, window.ColorPickerDrag, window.InputFocus = nil, nil, nil
            window:_renderColorSwatch(picker.Widget, 0, 0, 18, 1)
            assert(window.ColorPickerTarget == picker.Widget and window.InputFocus == picker.Widget)
            window.ColorPickerDrag = "sv"
            window:_renderColorSwatch(picker.Widget, 0, 0, 18, 1)
            assert(window.ColorPickerTarget == nil and window.ColorPickerDrag == nil and window.InputFocus == nil)
        end)
        window._square, window._hover, window._focusClick = oldSquare, oldHover, oldFocus
        window.ColorPickerTarget, window.ColorPickerDrag, window.InputFocus = oldTarget, oldDrag, oldInput
        picker:Destroy()
        assert(ok, tostring(reason))
    end)

    test("dropdown removals preserve valid selection and notify changes", function()
        local singleCalls, multiCalls = 0, 0
        local single = section:AddDropdown("RemoveSingle", { Values = { "A", library:DropdownDivider("Group"), false, "B" }, Default = "A", Callback = function() singleCalls = singleCalls + 1 end })
        local multi = section:AddDropdown("RemoveMulti", { Values = { "A", "A", "B" }, Multi = true, Default = { "A" }, Callback = function() multiCalls = multiCalls + 1 end })
        local ok, reason = pcall(function()
            assert(multi:GetActiveValues(true) == 1 and #multi:GetActiveValues() == 1)
            multi:RemoveOption("A")
            assert(multi.Value.A and multiCalls == 0)
            multi:RemoveOption("A")
            assert(not multi.Value.A and multiCalls == 1)
            multi:SetValue({ B = true }); assert(multiCalls == 2)
            multi:Clear(); multi:Clear()
            assert(not multi.Value.B and multiCalls == 3)
            single:RemoveOption("A")
            assert(single.Value == false and singleCalls == 1)
            single:RemoveOption(false)
            assert(single.Value == "B" and singleCalls == 2)
            single:Clear(); single:Clear()
            assert(single.Value == nil and singleCalls == 3)
        end)
        single:Destroy(); multi:Destroy()
        assert(ok, tostring(reason))
    end)

    test("color picker accepts and validates hexadecimal and RGB input", function()
        local calls = 0
        local picker = section:AddColorPicker("EditableColor", { Default = Color3.fromRGB(255, 255, 255), Transparency = 0.5, Callback = function() calls = calls + 1 end })
        local oldRead, oldKey, oldRepeat, oldHotkeys = window._readTextInput, window._keyPressed, window._readBackspaceRepeat, window._processHotkeys
        local oldTarget, oldInput = window.ColorPickerTarget, window.InputFocus
        local ok, reason = pcall(function()
            local nextChar, escape = nil, false
            window._readTextInput = function() local value = nextChar; nextChar = nil; return value end
            window._keyPressed = function(_, key) return key == 0x1B and escape end
            window._readBackspaceRepeat = function() return false end
            window._processHotkeys = function() assert(false, "Hotkeys ran while editing color!") end
            window.ColorPickerTarget, window.InputFocus = picker.Widget, picker.Widget
            local function typeText(text)
                for i = 1, #text do nextChar = text:sub(i, i); window:_handleGlobalInput() end
            end
            window:_beginColorEdit(picker.Widget, "hex", "#FFFFFF80")
            typeText("#FF008080"); nextChar = "enter"; window:_handleGlobalInput()
            assert(math.abs(picker.Value.R - 1) < 0.001 and math.abs(picker.Value.G) < 0.001 and math.abs(picker.Value.B - 128 / 255) < 0.001)
            assert(math.abs(picker.Transparency - (1 - 128 / 255)) < 0.001 and calls == 1)
            window:_beginColorEdit(picker.Widget, "rgb", "255, 0, 128")
            typeText("12, 34, 56"); nextChar = "enter"; window:_handleGlobalInput()
            assert(math.abs(picker.Value.R - 12 / 255) < 0.001 and math.abs(picker.Value.G - 34 / 255) < 0.001 and math.abs(picker.Value.B - 56 / 255) < 0.001 and calls == 2)
            window:_beginColorEdit(picker.Widget, "rgb", "12, 34, 56")
            typeText("999, 2, 3"); nextChar = "enter"; window:_handleGlobalInput()
            assert(picker.Widget._colorEdit.invalid and calls == 2)
            escape = true; window:_handleGlobalInput()
            assert(picker.Widget._colorEdit == nil and calls == 2)
        end)
        window._readTextInput, window._keyPressed, window._readBackspaceRepeat, window._processHotkeys = oldRead, oldKey, oldRepeat, oldHotkeys
        window.ColorPickerTarget, window.InputFocus = oldTarget, oldInput
        picker:Destroy()
        assert(ok, tostring(reason))
    end)

    test("dropdown constructor filters invalid defaults", function()
        local single = section:AddDropdown("invalidDefault", { Values = { "A", "B" }, Default = "missing" })
        assert(single.Value == nil)
        local multi = section:AddDropdown("filteredDefault", {
            Values = { "A", "B" }, Multi = true, Default = { "A", "missing" },
        })
        assert(multi.Value.A and not multi.Value.missing)
        single:Destroy()
        multi:Destroy()
    end)

    test("dropdown refresh, selection and reset", function()
        local calls = 0
        local single = section:AddDropdown("refreshSingle", {
            Values = { "A", "B" }, Default = 1,
            Callback = function() calls = calls + 1 end,
        })
        single:Refresh({ "B" })
        assert(single.Value == nil and calls == 1)
        single:Select("missing")
        assert(single.Value == nil and calls == 1)
        single:Refresh({ "B", "C" }, "C")
        assert(single.Value == "C" and calls == 2)
        single:Reset()
        assert(single.Value == nil and calls == 3)
        local multi = section:AddDropdown("refreshMulti", {
            Values = { "A", "B" }, Multi = true, Default = { "A" },
        })
        multi:Refresh({ "B" })
        assert(next(multi.Value) == nil)
        multi:Select("missing")
        assert(next(multi.Value) == nil)
        multi:Refresh({ "B", "C" }, { B = true, missing = true })
        assert(multi.Value.B == true and multi.Value.missing == nil)
        multi:Reset()
        assert(next(multi.Value) == nil)
        single:Destroy()
        multi:Destroy()
    end)

    test("slider precision and bounds", function()
        local free = section:AddSlider("free", { Min = 0, Max = 5, Default = 1.25, Round = false })
        assert(free.Value == 1.25)
        free:SetValue(1.75)
        assert(free.Value == 1.75)
        local precise = section:AddSlider("precise", { Min = 0, Max = 5, Default = 1.25, Precision = 2 })
        assert(precise.Value == 1.25)
        precise:SetValue(1.234)
        assert(precise.Value == 1.23)
        local bounded = section:AddSlider("bounded", { Min = 1.2, Max = 5.6, Default = 2, Rounding = 0 })
        bounded:SetValue(0)
        assert(bounded.Value == 1.2)
        bounded:SetValue(100)
        assert(bounded.Value == 5.6)
        bounded:SetMin(2.5)
        bounded:Reset()
        assert(bounded.Value >= 2.5 and bounded.Value <= 5.6)
        free:Destroy()
        precise:Destroy()
        bounded:Destroy()
    end)

    test("slider exposes current bounds and affixes", function()
        local calls = 0
        local slider = section:AddSlider("boundsAudit", { Min = 0, Max = 10, Default = 5, Prefix = "$", Suffix = "m", Callback = function() calls = calls + 1 end })
        local ok, reason = pcall(function()
            assert(slider.Min == 0 and slider.Max == 10 and slider.Prefix == "$" and slider.Suffix == "m")
            slider:SetMin(2); slider:SetMax(8); slider:SetPrefix("+"); slider:SetSuffix("s")
            assert(slider.Min == 2 and slider.Max == 8 and slider.Prefix == "+" and slider.Suffix == "s")
            assert(slider.Widget.Min == 2 and slider.Widget.Max == 8)
            slider.Min, slider.Max, slider.Prefix, slider.Suffix = 3, 7, "-", "kg"
            assert(slider.Min == 3 and slider.Max == 7 and slider.Prefix == "-" and slider.Suffix == "kg")
            assert(not pcall(function() slider.Max = 3 end) and slider.Max == 7)
            slider:SetValue(7); slider.Max = 6
            assert(slider.Value == 6 and slider.Max == 6 and calls == 2)
        end)
        slider:Destroy()
        assert(ok, tostring(reason))
    end)

    test("pair lifecycle and popup cleanup", function()
        local left = section:AddButton({ Text = "Left" })
        local right = left:AddButton({ Text = "Right" })
        local pair = left.Widget._parentPair
        assert(pair == right.Widget._parentPair)
        assert(window:_widgetHeight(pair) == 21)
        left:SetVisible(false)
        right:SetVisible(false)
        assert(window:_widgetHeight(pair) == 0)
        left:Destroy()
        right:Destroy()
        assert(pair.destroyed)

        local first, second = section:AddColorPickerPair("first", {}, "second", {})
        window.ColorPickerTarget, window.ColorPickerDrag = first.Widget, "sv"
        first:SetDisabled(true)
        assert(window.ColorPickerTarget == nil and window.ColorPickerDrag == nil)
        first:SetDisabled(false)
        window.ColorPickerTarget, window.ColorPickerDrag = first.Widget, "sv"
        first:Lock("Beta")
        assert(window.ColorPickerTarget == nil and window.ColorPickerDrag == nil)
        first:Destroy()
        second:Destroy()
    end)

    test("tabbox search, spacing, and repeated removal", function()
        local box = section:AddTabbox({ "Colors" })
        local inner = box:GetTab(1)
        inner:AddLabel("One")
        inner:AddLabel("Two")
        local height = window:_widgetHeight(box.Widget)
        local first, second = inner:AddColorPickerPair("first", { Text = "AlphaColor" }, "second", { Text = "BetaColor" })
        assert(window:_widgetHeight(box.Widget) == height + 26)
        second:SetVisible(false)
        window.SearchText = "alphacolor"
        assert(window:_matchesSearch(box.Widget, section))
        window.SearchText = "betacolor"
        assert(not window:_matchesSearch(box.Widget, section))
        window.SearchText = ""
        first:SetVisible(false)
        assert(window:_widgetHeight(box.Widget) == height)
        first:Destroy()
        second:Destroy()
        for i = 1, 5 do
            local a, b = inner:AddColorPickerPair("left" .. i, {}, "right" .. i, {})
            a:Destroy()
            b:Destroy()
            local c = inner:AddButton({ Text = "Left" })
            local d = c:AddButton({ Text = "Right" })
            c:Destroy()
            d:Destroy()
            assert(#inner.widgets == 2)
        end
    end)

    test("tabbox search opens and filters matching subtab", function()
        local box = section:AddTabbox({ "First", "Second" })
        box:GetTab(1):AddLabel("Alpha")
        box:GetTab(2):AddLabel("Beta")
        box:GetTab(2):AddLabel("Gamma")
        window.SearchText = "beta"
        assert(window:_widgetHeight(box.Widget) == 67 and box.Widget.active == 2)
        local drawn = {}
        local oldSquare, oldLine, oldTextCenter = window._square, window._line, window._textCenter
        local oldClick, oldRender, oldClose = window._click, window._renderWidget, window._closeClippedWidget
        window._square, window._line, window._textCenter = function() end, function() end, function() end
        window._click = function() return false end
        window._renderWidget = function(_, widget) drawn[#drawn + 1] = widget end
        window._closeClippedWidget = function() end
        window:_renderSectionTabs(box.Widget, 0, 0, 200, 1)
        assert(#drawn == 1 and drawn[1].text == "Beta")
        window.SearchText = "second"
        assert(window:_widgetHeight(box.Widget) == 93)
        drawn = {}
        window:_renderSectionTabs(box.Widget, 0, 0, 200, 1)
        assert(#drawn == 2 and drawn[1].text == "Beta" and drawn[2].text == "Gamma")
        window.SearchText = "regression"
        box.Widget.active = 1
        assert(window:_widgetHeight(box.Widget) == 67 and box.Widget.active == 1)
        box:GetTab(1):AddLabel("Automatic Aim")
        box:GetTab(2):AddLabel("Aim")
        window.SearchText = "aim"
        box.Widget.active = 1
        assert(window:_widgetHeight(box.Widget) == 67 and box.Widget.active == 2)
        local emptyBox = section:AddTabbox({ "NeedleEmpty", "Other" })
        local onlyChild = emptyBox:GetTab(2):AddLabel("NeedleEmpty")
        window.SearchText = "needleempty"
        assert(window:_widgetHeight(emptyBox.Widget) == 67 and emptyBox.Widget.active == 2)
        onlyChild:SetVisible(false)
        window.SearchText = "regression"
        assert(not window:_matchesSearch(emptyBox.Widget, section))
        window._square, window._line, window._textCenter = oldSquare, oldLine, oldTextCenter
        window._click, window._renderWidget, window._closeClippedWidget = oldClick, oldRender, oldClose
        window.SearchText = ""
    end)

    test("disabled dependency hides its controls", function()
        local toggle = section:AddToggle("dependency", { Default = true })
        local box = section:AddDependencyBox()
        box:SetupDependencies({ { toggle, true } })
        local label = box:AddLabel("Dependent")
        assert(toggle.Disabled == false and window:_widgetHeight(label.Widget) == 18)
        toggle:SetDisabled(true)
        assert(toggle.Disabled == true and window:_widgetHeight(label.Widget) == 0)
        toggle:SetDisabled(false)
        assert(toggle.Disabled == false and window:_widgetHeight(label.Widget) == 18)
        label:Destroy()
        toggle:Destroy()
    end)

    test("nested dependency boxes inherit conditions and destroy only their own controls", function()
        local group = tab:AddLeftGroupbox("NestedDependencyAudit")
        local outerToggle = group:AddToggle("nestedOuter", { Default = true })
        local innerToggle = group:AddToggle("nestedInner", { Default = true })
        local sibling = group:AddLabel("Unrelated")
        local outer = group:AddDependencyBox():SetupDependencies({ { outerToggle, true } })
        local outerLabel = outer:AddLabel("Outer")
        local inner = outer:AddDependencyBox():SetupDependencies({ { innerToggle, true } })
        local innerLabel = inner:AddLabel("Inner")
        local dropdown = inner:AddDropdown("nestedOwnedDropdown", { Values = { "One" } })
        local ok, reason = pcall(function()
            assert(window:_widgetHeight(outerLabel.Widget) > 0 and window:_widgetHeight(innerLabel.Widget) > 0)
            assert(not pcall(function() outer:SetupDependencies({ { outerToggle } }) end))
            window.SearchText, window._lastSearchText = "Nested", "Nested"
            outer:SetupDependencies({ { outerToggle, true } })
            assert(window._lastSearchText == nil)
            window.SearchText = ""
            outerToggle:SetValue(false)
            assert(window:_widgetHeight(outerLabel.Widget) == 0 and window:_widgetHeight(innerLabel.Widget) == 0)
            outerToggle:SetValue(true)
            innerToggle:SetValue(false)
            assert(window:_widgetHeight(outerLabel.Widget) > 0 and window:_widgetHeight(innerLabel.Widget) == 0)
            window.DropdownTarget = dropdown.Widget
            inner:Destroy()
            assert(innerLabel.Widget.destroyed and dropdown.Widget.destroyed and window.DropdownTarget == nil and library.Options.nestedOwnedDropdown == nil)
            assert(not outerLabel.Widget.destroyed and not sibling.Widget.destroyed and not group.destroyed)
            outer:Destroy()
            assert(outerLabel.Widget.destroyed and not sibling.Widget.destroyed and not group.destroyed)
            assert(not pcall(function() inner:AddLabel("After destruction") end))
            local parent = group:AddDependencyGroupbox():SetupDependencies({ { outerToggle, true } })
            local child = parent:AddDependencyGroupbox():SetupDependencies({ { innerToggle, true } })
            local descendant = child:AddLabel("Descendant")
            parent:Destroy()
            assert(descendant.Widget.destroyed and not group.destroyed and not pcall(function() child:AddLabel("After parent") end))
        end)
        group:Destroy()
        assert(ok, tostring(reason))
    end)

    test("dependency boxes inside tabboxes keep controls in their tab", function()
        local group = tab:AddLeftGroupbox("DependencyInTabboxAudit")
        local switch = group:AddToggle("dependencyTabboxSwitch", { Default = false })
        local box = group:AddTabbox({ "Inside" })
        local subtab = box:GetTab(1)
        local sibling = subtab:AddLabel("Sibling")
        local dependent = subtab:AddDependencyBox():SetupDependencies({ { switch, true } })
        local label = dependent:AddLabel("Inside dependency")
        local dropdown = dependent:AddDropdown("dependencyTabboxDropdown", { Values = { "One" } })
        local left = dependent:AddButton({ Text = "First" })
        local right = left:AddButton({ Text = "Second" })
        local ok, reason = pcall(function()
            assert(#group.widgets == 2 and #subtab.widgets == 4 and subtab.widgets[2] == label.Widget and subtab.widgets[4] == left.Widget._parentPair)
            assert(window:_widgetHeight(label.Widget) == 0)
            switch:SetValue(true)
            assert(window:_widgetHeight(label.Widget) > 0)
            window.DropdownTarget = dropdown.Widget
            switch:SetValue(false)
            library:UpdateDependencyBoxes(true)
            assert(window.DropdownTarget == nil)
            dependent:Destroy()
            assert(label.Widget.destroyed and dropdown.Widget.destroyed and library.Options.dependencyTabboxDropdown == nil and not sibling.Widget.destroyed and #subtab.widgets == 1)
            assert(left.Widget.destroyed and right.Widget.destroyed)
            local survivor = subtab:AddDependencyBox():SetupDependencies({ { switch, true } })
            survivor:AddLabel("Owned by tabbox")
            box:Destroy()
            assert(not group.destroyed and not pcall(function() survivor:AddLabel("After tabbox") end))
            assert(not pcall(function() subtab:AddLabel("After tabbox") end))
            local outer = group:AddDependencyBox():SetupDependencies({ { switch, true } })
            local innerTabbox = outer:AddTabbox({ "Inner" })
            local always = { Value = true }
            local nested = innerTabbox:GetTab(1):AddDependencyGroupbox():SetupDependencies({ { always, true } })
            local nestedLabel = nested:AddLabel("Nested dependency")
            assert(nested.Visible == false and window:_widgetHeight(nestedLabel.Widget) == 0)
            switch:SetValue(true)
            assert(nested.Visible == true and window:_widgetHeight(nestedLabel.Widget) > 0)
            outer:Destroy()
            assert(nestedLabel.Widget.destroyed and nested.Visible == false and not group.destroyed)
        end)
        group:Destroy()
        assert(ok, tostring(reason))
    end)

    test("tabbox subtabs select and destroy independently", function()
        local group = tab:AddLeftGroupbox("TabboxSubtabLifecycle")
        local sibling = group:AddLabel("Sibling")
        local box = group:AddTabbox({ "First", "Second", "Third" })
        local first, second, third = box:GetTab(1), box:GetTab(2), box:GetTab(3)
        local firstLabel = first:AddLabel("First child")
        local firstDropdown = first:AddDropdown("tabboxFirstPopup", { Values = { "One" } })
        local dependent = second:AddDependencyBox():SetupDependencies({ { { Value = true }, true } })
        local dropdown = dependent:AddDropdown("tabboxSubtabOwned", { Values = { "One" } })
        local thirdLabel = third:AddLabel("Third child")
        local ok, reason = pcall(function()
            window.DropdownTarget = firstDropdown.Widget
            second:Show()
            assert(box.ActiveTab == second and box.Widget.active == 2 and window.DropdownTarget == nil)
            second:Hide()
            assert(box.ActiveTab == nil)
            first:Show()
            window.DropdownTarget = firstDropdown.Widget
            box:SetActive(2)
            assert(box.ActiveTab == second and window.DropdownTarget == nil)
            first:Show()
            window.DropdownTarget = firstDropdown.Widget
            window.SearchText = "Third child"
            window:_widgetHeight(box.Widget)
            assert(box.ActiveTab == third and window.DropdownTarget == nil)
            window.SearchText = ""
            second:Show()
            first:Destroy()
            assert(first.Destroyed and firstLabel.Widget.destroyed and not group.destroyed and not sibling.Widget.destroyed)
            assert(box.ActiveTab == second and box.Widget.active == 1 and #box.Tabs == 2)
            window.DropdownTarget = dropdown.Widget
            second:Destroy()
            assert(second.Destroyed and dropdown.Widget.destroyed and window.DropdownTarget == nil and library.Options.tabboxSubtabOwned == nil)
            assert(box.ActiveTab == third and #box.Tabs == 1 and not thirdLabel.Widget.destroyed)
            assert(not pcall(function() second:AddLabel("Destroyed") end))
            assert(not pcall(function() dependent:AddLabel("Destroyed") end))
            third:Destroy()
            assert(#box.Tabs == 0 and box.ActiveTab == nil)
            local replacement = box:AddTab("Replacement")
            assert(box.ActiveTab == replacement)
            box:Destroy()
            assert(replacement.Destroyed and not group.destroyed and not sibling.Widget.destroyed)
        end)
        group:Destroy()
        assert(ok, tostring(reason))
    end)

    test("tabbox subtab icons fit alongside labels", function()
        local group = tab:AddLeftGroupbox("TabboxIconAudit")
        local box = group:AddTabbox()
        local named = box:AddTab("Settings", "settings")
        local iconOnly = box:AddTab(nil, "palette")
        local oldIcon, oldText, oldImage, oldImages = window._drawIcon, window._textCenter, window._image, window.ImagesEnabled
        local icons, labels, images = {}, {}, {}
        window.ImagesEnabled = true
        window._drawIcon = function(_, name, x, y, size) icons[#icons + 1] = { name = name, x = x, y = y, size = size }; return true end
        window._textCenter = function(_, text, x, y, w) labels[#labels + 1] = { text = text, x = x, w = w } end
        window._image = function(_, data) images[#images + 1] = data end
        local ok, reason = pcall(function()
            local largeAsset = box:AddTab("LargeAsset", "rbxassetid://9007199254740993")
            assert(largeAsset._iconURL == "https://thumbnails.roblox.com/v1/assets?assetIds=9007199254740993&size=150x150&format=Png&isCircular=false")
            largeAsset:Destroy()
            for _, dpi in ipairs({ 75, 100, 150, 200 }) do
                window.DPIScale = dpi
                icons, labels = {}, {}
                window:_renderSectionTabs(box.Widget, 0, 0, 240 * dpi / 100, 10)
                assert(#icons == 2 and icons[1].name == "settings" and icons[2].name == "palette")
                assert(icons[1].x - icons[1].size / 2 >= 0 and icons[1].x + icons[1].size / 2 <= 120 * dpi / 100)
                assert(labels[1].text == "Settings" and #labels == 1 and named.Icon == "settings" and iconOnly.Icon == "palette")
            end
            local png = string.char(137, 80, 78, 71, 13, 10, 26, 10) .. "test"
            local url = "https://example.invalid/tab-icon.png"
            local thumbnail = "https://thumbnails.roblox.com/v1/assets?assetIds=123&size=150x150&format=Png&isCircular=false"
            library.ImageCache[url], library.ImageCache[thumbnail] = png, png
            local remote = box:AddTab("Remote", url)
            local asset = box:AddTab("Asset", "rbxassetid://123")
            local raw = box:AddTab("Raw", png)
            window:_renderSectionTabs(box.Widget, 0, 0, 800, 10)
            task.wait(0.1)
            assert(remote._iconData == png and asset._iconData == png and raw._iconData == png)
            images = {}
            window:_renderSectionTabs(box.Widget, 0, 0, 800, 10)
            assert(#images == 3)
            library.ImageCache[url], library.ImageCache[thumbnail] = nil, nil
            local disabled = box:AddTab("Disabled", "https://example.invalid/disabled.png")
            window.ImagesEnabled = false
            window:_renderSectionTabs(box.Widget, 0, 0, 800, 10)
            assert(not disabled._iconRequested)
        end)
        window.DPIScale = 100
        window._drawIcon, window._textCenter, window._image, window.ImagesEnabled = oldIcon, oldText, oldImage, oldImages
        group:Destroy()
        assert(ok, tostring(reason))
    end)

    test("tabbox maximum height clips and scrolls independently", function()
        local box = tab:AddLeftTabbox({ Name = "Bounded", MaxHeight = 120 })
        local first, second = box:AddTab("First"), box:AddTab("Second", nil, 80)
        local labels = {}
        for i = 1, 8 do labels[i] = first:AddLabel("First " .. i); second:AddLabel("Second " .. i) end
        local widget = box.Widget
        widget._calcWidth = 200
        local oldRender, oldSquare, oldClick, oldFocusClick = window._renderWidget, window._square, window._click, window._focusClick
        local oldTop, oldBottom, oldMaskTop, oldMaskBottom = window._clipTop, window._clipBottom, window._maskTop, window._maskBottom
        local ok, reason = pcall(function()
            local count = #tab.Sections
            assert(not pcall(function() tab:AddLeftTabbox({ MaxHeight = 0 }) end) and #tab.Sections == count)
            assert(window:_widgetHeight(widget) == 120 and box.MaxHeight == 120)
            for _, dpi in ipairs({ 75, 100, 125, 200 }) do
                window.DPIScale = dpi
                assert(window:_widgetHeight(widget) == math.floor(120 * dpi / 100))
            end
            window.DPIScale = 100
            box:SetActive("Second")
            assert(window:_widgetHeight(widget) == 80)
            second:SetMaxHeight(nil)
            assert(window:_widgetHeight(widget) == 120)
            assert(not pcall(function() box:SetMaxHeight(0) end))
            assert(not pcall(function() second:SetMaxHeight("80") end))
            box:SetActive("First")
            local rows = {}
            window._clipTop, window._clipBottom, window._maskTop, window._maskBottom = 0, 500, 0, 500
            window._square, window._click, window._focusClick = function() end, function() return false end, function() return false end
            window._renderWidget = function(self, child, x, y, width, z, clipTop, clipBottom)
                assert(self:_clipAllowsBox(50, 10) and not self:_clipAllowsBox(110, 20))
                rows[#rows + 1] = { y = y, width = width, top = clipTop, bottom = clipBottom, maskTop = self._maskTop, maskBottom = self._maskBottom }
            end
            first._scroll = 40
            window:_renderSectionTabs(widget, 0, 0, 200, 1)
            assert(#rows == 8 and rows[1].y == 2 and rows[1].width < 186)
            assert(rows[1].top == 34 and rows[1].bottom == 120 and rows[1].maskTop == 34 and rows[1].maskBottom == 120)
            assert(window._maskTop == 0 and window._maskBottom == 500)
            for i = 2, 8 do labels[i]:SetVisible(false) end
            window:_renderSectionTabs(widget, 0, 0, 200, 1)
            assert(first._scroll == 0 and window:_widgetHeight(widget) == 67)
            for i = 2, 8 do labels[i]:SetVisible(true) end
            box:SetMaxHeight(nil)
            assert(window:_widgetHeight(widget) > 120)
            window._renderWidget = function() end
            window:_renderSectionTabs(widget, 0, 0, 200, 1)
            assert(first._scroll == 0)
            window.ScrollTarget, window.InputFocus = first, first
            window:_closeClippedWidget(widget)
            assert(window.ScrollTarget == nil and window.InputFocus == nil)
            window.ScrollTarget, window.InputFocus = first, first
            box:SetActive("Second")
            assert(window.ScrollTarget == nil and window.InputFocus == nil)
        end)
        window._renderWidget, window._square, window._click, window._focusClick = oldRender, oldSquare, oldClick, oldFocusClick
        window._clipTop, window._clipBottom, window._maskTop, window._maskBottom = oldTop, oldBottom, oldMaskTop, oldMaskBottom
        window.DPIScale = 100
        box:Destroy()
        assert(ok, tostring(reason))
    end)

    test("groupbox maximum height constrains layout and nested clipping", function()
        local testTab = window:AddTab("BoundedGroupbox")
        local before = #testTab.Sections
        assert(not pcall(function() testTab:AddLeftGroupbox("Bad", { MaxHeight = 0 }) end) and #testTab.Sections == before)
        assert(not pcall(function() testTab:AddLeftGroupbox("Bad", { MaxHeight = false }) end) and #testTab.Sections == before)
        local group = testTab:AddLeftGroupbox("Bounded", { MaxHeight = 120 })
        local labels = {}
        for i = 1, 8 do labels[i] = group:AddLabel("Row " .. i) end
        local oldRender, oldSquare, oldLine, oldText, oldIcon, oldFocus = window._renderWidget, window._square, window._line, window._text, window._drawIcon, window._focusClick
        local oldTop, oldBottom, oldMaskTop, oldMaskBottom = window._clipTop, window._clipBottom, window._maskTop, window._maskBottom
        local ok, reason = pcall(function()
            group._fullWidgetWidth = 200
            for _, dpi in ipairs({ 75, 100, 125, 200 }) do
                window.DPIScale = dpi
                assert(window:_sectionHeight(group) == math.floor(120 * dpi / 100))
            end
            window.DPIScale = 100
            assert(group.MaxHeight == 120 and not pcall(function() group:SetMaxHeight(0) end))
            local rows = {}
            window._square, window._line, window._text, window._drawIcon, window._focusClick = function() end, function() end, function() end, function() end, function() return false end
            window._maskTop, window._maskBottom = 0, 500
            window._renderWidget = function(self, child, x, y, width, z, clipTop, clipBottom)
                rows[#rows + 1] = { y = y, width = width, top = clipTop, bottom = clipBottom, maskTop = self._maskTop, maskBottom = self._maskBottom }
            end
            group._scroll = 45
            window:_renderSections(testTab, 0, 0, 500, 500, 1, 0, 500)
            assert(group._scroll == 45 and group._boundedOverflow and #rows > 0)
            assert(rows[1].maskTop == rows[1].top and rows[1].maskBottom == rows[1].bottom and rows[1].width == group._fullWidgetWidth - 14)
            assert(window._maskTop == 0 and window._maskBottom == 500)
            for i = 2, 8 do labels[i]:SetVisible(false) end
            window:_renderSections(testTab, 0, 0, 500, 500, 1, 0, 500)
            assert(group._scroll == 0 and not group._boundedOverflow)
            window.ScrollTarget, window.InputFocus = group, group
            group:SetCollapsed(true)
            assert(window.ScrollTarget == nil and window.InputFocus == nil)
            group:SetCollapsed(false)
            group:SetMaxHeight(nil)
            assert(group.MaxHeight == nil and group.maxHeight == nil)
        end)
        window._renderWidget, window._square, window._line, window._text, window._drawIcon, window._focusClick = oldRender, oldSquare, oldLine, oldText, oldIcon, oldFocus
        window._clipTop, window._clipBottom, window._maskTop, window._maskBottom = oldTop, oldBottom, oldMaskTop, oldMaskBottom
        window.DPIScale = 100
        testTab:Destroy()
        assert(ok, tostring(reason))
    end)

    test("bounded groupbox and tabbox keep independent scrollbars", function()
        local testTab = window:AddTab("NestedBounded")
        local group = testTab:AddLeftGroupbox("Outer", { MaxHeight = 120 })
        local box = group:AddTabbox({ MaxHeight = 90 })
        local sub = box:AddTab("Inner")
        for i = 1, 8 do sub:AddLabel("Row " .. i) end
        local oldSquare, oldLine, oldText, oldTextCenter, oldIcon, oldClick, oldFocus, oldScrollbar = window._square, window._line, window._text, window._textCenter, window._drawIcon, window._click, window._focusClick, window._renderBoundedScrollbar
        local oldTop, oldBottom, oldMaskTop, oldMaskBottom = window._clipTop, window._clipBottom, window._maskTop, window._maskBottom
        local ok, reason = pcall(function()
            local tracks, masks = {}, {}
            window._square, window._line, window._drawIcon = function() end, function() end, function() end
            window._click, window._focusClick = function() return false end, function() return false end
            window._textCenter = function() end
            window._text = function(self) masks[#masks + 1] = { self._maskTop, self._maskBottom } end
            window._renderBoundedScrollbar = function(self, owner, x, y, width, height, contentHeight, scroll, z)
                tracks[owner] = { x = x, y = y, height = height, contentHeight = contentHeight }
                return oldScrollbar(self, owner, x, y, width, height, contentHeight, scroll, z)
            end
            window._maskTop, window._maskBottom = 0, 500
            window:_renderSections(testTab, 0, 0, 500, 500, 1, 0, 500)
            assert(tracks[group] and tracks[sub] and tracks[group].contentHeight > tracks[group].height and tracks[sub].contentHeight > tracks[sub].height)
            assert(tracks[sub].x < tracks[group].x and #masks > 1)
            local last = masks[#masks]
            assert(last[1] >= tracks[group].y and last[2] <= tracks[group].y + tracks[group].height)
            assert(window._maskTop == 0 and window._maskBottom == 500)
        end)
        window._square, window._line, window._text, window._textCenter, window._drawIcon, window._click, window._focusClick, window._renderBoundedScrollbar = oldSquare, oldLine, oldText, oldTextCenter, oldIcon, oldClick, oldFocus, oldScrollbar
        window._clipTop, window._clipBottom, window._maskTop, window._maskBottom = oldTop, oldBottom, oldMaskTop, oldMaskBottom
        testTab:Destroy()
        assert(ok, tostring(reason))
    end)

    test("popped out groupbox keeps overflow reachable and clipped", function()
        local testTab = window:AddTab("BoundedPopOut")
        local group = testTab:AddLeftGroupbox("Floating")
        local labels = {}
        for i = 1, 8 do labels[i] = group:AddLabel("Row " .. i) end
        group:SetMaxPopOutHeight(120)
        group:SetPopOutWidth(240)
        group:SetPoppedOut(true, { X = 40, Y = 40 })
        local oldRender, oldSquare, oldLine, oldText, oldTextCenter, oldShadow, oldOver, oldFocus, oldScrollbar = window._renderWidget, window._square, window._line, window._text, window._textCenter, window._drawDropShadow, window._over, window._focusClick, window._renderBoundedScrollbar
        local oldTop, oldBottom, oldMaskTop, oldMaskBottom = window._clipTop, window._clipBottom, window._maskTop, window._maskBottom
        local ok, reason = pcall(function()
            local rows, track = {}, nil
            window._square, window._line, window._text, window._textCenter, window._drawDropShadow = function() end, function() end, function() end, function() end, function() end
            window._over, window._focusClick = function() return false end, function() return false end
            window._renderWidget = function(self, child, x, y, width, z, clipTop, clipBottom)
                rows[#rows + 1] = { width = width, top = clipTop, bottom = clipBottom, maskTop = self._maskTop, maskBottom = self._maskBottom }
            end
            window._renderBoundedScrollbar = function(self, owner, x, y, width, height, contentHeight, scroll, z)
                if owner == group then track = { height = height, contentHeight = contentHeight } end
                return oldScrollbar(self, owner, x, y, width, height, contentHeight, scroll, z)
            end
            window._maskTop, window._maskBottom = 0, 500
            group.PopOutScroll = 40
            window:_renderPoppedOutSections()
            assert(track and track.contentHeight > track.height and group.PopOutScroll == 40 and #rows > 0)
            assert(rows[1].width == 212 and rows[1].top == rows[1].maskTop and rows[1].bottom == rows[1].maskBottom)
            assert(window._maskTop == 0 and window._maskBottom == 500)
            for i = 2, 8 do labels[i]:SetVisible(false) end
            window:_renderPoppedOutSections()
            assert(group.PopOutScroll == 0 and track.contentHeight == track.height)
            window.ScrollTarget, window.InputFocus = group, group
            group:SetVisible(false)
            assert(window.ScrollTarget == nil and window.InputFocus == nil)
        end)
        window._renderWidget, window._square, window._line, window._text, window._textCenter, window._drawDropShadow, window._over, window._focusClick, window._renderBoundedScrollbar = oldRender, oldSquare, oldLine, oldText, oldTextCenter, oldShadow, oldOver, oldFocus, oldScrollbar
        window._clipTop, window._clipBottom, window._maskTop, window._maskBottom = oldTop, oldBottom, oldMaskTop, oldMaskBottom
        testTab:Destroy()
        assert(ok, tostring(reason))
    end)

    test("popped out tabbox preserves nested scroll clipping", function()
        local testTab = window:AddTab("FloatingTabbox")
        local box = testTab:AddLeftTabbox({ Name = "Floating", MaxHeight = 90 })
        local sub = box:AddTab("Inner")
        for i = 1, 8 do sub:AddLabel("Row " .. i) end
        box:SetMaxPopOutHeight(90)
        box:SetPopOutWidth(240)
        box:SetPoppedOut(true, { X = 40, Y = 40 })
        local group = box.Widget._section
        local oldSquare, oldLine, oldText, oldTextCenter, oldIcon, oldClick, oldOver, oldFocus, oldShadow, oldScrollbar = window._square, window._line, window._text, window._textCenter, window._drawIcon, window._click, window._over, window._focusClick, window._drawDropShadow, window._renderBoundedScrollbar
        local oldTop, oldBottom, oldMaskTop, oldMaskBottom = window._clipTop, window._clipBottom, window._maskTop, window._maskBottom
        local ok, reason = pcall(function()
            local tracks = {}
            window._square, window._line, window._text, window._textCenter, window._drawIcon, window._drawDropShadow = function() end, function() end, function() end, function() end, function() end, function() end
            window._click, window._over, window._focusClick = function() return false end, function() return false end, function() return false end
            window._renderBoundedScrollbar = function(self, owner, x, y, width, height, contentHeight, scroll, z)
                tracks[owner] = { x = x, height = height, contentHeight = contentHeight, maskTop = self._maskTop, maskBottom = self._maskBottom }
                return oldScrollbar(self, owner, x, y, width, height, contentHeight, scroll, z)
            end
            window._maskTop, window._maskBottom = 0, 500
            window:_renderPoppedOutSections()
            assert(tracks[group] and tracks[sub] and tracks[group].contentHeight > tracks[group].height and tracks[sub].contentHeight > tracks[sub].height)
            assert(tracks[sub].x < tracks[group].x and tracks[sub].maskTop >= tracks[group].maskTop and tracks[sub].maskBottom <= tracks[group].maskBottom)
            assert(window._maskTop == 0 and window._maskBottom == 500)
        end)
        window._square, window._line, window._text, window._textCenter, window._drawIcon, window._click, window._over, window._focusClick, window._drawDropShadow, window._renderBoundedScrollbar = oldSquare, oldLine, oldText, oldTextCenter, oldIcon, oldClick, oldOver, oldFocus, oldShadow, oldScrollbar
        window._clipTop, window._clipBottom, window._maskTop, window._maskBottom = oldTop, oldBottom, oldMaskTop, oldMaskBottom
        testTab:Destroy()
        assert(ok, tostring(reason))
    end)

    test("overlapping popout close targets the front section", function()
        local testTab = window:AddTab("OverlapPopOut")
        local back, front = testTab:AddLeftGroupbox("Back"), testTab:AddLeftGroupbox("Front")
        back:AddLabel("Back row"); front:AddLabel("Front row")
        back:SetPoppedOut(true, { X = 40, Y = 40 }); front:SetPoppedOut(true, { X = 40, Y = 40 })
        local oldRender, oldSquare, oldLine, oldText, oldTextCenter, oldShadow, oldOver, oldFocus = window._renderWidget, window._square, window._line, window._text, window._textCenter, window._drawDropShadow, window._over, window._focusClick
        local oldClick, oldHeld = window.Mouse1Clicked, window.Mouse1Held
        local ok, reason = pcall(function()
            window._renderWidget, window._square, window._line, window._text, window._textCenter, window._drawDropShadow = function() end, function() end, function() end, function() end, function() end, function() end
            window._over, window._focusClick = function() return true end, function() return false end
            window.Mouse1Clicked, window.Mouse1Held = true, true
            window:_renderPoppedOutSections()
            assert(back.PoppedOut and not front.PoppedOut)
        end)
        window._renderWidget, window._square, window._line, window._text, window._textCenter, window._drawDropShadow, window._over, window._focusClick = oldRender, oldSquare, oldLine, oldText, oldTextCenter, oldShadow, oldOver, oldFocus
        window.Mouse1Clicked, window.Mouse1Held = oldClick, oldHeld
        testTab:Destroy()
        assert(ok, tostring(reason))
    end)

    test("popout hover blocks covered input while dialogs retain priority", function()
        local testTab = window:AddTab("PopOutPriority")
        local back, front = testTab:AddLeftGroupbox("BackPriority"), testTab:AddLeftGroupbox("FrontPriority")
        back:AddLabel("Back row"); front:AddLabel("Front row")
        back:SetPoppedOut(true, { X = 40, Y = 40 }); front:SetPoppedOut(true, { X = 40, Y = 40 })
        local oldRender, oldSquare, oldLine, oldText, oldTextCenter, oldShadow, oldOver, oldFocus = window._renderWidget, window._square, window._line, window._text, window._textCenter, window._drawDropShadow, window._over, window._focusClick
        local oldClick, oldClick2, oldHeld, oldDialogs, oldMain, oldNotification = window.Mouse1Clicked, window.Mouse2Clicked, window.Mouse1Held, window.Dialogs, window._renderingMainWindow, window._mouseOverNotification
        local ok, reason = pcall(function()
            local allowed = {}
            window._square, window._line, window._text, window._textCenter, window._drawDropShadow = function() end, function() end, function() end, function() end, function() end
            window._over, window._focusClick = function() return true end, function() return false end
            window._renderWidget = function(self, child) allowed[child] = self:_canInteract(child) end
            window.Mouse1Clicked, window.Mouse1Held, window._mouseOverNotification = false, false, false
            window:_renderPoppedOutSections()
            assert(allowed[front.widgets[1]] and not allowed[back.widgets[1]] and window._mouseOverPopOut)
            window._renderingMainWindow = true
            assert(not window:_canInteract("WindowDrag"))
            window._renderingMainWindow = false
            window._over = function(_, x, y, w, h) return h > 34 end
            window.Mouse1Clicked, window.Mouse2Clicked = true, true
            window:_renderPoppedOutSections()
            assert(back.PoppedOut and front.PoppedOut and not window.Mouse1Clicked and not window.Mouse2Clicked)
            front.PopOutPos.X = 400
            window._over = function(_, x, y, w, h) return x < 100 and h > 34 end
            window.Mouse1Clicked = true
            window:_renderPoppedOutSections()
            assert(window.PoppedOutSections[#window.PoppedOutSections] == back)
            window._over = function() return true end
            local modal = { closed = false }
            window.Dialogs, window.Mouse1Clicked = { modal }, true
            window:_renderPoppedOutSections()
            assert(back.PoppedOut and front.PoppedOut and window.Mouse1Clicked and window:_canInteract(modal))
        end)
        window._renderWidget, window._square, window._line, window._text, window._textCenter, window._drawDropShadow, window._over, window._focusClick = oldRender, oldSquare, oldLine, oldText, oldTextCenter, oldShadow, oldOver, oldFocus
        window.Mouse1Clicked, window.Mouse2Clicked, window.Mouse1Held, window.Dialogs, window._renderingMainWindow, window._mouseOverNotification = oldClick, oldClick2, oldHeld, oldDialogs, oldMain, oldNotification
        window._mouseOverPopOut, window._popOutInputBlocked = false, false
        testTab:Destroy()
        assert(ok, tostring(reason))
    end)

    test("partially clipped scrollbar accepts input within its visible region", function()
        local mouse = game:GetService("Players").LocalPlayer:GetMouse()
        local oldSquare, oldOver = window._square, window._over
        local oldTop, oldBottom, oldMaskTop, oldMaskBottom = window._clipTop, window._clipBottom, window._maskTop, window._maskBottom
        local oldClick, oldHeld, oldTarget, oldInput = window.Mouse1Clicked, window.Mouse1Held, window.ScrollTarget, window.InputFocus
        local ok, reason = pcall(function()
            local owner, rects = {}, {}
            window._square = function(_, x, y, width, height) rects[#rects + 1] = { y = y, height = height } end
            window._over = function() return true end
            window._clipTop, window._clipBottom = mouse.Y - 12, mouse.Y + 12
            window._maskTop, window._maskBottom = mouse.Y - 8, mouse.Y + 8
            window.Mouse1Clicked, window.Mouse1Held, window.ScrollTarget, window.InputFocus = true, true, nil, nil
            window:_renderBoundedScrollbar(owner, mouse.X - 5, mouse.Y - 30, 8, 60, 180, 0, 1)
            assert(rects[1].y == mouse.Y - 8 and rects[1].height == 16)
            assert(window.ScrollTarget == owner and window.InputFocus == owner)
        end)
        window._square, window._over = oldSquare, oldOver
        window._clipTop, window._clipBottom, window._maskTop, window._maskBottom = oldTop, oldBottom, oldMaskTop, oldMaskBottom
        window.Mouse1Clicked, window.Mouse1Held, window.ScrollTarget, window.InputFocus = oldClick, oldHeld, oldTarget, oldInput
        assert(ok, tostring(reason))
    end)

    test("tabbox exposes named and unnamed subtabs without stale references", function()
        local group = tab:AddLeftGroupbox("TabboxNamedSubtabs")
        local box = group:AddTabbox({ "Alpha", "Beta" })
        local alpha, beta = box:GetTab(1), box:GetTab(2)
        local ok, reason = pcall(function()
            assert(box.Tabs.Alpha == alpha and box:GetTab("Beta") == beta)
            box:SetActive("Beta")
            assert(box.ActiveTab == beta)
            local duplicate, index = box:AddTab("Alpha")
            assert(index == "Alpha" and box.Tabs.Alpha == duplicate)
            alpha:Destroy()
            assert(box.Tabs.Alpha == duplicate)
            duplicate:Destroy()
            assert(box.Tabs.Alpha == nil and box.Tabs.Beta == beta)
            local unnamed, unnamedKey = box:AddTab()
            assert(type(unnamedKey) == "string" and box.Tabs[unnamedKey] == unnamed)
            unnamed:Destroy()
            assert(box.Tabs[unnamedKey] == nil)
            local nextUnnamed, nextKey = box:AddTab(" ")
            assert(nextKey ~= unnamedKey and box.Tabs[nextKey] == nextUnnamed and #box.Tabs == 2)
            local count = 0
            for _ in ipairs(box.Tabs) do count = count + 1 end
            assert(count == 2)
            nextUnnamed:Destroy()
            box:Destroy()
            assert(box.Tabs.Beta == nil and beta.Destroyed)
        end)
        group:Destroy()
        assert(ok, tostring(reason))
    end)

    test("dependency refresh closes hidden direct and nested popups", function()
        local group = tab:AddLeftGroupbox("DependencyPopupAudit")
        local source = { Value = true }
        local box = group:AddDependencyBox():SetupDependencies({ { source, true } })
        local direct = box:AddDropdown("dependencyDirectPopup", { Values = { "One" } })
        local nestedBox = box:AddTabbox({ "Nested" })
        local nested = nestedBox:GetTab(1):AddDropdown("dependencyNestedPopup", { Values = { "One" } })
        local label = box:AddLabel("Color")
        label:AddColorPicker("dependencyColorPopup", {})
        local color = library.Options.dependencyColorPopup
        window.DropdownTarget = direct.Widget
        source.Value = false
        box:Update()
        assert(window.DropdownTarget == nil)
        source.Value = true
        window.DropdownTarget = nested.Widget
        source.Value = false
        library:UpdateDependencyBoxes(true)
        assert(window.DropdownTarget == nil)
        source.Value = true
        window.ColorPickerTarget = color.Widget
        source.Value = false
        library:UpdateDependencyBoxes(true)
        assert(window.ColorPickerTarget == nil)
        source.Value = true
        window.DropdownTarget = direct.Widget
        box:SetupDependencies({ { source, false } })
        assert(window.DropdownTarget == nil and box.Visible == false)
        group:Destroy()
    end)

    test("dependency refresh updates search after external value changes", function()
        local target = window:AddTab("DependencySearchTarget")
        local group = target:AddLeftGroupbox("DependencySearchControls")
        local source = { Value = false }
        local box = group:AddDependencyBox():SetupDependencies({ { source, true } })
        local label = box:AddLabel("DependenceUniqueNeedle")
        tab:Select()
        library:UpdateSearch("DependenceUniqueNeedle")
        assert(box.Visible == false and window.ActiveTab == tab and window:_widgetHeight(label.Widget) == 0, "hidden dependency selected a tab")
        source.Value = true
        library:UpdateDependencyBoxes(true)
        assert(box.Visible == true and window.ActiveTab == target and window:_widgetHeight(label.Widget) > 0, "refresh did not select the newly matching tab")
        source.Value = false
        box:Update()
        assert(box.Visible == false and window:_widgetHeight(label.Widget) == 0 and window._searchBestTab == nil, "box update did not clear the match")
        library:UpdateSearch("")
        target:Destroy()
        tab:Select()
    end)

    test("global search keeps input focus and selects matching tabs", function()
        local target = window:AddTab("TargetGlobal")
        local targetSection = target:AddLeftGroupbox("Network")
        local match = targetSection:AddLabel("FluxQuantumUnique")
        tab:Select()
        window.SearchFocused = true
        window.InputFocus = "Search"
        window.SearchText = "fluxquantumunique"
        window:_render()
        assert(window.ActiveTab == target and window.SearchFocused and window.InputFocus == "Search")
        tab:Select()
        window.SearchText = "targetglobal"
        window:_render()
        assert(window.ActiveTab == target and window:_matchesSearch(match.Widget, targetSection))
        tab:Select()
        window.SearchText = "dynamicuniqueneedle"
        window._lastSearchText = window.SearchText
        assert(not window:_matchesSearch(match.Widget, targetSection))
        match:SetText("DynamicUniqueNeedle")
        assert(window._lastSearchText == nil)
        assert(window:_matchesSearch(match.Widget, targetSection))
        window:_render()
        assert(window.ActiveTab == target)
        local group = window:AddTab({ Name = "SearchGroup", SubTabs = true })
        local child = group:AddSubTab("SearchChild")
        child:AddLeftGroupbox("Nested"):AddLabel("NestedUniqueNeedle")
        tab:Select()
        window.SearchText = "nesteduniqueneedle"
        window:_render()
        assert(window.ActiveTab == child and group.ActiveSubTab == child)
        local partial = window:AddTab("PartialResults")
        partial:AddLeftGroupbox("Controls"):AddLabel("Automatic Photon")
        local exact = window:AddTab("ExactResults")
        exact:AddLeftGroupbox("Options"):AddLabel("Photon")
        partial:Select()
        window.SearchText = "photon"
        window:_render()
        assert(window.ActiveTab == exact)
        local dropdown = targetSection:AddDropdown("SearchDropdown", {
            Values = { "Crimson", "Azure" }, Tooltip = "Choose carefully", DisabledTooltip = "Requires Beta",
        })
        tab:Select()
        window.SearchText = "crimson"
        window:_render()
        assert(window.ActiveTab == target and window:_matchesSearch(dropdown.Widget, targetSection))
        window.SearchText = "carefully"
        assert(window:_matchesSearch(dropdown.Widget, targetSection))
        window.SearchText = "requires beta"
        assert(window:_matchesSearch(dropdown.Widget, targetSection))
        window.SearchText = "dyun"
        assert(window:_matchesSearch(match.Widget, targetSection))
        local unicode = targetSection:AddLabel("AÇÃO ΔΕΛΤΑ ДАННЫЕ")
        for _, query in ipairs({ "ação", "δελτα", "данные" }) do
            window.SearchText = query
            assert(window:_matchesSearch(unicode.Widget, targetSection), query)
        end
        window.SearchText = "newsearchoption"
        window._lastSearchText = window.SearchText
        dropdown:SetValues({ "NewSearchOption" })
        assert(window._lastSearchText == nil and window:_matchesSearch(dropdown.Widget, targetSection))
        local keyTab = window:AddKeyTab("SearchKey")
        keyTab:Select()
        window.SearchText = "dynamicuniqueneedle"
        window:_render()
        assert(window.ActiveTab == keyTab)
        window.SearchText = ""
        tab:Select()
    end)

    test("public UpdateSearch selects matching tabs and clears state", function()
        local target = window:AddTab("PublicSearchTarget")
        local targetSection = target:AddLeftGroupbox("SearchControls")
        local match = targetSection:AddLabel("PublicSearchNeedle")
        tab:Select()
        library:UpdateSearch("PublicSearchNeedle")
        assert(library.SearchText == "PublicSearchNeedle" and library.Searching == true)
        assert(window.SearchText == "PublicSearchNeedle" and window.ActiveTab == target and window:_matchesSearch(match.Widget, targetSection))
        library:UpdateSearch("   ")
        assert(library.Searching == false and window:_matchesSearch(match.Widget, targetSection))
        window.SearchText = "PublicSearchNeedle"
        window:_render()
        assert(library.SearchText == window.SearchText and library.Searching == true)
        local keyTab = window:AddKeyTab("PublicSearchKeys")
        keyTab:Select()
        library:UpdateSearch("PublicSearchNeedle")
        assert(window.ActiveTab == keyTab and library.Searching == false)
        library.GlobalSearch = true
        library:UpdateSearch("PublicSearchNeedle")
        assert(window.ActiveTab == target and library.Searching == true)
        keyTab:Select()
        window._lastSearchText = nil
        window:_render()
        assert(window.ActiveTab == target and library.Searching == true)
        library.GlobalSearch = false
        assert(not pcall(function() library:UpdateSearch(3) end))
        library:UpdateSearch("")
        keyTab:Destroy()
        target:Destroy()
        tab:Select()
    end)

    test("search filters popped-out sections according to global scope", function()
        local first = window:AddTab("FloatFirst")
        local second = window:AddTab("FloatSecond")
        local groupA = first:AddLeftGroupbox("FloatOne")
        local groupB = second:AddLeftGroupbox("FloatTwo")
        local dockedGroup = first:AddRightGroupbox("DockedControls")
        local docked = dockedGroup:AddLabel("QuartzUnrelated")
        dockedGroup:AddLabel("CobaltUniqueMatch")
        local dockedDropdown = dockedGroup:AddDropdown("DockedSearchDropdown", { Text = "CopperUnrelated", Values = { "One" } })
        local hiddenDropdown = first:AddLeftGroupbox("ExcludedControls"):AddDropdown("HiddenSearchDropdown", { Text = "CopperUnrelated", Values = { "One" } })
        local match = groupA:AddLabel("CobaltUniqueMatch")
        local hidden = groupA:AddLabel("AmberUnrelated")
        local dropdown = groupA:AddDropdown("FloatSearchDropdown", { Text = "CopperUnrelated", Values = { "One", "Two" } })
        local other = groupB:AddLabel("JadeUnrelated")
        local box = groupB:AddTabbox({ "Nested" })
        box:GetTab(1):AddLabel("NestedOne")
        box:GetTab(1):AddLabel("NestedTwo")
        local normalBoxHeight = window:_widgetHeight(box.Widget)
        groupA:SetPoppedOut(true, { X = 120, Y = 120 })
        groupB:SetPoppedOut(true, { X = 450, Y = 120 })
        first:Select()
        local originalRender = window._renderWidget
        local seen = {}
        local boxHeight
        window._renderWidget = function(self, widget)
            seen[widget] = true
            if widget == box.Widget then boxHeight = self:_widgetHeight(widget) end
        end
        local ok, reason = pcall(function()
            library.GlobalSearch = true
            library:UpdateSearch("CobaltUniqueMatch")
            window.DropdownTarget = dropdown.Widget
            window:_renderPoppedOutSections()
            assert(seen[match.Widget] and not seen[hidden.Widget] and not seen[other.Widget] and not seen[box.Widget] and window.DropdownTarget == nil)
            window.DropdownTarget = dockedDropdown.Widget
            window.Open = true
            window:_render()
            window.Open = false
            assert(window.DropdownTarget == nil)
            window.DropdownTarget = hiddenDropdown.Widget
            window.Open = true
            window:_render()
            window.Open = false
            assert(window.DropdownTarget == nil)
            seen = {}
            library.GlobalSearch = false
            library:UpdateSearch("CobaltUniqueMatch")
            window:_renderPoppedOutSections()
            assert(seen[match.Widget] and not seen[hidden.Widget] and seen[other.Widget] and seen[box.Widget] and boxHeight == normalBoxHeight)
            seen = {}
            library:UpdateSearch("NoSuchResultZZZ")
            window.Open = true
            window:_render()
            window.Open = false
            assert(seen[match.Widget] and seen[hidden.Widget] and seen[other.Widget] and seen[docked.Widget])
            seen = {}
            library.GlobalSearch = true
            library:UpdateSearch("NoSuchResultZZZ")
            window.Open = true
            window:_render()
            window.Open = false
            assert(not seen[match.Widget] and not seen[hidden.Widget] and not seen[other.Widget] and not seen[docked.Widget])
        end)
        window._renderWidget = originalRender
        library.GlobalSearch = false
        library:UpdateSearch("")
        first:Destroy()
        second:Destroy()
        tab:Select()
        window:_render()
        assert(ok, tostring(reason))
    end)

    test("JSON config export, import and write failures", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeSaveManager(files)
        local toggle = { Type = "Toggle", value = true }
        function toggle:Get() return self.value end
        function toggle:Set(value) self.value = value end
        manager.Library = { Options = {}, Toggles = { Flag = toggle } }
        local json, exported = manager:SaveJSON("Unsaved")
        assert(exported and type(json) == "string" and files.writes == 0)
        toggle.value = false
        assert(manager:LoadJSON(json) and toggle.value == true and files.writes == 0)
        toggle.value = false
        assert(manager:LoadJSON("Stored", json) and toggle.value == true and files.writes == 1)
        local cached = manager._data.Stored
        files.failWrite = true
        toggle.value = false
        local saved, reason = manager:LoadJSON("Stored", json)
        assert(not saved and tostring(reason):find("write denied", 1, true))
        assert(toggle.value == false and manager._data.Stored == cached and files.writes == 1)
        files.failWrite = false
        local invalid = game:GetService("HttpService"):JSONEncode({ Flag = true })
        assert(not manager:LoadJSON("Stored", invalid) and files.writes == 1)
        local upstream = game:GetService("HttpService"):JSONEncode({ name = "Original", objects = { { type = "Toggle", idx = "Flag", value = true } } })
        assert(manager:LoadJSON(upstream) and toggle.value == true)
        local unsupported = game:GetService("HttpService"):JSONEncode({ name = "Original", objects = {
            { type = "Toggle", idx = "Flag", value = false }, { type = "UnsupportedWidget", idx = "Layout" },
        } })
        local loaded, reason = manager:LoadJSON(unsupported)
        assert(not loaded and tostring(reason):find("UnsupportedWidget", 1, true) and toggle.value == true)
        local duplicate = game:GetService("HttpService"):JSONEncode({ name = "Original", objects = {
            { type = "Toggle", idx = "Flag", value = false }, { type = "Toggle", idx = "Flag", value = true },
        } })
        loaded, reason = manager:LoadJSON(duplicate)
        assert(not loaded and tostring(reason):find("Duplicate", 1, true) and toggle.value == true)
        local menu = game:GetService("HttpService"):JSONEncode({ name = "Original", keybindMenu = { visible = true }, objects = {
            { type = "Toggle", idx = "Flag", value = false },
        } })
        loaded, reason = manager:LoadJSON(menu)
        assert(not loaded and tostring(reason):find("keybind menu", 1, true) and toggle.value == true)
        manager.Library = { Options = {}, Toggles = {} }
        local empty, emptyOk = manager:SaveJSON()
        assert(emptyOk and empty == "{}" and manager:LoadJSON(empty))
        manager.Library = { Options = {}, Toggles = { Flag = toggle } }
        manager._data.Remote = { Flag = { false } }
        files.download, files.failWrite = json, true
        toggle.value = true
        local imported, importError = manager:Add("Remote")
        assert(not imported and tostring(importError):find("write denied", 1, true) and toggle.value == true)
        files.failWrite = false
        toggle.value = false
        assert(manager:Add("Remote") and toggle.value == true and files.writes == 2)
        files.download = "not json"
        local rejected = manager:Add("InvalidRemote")
        assert(not rejected and files.writes == 2 and toggle.value == true)
    end)

    test("configuration round trip for supported controls", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeSaveManager(files)
        local toggle = section:AddToggle("roundToggle", { Default = true })
        local slider = section:AddSlider("roundSlider", { Min = 0, Max = 5, Default = 1.25, Precision = 2 })
        local single = section:AddDropdown("roundSingle", { Values = { "A", "B" }, Default = 1 })
        local multi = section:AddDropdown("roundMulti", { Values = { "A", "B" }, Default = { "A", "B" }, Multi = true })
        local input = section:AddInput("roundInput", { Default = "Before" })
        local color = section:AddColorPicker("roundColor", { Default = Color3.new(0.2, 0.4, 0.6), Transparency = 0.3 })
        local key = section:AddKeyPicker("roundKey", { Default = "F", Mode = "Toggle" })
        manager.Library = {
            Options = { Slider = slider, Single = single, Multi = multi, Input = input, Color = color, Key = key },
            Toggles = { Toggle = toggle },
        }
        assert(manager:Save("RoundTrip"))
        toggle:SetValue(false)
        slider:SetValue(4)
        single:SetValue("B")
        multi:SetValue({})
        input:SetValue("Changed")
        color:SetValueRGB(Color3.new(1, 0, 0), 0)
        key:SetValue("G", "Hold")
        assert(manager:Load("RoundTrip"))
        assert(toggle.Value == true and slider.Value == 1.25 and single.Value == "A")
        assert(input.Value == "Before")
        assert(multi.Value.A == true and multi.Value.B == true)
        local restored, transparency = color:Get()
        assert(math.abs(restored.R - 0.2) < 0.001 and math.abs(restored.G - 0.4) < 0.001 and math.abs(restored.B - 0.6) < 0.001)
        assert(math.abs(transparency - 0.3) < 0.001 and key.Value == "F" and key.Mode == "Toggle")
        multi:SetValue({})
        assert(manager:Save("EmptyMulti"))
        multi:SetValue({ A = true })
        assert(manager:Load("EmptyMulti") and next(multi.Value) == nil)
        local original = game:GetService("HttpService"):JSONEncode({ name = "Original", objects = {
            { type = "Toggle", idx = "Toggle", value = false },
            { type = "Slider", idx = "Slider", value = "3.14" },
            { type = "Dropdown", idx = "Single", value = "B" },
            { type = "Dropdown", idx = "Multi", value = { A = true } },
            { type = "Input", idx = "Input", text = "Imported" },
            { type = "ColorPicker", idx = "Color", value = "336699", transparency = 0.25 },
            { type = "KeyPicker", idx = "Key", key = "G", mode = "Toggle", toggled = true },
        } })
        assert(manager:LoadJSON("ImportedOriginal", original))
        assert(toggle.Value == false and slider.Value == 3.14 and single.Value == "B")
        assert(input.Value == "Imported")
        assert(multi.Value.A and not multi.Value.B and key.Value == "G" and key:GetState() == true)
        restored, transparency = color:Get()
        assert(math.abs(restored.R - 0.2) < 0.001 and math.abs(restored.G - 0.4) < 0.001 and math.abs(restored.B - 0.6) < 0.001)
        assert(math.abs(transparency - 0.25) < 0.001)
        key.Widget._state = false
        assert(manager:Load("ImportedOriginal") and key:GetState() == true)
        key.Widget._state = false
        assert(manager:Save("FalseKeyState"))
        key.Widget._state = true
        assert(manager:Load("FalseKeyState") and key:GetState() == false)
        local malformed = game:GetService("HttpService"):JSONEncode({ name = "Original", objects = {
            { type = "Toggle", idx = "Toggle", value = true },
            { type = "ColorPicker", idx = "Color", value = "not-a-color" },
        } })
        local loaded, reason = manager:LoadJSON(malformed)
        assert(not loaded and tostring(reason):find("color", 1, true) and toggle.Value == false)
    end)

    test("image drawing accepts real PNG data", function()
        local png = string.char(137,80,78,71,13,10,26,10,0,0,0,13,73,72,68,82,0,0,0,1,0,0,0,1,8,6,0,0,0,31,21,196,137,0,0,0,13,73,68,65,84,120,156,99,248,207,192,240,31,0,5,0,1,255,137,153,61,29,0,0,0,0,73,69,78,68,174,66,96,130)
        window.ImagesEnabled = true
        local drawing = window:_image(png, -10000, -10000, 20, 30, 0, 5, 0.25)
        assert(drawing and drawing.Position.X == -10000 and drawing.Size.Y == 30)
        local deadline = os.clock() + 1
        while not drawing.IsLoaded and os.clock() < deadline do task.wait(0.05) end
        local loaded = drawing.IsLoaded
        drawing.Visible = false
        window.ImagesEnabled = false
        assert(loaded, "Image decoder did not load the test PNG!")
    end)

    test("background image renders in content and can be cleared", function()
        local image = string.char(137, 80, 78, 71, 13, 10, 26, 10) .. "test"
        local originalImage, originalOpen = window._image, window.Open
        local calls = {}
        window._image = function(_, data, x, y, w, h, rounding, z, opacity)
            if data == image then calls[#calls + 1] = { x = x, y = y, w = w, h = h, z = z, opacity = opacity } end
        end
        window:SetBackgroundImage(image)
        window.Open = true
        local ok, err = pcall(function() window:_render() end)
        window:SetBackgroundImage("")
        window.Open = originalOpen
        window._image = originalImage
        window:_render()
        assert(ok, tostring(err))
        assert(#calls == 1 and calls[1].w > 0 and calls[1].h > 0 and calls[1].z < 10)
        assert(window.BackgroundImageData == nil)
    end)

    test("theme snapshots export and restore the current window", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeThemeManager(files)
        manager.Library = library
        local originalRadius = window:GetCornerRadius()
        window:SetCornerRadius(9)
        assert(manager:SaveCustomTheme("Snapshot"))
        local json, exported = manager:SaveJSON()
        assert(exported and game:GetService("HttpService"):JSONDecode(json).CornerRadius == 9)
        local named, namedOk = manager:SaveJSON("Snapshot")
        assert(namedOk and game:GetService("HttpService"):JSONDecode(named).CornerRadius == 9)
        window:SetCornerRadius(2)
        assert(manager:LoadJSON(json))
        local restoredRadius = window:GetCornerRadius()
        window:SetCornerRadius(originalRadius)
        assert(restoredRadius == 9)
    end)

    test("theme background import, export and stale image loads", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeThemeManager(files)
        manager.Library = library
        local image = string.char(137, 80, 78, 71, 13, 10, 26, 10) .. "test"
        local url = "https://example.invalid/onyx-test.png"
        library.ImageCache[url] = image
        window:SetBackgroundImage(url)
        window:SetBackgroundImage("")
        task.wait(0.1)
        assert(window.BackgroundImageData == nil and window.BackgroundImageSource == "")
        local http = game:GetService("HttpService")
        assert(manager:LoadJSON(http:JSONEncode({ BackgroundImage = url })))
        task.wait(0.1)
        assert(window.BackgroundImageData == image)
        local exported, ok = manager:SaveJSON()
        assert(ok and http:JSONDecode(exported).BackgroundImage == url)
        assert(manager:LoadJSON(http:JSONEncode({ BackgroundImage = "" })))
        assert(window.BackgroundImageData == nil and window.BackgroundImageSource == "")
        local thumbnail = "https://thumbnails.roblox.com/v1/assets?assetIds=123&size=150x150&format=Png&isCircular=false"
        library.ImageCache[thumbnail] = image
        assert(manager:LoadJSON(http:JSONEncode({ BackgroundImage = 123 })))
        task.wait(0.1)
        assert(window.BackgroundImageData == image and window.BackgroundImageSource == 123)
        assert(manager:LoadJSON(http:JSONEncode({ BackgroundImage = "" })))
        library.ImageCache[thumbnail] = nil
        library.ImageCache[url] = nil
    end)

    test("theme contrast follows original ratio and warning transitions", function()
        local manager = buildFakeThemeManager({ files = {}, writes = 0 })
        local black, white = Color3.fromRGB(0, 0, 0), Color3.fromRGB(255, 255, 255)
        local font, background, main = white, black, black
        local notifications = 0
        manager.Library = {
            Options = {
                FontColor = { Get = function() return font end },
                BackgroundColor = { Get = function() return background end },
                MainColor = { Get = function() return main end },
            },
            ActiveWindow = { SetTheme = function() end },
            Notify = function() notifications = notifications + 1 end,
        }
        local label = section:AddLabel("Contrast")
        manager.ContrastLabel = label
        local report = manager:GetContrastReport()
        assert(report.Passes and math.abs(report.Ratio - 21) < 0.001)
        manager:ThemeUpdate()
        assert(label.Widget.text:find("21.0", 1, true) and notifications == 0)
        main = white
        manager:ThemeUpdate()
        report = manager:GetContrastReport()
        assert(not report.Passes and math.abs(report.Ratio - 1) < 0.001 and report.PairName == "font color vs. main color")
        assert(label.Widget.text:find("Low contrast", 1, true) and notifications == 1)
        manager:ThemeUpdate()
        assert(notifications == 1)
        main = black
        manager:ThemeUpdate()
        main = white
        manager:ThemeUpdate()
        assert(notifications == 2)
        label:Destroy()
    end)

    test("theme settings contrast updates from real color controls", function()
        local manager = buildFakeThemeManager({ files = {}, writes = 0 })
        manager.Library = library
        local originalTheme = assert(manager:SaveJSON())
        local group = tab:AddLeftGroupbox("ThemeContrastAudit")
        manager:CreateThemeManager(group)
        assert(manager.ContrastLabel.Widget.text:find("Contrast check", 1, true))
        library.Options.MainColor:SetValueRGB(Color3.fromRGB(255, 255, 255))
        library.Options.FontColor:SetValueRGB(Color3.fromRGB(255, 255, 255))
        assert(manager.ContrastLabel.Widget.text:find("Low contrast", 1, true))
        group:Destroy()
        assert(manager:LoadJSON(originalTheme))
    end)

    test("low contrast theme save requires confirmation", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeThemeManager(files)
        manager.Library = library
        local originalTheme = assert(manager:SaveJSON())
        local group = tab:AddLeftGroupbox("ThemeSaveAudit")
        manager:CreateThemeManager(group)
        library.Options.MainColor:SetValueRGB(Color3.fromRGB(255, 255, 255))
        library.Options.FontColor:SetValueRGB(Color3.fromRGB(255, 255, 255))
        library.Options.ThemeManager_CustomThemeName:SetValue("LowContrast")
        local create
        for _, widget in ipairs(group.widgets) do
            if widget.type == "button" and widget.label == "Create theme" then create = widget.callback end
        end
        assert(create)
        create()
        local dialog = window.Dialogs[#window.Dialogs]
        assert(files.writes == 0 and dialog and dialog.title == "Low contrast theme")
        dialog:Dismiss()
        assert(files.writes == 0)
        create()
        dialog = window.Dialogs[#window.Dialogs]
        assert(dialog and not dialog.closed)
        local save
        for _, button in ipairs(dialog.buttons) do if button.Id == "Save" then save = button.Callback end end
        assert(save)
        save(dialog)
        dialog:Dismiss()
        assert(files.writes == 1 and manager.CustomThemes.LowContrast)
        library.Options.ThemeManager_CustomThemeList:SetValue("LowContrast")
        local overwrite
        for _, widget in ipairs(group.widgets) do
            if widget.type == "button" and widget.label == "Overwrite theme" then overwrite = widget.callback end
        end
        assert(overwrite)
        overwrite()
        dialog = window.Dialogs[#window.Dialogs]
        assert(files.writes == 1 and dialog and not dialog.closed and dialog.title == "Low contrast theme")
        for _, button in ipairs(dialog.buttons) do if button.Id == "Save" then button.Callback(dialog) end end
        dialog:Dismiss()
        assert(files.writes == 2)
        library.Options.MainColor:SetValueRGB(Color3.fromRGB(0, 0, 0))
        library.Options.ThemeManager_CustomThemeName:SetValue("GoodContrast")
        create()
        assert(files.writes == 3 and manager.CustomThemes.GoodContrast)
        group:Destroy()
        assert(manager:LoadJSON(originalTheme))
    end)

    test("existing themes require confirmation and filename collisions are rejected", function()
        local files = { files = {}, writes = 0 }
        local manager, community = buildFakeThemeManager(files)
        manager.Library = library
        local originalTheme = assert(manager:SaveJSON())
        assert(manager:SaveCustomTheme("Alpha?", { name = "Alpha?", AccentColor = "#123456" }))
        local group = tab:AddLeftGroupbox("ThemeOverwriteAudit")
        manager:CreateThemeManager(group)
        local create
        for _, widget in ipairs(group.widgets) do
            if widget.type == "button" and widget.label == "Create theme" then create = widget.callback end
        end
        library.Options.ThemeManager_CustomThemeName:SetValue("Alpha*")
        create()
        assert(files.writes == 1 and manager.CustomThemes["Alpha?"] and not manager.CustomThemes["Alpha*"])
        local saved, reason = manager:SaveCustomTheme("Alpha*", { name = "Alpha*" })
        assert(not saved and tostring(reason):find("conflicts", 1, true) and files.writes == 1)
        local found, lookupError = manager:GetCustomTheme("Alpha*")
        assert(not found and tostring(lookupError):find("conflicts", 1, true))
        local added, addError = manager:Add("Alpha*")
        assert(not added and tostring(addError):find("conflicts", 1, true))
        local deleted, deleteError = manager:Delete("Alpha*")
        assert(not deleted and tostring(deleteError):find("conflicts", 1, true))
        assert(manager:GetCustomTheme("Alpha?") and manager.CustomThemes["Alpha?"])
        files.download = game:GetService("HttpService"):JSONEncode({ name = "Alpha*", AccentColor = "#654321" })
        community.loadTheme("Alpha*")
        assert(files.writes == 1 and files.warning and manager.CustomThemes["Alpha?"])
        library.Options.ThemeManager_CustomThemeName:SetValue("Alpha?")
        create()
        local dialog = window.Dialogs[#window.Dialogs]
        assert(files.writes == 1 and dialog and dialog.title == "Theme already exists")
        dialog:Dismiss()
        assert(files.writes == 1)
        create()
        dialog = window.Dialogs[#window.Dialogs]
        for _, button in ipairs(dialog.buttons) do if button.Id == "Overwrite" then button.Callback(dialog) end end
        dialog:Dismiss()
        assert(files.writes == 2)
        library.Options.MainColor:SetValueRGB(Color3.fromRGB(255, 255, 255))
        library.Options.FontColor:SetValueRGB(Color3.fromRGB(255, 255, 255))
        create()
        dialog = window.Dialogs[#window.Dialogs]
        assert(dialog.title == "Theme already exists")
        for _, button in ipairs(dialog.buttons) do if button.Id == "Overwrite" then button.Callback(dialog) end end
        dialog:Dismiss()
        local contrastDialog = window.Dialogs[#window.Dialogs]
        assert(contrastDialog ~= dialog and contrastDialog.title == "Low contrast theme" and files.writes == 2)
        for _, button in ipairs(contrastDialog.buttons) do if button.Id == "Save" then button.Callback(contrastDialog) end end
        contrastDialog:Dismiss()
        assert(files.writes == 3)
        group:Destroy()
        assert(manager:LoadJSON(originalTheme))
    end)

    test("original ApplyThemeData updates the window without saving", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeThemeManager(files)
        manager.Library = library
        local oldTheme = assert(manager:SaveJSON())
        local ok, reason = manager:ApplyThemeData({ BackgroundColor = "123456", AccentColor = "abcdef" })
        assert(ok, tostring(reason))
        local current = window:GetTheme()
        assert(math.abs(current.Background.R - 18 / 255) < 0.001 and math.abs(current.Accent.R - 171 / 255) < 0.001)
        assert(files.writes == 0 and next(manager.CustomThemes) == nil)
        ok = manager:ApplyThemeData({ BackgroundColor = "broken" })
        assert(not ok and math.abs(window:GetTheme().Background.R - 18 / 255) < 0.001)
        assert(not manager:ApplyThemeData("invalid"))
        assert(manager:LoadJSON(oldTheme))
    end)

    test("original SetDefaultTheme accepts a color scheme without writing files", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeThemeManager(files)
        manager.Library = library
        local originalTheme = assert(manager:SaveJSON())
        local applied, reason = manager:SetDefaultTheme({ AccentColor = Color3.fromRGB(12, 34, 56), BackgroundColor = "123456" })
        assert(applied, tostring(reason))
        assert(files.writes == 0 and manager.BuiltInThemes.Default.AccentColor == "#0c2238")
        local current = window:GetTheme()
        assert(math.abs(current.Accent.R - 12 / 255) < 0.001 and math.abs(current.Background.R - 18 / 255) < 0.001)
        local previous = manager.BuiltInThemes.Default
        applied = manager:SetDefaultTheme({ AccentColor = "invalid" })
        assert(not applied and manager.BuiltInThemes.Default == previous and files.writes == 0)
        assert(manager:LoadJSON(originalTheme))
    end)

    test("theme write failures preserve previous state", function()
        local files = { files = {}, writes = 0, failWrite = true }
        local manager = buildFakeThemeManager(files)
        local applied = 0
        manager.Library = { Options = {}, ActiveWindow = { SetTheme = function() applied = applied + 1 end } }
        local previous = { name = "Existing", AccentColor = "#123456" }
        manager.CustomThemes.Existing = previous
        local saved, reason = manager:SaveCustomTheme("Existing", { name = "Existing", AccentColor = "#654321" })
        assert(not saved and tostring(reason):find("write denied", 1, true) and manager.CustomThemes.Existing == previous)
        local priorDefault = manager.DefaultTheme
        saved, reason = manager:SaveDefault("Light", "web")
        assert(not saved and tostring(reason):find("write denied", 1, true) and manager.DefaultTheme == priorDefault)
        saved, reason = manager:SetDefaultTheme("Light")
        assert(not saved and tostring(reason):find("write denied", 1, true) and manager.DefaultTheme == priorDefault)
        saved, reason = manager:ResetDefault()
        assert(not saved and tostring(reason):find("write denied", 1, true) and manager.DefaultTheme == priorDefault)
        files.download = game:GetService("HttpService"):JSONEncode({ name = "OriginalName", AccentColor = "#123456" })
        local imported, importError = manager:Add("Remote")
        assert(not imported and tostring(importError):find("write denied", 1, true))
        assert(manager.CustomThemes.Remote == nil and applied == 0 and files.writes == 0)
        files.failWrite = false
        assert(manager:Add("Remote"))
        assert(manager.CustomThemes.Remote and manager.CustomThemes.Remote.name == "Remote" and applied == 1 and files.writes == 1)
        assert(manager:SaveDefault("Remote", "local") and manager.DefaultTheme.Name == "Remote")
        assert(manager:SetDefaultTheme("Light") and manager.DefaultTheme.Name == "Light")
        assert(manager:SetDefaultTheme({ Type = "web", Name = "Default" }) and manager.DefaultTheme.Name == "Default")
        local prior = manager.DefaultTheme
        assert(not manager:SetDefaultTheme({ Type = "web" }) and manager.DefaultTheme == prior)
        assert(manager:ResetDefault() and manager.DefaultTheme.Name == "Default")
    end)

    test("original Obsidian theme files load, save and delete", function()
        local http = game:GetService("HttpService")
        local path = "Onyx/Settings/Themes/Original.json"
        local files = { files = { [path] = http:JSONEncode({ FontColor = "ffffff", MainColor = "191919", AccentColor = "7d55ff", BackgroundColor = "0f0f0f", OutlineColor = "282828" }) }, writes = 0 }
        local manager = buildFakeThemeManager(files)
        manager.Library = library
        local originalTheme = assert(manager:SaveJSON())
        local names = manager:ReloadCustomThemes()
        assert(#names == 1 and names[1] == "Original")
        assert(manager:GetCustomTheme("Original") and manager:Add("Original"))
        assert(manager:SaveCustomTheme("Original"))
        assert(files.files[path] and not files.files["Onyx/Settings/Themes/Original.txt"])
        assert(manager:Delete("Original") and not files.files[path])
        local unicodePath = "Onyx/Settings/Themes/Tema verão.json"
        files.files[unicodePath] = http:JSONEncode({ FontColor = "ffffff", MainColor = "191919", AccentColor = "7d55ff", BackgroundColor = "0f0f0f", OutlineColor = "282828" })
        assert(manager:ReloadCustomThemes()[1] == "Tema verão")
        assert(manager:GetCustomTheme("Tema verão") and manager:Delete("Tema verão") and not files.files[unicodePath])
        assert(manager:LoadJSON(originalTheme))
    end)

    test("ApplyTheme loads a saved theme without a prior refresh", function()
        local http = game:GetService("HttpService")
        local path = "Onyx/Settings/Themes/Fresh.json"
        local files = { files = { [path] = http:JSONEncode({ BackgroundColor = "123456" }) }, writes = 0 }
        local manager = buildFakeThemeManager(files)
        manager.Library = library
        local originalTheme = assert(manager:SaveJSON())
        local ok, reason = manager:ApplyTheme("Fresh")
        assert(ok, tostring(reason))
        assert(math.abs(window:GetTheme().Background.R - 18 / 255) < 0.001 and files.writes == 0)
        files.files["Onyx/Settings/Themes/Bad.json"] = http:JSONEncode({ BackgroundColor = "invalid" })
        ok = manager:ApplyTheme("Bad")
        assert(not ok and manager.CustomThemes.Bad == nil and math.abs(window:GetTheme().Background.R - 18 / 255) < 0.001)
        assert(manager:LoadJSON(originalTheme))
    end)

    test("original default theme loads without replacing reset state", function()
        local http = game:GetService("HttpService")
        local legacy = "Onyx/Settings/Themes/default.txt"
        local theme = "Onyx/Settings/Themes/Original.json"
        local files = { files = { [legacy] = "Original", [theme] = http:JSONEncode({ FontColor = "ffffff", MainColor = "191919", AccentColor = "7d55ff", BackgroundColor = "0f0f0f", OutlineColor = "282828" }) }, writes = 0 }
        local manager = buildFakeThemeManager(files)
        manager.Library = { Options = {}, ActiveWindow = { SetTheme = function() end } }
        local kind, name = manager:GetDefaultTheme()
        assert(kind == "local" and name == "Original" and files.writes == 0)
        assert(manager:ResetDefault())
        assert(files.files[legacy] == "Original")
        local reloaded = buildFakeThemeManager(files)
        kind, name = reloaded:GetDefaultTheme()
        assert(kind == "web" and name == "Default")
        assert(reloaded:DeleteDefaultTheme())
        reloaded = buildFakeThemeManager(files)
        kind, name = reloaded:GetDefaultTheme()
        assert(kind == "web" and name == "Default" and files.files[legacy] == "Original")
    end)

    test("original defaults handle built-ins, missing themes and failed reset", function()
        local legacy = "Onyx/Settings/Themes/default.txt"
        local files = { files = { [legacy] = "Light" }, writes = 0 }
        local manager = buildFakeThemeManager(files)
        local kind, name = manager:GetDefaultTheme()
        assert(kind == "web" and name == "Light")
        local previous = manager.DefaultTheme
        files.failWrite = true
        local ok, reason = manager:DeleteDefaultTheme()
        assert(not ok and tostring(reason):find("write denied", 1, true) and manager.DefaultTheme == previous)
        assert(files.files[legacy] == "Light" and files.writes == 0)
        files.files[legacy] = "MissingTheme"
        local fresh = buildFakeThemeManager(files)
        ok, reason = pcall(function() fresh:GetDefaultTheme() end)
        assert(not ok and tostring(reason):find("MissingTheme", 1, true) and files.writes == 0)
    end)

    test("theme settings reset persists over the original default", function()
        local legacy = "Onyx/Settings/Themes/default.txt"
        local files = { files = { [legacy] = "Light" }, writes = 0 }
        local manager = buildFakeThemeManager(files)
        manager.Library = library
        local originalTheme = assert(manager:SaveJSON())
        local group = tab:AddLeftGroupbox("LegacyDefaultAudit")
        manager:CreateThemeManager(group)
        local reset
        for _, widget in ipairs(group.widgets) do
            if widget.type == "button" and widget.label == "Reset default" then reset = widget.callback end
        end
        assert(reset)
        reset()
        local fresh = buildFakeThemeManager(files)
        local kind, name = fresh:GetDefaultTheme()
        assert(kind == "web" and name == "Default" and files.files[legacy] == "Light")
        group:Destroy()
        assert(manager:LoadJSON(originalTheme))
    end)

    test("corrupted theme files fail visibly and preserve the previous list", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeThemeManager(files)
        assert(manager:SaveCustomTheme("Existing", { FontColor = "#ffffff" }))
        local previous = manager.CustomThemes
        files.files["Onyx/Settings/Themes/default.txt"] = "Existing"
        assert(manager:ReloadCustomThemes()[1] == "Existing")
        previous = manager.CustomThemes
        files.files["Onyx/Settings/Themes/Broken.json"] = "not json"
        local ok, reason = pcall(function() manager:ReloadCustomThemes() end)
        assert(not ok and tostring(reason):find("Broken.json", 1, true))
        assert(manager.CustomThemes == previous and manager.CustomThemes.Existing and files.writes == 1)
    end)

    test("duplicate theme formats do not overwrite or delete files", function()
        local http = game:GetService("HttpService")
        local data = http:JSONEncode({ name = "Duplicate", FontColor = "ffffff" })
        local textPath, jsonPath = "Onyx/Settings/Themes/Duplicate.txt", "Onyx/Settings/Themes/Duplicate.json"
        local files = { files = { [textPath] = data, [jsonPath] = data }, writes = 0 }
        local manager = buildFakeThemeManager(files)
        local found, reason = manager:GetCustomTheme("Duplicate")
        assert(not found and tostring(reason):find("Multiple theme files", 1, true))
        assert(not manager:SaveCustomTheme("Duplicate", { FontColor = "ffffff" }))
        assert(not manager:Delete("Duplicate"))
        assert(not pcall(function() manager:ReloadCustomThemes() end))
        assert(files.writes == 0 and files.files[textPath] == data and files.files[jsonPath] == data)
    end)

    test("custom theme deletion reports failures and preserves state", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeThemeManager(files)
        assert(manager:SaveCustomTheme("Existing", { name = "Existing", AccentColor = "#123456" }))
        local previous = manager.CustomThemes.Existing
        local invalid = manager:Delete(nil)
        assert(not invalid and manager.CustomThemes.Existing == previous)
        files.failDelete = true
        local ok, reason = manager:Delete("Existing")
        assert(not ok and tostring(reason):find("delete denied", 1, true) and manager.CustomThemes.Existing == previous)
        files.failDelete = false
        assert(manager:Delete("Existing") and manager.CustomThemes.Existing == nil)
        assert(manager:SaveCustomTheme("DefaultCustom", { name = "DefaultCustom", AccentColor = "#123456" }))
        assert(manager:SaveDefault("DefaultCustom", "local"))
        local default = manager.DefaultTheme
        files.failWrite = true
        ok, reason = manager:Delete("DefaultCustom")
        assert(not ok and tostring(reason):find("Theme deleted", 1, true))
        assert(manager.CustomThemes.DefaultCustom == nil and manager.DefaultTheme == default)
    end)

    test("theme default deletion preserves state on failure", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeThemeManager(files)
        assert(manager:SaveDefault("Light", "web"))
        local previous = manager.DefaultTheme
        files.failDelete = true
        local ok, reason = manager:DeleteDefaultTheme()
        assert(not ok and tostring(reason):find("delete denied", 1, true) and manager.DefaultTheme == previous)
        files.failDelete = false
        assert(manager:DeleteDefaultTheme() and manager.DefaultTheme.Name == "Default")
    end)

    test("original theme colors import and malformed colors are rejected", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeThemeManager(files)
        manager.Library = library
        local oldTheme = assert(manager:SaveJSON())
        local http = game:GetService("HttpService")
        local original = { FontColor = "ffffff", MainColor = "191919", AccentColor = "7d55ff", BackgroundColor = "123456", OutlineColor = "282828" }
        assert(manager:LoadJSON(http:JSONEncode(original)))
        local color = window:GetTheme().Background
        assert(math.abs(color.R - 0x12 / 255) < 0.001 and math.abs(color.G - 0x34 / 255) < 0.001)
        local previous = manager.CustomThemes.Imported
        original.BackgroundColor = "bad color"
        local ok = manager:LoadJSON(http:JSONEncode(original))
        local after = window:GetTheme().Background
        local preserved = manager.CustomThemes.Imported == previous and typeof(after) == "Color3" and math.abs(after.R - color.R) < 0.001
        assert(manager:LoadJSON(oldTheme))
        assert(not ok and preserved)
    end)

    test("theme import failure preserves existing cached data", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeThemeManager(files)
        local previous = { name = "Existing", AccentColor = "#123456" }
        manager.CustomThemes.Existing = previous
        local source = game:GetService("HttpService"):JSONEncode({ name = "Existing", AccentColor = "#654321" })
        local ok = manager:LoadJSON(source)
        assert(not ok and manager.CustomThemes.Existing == previous and files.writes == 0)
    end)

    test("community theme rejects malformed content before writing", function()
        local files = { files = {}, writes = 0, download = "not json" }
        local manager, community = buildFakeThemeManager(files)
        local applied = 0
        manager.Library = { Options = {}, ActiveWindow = { SetTheme = function() applied = applied + 1 end } }
        community.loadTheme("Remote")
        assert(files.writes == 0 and manager.CustomThemes.Remote == nil and applied == 0 and files.warning)
        files.download = game:GetService("HttpService"):JSONEncode({ name = "Remote", AccentColor = "invalid" })
        community.loadTheme("Remote")
        assert(files.writes == 0 and manager.CustomThemes.Remote == nil and applied == 0)
        local ok = manager:Add("Remote")
        assert(not ok and files.writes == 0 and manager.CustomThemes.Remote == nil)
        files.download = game:GetService("HttpService"):JSONEncode({ name = "Remote", AccentColor = "#123456" })
        community.loadTheme("Remote")
        assert(files.writes == 1 and manager.CustomThemes.Remote and applied == 1)
    end)

    test("imported synchronized keybind updates its parent toggle", function()
        local manager = buildFakeSaveManager({ files = {}, writes = 0 })
        local toggle = section:AddToggle("syncParent", { Default = false })
        toggle:AddKeyPicker("syncKey", { Default = "F", Mode = "Toggle", SyncToggleState = true })
        local key = library.Options.syncKey
        manager.Library = { Options = { syncKey = key }, Toggles = { syncParent = toggle } }
        local source = game:GetService("HttpService"):JSONEncode({ name = "Original", objects = {
            { type = "KeyPicker", idx = "syncKey", key = "F", mode = "Toggle", toggled = true },
        } })
        assert(manager:LoadJSON(source))
        assert(key:GetState() == true and toggle.Value == true)
    end)

    test("Obsidian layouts import and reload with preflight validation", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeSaveManager(files)
        manager.Library = library
        local owner = window:AddTab("ImportedLayout")
        local group = owner:AddLeftGroupbox("LayoutGroup")
        local toggle = group:AddToggle("layoutFlag", { Default = true })
        local box = owner:AddRightTabbox("LayoutBox")
        box:AddTab("Inside"):AddLabel("Content")
        local original = game:GetService("HttpService"):JSONEncode({ name = "Original", objects = {
            { type = "Toggle", idx = "layoutFlag", value = false },
            { type = "Groupbox", idx = "LayoutGroup", tabIdx = "ImportedLayout", collapsed = true, poppedOut = true,
                popoutPos = { X = { Scale = 0, Offset = 25 }, Y = { Scale = 0, Offset = 35 } } },
            { type = "Tabbox", idx = "LayoutBox", tabIdx = "ImportedLayout", poppedOut = true,
                popoutPos = { X = { Scale = 0, Offset = 45 }, Y = { Scale = 0, Offset = 55 } } },
        } })
        assert(manager:LoadJSON("ImportedLayoutConfig", original))
        assert(toggle.Value == false and group.collapsed and group.PoppedOut and box.PoppedOut)
        assert(group.PopOutPos.X == 25 and group.PopOutPos.Y == 35)
        assert(box.Widget._section.PopOutPos.X == 45 and box.Widget._section.PopOutPos.Y == 55)
        toggle:SetValue(true)
        group:SetCollapsed(false)
        group:SetPoppedOut(false)
        box:SetPoppedOut(false)
        assert(manager:Load("ImportedLayoutConfig"))
        assert(toggle.Value == false and group.collapsed and group.PoppedOut and box.PoppedOut)
        local invalid = game:GetService("HttpService"):JSONEncode({ name = "Original", objects = {
            { type = "Toggle", idx = "layoutFlag", value = true },
            { type = "Groupbox", idx = "Missing", tabIdx = "ImportedLayout", collapsed = true },
        } })
        local writes = files.writes
        local loaded, reason = manager:LoadJSON("InvalidLayout", invalid)
        assert(not loaded and tostring(reason):find("Missing", 1, true))
        assert(toggle.Value == false and files.writes == writes)
        group.PopOutEnabled = false
        loaded, reason = manager:LoadJSON("DisabledPopout", original)
        assert(not loaded and tostring(reason):find("disabled", 1, true) and files.writes == writes)
        group.PopOutEnabled = true
        local viewport = workspace.CurrentCamera.ViewportSize
        local scaled = game:GetService("HttpService"):JSONEncode({ name = "Original", objects = {
            { type = "Groupbox", idx = "LayoutGroup", tabIdx = "ImportedLayout", poppedOut = true,
                popoutPos = { X = { Scale = 0.25, Offset = 5 }, Y = { Scale = 0.5, Offset = 10 } } },
        } })
        assert(manager:LoadJSON(scaled))
        assert(math.abs(group.PopOutPos.X - (viewport.X * 0.25 + 5)) < 0.01)
        assert(math.abs(group.PopOutPos.Y - (viewport.Y * 0.5 + 10)) < 0.01)
        owner:Destroy()
    end)

    test("Obsidian keybind menu import and preflight", function()
        local files = { files = {}, writes = 0 }
        local manager = buildFakeSaveManager(files)
        manager.Library = library
        local owner = window:AddTab("ImportedKeyMenu")
        local label = owner:AddLeftGroupbox("Keys"):AddLabel("Key")
        label:AddKeyPicker("importedMenuKey", { Default = "F", Mode = "Toggle" })
        local key = library.Options.importedMenuKey
        local oldVisible, oldX, oldY, oldRender = window.ShowKeybindMenu, window.KeybindMenuX, window.KeybindMenuY, window._renderKeybindMenu
        window._renderKeybindMenu = function() end
        local menu = { visible = true, collapsed = false, settingsOpen = false,
            position = { X = { Scale = 0.25, Offset = 5 }, Y = { Scale = 0.5, Offset = 10 } },
            hidden = { importedMenuKey = true } }
        local original = { name = "Original", keybindMenu = menu, objects = {
            { type = "KeyPicker", idx = "importedMenuKey", key = "F", mode = "Toggle", toggled = false },
        } }
        local http = game:GetService("HttpService")
        local source = http:JSONEncode(original)
        assert(manager:LoadJSON("ImportedMenu", source))
        local viewport = workspace.CurrentCamera.ViewportSize
        assert(window.ShowKeybindMenu and not key.MenuVisible)
        assert(math.abs(window.KeybindMenuX - (viewport.X * 0.25 + 5)) < 0.01)
        assert(math.abs(window.KeybindMenuY - (viewport.Y * 0.5 + 10)) < 0.01)
        window:SetKeybindMenuVisible(false)
        key:SetMenuVisibility(true)
        assert(manager:Load("ImportedMenu") and window.ShowKeybindMenu and not key.MenuVisible)
        local writes = files.writes
        key.Widget._state = false
        original.objects[1].toggled = true
        menu.collapsed = true
        local loaded, reason = manager:LoadJSON("UnsupportedMenu", http:JSONEncode(original))
        assert(not loaded and tostring(reason):find("not supported", 1, true))
        assert(key:GetState() == false and files.writes == writes)
        menu.collapsed = false
        menu.hidden = { missingKey = true }
        loaded, reason = manager:LoadJSON("MissingMenuKey", http:JSONEncode(original))
        assert(not loaded and tostring(reason):find("missingKey", 1, true) and files.writes == writes)
        window.ShowKeybindMenu, window.KeybindMenuX, window.KeybindMenuY, window._renderKeybindMenu = oldVisible, oldX, oldY, oldRender
        owner:Destroy()
    end)

    test("keybinds in main subtabs are processed", function()
        local group = window:AddTab({ Name = "HotkeyGroup", SubTabs = true })
        local child = group:AddSubTab("HotkeyChild")
        local calls = 0
        child:AddLeftGroupbox("Hotkeys"):AddLabel("Test"):AddKeyPicker("subtabAlways", {
            Mode = "Always", Callback = function(active) if active then calls = calls + 1 end end,
        })
        local tabs = window.Tabs
        window.Tabs = { group }
        window:_processHotkeys()
        window.Tabs = tabs
        assert(calls == 1)
    end)

    test("keybind menu includes main subtabs", function()
        local group = window:AddTab({ Name = "MenuGroup", SubTabs = true })
        local child = group:AddSubTab("MenuChild")
        child:AddLeftGroupbox("Hotkeys"):AddLabel("Test"):AddKeyPicker("subtabMenuKey", {
            Default = "F", Mode = "Toggle", Text = "Subtab Key",
        })
        local tabs = window.Tabs
        window.Tabs = { group }
        local rows = window:_collectKeybindRows()
        window.Tabs = tabs
        assert(#rows == 1 and rows[1].widget.id == "subtabMenuKey")
        group:Destroy()
    end)

    test("keybind popup and menu visibility are independent", function()
        local owner = window:AddTab("KeyMenuVisibility")
        local label = owner:AddLeftGroupbox("Keys"):AddLabel("Test")
        label:AddKeyPicker("visibleNoPopup", { Default = "F", Mode = "Toggle", Popup = false })
        label:AddKeyPicker("hiddenNoUI", { Default = "G", Mode = "Toggle", NoUI = true })
        local oldTabs = window.Tabs
        window.Tabs = { owner }
        local rows = window:_collectKeybindRows()
        local visible = library.Options.visibleNoPopup
        local hidden = library.Options.hiddenNoUI
        visible:SetMenuVisibility(false)
        local hiddenRows = window:_collectKeybindRows()
        visible:SetMenuVisibility(true)
        hidden:SetMenuVisibility(true)
        local restoredRows = window:_collectKeybindRows()
        window.Tabs = oldTabs
        assert(#rows == 1 and rows[1].widget.id == "visibleNoPopup")
        assert(#hiddenRows == 0 and #restoredRows == 1 and restoredRows[1].widget.id == "visibleNoPopup")
        assert(visible.MenuVisible and hidden.NoUI)
        owner:Destroy()
    end)

    test("keybind menu cannot change disabled controls", function()
        local owner = window:AddTab("DisabledMenu")
        local parent = owner:AddLeftGroupbox("Controls"):AddToggle("menuDisabled", { Default = false, Disabled = true })
        local calls = 0
        parent:AddKeyPicker("menuDisabledKey", { Default = "F", Mode = "Toggle", SyncToggleState = true,
            Callback = function() calls = calls + 1 end })
        local key = library.Options.menuDisabledKey
        local oldTabs, oldVisible, oldX, oldY = window.Tabs, window.ShowKeybindMenu, window.KeybindMenuX, window.KeybindMenuY
        local oldHover, oldClick, oldClamp = window._hover, window._click, window._clampToViewport
        local oldSquare, oldText, oldLine, oldIcon = window._square, window._text, window._line, window._drawIcon
        window.Tabs, window.ShowKeybindMenu, window.KeybindMenuX, window.KeybindMenuY = { owner }, true, 100, 100
        window._hover = function() return false end
        window._click = function() return true end
        window._clampToViewport = function(_, x, y) return x, y end
        window._square, window._text, window._line, window._drawIcon = function() end, function() end, function() end, function() end
        window:_renderKeybindMenu()
        local disabledValue = parent.Value
        parent:SetDisabled(false)
        window:_renderKeybindMenu()
        local enabledValue = parent.Value
        local enabledState, enabledCalls = key:GetState(), calls
        parent:SetValue(false)
        key.Widget.syncToggleState = false
        key.Widget._state = false
        calls = 0
        window:_renderKeybindMenu()
        local independentValue, independentState, independentCalls = parent.Value, key:GetState(), calls
        window.Tabs, window.ShowKeybindMenu, window.KeybindMenuX, window.KeybindMenuY = oldTabs, oldVisible, oldX, oldY
        window._hover, window._click, window._clampToViewport = oldHover, oldClick, oldClamp
        window._square, window._text, window._line, window._drawIcon = oldSquare, oldText, oldLine, oldIcon
        assert(disabledValue == false and enabledValue == true and enabledState == true and enabledCalls == 1)
        assert(independentValue == false and independentState == true and independentCalls == 1)
        owner:Destroy()
    end)

    test("destroyed sections stop processing keybinds", function()
        local isolated = window:AddTab("DestroyedHotkeys")
        local box = isolated:AddLeftGroupbox("Destroyed")
        local calls = 0
        box:AddLabel("Test"):AddKeyPicker("destroyedAlways", {
            Mode = "Always", Callback = function(active) if active then calls = calls + 1 end end,
        })
        box:AddToggle("destroyedToggle", { Default = false })
        local dropdown = box:AddDropdown("destroyedDropdown", { Values = { "A" } })
        window.DropdownTarget, window.DropdownSearch = dropdown.Widget, dropdown.Widget
        box:Destroy()
        local tabs = window.Tabs
        window.Tabs = { isolated }
        window:_processHotkeys()
        window.Tabs = tabs
        assert(calls == 0)
        assert(library.Options.destroyedAlways == nil and library.Toggles.destroyedToggle == nil)
        assert(library.Options.destroyedDropdown == nil and window.DropdownTarget == nil and window.DropdownSearch == nil)
    end)

    test("disabled parent blocks simulated keybind input", function()
        local fakeWindow = buildFakeHotkeyProcessor()
        local probe = setmetatable({ Tabs = {}, Open = false }, { __index = fakeWindow })
        function probe:_syncToggleKeypickerAddons() end
        local parent = { type = "toggle", value = false, disabled = true }
        local key = { type = "keybind", parent = parent, syncToggleState = true, value = "F", mode = "Toggle", _state = false }
        parent.addons = { key }
        probe.Tabs = { { Sections = { { widgets = { parent } } } } }
        probe:_processHotkeys()
        assert(parent.value == false and key._state == false)
        parent.disabled = false
        probe:_processHotkeys()
        assert(parent.value == true and key._state == true)
    end)

    test("section cleanup covers nested controls and preserves replacement IDs", function()
        local owner = window:AddTab("Cleanup")
        local first = owner:AddLeftGroupbox("First")
        local second = owner:AddRightGroupbox("Second")
        first:AddDropdown("duplicateId", { Values = { "A" } })
        local replacement = second:AddDropdown("duplicateId", { Values = { "B" } })
        local left, right = first:AddColorPickerPair("cleanupLeft", {}, "cleanupRight", {})
        local box = first:AddTabbox({ "Inner" })
        local inner = box:GetTab(1)
        inner:AddToggle("cleanupToggle", { Default = false })
        inner:AddLabel("Inner key"):AddKeyPicker("cleanupKey", { Mode = "Toggle" })
        window.ColorPickerTarget, window.ColorPickerDrag, window.InputFocus = left.Widget, "sv", left.Widget
        first:Destroy()
        assert(window.ColorPickerTarget == nil and window.ColorPickerDrag == nil and window.InputFocus == nil)
        assert(left.Widget.destroyed and right.Widget.destroyed)
        assert(library.Options.cleanupLeft == nil and library.Options.cleanupRight == nil)
        assert(library.Toggles.cleanupToggle == nil and library.Options.cleanupKey == nil)
        assert(library.Options.duplicateId == replacement)
        for _, remaining in ipairs(owner.Sections) do assert(remaining ~= first) end
        first:Destroy()
        second:Destroy()
        assert(library.Options.duplicateId == nil)
    end)

    test("destroyed images are removed from tabboxes", function()
        local host = window:AddTab("ImageCleanup"):AddLeftGroupbox("Images")
        local box = host:AddTabbox({ "Inner" })
        local inner = box:GetTab(1)
        local png = string.char(137, 80, 78, 71, 13, 10, 26, 10) .. "test"
        local image = inner:AddImage(png, { Height = 20 })
        assert(#inner.widgets == 1)
        image:Destroy()
        assert(image.Widget.destroyed and #inner.widgets == 0)
        host:Destroy()
    end)

    test("tabbox destroy clears nested controls without deleting siblings", function()
        local owner = window:AddTab("TabboxDestroy")
        local host = owner:AddLeftGroupbox("Host")
        local sibling = host:AddLabel("Sibling")
        local box = host:AddTabbox({ "Inner" })
        local first, second = box:GetTab(1):AddColorPickerPair("boxLeft", {}, "boxRight", {})
        window.ColorPickerTarget, window.InputFocus = first.Widget, first.Widget
        box:Destroy()
        assert(#host.widgets == 1 and host.widgets[1] == sibling.Widget)
        assert(first.Widget.destroyed and second.Widget.destroyed)
        assert(library.Options.boxLeft == nil and library.Options.boxRight == nil)
        assert(window.ColorPickerTarget == nil and window.InputFocus == nil)
        box:Destroy()
        host:Destroy()
    end)

    test("destroying tabs and subtabs selects a surviving tab", function()
        local group = window:AddTab({ Name = "DestroyGroup", SubTabs = true })
        local first = group:AddSubTab("First")
        local second = group:AddSubTab("Second")
        first:AddLeftGroupbox("Controls"):AddToggle("tabDestroyToggle", { Default = false })
        first:Select()
        first:Destroy()
        assert(window.ActiveTab == second and group.ActiveSubTab == second)
        assert(library.Toggles.tabDestroyToggle == nil and #group.SubTabs == 1)
        group:Destroy()
        assert(window.ActiveTab ~= first and window.ActiveTab ~= second and window.ActiveTab ~= group)
        for _, remaining in ipairs(window.Tabs) do assert(remaining ~= group) end
        group:Destroy()
    end)

    test("standalone tabbox and last subtab cleanup", function()
        local owner = window:AddTab("StandaloneTabbox")
        local box = owner:AddLeftTabbox()
        box:AddTab("Inner"):AddToggle("standaloneToggle", { Default = false })
        box:SetPoppedOut(true)
        assert(box.PoppedOut and #owner.Sections == 1)
        local ownerSection = box.Widget._section
        box:Destroy()
        assert(box.Destroyed and ownerSection.Destroyed and #owner.Sections == 0)
        assert(library.Toggles.standaloneToggle == nil)
        for _, popped in ipairs(window.PoppedOutSections) do assert(popped ~= ownerSection) end
        box:Destroy()
        owner:Destroy()

        local group = window:AddTab({ Name = "SingleSubtab", SubTabs = true })
        local only = group:AddSubTab("Only")
        only:Select()
        only:Destroy()
        assert(window.ActiveTab == group and #group.SubTabs == 0)
        assert(not pcall(function() only:Select() end))
        group:Destroy()
    end)

    test("named tab, groupbox and tabbox registries follow lifecycle", function()
        local owner = window:AddTab("RegistryAudit")
        local group = owner:AddLeftGroupbox("Controls")
        local box = owner:AddRightTabbox("Tools")
        assert(library.Tabs.RegistryAudit == owner)
        assert(owner.Groupboxes.Controls == group and owner.Tabboxes.Tools == box)
        group:Destroy()
        assert(owner.Groupboxes.Controls == nil)
        box:Destroy()
        assert(owner.Tabboxes.Tools == nil)
        owner:Destroy()
        assert(library.Tabs.RegistryAudit == nil)
    end)

    test("registries preserve replacement names and nested tab keys", function()
        local old = window:AddTab("DuplicateRegistry")
        local replacement = window:AddTab("DuplicateRegistry")
        assert(library.Tabs.DuplicateRegistry == replacement)
        old:Destroy()
        assert(library.Tabs.DuplicateRegistry == replacement)
        local oldGroup = replacement:AddLeftGroupbox("DuplicateGroup")
        local newGroup = replacement:AddRightGroupbox("DuplicateGroup")
        oldGroup:Destroy()
        assert(replacement.Groupboxes.DuplicateGroup == newGroup)
        local oldBox = replacement:AddLeftTabbox("DuplicateBox")
        local newBox = replacement:AddRightTabbox("DuplicateBox")
        oldBox:Destroy()
        assert(replacement.Tabboxes.DuplicateBox == newBox)
        local unnamed = replacement:AddLeftTabbox()
        assert(replacement.Tabboxes[1] == unnamed)
        unnamed:Destroy()
        assert(#replacement.Tabboxes == 0)
        replacement:Destroy()
        assert(library.Tabs.DuplicateRegistry == nil)

        local parent = window:AddTab({ Name = "RegistryParent", SubTabs = true })
        local child = parent:AddSubTab("Child")
        assert(library.Tabs["RegistryParent/Child"] == child)
        parent:Destroy()
        assert(library.Tabs.RegistryParent == nil and library.Tabs["RegistryParent/Child"] == nil)
    end)

    test("floating overlays and popouts render above main window chrome", function()
        local tab = window:AddTab("ZOrderAudit")
        local group = tab:AddLeftGroupbox("FloatGroup")
        group:AddToggle("zOrderToggle", { Text = "Item" })
        local maxWindowChromeZ, minPopoutZ, minKeybindZ = 0, math.huge, math.huge
        local oldSquare = window._square
        local oldOpen = window.Open
        local oldKm = window.ShowKeybindMenu
        local ok, reason = pcall(function()
            window.Open = true
            window.ShowKeybindMenu = true
            group:SetPoppedOut(true, { X = 100, Y = 100 })
            window._square = function(self, x, y, w, h, color, filled, trans, corner, z)
                local resolved = self:_zIndex(z, 1)
                if self._renderingMainWindow then
                    if resolved > maxWindowChromeZ then maxWindowChromeZ = resolved end
                elseif resolved >= 1140 and resolved < 1300 then
                    if resolved < minPopoutZ then minPopoutZ = resolved end
                elseif resolved >= 1110 and resolved < 1140 then
                    if resolved < minKeybindZ then minKeybindZ = resolved end
                end
                return nil
            end
            window:_render()
            assert(maxWindowChromeZ > 0 and minKeybindZ > maxWindowChromeZ, "KeybindMenu must render above main window chrome!")
            assert(minPopoutZ > maxWindowChromeZ, "PoppedOut section must render above main window chrome!")
        end)
        window._square = oldSquare
        window.Open = oldOpen
        window.ShowKeybindMenu = oldKm
        group:SetPoppedOut(false)
        tab:Destroy()
        assert(ok, tostring(reason))
    end)

    test("color picker inline edit commits on outside click and preserves editing on re-click", function()
        local picker = section:AddColorPicker("ColorEditCommit", { Default = Color3.fromRGB(10, 20, 30) })
        local oldTarget, oldInput, oldClick, oldOver = window.ColorPickerTarget, window.InputFocus, window.Mouse1Clicked, window._over
        local ok, reason = pcall(function()
            picker.Widget.popup = { x = 100, y = 100, w = 234, h = 240, swatchX = 300, swatchY = 500, swatchSize = 18 }
            window.ColorPickerTarget, window.InputFocus = picker.Widget, picker.Widget
            window:_beginColorEdit(picker.Widget, "hex", "#0A141E")
            picker.Widget._colorEdit.value = "#FF0000"
            picker.Widget._colorEdit.selectAll = false
            window.Mouse1Clicked = true
            window._over = function() return false end
            assert(window:_consumeOutsideFloatingClick() == true)
            assert(window.ColorPickerTarget == nil and picker.Widget._colorEdit == nil)
            assert(math.abs(picker.Value.R - 1) < 0.001 and picker.Value.G < 0.001 and picker.Value.B < 0.001)
        end)
        window.ColorPickerTarget, window.InputFocus, window.Mouse1Clicked, window._over = oldTarget, oldInput, oldClick, oldOver
        picker:Destroy()
        assert(ok, tostring(reason))
    end)

    test("escape cancels keybind listening and blurs text inputs without binding escape", function()
        local kb = section:AddKeybind("EscKey", { Default = "F", Mode = "Toggle" })
        local inp = section:AddInput("EscInput", { Default = "KeepMe", Finished = true })
        assert(inp.Widget.clearTextOnFocus == false)
        local oldKey, oldRead = window._keyPressed, window._readTextInput
        local oldListen, oldSearch, oldText, oldDropSearch = window.KeyListenTarget, window.SearchFocused, window.TextTarget, window.DropdownSearch
        local ok, reason = pcall(function()
            window._keyPressed = function(_, key) return key == 0x1B end
            window._readTextInput = function() return nil end
            window:_startListening(kb.Widget)
            window:_handleGlobalInput()
            assert(window.KeyListenTarget == nil and kb.Widget.listening == false and kb.Value == "F")
            window.SearchFocused = true
            window:_handleGlobalInput()
            assert(window.SearchFocused == false)
            window.TextTarget = inp.Widget
            window:_handleGlobalInput()
            assert(window.TextTarget == nil and inp.Value == "KeepMe")
        end)
        window._keyPressed, window._readTextInput = oldKey, oldRead
        window.KeyListenTarget, window.SearchFocused, window.TextTarget, window.DropdownSearch = oldListen, oldSearch, oldText, oldDropSearch
        kb:Destroy()
        inp:Destroy()
        assert(ok, tostring(reason))
    end)

    test("ForceCheckbox and toggle addon click isolation work cleanly", function()
        local oldForce = library.ForceCheckbox
        library.ForceCheckbox = true
        local forced = section:AddToggle("ForcedBox", { Text = "Forced", Default = false })
        library.ForceCheckbox = oldForce
        assert(forced.Widget.type == "checkbox")
        forced:Destroy()

        local tog = section:AddToggle("AddonGuardToggle", { Text = "Guard", Default = false })
        tog:AddColorPicker("AddonGuardColor", { Default = Color3.fromRGB(255, 0, 0), Disabled = true })
        local oldOver, oldClick, oldSquare, oldText, oldCircle = window._over, window.Mouse1Clicked, window._square, window._text, window._circle
        local ok, reason = pcall(function()
            window._square = function() end
            window._text = function() end
            window._circle = function() end
            -- Simulate click landing inside the addon swatch area (x=10, w=200 -> switchX=178, addonStartX=154..172)
            window._over = function(_, rx, ry, rw, rh)
                return 160 >= rx and 160 <= rx + rw and 25 >= ry and 25 <= ry + rh
            end
            window.Mouse1Clicked = true
            window:_renderToggle(tog.Widget, 10, 20, 200, 10)
            assert(tog.Value == false, "Clicking disabled addon must not flip parent toggle!")
        end)
        window._over, window.Mouse1Clicked, window._square, window._text, window._circle = oldOver, oldClick, oldSquare, oldText, oldCircle
        tog:Destroy()
        assert(ok, tostring(reason))
    end)

    test("notifications invoke onDismiss once and dialogs wrap long messages", function()
        local dismissed = 0
        local n = library:Notify("LongNotificationWordWithoutSpacesToForceWrappingProperly", "Title", 5)
        n.onDismiss(function() dismissed = dismissed + 1 end)
        n.destroy()
        assert(dismissed == 1)
        library.NotificationManager:RenderNotifications(window)
        assert(dismissed == 1, "onDismiss must not fire twice!")

        local dlg = window:AddDialog({
            Title = "WrapTest",
            Description = "This is a deliberately long dialog description that should wrap cleanly across multiple lines inside a narrow modal.",
            Width = 220,
            Buttons = { { Title = "OK", Primary = true } },
        })
        local drawnLines = 0
        local oldText, oldSquare, oldLine = window._text, window._square, window._line
        local ok, reason = pcall(function()
            window._square = function() end
            window._line = function() end
            window._text = function(_, text)
                if type(text) == "string" and text ~= "WrapTest" and text ~= "OK" then
                    drawnLines = drawnLines + 1
                end
            end
            library.DialogManager:RenderDialogs(window)
            assert(drawnLines >= 2, "Dialog description should wrap into multiple lines!")
        end)
        window._text, window._square, window._line = oldText, oldSquare, oldLine
        dlg:Destroy()
        library.DialogManager:RenderDialogs(window)
        assert(ok, tostring(reason))
    end)

    test("popped out sections default relative to window position and clear drag on interaction reset", function()
        local tab = window:AddTab("PopoutPosAudit")
        local grp = tab:AddLeftGroupbox("PosGroup")
        grp:AddLabel("Hello")
        window.Position = Vector2.new(250, 140)
        window.Size = Vector2.new(600, 500)
        grp:SetPoppedOut(true)
        local oldSquare, oldText, oldLine = window._square, window._text, window._line
        local ok, reason = pcall(function()
            window._square = function() end
            window._text = function() end
            window._line = function() end
            window:_renderPoppedOutSections()
            assert(grp.PopOutPos ~= nil and grp.PopOutPos.X > 600, "PopOutPos should be placed relative to window.Position + window.Size!")
            window.PopOutMove = { section = grp, offsetX = 0, offsetY = 0 }
            window._profilePopoverOpen = true
            window:_clearInteraction()
            assert(window.PopOutMove == nil and window._profilePopoverOpen == false)
        end)
        window._square, window._text, window._line = oldSquare, oldText, oldLine
        grp:SetPoppedOut(false)
        tab:Destroy()
        assert(ok, tostring(reason))
    end)

    test("theme manager contrast label turns red on low contrast and resets on good contrast", function()
        local state = { files = {}, writes = 0 }
        local tm = buildFakeThemeManager(state)
        tm:SetLibrary(library)
        local tab = window:AddTab("ContrastColorAudit")
        local box = tab:AddLeftGroupbox("ThemeColors")
        tm:CreateThemeManager(box)
        library.Options.BackgroundColor:SetValueRGB(Color3.fromRGB(0, 0, 0))
        library.Options.MainColor:SetValueRGB(Color3.fromRGB(0, 0, 0))
        library.Options.FontColor:SetValueRGB(Color3.fromRGB(10, 10, 10))
        tm:UpdateContrastWarning()
        assert(tm.ContrastLabel.Widget.color ~= nil, "Low contrast label must have warning color!")
        library.Options.FontColor:SetValueRGB(Color3.fromRGB(255, 255, 255))
        tm:UpdateContrastWarning()
        assert(tm.ContrastLabel.Widget.color == nil, "Good contrast label must reset color!")
        tab:Destroy()
    end)

    test("Library.Toggled and SetKeybindMenuVisible stay synchronized", function()
        local prevOpen = window.Open
        window:SetVisible(false)
        assert(window.Open == false and library.Toggled == false)
        library:Toggle(true)
        assert(window.Open == true and library.Toggled == true)
        library:Toggle()
        assert(window.Open == false and library.Toggled == false)
        window:SetVisible(prevOpen)
        assert(library.Toggled == (prevOpen == true))

        local prevKm = window.ShowKeybindMenu
        library:SetKeybindMenuVisible(true)
        assert(window.ShowKeybindMenu == true)
        library:SetKeybindMenuVisible(false)
        assert(window.ShowKeybindMenu == false)
        window:SetKeybindMenuVisible(prevKm == true)
    end)

    test("textbox ClearTextOnBlur clears value on blur and commits when finished", function()
        local lastVal = nil
        local inp = section:AddInput("BlurClearInput", {
            Default = "Initial",
            Finished = true,
            ClearTextOnBlur = true,
            Callback = function(v) lastVal = v end,
        })
        assert(inp.Widget.clearTextOnBlur == true)
        window:_blurTextTarget(inp.Widget)
        assert(inp.Value == "" and lastVal == "")
        inp:Destroy()
    end)

    test("SaveManager and ThemeManager UI omit clipboard-paste inputs, return groupbox and sync labels", function()
        local saveState = { files = {}, writes = 0 }
        local sm = buildFakeSaveManager(saveState)
        sm:SetLibrary(library)
        local tab = window:AddTab("AddonParityAudit")
        local saveBox = sm:BuildConfigSection(tab)
        assert(saveBox ~= nil and saveBox.Name == "Configuration")
        assert(library.Options.SaveManager_JSON == nil)
        assert(sm:IsAllowedIndex("SaveManager_JSON") == false)
        assert(sm:IsAllowedIndex("ThemeManager_ThemeJSON") == false)

        local themeState = { files = {}, writes = 0 }
        local tm = buildFakeThemeManager(themeState)
        tm:SetLibrary(library)
        local themeBox = tm:ApplyToTab(tab)
        assert(themeBox ~= nil and themeBox.Name == "Themes")
        assert(library.Options.BackgroundImage == nil)
        assert(library.Options.ThemeManager_ThemeJSON == nil)
        assert(tm.DefaultThemeLabel ~= nil)
        local okLoad, loadErr = tm:ApplyTheme("DoesNotExist", "local")
        assert(okLoad == false and type(loadErr) == "string")
        tab:Destroy()
    end)

    test("independent audit fixes: constructors, hold release, color RGB table, pool and SetupSettingsTab", function()
        -- AddKeyPicker without Default must keep value nil, never the config table
        local kb = section:AddKeyPicker("NoDefaultKey", { Text = "No Default" })
        assert(kb.Value == nil and type(kb.Widget.id) == "string")
        kb:Destroy()

        -- AddImage must not mutate caller config table
        local imgCfg = { Image = "https://example.com/a.png", Height = 80 }
        local img = section:AddImage("NoMutateImg", imgCfg)
        assert(imgCfg.Index == nil and img.Widget.id == "NoMutateImg")
        img:Destroy()

        -- AddButton registers ID and repeated chained AddButton updates existing pair
        local b1 = section:AddButton({ Index = "AuditBtn1", Text = "One", Func = function() end })
        assert(library.Buttons.AuditBtn1 == b1)
        local b2 = b1:AddButton({ Index = "AuditBtn2", Text = "Two", Func = function() end })
        local pair = b1.Widget._parentPair
        local b3 = b1:AddButton({ Index = "AuditBtn3", Text = "Three", Func = function() end })
        assert(pair ~= nil and b1.Widget._parentPair == pair and pair.right == b3.Widget and b2.Widget.destroyed == true)
        b1:Destroy(); b3:Destroy()

        -- AddSlider rejects Min > Max
        local badSliderOk = pcall(function()
            section:AddSlider("BadRangeSlider", { Min = 50, Max = 10, Default = 20 })
        end)
        assert(not badSliderOk, "Slider with Min > Max must fail!")

        -- ColorPicker:Set normalizes RGB table into Color3
        local cp = section:AddColorPicker("RgbTableColor", { Default = Color3.new(0, 0, 0) })
        cp:Set({ R = 255, G = 0, B = 128 })
        assert(typeof(cp.Value) == "Color3" and math.abs(cp.Value.R - 1) < 0.001 and math.abs(cp.Value.B - 128 / 255) < 0.001)
        cp:Destroy()

        -- Hold keybind releases when textbox is focused or parent is disabled
        local released = 0
        local holdParent = section:AddToggle("HoldParent", { Text = "HP", Default = false })
        holdParent:AddKeyPicker("HoldChild", { Text = "HC", Default = "F", Mode = "Hold", SyncToggleState = true, Callback = function(v) if v == false then released = released + 1 end end })
        local holdWidget = library.Options.HoldChild.Widget
        holdWidget._state = true
        holdParent.Widget.value = true
        local oldTextTarget = window.TextTarget
        window.TextTarget = {}
        window:_processHotkeys()
        window.TextTarget = oldTextTarget
        assert(holdWidget._state == false and holdParent.Value == false and released == 1)
        holdParent:Destroy()

        -- ColorPicker swatch hitbox precedence (click above popup must NOT count as swatch)
        local oldPickerTarget, oldClick, oldOver = window.ColorPickerTarget, window.Mouse1Clicked, window._over
        local cp2 = section:AddColorPicker("SwatchHitbox", { Default = Color3.new(1, 1, 1) })
        cp2.Widget.popup = { x = 100, y = 200, w = 234, h = 240, swatchX = 320, swatchY = 100, swatchSize = 18 }
        window.ColorPickerTarget = cp2.Widget
        window.Mouse1Clicked = true
        window._over = function(_, rx, ry, rw, rh)
            -- Simulated click at (120, 185) -> above popup, NOT on swatch (320, 100)
            return 120 >= rx and 120 <= rx + rw and 185 >= ry and 185 <= ry + rh
        end
        assert(window:_consumeOutsideFloatingClick() == true and window.ColorPickerTarget == nil)
        window.ColorPickerTarget, window.Mouse1Clicked, window._over = oldPickerTarget, oldClick, oldOver
        cp2:Destroy()

        -- Font pool isolation (must NOT pollute window.Pool so _hideUnused stays clean)
        local oldPool = window.Pool.Text
        window:_onFontChanged(Drawing.Fonts.Monospace)
        assert(window.Pool.Text ~= oldPool and window.Pool.TextByFont == nil)
        window:_hideUnused()
        window:_onFontChanged(Drawing.Fonts.SystemBold)
        assert(window.Pool.Text == oldPool and window.Pool.TextByFont == nil)
        window:_hideUnused()

        -- _commitTextTarget updates _lastValid even without verifyValue
        local finInp = section:AddInput("FinishLastValid", { Default = "Start", Finished = true })
        finInp.Widget.value = "Updated"
        window:_commitTextTarget(finInp.Widget)
        window:_blurTextTarget(finInp.Widget)
        assert(finInp.Value == "Updated", "_lastValid must update on Enter without VerifyValue!")
        finInp:Destroy()

        -- btn:AddButton accepts positional (text, callback)
        local posCalled = 0
        local bp1 = section:AddButton("PosLeft", function() end)
        local bp2 = bp1:AddButton("PosRight", function() posCalled = posCalled + 1 end)
        assert(bp2.Widget.label == "PosRight")
        bp2.Widget.callback()
        assert(posCalled == 1)
        bp1:Destroy(); bp2:Destroy()

        -- Draggable table configs & AddDraggableImageButton
        local dl = window:AddDraggableLabel({ Text = "TblLabel", X = 50, Y = 60, Icon = "user", IconPosition = "Right" })
        local db = window:AddDraggableButton({ Text = "TblBtn", Func = function() end, X = 70, Y = 80, ExcludeScaling = true, ExcludeDragging = true })
        local dib = library:AddDraggableImageButton("shield", 24, function() end, true, true)
        assert(dl.text == "TblLabel" and dl.px == 50 and dl.icon == "user" and dl.iconPosition == "Right")
        assert(db.text == "TblBtn" and type(db.callback) == "function" and db.excludeScaling == true and db.excludeDragging == true)
        assert(dib.icon == "shield" and dib.iconSize == 24 and type(dib.callback) == "function" and dib.excludeScaling == true and dib.excludeDragging == true)
        dl:Destroy(); db:Destroy(); dib:Destroy()

        -- _activeFontKey initialized at window creation and GetMemoryUsage counts inactive TextPools
        assert(window._activeFontKey ~= nil)
        window.TextPools[Drawing.Fonts.Minecraft] = { Drawing.new("Text") }
        local totalMem, byKindMem = window:GetMemoryUsage()
        assert(byKindMem.Text >= #window.Pool.Text + 1 and totalMem >= byKindMem.Text)
        window.TextPools[Drawing.Fonts.Minecraft][1]:Remove()
        window.TextPools[Drawing.Fonts.Minecraft] = nil

        -- SetupSettingsTab fails when no manager addon is set
        local oldEm, oldTm, oldSm = library.EssentialsManager, library.ThemeManager, library.SaveManager
        library.EssentialsManager, library.ThemeManager, library.SaveManager = nil, nil, nil
        local emptySettingsOk = pcall(function() library:SetupSettingsTab(window) end)
        library.EssentialsManager, library.ThemeManager, library.SaveManager = oldEm, oldTm, oldSm
        assert(not emptySettingsOk, "SetupSettingsTab must require at least one manager addon!")
    end)

    test("audit b141803 fixes: Clear, key listen cancel, blur, SaveJSON, images, ColorPickerPair and DPIScale", function()
        local tab = window:AddTab("AuditB141803")
        local section = tab:AddLeftGroupbox("Checks")

        -- 1. Clear() clears _optionLabelSource so old map entries don't reappear
        local mapDd = section:AddDropdown("ClearMapDd", { Values = { old_key = "Old Label" }, Default = "old_key" })
        mapDd:Clear()
        mapDd:AddValues({ new_key = "New Label" })
        local opts = mapDd:GetOptions()
        assert(#opts == 1 and opts[1] == "new_key", "Clear() must clear _optionLabelSource!")
        mapDd:Destroy()

        -- 2. Keybind capture cancelled on hide / _closeClippedWidget / _clearInteraction
        local kbLbl = section:AddLabel("BindRow")
        local kb = kbLbl:AddKeyPicker("CancelBindTest", { Default = "F", Mode = "Toggle" })
        kb.Widget.listening = true
        window.KeyListenTarget = kb.Widget
        window.InputFocus = kb.Widget
        kb:SetVisible(false)
        assert(window.KeyListenTarget == nil and kb.Widget.listening == false and window.InputFocus == nil, "SetVisible(false) must cancel key listen!")
        kb:SetVisible(true)
        kb.Widget.listening = true
        window.KeyListenTarget = kb.Widget
        window.InputFocus = kb.Widget
        window:_clearInteraction()
        assert(window.KeyListenTarget == nil and kb.Widget.listening == false and window.InputFocus == nil, "_clearInteraction must cancel key listen!")
        kbLbl:Destroy()

        -- 3. Textbox Finished = true restores _lastValid on _clearInteraction and _closeClippedWidget
        local finTb = section:AddInput("BlurOnClose", { Default = "Valid", Finished = true })
        finTb.Widget.value = "Partial"
        window.TextTarget = finTb.Widget
        window:_clearInteraction()
        assert(finTb.Value == "Valid", "_clearInteraction must blur Finished textbox!")
        finTb.Widget.value = "Partial2"
        window.TextTarget = finTb.Widget
        window:_closeClippedWidget(finTb.Widget)
        assert(finTb.Value == "Valid", "_closeClippedWidget must blur Finished textbox!")
        finTb:Destroy()

        -- 4. SaveManager:LoadJSON rejects malformed RGB / Toggle / Slider before saving
        local smState = { files = {}, writes = 0 }
        local sm = buildFakeSaveManager(smState)
        sm:SetLibrary(library)
        local smCp = section:AddColorPicker("SmBadCp", { Default = Color3.new(1, 0, 0) })
        local smTog = section:AddToggle("SmBadTog", { Default = false })
        local smSl = section:AddSlider("SmBadSl", { Default = 10, Min = 0, Max = 100 })
        local okBadCp, errBadCp = sm:LoadJSON("BadCp", '{"SmBadCp":["red",0,0]}')
        local okBadTog, errBadTog = sm:LoadJSON("BadTog", '{"SmBadTog":["yes"]}')
        local okBadSl, errBadSl = sm:LoadJSON("BadSl", '{"SmBadSl":["fast"]}')
        assert(not okBadCp and tostring(errBadCp):find("Invalid ColorPicker", 1, true), "Bad RGB must be rejected!")
        assert(not okBadTog and tostring(errBadTog):find("Invalid Toggle", 1, true), "Bad Toggle must be rejected!")
        assert(not okBadSl and tostring(errBadSl):find("Invalid Slider", 1, true), "Bad Slider must be rejected!")
        assert(smState.writes == 0, "Invalid JSON must not be saved!")
        smCp:Destroy(); smTog:Destroy(); smSl:Destroy()

        -- 6. SetIconUrl / SetIconData / SetProfile bump request generation IDs
        local oldReqId = window._iconRequestId
        window:SetIconData("fake")
        assert(window._iconRequestId > oldReqId, "SetIconData must bump _iconRequestId!")
        assert(window:_drawIcon("", 0, 0, 14, false, 1) == false, "_drawIcon must resolve the theme helper without an icon request!")
        local oldAvId = window._profileAvatarRequestId
        window._profileAvatarRetry = { tries = 3, retryAt = 999 }
        window:SetProfile({ Enabled = true, Avatar = "https://example.com/a.png" })
        assert(window._profileAvatarRequestId > oldAvId and window._profileAvatarRetry == nil, "SetProfile must invalidate stale avatar requests and retries!")
        window:SetProfile(false)
        assert(window._profileAvatarRequested == false and window._profileAvatarData == nil)

        -- 7. SetValueImages invalidates cached image data & URLs
        local imgDd = section:AddDropdown("ImgDd", { Values = { "A", "B" } })
        imgDd.Widget._valueImageData = { A = "old" }
        imgDd.Widget._valueImageLoading = { A = true }
        imgDd.Widget._valueImageUrls = { A = "https://example.com/old.png" }
        imgDd.Widget._valueImageRetry = { A = { tries = 3, retryAt = 999 } }
        imgDd:SetValueImages({ A = "https://example.com/new.png" })
        assert(imgDd.Widget._valueImageData.A == nil and imgDd.Widget._valueImageLoading.A == nil and imgDd.Widget._valueImageUrls.A == nil and imgDd.Widget._valueImageRetry.A == nil, "SetValueImages must invalidate caches and retries!")
        imgDd.Widget._valueImageRetry.A = { tries = 3, retryAt = 999 }
        imgDd:AddValueImages({ A = "https://example.com/newer.png" })
        assert(imgDd.Widget._valueImageRetry.A == nil, "AddValueImages must reset retry state for changed URLs!")
        imgDd:Destroy()

        -- 8, 9, 10. ColorPicker & ColorPickerPair Reset(), RGB table default, invalid default error, table config ID
        local cp = section:AddColorPicker("CpReset", { Default = Color3.new(0.2, 0.4, 0.6), Transparency = 0.25 })
        cp:SetValueRGB(Color3.new(1, 0, 0), 0.9)
        cp:Reset()
        assert(math.abs(cp.Value.R - 0.2) < 0.01 and math.abs(cp.Value.G - 0.4) < 0.01 and math.abs(cp.Widget.transparency - 0.25) < 0.01, "ColorPicker Reset() must restore color and transparency!")
        cp:Destroy()
        local badColorDefaultOk = pcall(function() section:AddColorPicker("BadColorDefault", { Default = "not-a-color" }) end)
        assert(not badColorDefaultOk, "ColorPicker must reject invalid Default!")
        local badColorTransparencyOk = pcall(function() section:AddColorPicker("BadColorTransparency", { Transparency = 2 }) end)
        assert(not badColorTransparencyOk, "ColorPicker must reject Transparency outside 0..1!")

        local retryState = window:_nextImageRetry(nil, 100)
        assert(retryState.tries == 1 and retryState.retryAt == 101 and not window:_imageRetryReady(retryState, 100.5), "First image retry must wait one second!")
        retryState = window:_nextImageRetry(retryState, retryState.retryAt)
        assert(retryState.tries == 2 and retryState.retryAt == 103 and window:_imageRetryReady(retryState, 103), "Second image retry must use bounded backoff!")
        retryState = window:_nextImageRetry(retryState, retryState.retryAt)
        assert(retryState.tries == 3 and not window:_imageRetryReady(retryState, 999), "Image failures must stop after three attempts!")

        local lp, rp = section:AddColorPickerPair(
            { Text = "PairL", Default = { R = 255, G = 0, B = 0 }, Transparency = 0.5 },
            nil,
            { Index = "PairRight", Text = "PairR", Default = { R = 0, G = 1, B = 0 } },
            nil
        )
        assert(lp.Widget.id == nil and rp.Widget.id == "PairRight", "ColorPickerPair must resolve ID without using config table!")
        assert(math.abs(lp.Value.R - 1) < 0.01 and math.abs(lp.Value.G) < 0.01, "ColorPickerPair must normalize 0-255 RGB table!")
        assert(math.abs(rp.Value.G - 1) < 0.01, "ColorPickerPair must normalize 0-1 RGB table!")
        lp:SetValueRGB(Color3.new(0, 0, 1), 0.1)
        lp:Reset()
        assert(math.abs(lp.Value.R - 1) < 0.01 and math.abs(lp.Widget.transparency - 0.5) < 0.01, "ColorPickerPair Reset() must restore color and transparency!")
        local badPairOk = pcall(function() section:AddColorPickerPair("BadPairL", { Default = "not-a-color" }, "BadPairR", {}) end)
        assert(not badPairOk, "ColorPickerPair must reject invalid Default!")
        local badPairTransparencyOk = pcall(function() section:AddColorPickerPair("BadPairL", { Transparency = "0.5" }, "BadPairR", {}) end)
        assert(not badPairTransparencyOk, "ColorPickerPair must reject non-number Transparency!")
        lp:Destroy(); rp:Destroy()

        -- 11. DPIScale > 250 clamped on window creation and GetScale()
        local oldDpi = window.DPIScale
        window.DPIScale = 300
        assert(math.abs(window:GetScale() - 2.5) < 0.001, "GetScale() must clamp to 2.5!")
        window.DPIScale = 10
        assert(math.abs(window:GetScale() - 0.5) < 0.001, "GetScale() must clamp to 0.5!")
        window.DPIScale = oldDpi
        local savedGlobalDpi = library.DPIScale
        local clampedWin = library:CreateWindow({ Title = "DpiTest", DPIScale = 300 })
        assert(clampedWin.DPIScale == 250 and math.abs(clampedWin:GetScale() - 2.5) < 0.001, "CreateWindow must clamp initial DPIScale to 250!")
        clampedWin:Destroy()
        library.DPIScale = savedGlobalDpi
        window = library:CreateWindow({ Title = "OnyxTest", Size = Vector2.new(640, 480) })
        tab:Destroy()
    end)
end)

if not ok then
    failures = failures + 1
    print("SETUP FAIL: " .. tostring(result))
end
if library then
    local cleaned, errorMessage = pcall(function() library:Unload() end)
    if not cleaned then
        failures = failures + 1
        print("CLEANUP FAIL: " .. tostring(errorMessage))
    end
end
if type(previousOnyx) == "table" then
    previousOnyx["Library.lua"] = previousEntry
end
_G.Onyx = previousOnyx
if environment then environment.Library = previousLibrary end
UI.SetValue("onyx_ui_state", previousState or "")
print("ONYX_REGRESSIONS failures=" .. failures)
