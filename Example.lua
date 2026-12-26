local repo = "https://raw.githubusercontent.com/WhyMayko/Onyx/main/"

local Library, ThemeManager, SaveManager
if _G.Onyx and _G.Onyx.Library then
    Library, ThemeManager, SaveManager = _G.Onyx.Library, _G.Onyx.ThemeManager, _G.Onyx.SaveManager
elseif game and game.HttpGet then
    loadstring(game:HttpGet(repo .. "Loader.lua"))()
    Library, ThemeManager, SaveManager = _G.Onyx()
end

local function BuildShowcase(customLib)
    local Lib = customLib or Library
    assert(Lib, "Onyx library instance could not be loaded!")

    local lp = game and game:GetService("Players").LocalPlayer
    local role = (type(UI) == "table" and UI.GetValue and UI.GetValue("breeze_role")) or "User"
    if role == "" then role = "User" end

    local Window = Lib:CreateWindow({
        Title = "GalaxHub",
        Folder = "GalaxHub/OnyxShowcase",
        Size = Vector2.new(660, 480),
        Theme = "Dark",
        ShowKeybindMenu = true,
        Profile = {
            Enabled = true,
            Tag = { Text = role, Icon = "shield", Color = Color3.fromRGB(125, 85, 255) },
            ShowDate = true,
            ShowTime = true,
            ShowUptime = true,
            ShowFPS = true,
            Fields = {
                { Label = "Build", Value = "Onyx" },
            },
        },
    })

    Lib:SetWatermark("GalaxHub | " .. (lp and lp.Name or "Player"))
    Lib:SetWatermarkVisibility(true)

    Window:EditOpenButton({
        Title = "Open GalaxHub",
        Draggable = true,
    })

    -- ========================================================================
    -- 1. OVERVIEW TAB (Group HStack, Dynamic Show/Hide, Notify, Popup, Display)
    -- ========================================================================
    local TabOverview = Window:AddTab({ Title = "Overview", Icon = "home" })

    local BoxActions = TabOverview:AddLeftGroupbox("Actions & Overlays")
    local grp = BoxActions:Group()
    grp:Button({
        Title = "Notify",
        Justify = "Center",
        Callback = function()
            Lib:Notify({
                Title = "GalaxHub",
                Content = "Notification working cleanly!",
                Icon = "bell-ring",
                Duration = 4,
            })
        end,
    })
    grp:Button({
        Title = "Popup",
        Justify = "Center",
        Variant = "Primary",
        Callback = function()
            Lib:Popup({
                Title = "GalaxHub Popup",
                Content = "Centered modal popup.",
                Buttons = {
                    { Title = "OK", Variant = "Primary", Callback = function() end },
                },
            })
        end,
    })

    local extraSlider = BoxActions:AddSlider("ExtraPower", {
        Text = "Extra Power",
        Min = 1,
        Max = 100,
        Default = 50,
        Precision = 0,
        Hidden = true,
    })
    BoxActions:AddDropdown("DynamicMode", {
        Text = "Dynamic Mode",
        Values = { "Standard", "Custom" },
        Default = "Standard",
        Callback = function(val)
            if val == "Custom" then
                extraSlider:Show()
            else
                extraSlider:Hide()
            end
        end,
    })
    BoxActions:AddButton({
        Title = "Confirm Dialog",
        Variant = "Danger",
        Tags = { { Title = "Modal", Color = "Red" } },
        Callback = function()
            Window:Dialog({
                Title = "Reset Settings",
                Content = "Confirm test dialog action?",
                Buttons = {
                    { Title = "Cancel", Variant = "Secondary", Callback = function() end },
                    { Title = "Confirm", Variant = "Primary", Callback = function() end },
                },
            })
        end,
    })

    local BoxDisplay = TabOverview:AddRightGroupbox("Display & Status")
    BoxDisplay:Paragraph({
        Title = "Onyx UI",
        Desc = "Obsidian-styled interface running on the modular Onyx engine.",
    })
    BoxDisplay:Code({
        Title = "Loader",
        Code = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/WhyMayko/Onyx/main/Loader.lua"))()',
    })
    local prog = BoxDisplay:AddProgressBar("LoadProgress", {
        Title = "Sync Progress",
        Value = 65,
        Max = 100,
    })
    BoxDisplay:AddButton({
        Title = "Advance Progress",
        Variant = "Success",
        Callback = function()
            local nextVal = (prog.Value or 0) + 15
            if nextVal > 100 then nextVal = 10 end
            prog:Set(nextVal)
        end,
    })

    -- ========================================================================
    -- 2. COMBAT TAB (Toggles, KeyPicker, Checkbox, Sliders, Dropdowns, Inputs)
    -- ========================================================================
    local TabCombat = Window:AddTab({ Title = "Combat", Icon = "crosshair" })

    local BoxAim = TabCombat:AddLeftGroupbox("Aim & Targeting")
    local TogAim = BoxAim:AddToggle("AimbotEnabled", { Text = "Aimbot", Default = false })
    TogAim:AddKeyPicker("AimbotKey", { Default = "Q", Mode = "Hold", Modes = { "Toggle", "Hold" } })
    BoxAim:AddCheckbox("SilentCheck", { Text = "Silent Aim", Default = false })
    BoxAim:AddSlider("AimFOV", { Text = "FOV", Min = 30, Max = 180, Default = 90, Precision = 0 })
    BoxAim:AddSlider("Smoothness", { Text = "Smoothness", Min = 0.1, Max = 1.0, Default = 0.35, Step = 0.05, Precision = 2 })
    BoxAim:AddKeybind("PanicKey", { Text = "Panic Key", Default = "End", Mode = "Toggle" })

    local BoxVisuals = TabCombat:AddRightGroupbox("Visuals & Filters")
    BoxVisuals:AddDropdown("TargetPart", {
        Text = "Target Part",
        Values = { "Head", "Torso", "HumanoidRootPart" },
        Default = "Head",
        Search = true,
    })
    BoxVisuals:AddDropdown("EspFilters", {
        Text = "Filters",
        Values = { "Box", "Tracer", "Name", "Distance" },
        Multi = true,
        AllowNone = true,
    })
    BoxVisuals:AddColorPicker("EspColor", {
        Title = "Highlight Color",
        Default = Color3.fromRGB(125, 85, 255),
        Transparency = 0,
    })
    BoxVisuals:AddInput("CustomTag", {
        Text = "Tag Label",
        Default = "Enemy",
        Placeholder = "Enter label...",
        Finished = true,
    })

    -- ========================================================================
    -- 3. SETTINGS TAB (Onyx 18 Themes + Rainbow, Keybinds, Configs)
    -- ========================================================================
    Lib:SetupSettingsTab(Window)

    return Window
end

if _G.Onyx and _G.Onyx.Library and not _G.__ONYX_NO_AUTO_EXAMPLE then
    return BuildShowcase(_G.Onyx.Library)
end

return BuildShowcase
