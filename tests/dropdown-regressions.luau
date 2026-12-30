local function dropdown(value, multi, callback)
    return {
        type = multi and "multidropdown" or "dropdown",
        options = { "A", "B" },
        value = multi and nil or value,
        selected = multi and { [value] = true } or nil,
        _default = multi and { value } or value,
        callback = callback,
    }
end

local calls = 0
local widget = dropdown("A", false, function() calls += 1 end)
local single = makeHandle(widget)
single:Refresh({ "B" })
assert(single.Value == nil and calls == 1)
single:Select("missing")
assert(single.Value == nil and calls == 1)
single:Refresh({ "B", "C" }, "C")
assert(single.Value == "C" and calls == 2)
single:Refresh({ "B", "C" }, "C")
assert(calls == 2)
single:Reset()
assert(single.Value == nil and calls == 3)
print("PASS dropdown refresh, selection and reset")

calls = 0
widget = dropdown("A", true, function() calls += 1 end)
local multi = makeHandle(widget)
multi:Refresh({ "B" })
assert(next(multi.Value) == nil and calls == 1)
multi:Select("missing")
assert(next(multi.Value) == nil and calls == 1)
multi:Refresh({ "B", "C" }, { B = true, missing = true })
assert(multi.Value.B and not multi.Value.missing and calls == 2)
multi:Refresh({ "B", "C" }, { B = true })
assert(calls == 2)
multi:Reset()
assert(next(multi.Value) == nil and calls == 3)
print("PASS multiple selections and callback counts")

widget = dropdown("A", false, function() assert(false, "Disabled callback was called!") end)
widget.disabled = true
local disabled = makeHandle(widget)
disabled:Refresh({ "B" })
assert(disabled.Value == nil)
print("PASS disabled callbacks")

widget = { type = "dropdown", options = { true, false }, value = true, _default = false }
local boolean = makeHandle(widget)
boolean:Refresh({ true, false }, false)
assert(boolean.Value == false)
boolean:SetValue(true)
boolean:Reset()
assert(boolean.Value == false)
print("PASS false selection")

widget = { type = "slider", min = 1.2, max = 5.6, value = 5.6, rounding = 0, _default = 2 }
local slider = makeHandle(widget)
slider:SetMin(2.5)
slider:Reset()
assert(slider.Value >= 2.5 and slider.Value <= 5.6)
print("PASS slider reset bounds")

calls = 0
widget = dropdown("A", false, function() calls += 1 end)
local dynamic = makeHandle(widget)
updateDropdownOptions(widget, { "B" })
assert(dynamic.Value == nil and calls == 1)
print("PASS dynamic option update")

local invalid = Section:AddDropdown("invalid", { Values = { "A", "B" }, Default = "missing" })
assert(invalid.Value == nil)
local filtered = Section:AddDropdown("filtered", { Values = { "A", "B" }, Multi = true, Default = { "A", "missing" } })
assert(filtered.Value.A and not filtered.Value.missing)
local indexed = Section:AddDropdown("indexed", { Values = { "A", "B" }, Multi = true, Default = { 2 } })
assert(indexed.Value.B and not indexed.Value.A)
local mapped = Section:AddDropdown("mapped", { Values = { "A", "B" }, Multi = true, Default = { A = true, missing = true } })
assert(mapped.Value.A and not mapped.Value.missing)
local falseValue = Section:AddDropdown("falseValue", { Values = { false, true }, Default = 1 })
assert(falseValue.Value == false)
print("PASS dropdown constructor defaults")

Onyx.ActiveWindow = { SearchText = "needle", _lastSearchText = "needle" }
local label = makeHandle({ type = "label", text = "old" })
label:SetText("needle")
assert(Onyx.ActiveWindow._lastSearchText == nil)
Onyx.ActiveWindow._lastSearchText = "needle"
label:SetVisible(false)
assert(Onyx.ActiveWindow._lastSearchText == nil)
Onyx.ActiveWindow._lastSearchText = "needle"
local toggle = makeHandle({ type = "toggle", value = false })
toggle:SetValue(true)
assert(Onyx.ActiveWindow._lastSearchText == nil)
Onyx.ActiveWindow._lastSearchText = "needle"
toggle:SetDisabled(true)
assert(Onyx.ActiveWindow._lastSearchText == nil)
Onyx.ActiveWindow._lastSearchText = "needle"
local searchable = makeHandle(dropdown("A", false))
searchable:SetValues({ "A", "needle" })
assert(Onyx.ActiveWindow._lastSearchText == nil)
Onyx.ActiveWindow._lastSearchText = "needle"
label:SetTooltip("needle")
assert(Onyx.ActiveWindow._lastSearchText == nil)
Onyx.ActiveWindow = nil
print("PASS dynamic changes invalidate search")
