-- Library/Onyx/Init.lua
-- Main entry point and public API export for the Onyx Drawing UI Library.

local PoolModule = require("./Core/Pool")
local MetaModule = require("./Core/Meta")
local GeometryModule = require("./Core/Geometry")
local MetricsModule = require("./Core/Metrics")

local ThemeModule = require("./Layout/Theme")
local WindowModule = require("./Layout/Window")
local SidebarModule = require("./Layout/Sidebar")
local TabModule = require("./Layout/Tab")
local ContentSectionModule = require("./Layout/ContentSection")

local ClampingModule = require("./Engine/Clamping")
local DragModule = require("./Engine/Drag")
local AnimationsModule = require("./Engine/Animations")
local InputHandlerModule = require("./Engine/InputHandler")

local IconsModule = require("./Subsystems/Icons")
local SettingsModule = require("./Subsystems/Settings")
local NotifyModule = require("./Subsystems/Notify")
local DialogModule = require("./Subsystems/Dialog")
local OverlayModule = require("./Subsystems/Overlay")

local ToggleModule = require("./Components/Toggle")
local ButtonModule = require("./Components/Button")
local SliderModule = require("./Components/Slider")
local DropdownModule = require("./Components/Dropdown")
local InputModule = require("./Components/Input")
local KeybindModule = require("./Components/Keybind")
local ParagraphModule = require("./Components/Paragraph")
local CodeModule = require("./Components/Code")
local ImageModule = require("./Components/Image")
local ProgressBarModule = require("./Components/ProgressBar")
local ColorpickerModule = require("./Components/Colorpicker")

local Onyx = {}

-- State registries with fail-fast proxies (Rules 2 & 3: single central gate, no silent fallback)
local rawOptions = {}
local rawToggles = {}
local initialDefaults = { Options = {}, Toggles = {} }
local profiles = {}

local OptionsProxy = setmetatable({}, {
    __index = function(tbl, k)
        local raw = rawget(tbl, k)
        if raw ~= nil then return raw end
        if rawOptions[k] ~= nil then return rawOptions[k] end
        assert(false, string.format("Option '%s' not found! (Option does not exist)", tostring(k)))
    end,
    __newindex = function(tbl, k, v)
        if rawOptions[k] ~= nil then
            rawOptions[k]:Set(v)
            return
        end
        local raw = rawget(tbl, k)
        if raw ~= nil and type(raw) == "table" and raw.Set then
            raw:Set(v)
            return
        end
        assert(false, string.format("Cannot assign unregistered Option '%s'!", tostring(k)))
    end
})

local TogglesProxy = setmetatable({}, {
    __index = function(tbl, k)
        local raw = rawget(tbl, k)
        if raw ~= nil then return raw end
        if rawToggles[k] ~= nil then return rawToggles[k] end
        assert(false, string.format("Toggle '%s' not found! (Toggle does not exist)", tostring(k)))
    end,
    __newindex = function(tbl, k, v)
        if rawToggles[k] ~= nil then
            rawToggles[k]:Set(v)
            return
        end
        local raw = rawget(tbl, k)
        if raw ~= nil and type(raw) == "table" and raw.Set then
            raw:Set(v)
            return
        end
        assert(false, string.format("Cannot assign unregistered Toggle '%s'!", tostring(k)))
    end
})

-- Shared properties and submodules
Onyx._windows = {}
local prevOrphans = type(_G) == "table" and rawget(_G, "__Onyx_OrphanWindows")
if type(prevOrphans) == "table" then
    for _, oldWin in ipairs(prevOrphans) do
        if oldWin and not oldWin.Destroyed and oldWin.Destroy then
            oldWin:Destroy()
        end
    end
end
if type(_G) == "table" and not (table and table.isfrozen and table.isfrozen(_G)) then
    rawset(_G, "__Onyx_OrphanWindows", Onyx._windows)
end

Onyx.Options = OptionsProxy
Onyx.Toggles = TogglesProxy
Onyx._rawOptions = rawOptions
Onyx._rawToggles = rawToggles
Onyx._initialDefaults = initialDefaults
Onyx._defaults = { options = {}, toggles = {} }
Onyx._profiles = profiles

Onyx.Pool = PoolModule
Onyx.Meta = MetaModule
Onyx.Geometry = GeometryModule
Onyx.Metrics = MetricsModule
Onyx.Theme = ThemeModule
Onyx.Window = WindowModule
Onyx.Sidebar = SidebarModule
Onyx.Tab = TabModule
Onyx.ContentSection = ContentSectionModule

Onyx.Clamping = ClampingModule
Onyx.Drag = DragModule
Onyx.Animations = AnimationsModule
Onyx.AnimationEngine = AnimationsModule
Onyx.InputHandler = InputHandlerModule
Onyx.Icons = IconsModule
Onyx.IconSubsystem = IconsModule
Onyx.Settings = SettingsModule
Onyx.NotifySubsystem = NotifyModule
Onyx.DialogSubsystem = DialogModule
Onyx.OverlaySubsystem = OverlayModule
Onyx.ThemeManager = ThemeModule
Onyx.SaveManager = SettingsModule
Onyx.UnloadCallbacks = {}
Onyx._connections = {}
Onyx.Unloaded = false

Onyx.Components = {
    Toggle = ToggleModule,
    Button = ButtonModule,
    Slider = SliderModule,
    Dropdown = DropdownModule,
    Input = InputModule,
    Keybind = KeybindModule,
    Paragraph = ParagraphModule,
    Code = CodeModule,
    Image = ImageModule,
    ProgressBar = ProgressBarModule,
    Colorpicker = ColorpickerModule,
}

Onyx.Scale = 1.0
Onyx.Version = "1.6.63"
Onyx.Creator = { AddIcons = IconsModule.AddIcons }
Onyx.FocusedWidget = nil
Onyx.ActiveAnimations = {}
Onyx.TargetFPS = 60
Onyx.IdleTimer = 0
Onyx.IdleTimeout = 1.0
Onyx._activeWindow = nil
Onyx.Destroyed = false
Onyx._destroyed = false

function Onyx:Notify(cfg, title, duration)
    if type(cfg) == "table" and not cfg.Side and self._activeWindow and self._activeWindow.NotifySide then
        cfg.Side = self._activeWindow.NotifySide
    end
    return NotifyModule.Push(cfg, title, duration)
end

function Onyx:Progress(title, message, duration)
    return NotifyModule.Progress(title, message, duration)
end

function Onyx:Update(dt)
    if self._activeWindow and not self._activeWindow.Destroyed then
        self._activeWindow:Update(dt)
    else
        NotifyModule.Update(dt or 0.016, nil)
        DialogModule.Update(dt or 0.016, nil)
    end
end

function Onyx:SetWatermark(text)
    if type(text) == "table" then
        self.WatermarkTokens = text
        self.WatermarkText = table.concat(text, " | ")
    else
        self.WatermarkTokens = nil
        self.WatermarkText = tostring(text or "")
    end
    self.WatermarkVisible = self.WatermarkText ~= ""
    if self._activeWindow and self._activeWindow.SetWatermark then
        self._activeWindow:SetWatermark(text)
    end
end

function Onyx:SetWatermarkVisibility(visible)
    self.WatermarkVisible = visible == true
    if self._activeWindow and self._activeWindow.SetWatermarkVisibility then
        self._activeWindow:SetWatermarkVisibility(visible)
    end
end

function Onyx:SetKeybindMenuVisible(state)
    self.ShowKeybindMenu = state == true
    if self._activeWindow and self._activeWindow.SetKeybindMenuVisible then
        self._activeWindow:SetKeybindMenuVisible(state)
    end
end

function Onyx:SetInputBlocking(state)
    self.BlockRobloxInput = state == true
    if self._activeWindow and self._activeWindow.SetInputBlocking then
        self._activeWindow:SetInputBlocking(state)
    end
end

function Onyx:Toggle(state)
    local win = self._activeWindow
    if win and not win.Destroyed and win.SetVisible then
        local target = state ~= nil and (state == true) or (not win.Visible)
        win:SetVisible(target)
    end
end

function Onyx:Popup(cfg)
    return DialogModule.Show(cfg, self._activeWindow, "Popup")
end

-- Link lastEnv for Settings
SettingsModule._lastEnv = Onyx

-- Interaction Locking API
function Onyx:ClaimInteraction(widgetId)
    if self.FocusedWidget == nil or self.FocusedWidget == widgetId then
        self.FocusedWidget = widgetId
        self.TargetFPS = 60
        self.IdleTimer = 0
        AnimationsModule.CurrentFocusedWidget = widgetId
        return true
    end
    return false
end

function Onyx:ReleaseInteraction(widgetId)
    if self.FocusedWidget == widgetId then
        self.FocusedWidget = nil
        AnimationsModule.CurrentFocusedWidget = nil
    end
end

function Onyx:CanInteract(widgetId)
    return self.FocusedWidget == nil or self.FocusedWidget == widgetId
end

-- Clamping & Snapping API
function Onyx:ClampAndSnap(pos, size, customViewport, customInsetTop)
    return ClampingModule.ClampAndSnap(pos, size, customViewport, customInsetTop)
end

-- Animation Delegation API
function Onyx:RegisterAnimation(id, animConfig)
    AnimationsModule.RegisterAnimation(id, animConfig)
end

function Onyx:NotifyInput()
    AnimationsModule.NotifyInput()
end

function Onyx:GetActiveAnimationCount()
    return AnimationsModule.GetActiveAnimationCount()
end

function Onyx:StepAnimations(dt)
    return AnimationsModule.Step(dt)
end

-- Theme & Scaling API
function Onyx:SetTheme(themeName)
    ThemeModule.SetCurrent(themeName)
    local theme = type(themeName) == "table" and themeName or ThemeModule.GetTheme(themeName)
    self.CurrentTheme = theme
    for _, win in ipairs(self._windows) do
        if not win.Destroyed and win.UpdateTheme then
            win:UpdateTheme(theme)
        end
    end
end

function Onyx:SetScale(scale)
    self.Scale = scale
    for _, win in ipairs(self._windows) do
        if not win.Destroyed and win.SetScale then
            win:SetScale(scale)
        end
    end
end

-- Theme enumeration (includes Light theme with dark icon set)
function Onyx:GetThemes()
    return ThemeModule.GetThemes()
end

-- Notify side helper (delegates to NotifyModule)
function Onyx:SetNotifySide(side)
    NotifyModule.SetSide(side)
    if self._activeWindow then
        self._activeWindow.NotifySide = side
    end
end

-- Settings tab builder: creates a fully-wired Settings tab on the given window.
function Onyx:SetupSettingsTab(win)
    assert(win and not win.Destroyed, "SetupSettingsTab: window must be a live Window instance!")
    return SettingsModule.BuildTab(win)
end

-- Window Construction
local str_ui_state = "breeze_ui_state"
local str_running  = "running:"
local str_unload   = "unload"

function Onyx:CreateWindow(config)
    -- Auto-close previous active window first so _cleanupRuntime does not clobber the new session state
    if self._activeWindow and not self._activeWindow.Destroyed then
        self._activeWindow:Destroy()
    end

    self.Unloaded = false
    self.Destroyed = false
    self._destroyed = false
    self._connections = self._connections or {}
    self.UnloadCallbacks = self.UnloadCallbacks or {}

    -- Cross-VM Matcha UI handshake: overwriting token immediately supersedes any prior running VM (and recovers cleanly from Lua VM resets)
    local uiStateToken = str_running .. tostring(os.clock()) .. ":" .. tostring(math.random(1000, 9999))
    UI.SetValue(str_ui_state, uiStateToken)

    assert(type(config) == "table", "CreateWindow requires configuration table!")
    if config.Folder and config.Folder ~= "" then
        SettingsModule.SetFolder(config.Folder)
    end

    config.Env = self
    local win = WindowModule.new(config)
    win._uiStateToken = uiStateToken
    self._activeWindow = win
    table.insert(self._windows, win)
    return win
end

function Onyx:IsLoaded()
    if self.Unloaded or self.Destroyed then return false end
    local win = self._activeWindow
    if not win or win.Destroyed then return false end
    local cur = UI and UI.GetValue and UI.GetValue(str_ui_state)
    if cur == str_unload or (win._uiStateToken and cur ~= nil and cur ~= "" and cur ~= win._uiStateToken) then
        return false
    end
    return true
end

function Onyx:OnUnload(cb)
    assert(type(cb) == "function", "OnUnload requires callback function!")
    table.insert(self.UnloadCallbacks, cb)
end

function Onyx:KeyCode(key)
    return MetricsModule.KeyCode(key)
end

function Onyx:GiveConnection(conn)
    if conn then table.insert(self._connections, conn) end
    return conn
end

function Onyx:Connect(signal, fn)
    assert(signal and signal.Connect and type(fn) == "function", "Connect requires signal and callback!")
    local conn
    conn = signal:Connect(function(...)
        if not self:IsLoaded() then return end
        fn(...)
    end)
    return self:GiveConnection(conn)
end

function Onyx:_cleanupRuntime()
    if self.Unloaded then return end
    self.Unloaded = true
    self.Destroyed = true
    self._destroyed = true

    for _, conn in ipairs(self._connections) do
        if conn and conn.Disconnect then
            conn:Disconnect()
        end
    end
    self._connections = {}

    local cbs = self.UnloadCallbacks
    self.UnloadCallbacks = {}
    for _, cb in ipairs(cbs) do
        pcall(cb)
    end
end

-- Destruction
function Onyx:Destroy()
    self:_cleanupRuntime()
    for _, win in ipairs(self._windows) do
        if win.Destroy and not win.Destroyed then
            win:Destroy()
        end
    end
    self._windows = {}
    self._activeWindow = nil

    for k in pairs(rawOptions) do rawOptions[k] = nil end
    for k in pairs(rawToggles) do rawToggles[k] = nil end

    AnimationsModule.Reset()
    NotifyModule.Destroy()
    DialogModule.Destroy()
    OverlayModule.Destroy()
    IconsModule.ClearCache()
end

function Onyx:Unload()
    self:Destroy()
end

-- Export global library handle for scripts running inside Matcha
if _G and (not table.isfrozen or not table.isfrozen(_G)) then
    _G.Onyx = _G.Onyx or {}
    _G.Onyx["Library.lua"] = Onyx
    _G.Onyx.Library = Onyx
    _G.Onyx.ThemeManager = Onyx.Theme
    _G.Onyx.SaveManager = Onyx.Settings
    _G.Onyx.Options = Onyx.Options
    _G.Onyx.Toggles = Onyx.Toggles
    _G.Onyx.Get = function()
        return Onyx, Onyx.Theme, Onyx.Settings
    end
    setmetatable(_G.Onyx, {
        __call = function()
            return Onyx, Onyx.Theme, Onyx.Settings
        end,
        __index = Onyx,
    })
    _G.Library = Onyx
end

return Onyx
