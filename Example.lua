local repo = "https://raw.githubusercontent.com/WhyMayko/Onyx/main/"

local Library, ThemeManager, SaveManager, EssentialsManager
if not _G.__ONYX_NO_AUTO_EXAMPLE and game and game.HttpGet then
    _G.Onyx = nil
    loadstring(game:HttpGet(repo .. "Loader.lua"))()
    Library, ThemeManager, SaveManager, EssentialsManager = _G.Onyx()
elseif _G.Onyx and _G.Onyx.Library then
    Library, ThemeManager, SaveManager, EssentialsManager = _G.Onyx()
end

local function BuildShowcase(customLib)
    local Lib = customLib or Library
    assert(Lib, "Onyx library instance could not be loaded!")

    local Options = Lib.Options
    local Toggles = Lib.Toggles

    local Window = Lib:CreateWindow({
        Title = "GalaxHub",
        Footer = "Onyx Showcase",
        NotifySide = "Right",
        ShowSearch = true,
        Profile = {
            Enabled = true,
            Tag = { Text = "Onyx", Color = Color3.fromRGB(125, 85, 255) },
            ShowDate = true,
            ShowTime = true,
            ShowUptime = true,
            ShowFPS = true,
            Fields = {
                { Label = "Version", Value = Lib.Version or "1.0.0" },
            },
        },
    })

    Lib:SetWatermark("Onyx | Showcase")
    Lib:SetWatermarkVisibility(true)

    local Tabs = {
        Main = Window:AddTab("Main", "user"),
        Visuals = Window:AddTab("Visuals", "eye"),
    }

    local MainLeft = Tabs.Main:AddLeftGroupbox("Controls", "layout-grid")
    local MainRight = Tabs.Main:AddRightGroupbox("Dropdowns & Inputs", "list")

    MainLeft:AddToggle("MyToggle", {
        Text = "Auto Aim",
        Default = true,
        Tooltip = "Toggle aim assist",
        Callback = function(value)
            print("MyToggle:", value)
        end,
    })
        :AddKeyPicker("AimKey", {
            Default = "Q",
            Mode = "Hold",
            SyncToggleState = false,
            Text = "Aim Key",
        })
        :AddColorPicker("AimColor", {
            Default = Color3.fromRGB(125, 85, 255),
            Title = "FOV Color",
            Transparency = 0,
        })

    MainLeft:AddCheckbox("MyCheckbox", {
        Text = "Silent Check",
        Default = false,
    })

    MainLeft:AddSlider("MySlider", {
        Text = "FOV Radius",
        Default = 90,
        Min = 10,
        Max = 360,
        Rounding = 0,
        Suffix = "px",
    })

    MainLeft:AddDivider()
    MainLeft:AddLabel("Status: Ready")

    local MyButton = MainLeft:AddButton({
        Text = "Notify",
        Func = function()
            Lib:Notify("Notification working cleanly!", "Onyx", 4)
        end,
    })
    MyButton:AddButton({
        Text = "Dialog",
        Func = function()
            Window:AddDialog({
                Title = "Confirm",
                Description = "Example modal dialog.",
                Buttons = {
                    Cancel = { Title = "Cancel", Variant = "Secondary", Callback = function() end },
                    Confirm = { Title = "OK", Variant = "Primary", Callback = function() end },
                },
            })
        end,
    })

    MainRight:AddDropdown("ModeDropdown", {
        Values = { "Closest", "Lowest HP", "Crosshair" },
        Default = 1,
        Text = "Target Mode",
        Searchable = true,
    })

    MainRight:AddDropdown("MultiDropdown", {
        Values = { "Box", "Tracer", "Name", "Distance" },
        Default = 1,
        Multi = true,
        Text = "ESP Layers",
    })

    MainRight:AddInput("TagInput", {
        Default = "Onyx",
        Text = "Custom Label",
        Placeholder = "Type here...",
        Finished = true,
    })

    local VisLeft = Tabs.Visuals:AddLeftGroupbox("Colors", "palette")
    VisLeft:AddLabel("Box Color"):AddColorPicker("BoxColor", {
        Default = Color3.fromRGB(255, 255, 255),
        Title = "Box Color",
        Transparency = 0,
    })
    VisLeft:AddLabel("Panic Key"):AddKeyPicker("PanicKey", {
        Default = "End",
        Mode = "Toggle",
        Text = "Panic Key",
    })

    Lib:SetupSettingsTab(Window)

    return Window
end

if _G.Onyx and _G.Onyx.Library and not _G.__ONYX_NO_AUTO_EXAMPLE then
    return BuildShowcase(_G.Onyx.Library)
end

return BuildShowcase
