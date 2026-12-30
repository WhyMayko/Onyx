local single = Section:AddColorPicker("ValidColor", { Transparency = 0.5 })
assert(single.Widget.value._auditColor3 == true and single.Widget.transparency == 0.5)

assert(not pcall(function()
    Section:AddColorPicker("InvalidColor", { Default = "not-a-color" })
end))
assert(not pcall(function()
    Section:AddColorPicker("InvalidTransparency", { Transparency = 2 })
end))

local left, right = Section:AddColorPickerPair(
    "Left",
    { Default = { R = 255, G = 0, B = 0 }, Transparency = 0.25 },
    "Right",
    { Default = { R = 0, G = 255, B = 0 } }
)
assert(left.Widget.value.R == 1 and left.Widget.transparency == 0.25)
assert(right.Widget.value.G == 1 and right.Widget.transparency == 0)
assert(not pcall(function()
    Section:AddColorPickerPair("BadLeft", { Transparency = "0.5" }, "BadRight", {})
end))

print("PASS color picker constructor validation")
