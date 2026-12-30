local ThemeFields = {
	"BackgroundColor",
	"MainColor",
	"AccentColor",
	"OutlineColor",
	"FontColor",
}

local ExtraColorFields = {
	"Outline2", "Surface2", "Muted", "DimText", "PopupHover", "Bottombar", "BottombarBorder", "FooterText",
}

local BuiltInThemes = {
	{ name = "Default", FontColor = "#ffffff", MainColor = "#191919", AccentColor = "#7d55ff", BackgroundColor = "#0f0f0f", OutlineColor = "#282828" },
	{ name = "Light", FontColor = "#18181b", MainColor = "#ffffff", AccentColor = "#6d28d9", BackgroundColor = "#f4f4f6", OutlineColor = "#d4d4d8" },
	{ name = "GitHub Light", FontColor = "#1f2328", MainColor = "#ffffff", AccentColor = "#0969da", BackgroundColor = "#f6f8fa", OutlineColor = "#d0d7de" },
	{ name = "Ayu Dark", FontColor = "#b3b1ad", MainColor = "#0f1419", AccentColor = "#e6b450", BackgroundColor = "#0a0e14", OutlineColor = "#273747" },
	{ name = "BBot", FontColor = "#ffffff", MainColor = "#1e1e1e", AccentColor = "#7e48a3", BackgroundColor = "#232323", OutlineColor = "#141414" },
	{ name = "Blood Moon", FontColor = "#ffcccc", MainColor = "#1e0000", AccentColor = "#ff0000", BackgroundColor = "#140000", OutlineColor = "#330000" },
	{ name = "Catppuccin", FontColor = "#d9e0ee", MainColor = "#302d41", AccentColor = "#f5c2e7", BackgroundColor = "#1e1e2e", OutlineColor = "#575268" },
	{ name = "Cyberpunk", FontColor = "#f9f9f9", MainColor = "#262335", AccentColor = "#00ff9f", BackgroundColor = "#1a1a2e", OutlineColor = "#413c5e" },
	{ name = "Discord", FontColor = "#dbdee1", MainColor = "#2b2d31", AccentColor = "#5865f2", BackgroundColor = "#313338", OutlineColor = "#1e1f22" },
	{ name = "Dracula", FontColor = "#f8f8f2", MainColor = "#44475a", AccentColor = "#ff79c6", BackgroundColor = "#282a36", OutlineColor = "#6272a4" },
	{ name = "Everforest", FontColor = "#d3c6aa", MainColor = "#323c41", AccentColor = "#a7c080", BackgroundColor = "#2b3339", OutlineColor = "#4b565c" },
	{ name = "Fatality", FontColor = "#ffffff", MainColor = "#1e1842", AccentColor = "#c50754", BackgroundColor = "#191335", OutlineColor = "#3c355d" },
	{ name = "GitHub", FontColor = "#c9d1d9", MainColor = "#161b22", AccentColor = "#58a6ff", BackgroundColor = "#0d1117", OutlineColor = "#30363d" },
	{ name = "Gruvbox", FontColor = "#ebdbb2", MainColor = "#3c3836", AccentColor = "#fb4934", BackgroundColor = "#282828", OutlineColor = "#504945" },
	{ name = "Jester", FontColor = "#ffffff", MainColor = "#242424", AccentColor = "#db4467", BackgroundColor = "#1c1c1c", OutlineColor = "#373737" },
	{ name = "Material", FontColor = "#eeffff", MainColor = "#212121", AccentColor = "#82aaff", BackgroundColor = "#151515", OutlineColor = "#424242" },
	{ name = "Matrix", FontColor = "#00ff41", MainColor = "#111111", AccentColor = "#00ff41", BackgroundColor = "#0d0d0d", OutlineColor = "#003b00" },
	{ name = "Mint", FontColor = "#ffffff", MainColor = "#242424", AccentColor = "#3db488", BackgroundColor = "#1c1c1c", OutlineColor = "#373737" },
	{ name = "Monokai", FontColor = "#f8f8f2", MainColor = "#272822", AccentColor = "#f92672", BackgroundColor = "#1e1f1c", OutlineColor = "#49483e" },
	{ name = "Nebula", FontColor = "#e0e0e0", MainColor = "#1b1442", AccentColor = "#b06ab3", BackgroundColor = "#0f0c29", OutlineColor = "#302b63" },
	{ name = "Nord", FontColor = "#eceff4", MainColor = "#3b4252", AccentColor = "#88c0d0", BackgroundColor = "#2e3440", OutlineColor = "#4c566a" },
	{ name = "Oceanic Next", FontColor = "#d8dee9", MainColor = "#1b2b34", AccentColor = "#6699cc", BackgroundColor = "#16232a", OutlineColor = "#343d46" },
	{ name = "One Dark", FontColor = "#abb2bf", MainColor = "#282c34", AccentColor = "#c678dd", BackgroundColor = "#21252b", OutlineColor = "#5c6370" },
	{ name = "Outrun", FontColor = "#00ffff", MainColor = "#1a0a3a", AccentColor = "#ff007f", BackgroundColor = "#0d0221", OutlineColor = "#2b1154" },
	{ name = "Quartz", FontColor = "#ffffff", MainColor = "#232330", AccentColor = "#426e87", BackgroundColor = "#1d1b26", OutlineColor = "#27232f" },
	{ name = "Rosé Pine", FontColor = "#e0def4", MainColor = "#1f1d2e", AccentColor = "#c4a7e7", BackgroundColor = "#191724", OutlineColor = "#26233a" },
	{ name = "Royal", FontColor = "#ffffff", MainColor = "#24243e", AccentColor = "#e94560", BackgroundColor = "#1a1a2e", OutlineColor = "#3a3a5a" },
	{ name = "Solarized", FontColor = "#839496", MainColor = "#073642", AccentColor = "#cb4b16", BackgroundColor = "#002b36", OutlineColor = "#586e75" },
	{ name = "Spotify", FontColor = "#ffffff", MainColor = "#181818", AccentColor = "#1db954", BackgroundColor = "#121212", OutlineColor = "#282828" },
	{ name = "Synthwave", FontColor = "#f0f0f0", MainColor = "#2b213a", AccentColor = "#f92aad", BackgroundColor = "#262335", OutlineColor = "#36274e" },
	{ name = "Tokyo Night", FontColor = "#ffffff", MainColor = "#191925", AccentColor = "#6759b3", BackgroundColor = "#16161f", OutlineColor = "#323232" },
	{ name = "Twitch", FontColor = "#efeff1", MainColor = "#18181b", AccentColor = "#9146ff", BackgroundColor = "#0e0e10", OutlineColor = "#303032" },
	{ name = "Ubuntu", FontColor = "#ffffff", MainColor = "#3e3e3e", AccentColor = "#e2581e", BackgroundColor = "#323232", OutlineColor = "#191919" },
	{ name = "Vampire", FontColor = "#ffb3c6", MainColor = "#24141c", AccentColor = "#ff3366", BackgroundColor = "#1a0f14", OutlineColor = "#3d1f2d" },
	{ name = "Vercel", FontColor = "#ededed", MainColor = "#111111", AccentColor = "#ffffff", BackgroundColor = "#000000", OutlineColor = "#333333" },
}

local ThemeManager = {
	Library = nil,
	Folder = "Onyx/Settings",
	CustomThemes = {},
	BuiltInThemes = {},
	DefaultTheme = { Type = "web", Name = "Default" },
}

for idx, theme in ipairs(BuiltInThemes) do
	theme.index = idx
	ThemeManager.BuiltInThemes[theme.name] = theme
end

local HttpService = game:GetService("HttpService")
local SettingsFolder = "Onyx/Settings"
local ThemeFolder = SettingsFolder .. "/Themes"
local DefaultThemeFile = SettingsFolder .. "/DefaultTheme.txt"
local CommunityRepo = "https://raw.githubusercontent.com/WhyMayko/Onyx/main/community/"

local function ensureFolder(path)
	local current = ""
	for part in tostring(path):gmatch("[^/\\]+") do
		current = current == "" and part or (current .. "/" .. part)
		if not isfolder(current) then
			makefolder(current)
		end
	end
end

local function fileName(name)
	return tostring(name or "Theme"):gsub("[^%w%s_%-]", "_") .. ".txt"
end

local function themePath(name)
	local textPath = ThemeFolder .. "/" .. fileName(name)
	local jsonPath
	if type(name) == "string" and not name:find('[<>:"/\\|%?%*%z]') then
		jsonPath = ThemeFolder .. "/" .. name .. ".json"
	end
	if jsonPath and isfile(jsonPath) then
		if isfile(textPath) then return false, "Multiple theme files match " .. name .. "!" end
		return jsonPath
	end
	return textPath
end

local function writeTable(path, data)
	local folder = tostring(path):match("^(.*)[/\\][^/\\]+$")
	ensureFolder(folder or SettingsFolder)

	local parts = {}
	for k, v in pairs(data) do
		local okKey, encodedKey = pcall(HttpService.JSONEncode, HttpService, tostring(k))
		if not okKey then
			return false, tostring(encodedKey)
		end
		local okVal, encodedVal = pcall(HttpService.JSONEncode, HttpService, v)
		if not okVal then
			return false, tostring(encodedVal)
		end
		parts[#parts + 1] = "\t" .. encodedKey .. ": " .. encodedVal
	end
	table.sort(parts)
	local encoded = #parts > 0 and ("{\n" .. table.concat(parts, ",\n") .. "\n}") or "{}"

	local okWrite, errWrite = pcall(writefile, path, encoded)
	if not okWrite then
		return false, tostring(errWrite)
	end
	return true
end

local function readTable(path)
	if not isfile(path) then
		return nil
	end

	local okRead, source = pcall(readfile, path)
	if not okRead or type(source) ~= "string" then
		assert(false, "ThemeManager readTable: file read failed for " .. path .. "!")
	end

	local ok, data = pcall(HttpService.JSONDecode, HttpService, source)
	if not ok then
		assert(false, "ThemeManager readTable: failed to decode JSON from " .. path .. "!")
	end

	if type(data) == "table" then
		return data
	end

	assert(false, "ThemeManager readTable: decoded JSON is not a table for " .. path .. "!")
end

local function readNamedTheme(name)
	local path, err = themePath(name)
	if not path then return false, err end
	local data = readTable(path)
	if path:match("%.txt$") and data and data.name and data.name ~= name then
		return false, "Theme filename conflicts with " .. tostring(data.name) .. "!"
	end
	return data
end

local function readLegacyDefaultName()
	local path = ThemeFolder .. "/default.txt"
	if not isfile(path) then return nil end
	local okRead, source = pcall(readfile, path)
	assert(okRead and type(source) == "string", "ThemeManager: failed to read " .. path .. "!")
	if source:match("^%s*[%{%[]") then return nil end
	local name = source:match("^%s*(.-)%s*$")
	if name == "" then return nil end
	return name
end

local function colorToHex(color, alpha)
	if not color or typeof(color) ~= "Color3" then
		return nil
	end

	local r = math.floor(color.R * 255 + 0.5)
	local g = math.floor(color.G * 255 + 0.5)
	local b = math.floor(color.B * 255 + 0.5)

	if alpha and alpha > 0 then
		local a = math.floor((1 - alpha) * 255 + 0.5)
		return string.format("#%02x%02x%02x%02x", r, g, b, a)
	end

	return string.format("#%02x%02x%02x", r, g, b)
end

local function hexToColor3(hex)
	if typeof(hex) == "Color3" then
		return hex
	end

	if type(hex) ~= "string" then
		return nil
	end

	hex = hex:gsub("#", "")
	if (#hex ~= 6 and #hex ~= 8) or not hex:match("^%x+$") then
		return nil
	end

	local r = tonumber(hex:sub(1, 2), 16)
	local g = tonumber(hex:sub(3, 4), 16)
	local b = tonumber(hex:sub(5, 6), 16)

	if not r or not g or not b then
		return nil
	end

	return Color3.fromRGB(r, g, b)
end

local function validateTheme(data)
	if data.BackgroundImage ~= nil and type(data.BackgroundImage) ~= "string" and type(data.BackgroundImage) ~= "number" then
		return false, "Invalid theme background image!"
	end
	for _, list in ipairs({ ThemeFields, ExtraColorFields }) do
		for _, field in ipairs(list) do
			if data[field] ~= nil and not hexToColor3(data[field]) then
				return false, "Invalid theme color: " .. field .. "!"
			end
		end
	end
	return true
end

local function currentThemeSnapshot(Library, name)
	local theme = { name = name }
	local window = Library.ActiveWindow
	local current = window and window:GetTheme() or {}

	theme.BackgroundColor = colorToHex(current.Background)
	theme.MainColor = colorToHex(current.Main)
	theme.AccentColor = colorToHex(current.Accent)
	theme.OutlineColor = colorToHex(current.Outline)
	theme.FontColor = colorToHex(current.Text)
	theme.Outline2 = colorToHex(current.Outline2)
	theme.Surface2 = colorToHex(current.Surface2)
	theme.Muted = colorToHex(current.Muted)
	theme.DimText = colorToHex(current.DimText)
	theme.PopupHover = colorToHex(current.PopupHover)
	theme.Bottombar = colorToHex(current.Bottombar)
	theme.BottombarBorder = colorToHex(current.BottombarBorder)
	theme.FooterText = colorToHex(current.FooterText)
	theme.Transparency = window and window:GetTransparency() or 1
	theme.CornerRadius = window and window:GetCornerRadius() or 4
	theme.BackgroundImage = window and window.BackgroundImageSource or nil

	return theme
end

function ThemeManager:SetLibrary(library)
	self.Library = library
end

function ThemeManager:SetFolder(folder)
	assert(type(folder) == "string", "ThemeManager folder must be a string!")
	folder = folder:gsub("\\", "/"):gsub("/+$", "")
	assert(folder ~= "", "ThemeManager folder is required!")
	SettingsFolder = folder
	ThemeFolder = SettingsFolder .. "/Themes"
	DefaultThemeFile = SettingsFolder .. "/DefaultTheme.txt"
	ensureFolder(ThemeFolder)
	self.Folder = folder
end

local function luminance(color)
	local function linear(channel)
		if channel <= 0.03928 then return channel / 12.92 end
		return ((channel + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * linear(color.R) + 0.7152 * linear(color.G) + 0.0722 * linear(color.B)
end

function ThemeManager:GetContrastReport()
	local options = self.Library and self.Library.Options
	if not options or not options.FontColor or not options.BackgroundColor or not options.MainColor then
		return { Ratio = math.huge, PairName = "", Passes = true }
	end
	local font = luminance(options.FontColor:Get())
	local worst, pair = math.huge, ""
	for _, surface in ipairs({ { "font color vs. background color", options.BackgroundColor:Get() }, { "font color vs. main color", options.MainColor:Get() } }) do
		local value = luminance(surface[2])
		local ratio = (math.max(font, value) + 0.05) / (math.min(font, value) + 0.05)
		if ratio < worst then worst, pair = ratio, surface[1] end
	end
	return { Ratio = worst, PairName = pair, Passes = worst >= 4.5 }
end

function ThemeManager:UpdateContrastWarning()
	local label = self.ContrastLabel
	if not label or label.Widget.destroyed then return end
	local report = self:GetContrastReport()
	if report.Passes then
		label:SetColor(nil)
		label:SetText(string.format("Contrast check: good (%.1f:1)", report.Ratio))
	else
		local lib = self.Library
		local red = (lib and lib.Scheme) and lib.Scheme.RedColor or Color3.fromRGB(255, 50, 50)
		label:SetColor(red)
		label:SetText(string.format("Low contrast (%.1f:1) between %s. Aim for at least 4.5:1.", report.Ratio, report.PairName))
		if not self.ContrastWasPoor then
			lib:Notify({ Title = "Low contrast theme", Description = string.format("Text may be hard to read (%.1f:1).", report.Ratio), Time = 10 })
		end
	end
	self.ContrastWasPoor = not report.Passes
end

function ThemeManager:ThemeUpdate()
	local Library = self.Library
	if not Library then
		return
	end

	local theme = {}

	for _, field in ipairs(ThemeFields) do
		local option = Library.Options[field]
		if option and option.Get then
			theme[field] = option:Get()
		end
	end

	if Library.ActiveWindow then
		Library.ActiveWindow:SetTheme(theme)
	end
	self:UpdateContrastWarning()
end

function ThemeManager:ApplyTheme(name, themeType)
	if type(name) ~= "string" or name == "" then return false, "Theme name is required!" end
	local data, loaded

	if themeType == "web" then
		data = self.BuiltInThemes[name]
	else
		data = self.CustomThemes[name]
		if not data then
			local err
			data, err = readNamedTheme(name)
			if data == false then return false, err end
			loaded = data ~= nil
		end
		if not data and themeType ~= "local" and themeType ~= "custom" then data = self.BuiltInThemes[name] end
	end

	if not data then return false, "Theme not found!" end
	local ok, err = self:ApplyThemeData(data)
	if ok and loaded then self.CustomThemes[name] = data end
	return ok, err
end

function ThemeManager:ApplyThemeData(data)
	local Library = self.Library
	if not Library then return false, "Library is not set!" end
	if type(data) ~= "table" then return false, "Invalid theme data!" end
	local valid, err = validateTheme(data)
	if not valid then return false, err end

	self._applyingTheme = true
	local okApply, applyErr = pcall(function()
		if Library.ActiveWindow then
			Library.ActiveWindow:SetTheme(data)
		end

		for _, field in ipairs(ThemeFields) do
			local option = Library.Options[field]
			local color = hexToColor3(data[field])
			if option and option.SetValueRGB and color then
				option:SetValueRGB(color)
			end
		end

		local win = Library.ActiveWindow
		if win then
			if data.BackgroundImage ~= nil then
				win:SetBackgroundImage(data.BackgroundImage)
				local bgOption = Library.Options.BackgroundImage
				if bgOption and bgOption.SetValue then bgOption:SetValue(tostring(data.BackgroundImage)) end
			end
			local transparency = tonumber(data.Transparency)
			if transparency then
				win:SetTransparency(math.max(0.1, math.min(1, transparency)))
			end
			if tonumber(data.CornerRadius) then
				win:SetCornerRadius(data.CornerRadius)
			end
			if data.WindowIcon ~= nil then
				win:SetIconUrl(data.WindowIcon)
			end
			if type(data.WindowTitle) == "string" and data.WindowTitle ~= "" then
				win.Title = data.WindowTitle
			end
			if type(data.WindowFooter) == "string" then
				win.Footer = data.WindowFooter
			end
		end
	end)
	self._applyingTheme = false
	if not okApply then
		assert(false, tostring(applyErr))
	end
	self:UpdateContrastWarning()
	return true
end

function ThemeManager:SaveCustomTheme(name, overrideData)
	local Library = self.Library

	if not Library and type(overrideData) ~= "table" then
		return false, "Library is not set!"
	end

	if type(name) ~= "string" or name:match("^%s*$") then
		return false, "Theme name cannot be empty!"
	end

	local theme
	if type(overrideData) == "table" then
		theme = {}
		for key, value in pairs(overrideData) do theme[key] = value end
		theme.name = name
	else
		local existingTheme = self.CustomThemes[name] or {}
		theme = currentThemeSnapshot(Library, name)

		theme.WindowIcon = existingTheme.WindowIcon or (Library.ActiveWindow and Library.ActiveWindow.IconUrl)
		theme.WindowTitle = existingTheme.WindowTitle
		theme.WindowFooter = existingTheme.WindowFooter

		for _, field in ipairs(ThemeFields) do
			local option = Library.Options[field]
			if option and option.Get then
				theme[field] = colorToHex(option:Get()) or theme[field]
			end
		end
	end

	local path, pathError = themePath(name)
	if not path then return false, pathError end
	if isfile(path) then
		local existing, err = readNamedTheme(name)
		if existing == false then return false, err end
	end
	local valid, reason = validateTheme(theme)
	if not valid then return false, reason end
	local ok, err = writeTable(path, theme)
	if not ok then
		return false, err
	end
	self.CustomThemes[name] = theme

	return true
end

function ThemeManager:Delete(name)
	if type(name) ~= "string" or name == "" then return false, "Theme name is required!" end
	local path, pathError = themePath(name)
	if not path then return false, pathError end
	if isfile(path) then
		local existing, err = readNamedTheme(name)
		if existing == false then return false, err end
		local ok, delErr = pcall(delfile, path)
		if not ok then return false, tostring(delErr) end
	end
	self.CustomThemes[name] = nil
	if self.DefaultTheme.Type == "local" and self.DefaultTheme.Name == name then
		local ok, err = self:SaveDefault("Default", "web")
		if not ok then return false, "Theme deleted, but default could not be updated: " .. tostring(err) .. "!" end
	end
	return true
end

function ThemeManager:ReloadCustomThemes()
	ensureFolder(ThemeFolder)
	local fresh = {}

	for _, path in ipairs(listfiles(ThemeFolder) or {}) do
		local pathText = tostring(path)
		local baseName = pathText:match("([^/\\]+)$") or pathText
		local jsonName = baseName:match("^(.*)%.json$")
		if baseName:match("%.txt$") or jsonName then
			if baseName:lower() == "default.txt" then
				local okRead, raw = pcall(readfile, pathText)
				if okRead and type(raw) == "string" and not raw:match("^%s*[%{%[]") then
					continue
				end
			end
			local data = readTable(pathText)
			if not data then
				assert(false, "ThemeManager: theme file disappeared: " .. pathText .. "!")
			end
			if jsonName then
				data.name = jsonName
			end
			if data.name then
				local resolved, err = themePath(data.name)
				assert(resolved, "ThemeManager: " .. tostring(err) .. "!")
				fresh[data.name] = data
			end
		end
	end

	self.CustomThemes = fresh
	local names = {}

	for name in pairs(self.CustomThemes) do
		names[#names + 1] = name
	end

	table.sort(names)
	return names
end

function ThemeManager:GetDefaultTheme()
	local saved = readTable(DefaultThemeFile)
	if saved and saved.Type and saved.Name then
		self.DefaultTheme = saved
	elseif not saved then
		local legacy = readLegacyDefaultName()
		if legacy then
			self:ReloadCustomThemes()
			if self.CustomThemes[legacy] then
				self.DefaultTheme = { Type = "local", Name = legacy }
			elseif self.BuiltInThemes[legacy] then
				self.DefaultTheme = { Type = "web", Name = legacy }
			else
				assert(false, "ThemeManager: original default theme not found: " .. legacy .. "!")
			end
		end
	end

	local themeType = self.DefaultTheme.Type or "web"
	local themeName = self.DefaultTheme.Name or "Default"

	if themeType == "custom" then
		themeType = "local"
	end

	if themeType == "web" then
		if not self.BuiltInThemes[themeName] then
			themeName = "Default"
		end
	elseif themeType == "local" then
		self:ReloadCustomThemes()
		if not self.CustomThemes[themeName] then
			self:ResetDefault()
			themeType = "web"
			themeName = "Default"
		end
	else
		themeType = "web"
		themeName = "Default"
	end

	return themeType, themeName
end

function ThemeManager:LoadDefault()
	local themeType, themeName = self:GetDefaultTheme()
	self:ApplyTheme(themeName, themeType)
end

function ThemeManager:SaveDefault(name, themeType)
	local resolvedType = themeType == "custom" and "local" or (themeType or (self.CustomThemes[name] and "local" or "web"))
	local resolvedName = name or "Default"

	if resolvedType == "web" and not self.BuiltInThemes[resolvedName] then
		return false, "Web theme not found!"
	end
	if resolvedType == "local" and not self.CustomThemes[resolvedName] then
		self:ReloadCustomThemes()
		if not self.CustomThemes[resolvedName] then
			return false, "Local theme not found!"
		end
	end

	local theme = {
		Type = resolvedType,
		Name = resolvedName,
	}
	local ok, err = writeTable(DefaultThemeFile, theme)
	if not ok then return false, err end
	self.DefaultTheme = theme
	return true
end

function ThemeManager:ResetDefault()
	local ok, err = self:SaveDefault("Default", "web")
	if not ok then return false, err end
	self:ApplyTheme("Default", "web")
	return true, "web", "Default"
end

function ThemeManager:CreateGroupBox(tab, iconName)
	assert(tab, "ThemeManager:CreateGroupBox requires a Tab!")
	return tab:AddLeftGroupbox("Themes", iconName or "palette")
end

function ThemeManager:CreateThemeManager(groupbox)
	local Library = self.Library
	assert(Library, "ThemeManager: call SetLibrary first!")

	ensureFolder(ThemeFolder)

	local function resetDefaultTheme()
		local ok, err = self:ResetDefault()
		if not ok then
			Library:Notify("Failed to reset default theme: " .. tostring(err), 4)
			return
		end
		self._applyingTheme = true
		if Library.Options.ThemeManager_ThemeList then
			Library.Options.ThemeManager_ThemeList:SetValue("Default")
		end
		if Library.Options.ThemeManager_CustomThemeList then
			Library.Options.ThemeManager_CustomThemeList:SetValue(nil)
		end
		self._applyingTheme = false

		Library:Notify("Reset default theme to Onyx Default.", 4)
	end

	local function refreshCustomThemeList()
		if Library.Options.ThemeManager_CustomThemeList then
			Library.Options.ThemeManager_CustomThemeList:SetValues(self:ReloadCustomThemes())
			Library.Options.ThemeManager_CustomThemeList:SetValue(nil)
		end
	end

	local function saveTheme(name, overwrite, refreshAfter)
		local function save()
			local ok, err = self:SaveCustomTheme(name)
			if not ok then
				Library:Notify("Failed to save theme: " .. tostring(err), 4)
				return
			end
			Library:Notify(string.format(overwrite and "Overwrote theme %q" or "Created theme %q", name), 4)
			if refreshAfter ~= false and not overwrite then refreshCustomThemeList() end
			if refreshAfter == true then refreshCustomThemeList() end
		end
		local report = self:GetContrastReport()
		if report.Passes then return save() end
		Library.ActiveWindow:AddDialog({
			Title = "Low contrast theme",
			Description = string.format("Contrast is %.1f:1 for %s. Save anyway?", report.Ratio, report.PairName),
			FooterButtons = {
				Cancel = { Title = "Cancel", Order = 1 },
				Save = { Title = "Save anyway", Variant = "Primary", Order = 2, Callback = save },
			},
		})
	end

	local function refreshDefaultLabel()
		if self.DefaultThemeLabel then
			local _, defName = self:GetDefaultTheme()
			self.DefaultThemeLabel:SetText("Current default theme: " .. tostring(defName or "Default"))
		end
	end

	local scheme = Library.Scheme
	local defaultTheme = self.BuiltInThemes.Default
	local function schemeColor(field, fallbackHex)
		local color = scheme and scheme[field]
		if typeof(color) == "Color3" then
			return color
		end
		return hexToColor3(defaultTheme[field] or fallbackHex)
	end

	groupbox:AddLabel("Background color"):AddColorPicker("BackgroundColor", { Default = schemeColor("BackgroundColor", "#0f0f0f") })
	groupbox:AddLabel("Main color"):AddColorPicker("MainColor", { Default = schemeColor("MainColor", "#191919") })
	groupbox:AddLabel("Accent color"):AddColorPicker("AccentColor", { Default = schemeColor("AccentColor", "#7d55ff") })
	groupbox:AddLabel("Outline color"):AddColorPicker("OutlineColor", { Default = schemeColor("OutlineColor", "#282828") })
	groupbox:AddLabel("Font color"):AddColorPicker("FontColor", { Default = schemeColor("FontColor", "#ffffff") })
	self.ContrastLabel = groupbox:AddLabel({ Text = "Contrast check: n/a", DoesWrap = true })

	groupbox:AddInput("BackgroundImage", {
		Text = "Background Image",
		Default = "",
		Finished = true,
		ClearTextOnFocus = false,
		ClearTextOnBlur = false,
		Callback = function(value)
			if not self._applyingTheme then
				Library:SetBackgroundImage(value)
			end
		end,
	})

	local themeNames = {}
	for name in pairs(self.BuiltInThemes) do
		themeNames[#themeNames + 1] = name
	end
	table.sort(themeNames, function(a, b)
		return (self.BuiltInThemes[a].index or 99) < (self.BuiltInThemes[b].index or 99)
	end)

	groupbox:AddDivider()

	local function formatBuiltInTheme(value)
		if value ~= nil and value ~= "Default" and self.DefaultTheme and self.DefaultTheme.Type == "web" and value == self.DefaultTheme.Name then
			return tostring(value) .. " (default)"
		end
		return value
	end

	groupbox:AddDropdown("ThemeManager_ThemeList", {
		Text = "Theme list",
		Values = themeNames,
		Default = themeNames[1],
		FormatDisplayValue = formatBuiltInTheme,
		FormatListValue = formatBuiltInTheme,
	})

	groupbox:AddButton("Set as default", function()
		local themeName = Library.Options.ThemeManager_ThemeList.Value
		if not themeName then
			Library:Notify("No theme selected!", 4)
			return
		end
		local ok, err = self:SaveDefault(themeName, "web")
		if not ok then
			Library:Notify("Failed to set default theme: " .. tostring(err), 4)
			return
		end
		Library:Notify(string.format("Set default theme to %q", tostring(themeName)), 4)
		refreshDefaultLabel()
	end)

	if Library.Options.ThemeManager_ThemeList then
		Library.Options.ThemeManager_ThemeList:OnChanged(function()
			if self._applyingTheme then
				return
			end
			local themeName = Library.Options.ThemeManager_ThemeList.Value
			if not themeName then
				return
			end
			if Library.Options.ThemeManager_CustomThemeList then
				Library.Options.ThemeManager_CustomThemeList:SetValue(nil)
			end
			local ok, err = self:ApplyTheme(themeName, "web")
			if not ok then
				Library:Notify("Failed to apply theme: " .. tostring(err), 4)
			end
		end)
	end

	groupbox:AddDivider()

	groupbox:AddInput("ThemeManager_CustomThemeName", {
		Text = "Custom theme name",
	})

	groupbox:AddButton("Create theme", function()
		local name = Library.Options.ThemeManager_CustomThemeName.Value

		if type(name) ~= "string" or name:match("^%s*$") then
			Library:Notify("Invalid theme name (empty)!", 4)
			return
		end

		local path, pathError = themePath(name)
		if not path then Library:Notify(pathError, 4); return end
		if not isfile(path) then return saveTheme(name, false) end
		local existing, err = readNamedTheme(name)
		if existing == false then
			Library:Notify(err, 4)
			return
		end
		Library.ActiveWindow:AddDialog({
			Title = "Theme already exists",
			Description = string.format("Overwrite theme %q?", name),
			FooterButtons = {
				Cancel = { Title = "Cancel", Order = 1 },
				Overwrite = { Title = "Overwrite", Variant = "Primary", Order = 2, Callback = function() saveTheme(name, true, true) end },
			},
		})
	end)

	groupbox:AddDivider()

	local function formatCustomTheme(value)
		if value ~= nil and self.DefaultTheme and self.DefaultTheme.Type == "local" and value == self.DefaultTheme.Name then
			return tostring(value) .. " (default)"
		end
		return value
	end

	groupbox:AddDropdown("ThemeManager_CustomThemeList", {
		Text = "Custom themes",
		Values = self:ReloadCustomThemes(),
		AllowNull = true,
		FormatDisplayValue = formatCustomTheme,
		FormatListValue = formatCustomTheme,
	})

	groupbox:AddButton("Load theme", function()
		local name = Library.Options.ThemeManager_CustomThemeList.Value
		if name then
			local ok, err = self:ApplyTheme(name, "local")
			if not ok then
				Library:Notify("Failed to load theme: " .. tostring(err), 4)
				return
			end
			if Library.Options.ThemeManager_ThemeList then
				self._applyingTheme = true
				Library.Options.ThemeManager_ThemeList:SetValue(nil)
				self._applyingTheme = false
			end
			Library:Notify(string.format("Loaded theme %q", name), 4)
		end
	end)

	groupbox:AddButton("Overwrite theme", function()
		local name = Library.Options.ThemeManager_CustomThemeList.Value
		if name then
			saveTheme(name, true)
		end
	end)

	groupbox:AddButton({
		Text = "Delete theme",
		DoubleClick = true,
		Func = function()
			local name = Library.Options.ThemeManager_CustomThemeList.Value
			if not name then
				return
			end

			local ok, err = self:Delete(name)
			if not ok then
				Library:Notify("Failed to delete theme: " .. tostring(err), 4)
				return
			end

			Library:Notify(string.format("Deleted theme %q", name), 4)
			refreshCustomThemeList()
			refreshDefaultLabel()
		end
	})

	groupbox:AddButton("Refresh list", function()
		refreshCustomThemeList()
	end)

	groupbox:AddButton("Set as default", function()
		local name = Library.Options.ThemeManager_CustomThemeList.Value
		if not name then
			Library:Notify("No custom theme selected", 4)
			return
		end

		local ok, err = self:SaveDefault(name, "local")
		if not ok then
			Library:Notify("Failed to set default theme: " .. tostring(err), 4)
			return
		end
		Library:Notify(string.format("Set default local theme to %q", name), 4)
		refreshDefaultLabel()
	end)

	groupbox:AddButton("Reset default", function()
		resetDefaultTheme()
		refreshDefaultLabel()
	end)

	self.DefaultThemeLabel = groupbox:AddLabel("Current default theme: ...", true)

	groupbox:AddDivider()

	groupbox:AddInput("ThemeManager_ThemeJSON", {
		Text = "Theme JSON",
	})

	groupbox:AddButton("Import theme", function()
		local raw = Library.Options.ThemeManager_ThemeJSON and Library.Options.ThemeManager_ThemeJSON.Value or ""
		if raw:gsub("%s+", "") == "" then
			Library:Notify("Theme JSON cannot be empty", 4)
			return
		end
		local ok, err = self:LoadJSON(raw)
		if not ok then
			Library:Notify("Failed to import theme: " .. tostring(err), 4)
			return
		end
		Library:Notify("Successfully imported theme", 4)
	end)

	groupbox:AddButton("Export current theme", function()
		local encoded, ok, err = self:SaveJSON()
		if not ok then
			Library:Notify("Failed to export theme: " .. tostring(err), 4)
			return
		end
		if Library.Options.ThemeManager_ThemeJSON then
			Library.Options.ThemeManager_ThemeJSON:SetValue(encoded)
		end
		if setclipboard then
			pcall(setclipboard, encoded)
			Library:Notify("Copied theme to clipboard", 4)
		end
	end)

	local function updateTheme()
		if self._applyingTheme then
			return
		end
		self:ThemeUpdate()
	end

	for _, field in ipairs({ "BackgroundColor", "MainColor", "AccentColor", "OutlineColor", "FontColor" }) do
		if Library.Options[field] then
			Library.Options[field]:OnChanged(updateTheme)
		end
	end

	local themeType, themeName = self:GetDefaultTheme()
	if themeName then
		self:ApplyTheme(themeName, themeType)
		self._applyingTheme = true
		if themeType == "local" or themeType == "custom" then
			if Library.Options.ThemeManager_CustomThemeList then
				Library.Options.ThemeManager_CustomThemeList:SetValue(themeName)
			end
			if Library.Options.ThemeManager_ThemeList then
				Library.Options.ThemeManager_ThemeList:SetValue(nil)
			end
		else
			if Library.Options.ThemeManager_ThemeList then
				Library.Options.ThemeManager_ThemeList:SetValue(themeName)
			end
			if Library.Options.ThemeManager_CustomThemeList then
				Library.Options.ThemeManager_CustomThemeList:SetValue(nil)
			end
		end
		self._applyingTheme = false
	end
	refreshDefaultLabel()
	return groupbox
end

function ThemeManager:ApplyToTab(tab, iconName)
	return self:CreateThemeManager(self:CreateGroupBox(tab, iconName))
end

function ThemeManager:ApplyToGroupbox(groupbox)
	return self:CreateThemeManager(groupbox)
end

function ThemeManager:Add(name, data)
	if type(name) ~= "string" or name == "" then
		return false, "Theme name is required!"
	end
	if type(data) == "table" then
		return self:SaveCustomTheme(name, data)
	end
	local localData = self.CustomThemes[name]
	if not localData then
		local err
		localData, err = readNamedTheme(name)
		if localData == false then return false, err end
	end
	if localData then
		self.CustomThemes[name] = localData
		return self:ApplyTheme(name, "local")
	end
	if self.BuiltInThemes[name] then
		return self:ApplyTheme(name, "web")
	end
	local url = CommunityRepo .. "themes/" .. tostring(name) .. ".txt"
	local ok, source = pcall(game.HttpGet, game, url)
	if ok and type(source) == "string" and source ~= "" then
		local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, source)
		if okDec and type(decoded) == "table" then
			decoded.name = decoded.name or name
			local saved, err = self:SaveCustomTheme(name, decoded)
			if not saved then return false, err end
			return self:ApplyTheme(name, "local")
		end
	end
	return false, "Theme not found!"
end

function ThemeManager:BuildFolderTree()
	ensureFolder(SettingsFolder)
	ensureFolder(ThemeFolder)
end

function ThemeManager:CheckFolderTree()
	if not isfolder(SettingsFolder) or not isfolder(ThemeFolder) then
		self:BuildFolderTree()
	end
end

function ThemeManager:GetPaths()
	return { SettingsFolder, ThemeFolder }
end

function ThemeManager:GetCustomTheme(file)
	if not file or file == "" then return nil end
	local clean = tostring(file):gsub("%.txt$", ""):gsub("%.json$", "")
	if self.CustomThemes[clean] then return self.CustomThemes[clean] end
	return readNamedTheme(clean)
end

function ThemeManager:SetDefaultTheme(theme)
	local defaultTheme
	if type(theme) == "table" and theme.Type == nil and theme.Name == nil then
		if not self.Library then return false, "Library is not set!" end
		local valid, err = validateTheme(theme)
		if not valid then return false, err end
		local previous = self.BuiltInThemes.Default
		local updated = {}
		for key, value in pairs(previous) do updated[key] = value end
		for _, list in ipairs({ ThemeFields, ExtraColorFields }) do
			for _, field in ipairs(list) do
				if theme[field] ~= nil then updated[field] = colorToHex(hexToColor3(theme[field])) end
			end
		end
		if theme.BackgroundImage ~= nil then updated.BackgroundImage = theme.BackgroundImage end
		self.BuiltInThemes.Default = updated
		local applied, reason = self:ApplyTheme("Default", "web")
		if not applied then self.BuiltInThemes.Default = previous; return false, reason end
		return true
	elseif type(theme) == "table" then
		if type(theme.Type) ~= "string" or type(theme.Name) ~= "string" then return false, "Invalid default theme!" end
		defaultTheme = theme
	elseif type(theme) == "string" then
		defaultTheme = { Type = self.CustomThemes[theme] and "local" or "web", Name = theme }
	else
		return false, "Invalid default theme!"
	end
	local ok, err = writeTable(DefaultThemeFile, defaultTheme)
	if not ok then return false, err end
	self.DefaultTheme = defaultTheme
	return true
end

function ThemeManager:DeleteDefaultTheme()
	if readLegacyDefaultName() then return self:SaveDefault("Default", "web") end
	if type(delfile) == "function" and isfile(DefaultThemeFile) then
		local ok, err = pcall(delfile, DefaultThemeFile)
		if not ok then return false, tostring(err) end
	end
	self.DefaultTheme = { Type = "web", Name = "Default" }
	return true
end

function ThemeManager:SaveJSON(name)
	local theme
	if name ~= nil then
		theme = self.CustomThemes[name] or self.BuiltInThemes[name]
		if not theme then return "", false, "Theme not found!" end
	else
		local library = self.Library
		if not library or not library.ActiveWindow then return "", false, "Window is not set!" end
		theme = currentThemeSnapshot(library)
		for _, field in ipairs(ThemeFields) do
			local option = library.Options[field]
			if option and option.Get then theme[field] = colorToHex(option:Get()) or theme[field] end
		end
	end
	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, theme)
	if not ok then return "", false, tostring(encoded) end
	return encoded, true
end

function ThemeManager:LoadJSON(jsonStr)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, jsonStr)
	if not ok or type(data) ~= "table" then return false, "Invalid JSON!" end
	if not self.Library then return false, "Library is not set!" end
	local valid, err = validateTheme(data)
	if not valid then return false, err end
	local okApply, applyErr = self:ApplyThemeData(data)
	if not okApply then return false, applyErr end
	local name = data.name or "Imported"
	self.CustomThemes[name] = data
	return true
end

_G.Onyx = _G.Onyx or {}
_G.Onyx["addons/ThemeManager.lua"] = ThemeManager
_G.Onyx.ThemeManager = ThemeManager

if type(getgenv) == "function" then
	getgenv().ObsidianThemeManager = ThemeManager
end

_G.community = _G.community or {}

_G.community.loadTheme = function(name)
	if type(name) ~= "string" or name == "" then
		warn("community.loadTheme: name is required!")
		return
	end
	task.spawn(function()
		local url = CommunityRepo .. "themes/" .. tostring(name) .. ".txt"
		local ok, source = pcall(game.HttpGet, game, url)
		if not ok or type(source) ~= "string" or source == "" then
			warn("community.loadTheme: failed to download '" .. name .. "'!")
			return
		end
		local okDec, data = pcall(HttpService.JSONDecode, HttpService, source)
		if not okDec or type(data) ~= "table" then
			warn("community.loadTheme: invalid theme data!")
			return
		end
		local valid, reason = validateTheme(data)
		if not valid then
			warn("community.loadTheme: " .. reason)
			return
		end
		local saved, err = ThemeManager:SaveCustomTheme(name, data)
		if not saved then
			warn("community.loadTheme: failed to save file: " .. tostring(err))
			return
		end
		local applied, applyErr = ThemeManager:ApplyTheme(name, "local")
		if not applied then warn("community.loadTheme: " .. tostring(applyErr)) end
	end)
end

return ThemeManager
