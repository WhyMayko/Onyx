-- Library/BreezeUI/Layout/Sidebar.lua
-- Navigation container with live interactive Search bar, collapsible sections, and layout sync invariant.

local PoolModule = Pool or require("../Core/Pool")
local index = PoolModule.index
local MetaModule = Meta or require("../Core/Meta")
local GeometryModule = Geometry or require("../Core/Geometry")
local MetricsModule = Metrics or require("../Core/Metrics")
local ThemeModule = Theme or require("./Theme")
local TabModule = Tab or require("./Tab")
local ProfileCardModule = ProfileCard or require("./ProfileCard")
local IconsModule = Icons or require("../Subsystems/Icons")

local Sidebar = {}
Sidebar.__index = Sidebar

-- ============================================================================
-- Section Class (NavigationSection)
-- ============================================================================

local Section = {}
Section.__index = Section

function Section.new(sidebar, config)
    local cfg = type(config) == "table" and config or { Title = tostring(config or "Section") }
    local self = setmetatable({
        Type = "Section",
        Title = cfg.Title or "Section",
        Opened = cfg.Opened ~= false,
        Sidebar = sidebar,
        Tabs = {},
        Height = 26,
        HeaderHeight = 26,
        RelX = 10,
        RelY = 0,
        Visible = true,

        -- Primitives
        Caret = nil,
        TitleText = nil,
    }, Section)

    self:_initDrawings()
    return self
end

local str_muted  = "Text.Muted"
local str_title  = "Text.Title"
local str_border = "Window.Border"

function Section:_initDrawings()
    local pool = self.Sidebar.Pool
    if not pool then return end
    local fontUI = (Drawing and Drawing.Fonts and Drawing.Fonts.System) or 1

    local tri = pool:Get("Image")
    tri.Size = Vector2.new(12, 12)
    tri.Transparency = 0.34
    tri.ZIndex = index(4)
    tri.Visible = true
    self.Caret = tri
    self:_syncCaretIcon()

    local txt = pool:Get("Text")
    txt.Size = 11
    txt.Font = fontUI
    txt.Outline = false
    txt.Color = ThemeModule.Get(str_muted)
    txt.ZIndex = index(4)
    txt.Visible = true
    self.TitleText = txt

    local win = self.Sidebar.Window
    if win and win._drawings then
        table.insert(win._drawings, self.Caret)
        table.insert(win._drawings, self.TitleText)
    end
end

function Section:_syncCaretIcon()
    if not self.Caret then return end
    if not self._caretCb then
        self._caretCb = function(png)
            if self.Caret and png then
                self.Caret.Data = png
            end
        end
    end
    IconsModule.Get(self.Opened and "chevron-up" or "chevron-down", self._caretCb)
end

function Section:HasActiveChild()
    local win = self.Sidebar.Window
    local curTab = win and win.ActiveTab
    if not curTab then return false end
    for _, tab in ipairs(self.Tabs) do
        if tab == curTab then return true end
    end
    return false
end

-- Always recalculate positions unconditionally (never skip when minimized/hidden!)
function Section:UpdatePositions(winPos)
    local hx = winPos.X + self.RelX
    local hy = winPos.Y + self.RelY
    local sbW = (self.Sidebar and self.Sidebar.Width or 190) - 20

    local mutedCol = ThemeModule.Get(str_muted)
    local titleCol = ThemeModule.Get(str_title)
    local isHighlighted = (not self.Opened) and self:HasActiveChild()

    if self.Caret then
        self.Caret.Position = Vector2.new(hx + sbW - 16, hy + 7)
        self.Caret.Transparency = isHighlighted and 0.90 or 0.34
    end

    if self.TitleText then
        self.TitleText.Text = MetricsModule.Fit(tostring(self.Title), sbW - 24, 11)
        self.TitleText.Position = Vector2.new(hx + 6, hy + math.floor((self.Height - 11) * 0.5))
        self.TitleText.Color = isHighlighted and titleCol or mutedCol
    end
end

function Section:SetVisible(vis)
    self.Visible = vis
    if self.Caret then self.Caret.Visible = vis end
    if self.TitleText then self.TitleText.Visible = vis end

    for _, tab in ipairs(self.Tabs) do
        tab:SetSidebarVisible(vis and (self.Opened or self.Sidebar.SearchQuery ~= ""))
    end
end

function Section:Tab(tabConfig)
    assert(TabModule, "Tab module not available!")
    local tab = TabModule.new(tabConfig, self.Sidebar.Window, self)
    tab.ParentSection = self

    table.insert(self.Tabs, tab)
    table.insert(self.Sidebar.Tabs, tab)
    if self.Sidebar.Window and self.Sidebar.Window.Tabs then
        table.insert(self.Sidebar.Window.Tabs, tab)
    end

    self.Sidebar:RecalculateLayout()

    if self.Sidebar.Window and not self.Sidebar.Window.ActiveTab then
        self.Sidebar.Window:SelectTab(tab)
    end
    return tab
end

function Section:Toggle()
    self.Opened = not self.Opened
    self:_syncCaretIcon()
    self.Sidebar:RecalculateLayout()
end

-- ============================================================================
-- Sidebar Container Class
-- ============================================================================

function Sidebar.new(window, config)
    local cfg = config or {}
    local pool = window and window.Pool

    local self = setmetatable({
        Window = window,
        Pool = pool,
        Theme = window and window.Theme,

        -- Geometry
        RelX = 10,
        RelY = 54,
        Width = cfg.Width or (window and window.SidebarWidth) or 190,

        -- Search state (kept for programmatic FilterTabs compatibility)
        SearchFocused = false,
        SearchQuery = "",

        -- Collections
        Items = {},
        Sections = {},
        Tabs = {},

        -- Primitives
        Divider = nil,
        Visible = true,
        Destroyed = false,
    }, Sidebar)

    self:_initDivider()
    if ProfileCardModule then
        self.ProfileCard = ProfileCardModule.new(self, window and window.ProfileConfig)
    end
    return self
end

function Sidebar:_initDivider()
    local pool = self.Pool
    if not pool then return end

    local div = pool:Get("Square")
    local winPos = self.Window and self.Window.Position or Vector2.new(0, 0)
    local winSize = self.Window and self.Window.Size or Vector2.new(620, 440)
    local divX = winPos.X + self.Width
    local divY = winPos.Y
    local divH = math.max(0, winSize.Y - 1)
    local divCol = ThemeModule.Get("Sidebar.Divider")

    div.Position = Vector2.new(divX, divY)
    div.Size = Vector2.new(1, divH)
    div.Color = divCol
    div.Filled = true
    div.ZIndex = index(4)
    div.Visible = true
    self.Divider = div

    if self.Window and self.Window._drawings then
        table.insert(self.Window._drawings, div)
    end
end

function Sidebar:RefreshSearchDisplay()
    local win = self.Window
    if not win or not win.SearchText then return end
    local t = win.ThemeTokens
    if #self.SearchQuery > 0 then
        local caret = (self.SearchFocused and math.floor(os.clock() * 2) % 2 == 0) and "|" or ""
        win.SearchText.Text = self.SearchQuery .. caret
        win.SearchText.Color = ThemeModule.Resolve(t, str_title)
    elseif self.SearchFocused then
        win.SearchText.Text = (math.floor(os.clock() * 2) % 2 == 0) and "|" or ""
        win.SearchText.Color = ThemeModule.Resolve(t, str_title)
    else
        win.SearchText.Text = "Search"
        win.SearchText.Color = ThemeModule.Resolve(t, str_muted)
    end
    if win.SearchBorder then
        win.SearchBorder.Color = ThemeModule.Resolve(t, self.SearchFocused and "Accent.Blue" or "Card.Border")
    end
end

local function tab_matches_query(tab, q)
    if tostring(tab.Title or ""):lower():find(q, 1, true) then
        return true
    end
    for _, sec in ipairs(tab.Sections or {}) do
        if sec.Title and tostring(sec.Title):lower():find(q, 1, true) then
            return true
        end
        for _, ctrl in ipairs(sec.Controls or {}) do
            local t = ctrl.Text or ctrl.Title
            local d = ctrl.Desc or ctrl.Description
            if (t and tostring(t):lower():find(q, 1, true))
                or (d and tostring(d):lower():find(q, 1, true)) then
                return true
            end
        end
    end
    return false
end

function Sidebar:SetSearchQuery(query)
    self.SearchQuery = tostring(query or "")
    local q = self.SearchQuery:lower()

    for _, tab in ipairs(self.Tabs) do
        if q == "" then
            tab.FilteredOut = false
        else
            tab.FilteredOut = not tab_matches_query(tab, q)
        end
    end

    self:RefreshSearchDisplay()
    self:RecalculateLayout()
end

function Sidebar:FocusSearch()
    self.SearchFocused = true
    if self.Window and self.Window.ClaimInteraction then
        self.Window:ClaimInteraction("SidebarSearch")
    end
    self:RefreshSearchDisplay()
end

function Sidebar:BlurSearch()
    self.SearchFocused = false
    if self.Window and self.Window.ReleaseInteraction then
        self.Window:ReleaseInteraction("SidebarSearch")
    end
    self:RefreshSearchDisplay()
end

function Sidebar:ProcessSearchKey(token)
    if not self.SearchFocused or not token then return end
    if token == "enter" then
        self:BlurSearch()
    elseif token == "escape" then
        self:SetSearchQuery("")
        self:BlurSearch()
    elseif token == "backspace" then
        if #self.SearchQuery > 0 then
            self:SetSearchQuery(string.sub(self.SearchQuery, 1, #self.SearchQuery - 1))
        end
    elseif token == "clear" then
        self:SetSearchQuery("")
    elseif #self.SearchQuery < 32 then
        self:SetSearchQuery(self.SearchQuery .. token)
    end
end

function Sidebar:RecalculateLayout()
    local curRelY = self.RelY
    local winPos = self.Window and self.Window.Position or Vector2.new(0, 0)
    local winSize = self.Window and self.Window.Size or Vector2.new(620, 440)
    local maxRelY = winSize.Y - ((self.ProfileCard and self.ProfileCard.Enabled) and 64 or 6)
    local isSearching = self.SearchQuery ~= ""

    for _, item in ipairs(self.Items) do
        if item.Type == "Section" then
            local matchingTabs = 0
            for _, tab in ipairs(item.Tabs) do
                if not tab.FilteredOut then
                    matchingTabs = matchingTabs + 1
                end
            end

            if isSearching and matchingTabs == 0 then
                if item.Caret then item.Caret.Visible = false end
                if item.TitleText then item.TitleText.Visible = false end
                for _, tab in ipairs(item.Tabs) do
                    tab:SetSidebarVisible(false)
                end
            else
                item.RelY = curRelY
                item:UpdatePositions(winPos)
                local secFits = self.Visible and (curRelY + item.Height <= maxRelY)
                if item.Caret then item.Caret.Visible = secFits and (#item.Tabs > 0) and not isSearching end
                if item.TitleText then item.TitleText.Visible = secFits end
                curRelY = curRelY + item.Height

                if item.Opened or isSearching then
                    for _, tab in ipairs(item.Tabs) do
                        if not tab.FilteredOut then
                            tab.RelY = curRelY
                            tab:UpdateSidebarPositions(winPos)
                            local fits = self.Visible and (curRelY + tab.Height <= maxRelY)
                            tab:SetSidebarVisible(fits)
                            curRelY = curRelY + tab.Height + 4
                        else
                            tab:SetSidebarVisible(false)
                        end
                    end
                else
                    for _, tab in ipairs(item.Tabs) do
                        tab:SetSidebarVisible(false)
                    end
                end
            end
        elseif item.Type == "Tab" then
            if not item.FilteredOut then
                item.RelY = curRelY
                item:UpdateSidebarPositions(winPos)
                local fits = self.Visible and (curRelY + item.Height <= maxRelY)
                item:SetSidebarVisible(fits)
                curRelY = curRelY + item.Height + 4
            else
                item:SetSidebarVisible(false)
            end
        end
    end
end

function Sidebar:AddSection(config)
    local sec = Section.new(self, config)
    table.insert(self.Items, sec)
    table.insert(self.Sections, sec)
    if self.Window and self.Window.Sections then
        table.insert(self.Window.Sections, sec)
    end
    self:RecalculateLayout()
    return sec
end

function Sidebar:AddTab(config)
    assert(TabModule, "Tab module not available!")
    local tab = TabModule.new(config, self.Window, nil)
    table.insert(self.Items, tab)
    table.insert(self.Tabs, tab)
    if self.Window and self.Window.Tabs then
        table.insert(self.Window.Tabs, tab)
    end
    self:RecalculateLayout()

    if self.Window and not self.Window.ActiveTab then
        self.Window:SelectTab(tab)
    end
    return tab
end

function Sidebar:Tab(config)
    return self:AddTab(config)
end

function Sidebar:SetPosition(pos)
    local winPos = pos or (self.Window and self.Window.Position) or Vector2.new(0, 0)

    if self.Divider then
        self.Divider.Position = Vector2.new(winPos.X + self.Width, winPos.Y)
    end

    self:RecalculateLayout()
    if self.ProfileCard then self.ProfileCard:UpdateLayout() end
end

function Sidebar:SetSize(size)
    local winSize = self.Window and self.Window.Size or Vector2.new(620, 440)
    local divH = math.max(0, winSize.Y - 1)

    if self.Divider then
        self.Divider.Size = Vector2.new(1, divH)
    end

    self:RecalculateLayout()
    if self.ProfileCard then self.ProfileCard:UpdateLayout() end
end

function Sidebar:SetVisible(visible)
    self.Visible = visible
    if self.Divider then self.Divider.Visible = visible end

    self:RecalculateLayout()
    if self.ProfileCard then self.ProfileCard:SetVisible(visible) end
end

function Sidebar:UpdateTheme(t, skipLayout)
    local divCol = ThemeModule.Resolve(t, "Sidebar.Divider")
    local mutedCol = ThemeModule.Resolve(t, str_muted)
    local titleCol = ThemeModule.Resolve(t, str_title)
    if self.Divider then
        self.Divider.Color = divCol
    end
    for _, sec in ipairs(self.Sections or {}) do
        if sec.TitleText then
            local isHighlighted = (not sec.Opened) and sec:HasActiveChild()
            sec.TitleText.Color = isHighlighted and titleCol or mutedCol
        end
    end
    if not skipLayout then
        self:RecalculateLayout()
    end
    if self.ProfileCard then self.ProfileCard:UpdateTheme(t) end
end

function Sidebar:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    self:SetVisible(false)

    for _, tab in ipairs(self.Tabs) do
        if tab.Destroy then tab:Destroy() end
    end

    self.Items = {}
    self.Sections = {}
    self.Tabs = {}
end

return Sidebar
