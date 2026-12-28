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

widget = dropdown("A", false, function() error("Disabled callback was called!") end)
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
