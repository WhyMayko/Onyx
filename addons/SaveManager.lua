local SaveManager = {
	Library = nil,
	Folder = "Onyx/Settings",
	SubFolder = "",
	_data = {},
	_ignore = {},
	_allowed = nil,
	_autoload = "",
}
SaveManager.Ignore = SaveManager._ignore

local SettingsFolder = "Onyx/Settings"
local ConfigFolder = SettingsFolder .. "/Configs"
local DefaultConfigFile = SettingsFolder .. "/DefaultConfig.txt"
local CommunityRepo = "https://raw.githubusercontent.com/WhyMayko/Onyx/main/community/"
local SubFolder

local HttpService = game:GetService("HttpService")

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
	return tostring(name or "Config"):gsub("[^%w%s_%-]", "_") .. ".txt"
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
		return nil, "Failed to read config file " .. tostring(path) .. "!"
	end

	local okDec, data = pcall(HttpService.JSONDecode, HttpService, source)
	if not okDec or type(data) ~= "table" then
		return nil, "Failed to decode JSON from " .. tostring(path) .. "!"
	end
	return data
end

function SaveManager:SetLibrary(library)
	self.Library = library
	self:IgnoreThemeSettings()
end

function SaveManager:SetFolder(folder)
	assert(type(folder) == "string", "SaveManager folder must be a string!")
	folder = folder:gsub("\\", "/"):gsub("/+$", "")
	assert(folder ~= "", "SaveManager folder is required!")
	SettingsFolder = folder
	self.Folder = folder
	local root = SubFolder and (SettingsFolder .. "/" .. SubFolder) or SettingsFolder
	ConfigFolder = root .. "/Configs"
	DefaultConfigFile = root .. "/DefaultConfig.txt"
	self:BuildFolderTree()
end

function SaveManager:SetSubFolder(folder)
	folder = tostring(folder or ""):gsub("\\", "/"):gsub("^/+", ""):gsub("/+$", "")
	assert(not folder:find("%.%."), "SaveManager SubFolder cannot contain '..'!")
	self.SubFolder = folder
	SubFolder = folder ~= "" and folder or nil
	local root = SubFolder and (SettingsFolder .. "/" .. SubFolder) or SettingsFolder
	ConfigFolder = root .. "/Configs"
	DefaultConfigFile = root .. "/DefaultConfig.txt"
	self:BuildFolderTree()
end

function SaveManager:SetLoadingOrder(enabled, order)
	self.UseLoadingOrder = enabled == true
	self.LoadingOrder = type(order) == "table" and order or self.LoadingOrder
end

function SaveManager:SetIgnoreIndexes(indexes)
	assert(type(indexes) == "table", "Indexes must be a table!")
	for _, index in ipairs(indexes) do
		self._ignore[index] = true
	end
end

function SaveManager:SetAllowedIndexes(indexes)
	assert(type(indexes) == "table", "Indexes must be a table!")
	self._allowed = {}

	for _, index in ipairs(indexes) do
		self._allowed[index] = true
	end
end

function SaveManager:IsAllowedIndex(index)
	if self._ignore[index] then
		return false
	end

	if self._allowed and not self._allowed[index] then
		return false
	end

	return true
end

function SaveManager:IgnoreThemeSettings()
	local indexes = {
		"BackgroundColor",
		"MainColor",
		"AccentColor",
		"OutlineColor",
		"Outline2",
		"Surface2",
		"Muted",
		"DimText",
		"PopupHover",
		"FontColor",
		"FontFace",
		"BackgroundImage",
		"ThemeManager_Transparency",
		"ThemeManager_CornerRadius",
		"ThemeManager_ThemeList",
		"ThemeManager_CustomThemeName",
		"ThemeManager_CustomThemeList",
		"ThemeManager_CustomThemesList",
		"ThemeManager_SaveCustomTheme",
		"ThemeManager_ThemeJSON",
		"UICornerSlider",
		"CornerRadius",
		"DPIDropdown",
		"NotificationSide",
		"StartMinimized",
		"KeybindMenuOpen",
		"InputBlock",
		"MenuKeybind",
		"SaveManager_ConfigName",
		"SaveManager_ConfigList",
		"SaveManager_JSON",
	}

	self:SetIgnoreIndexes(indexes)
end

local _configurableTypes = {
	Toggle = true,
	Slider = true,
	Dropdown = true,
	ColorPicker = true,
	KeyPicker = true,
	Keybind = true,
	Input = true,
}

local function collectData(self)
	local Library = self.Library
	local data = {}
	if not Library then
		return data
	end
	for index, option in pairs(Library.Options) do
		if self:IsAllowedIndex(index) and option.Get and _configurableTypes[option.Type] then
			if option.Type == "KeyPicker" or option.Type == "Keybind" then
				local toggled
				if option.Mode == "Toggle" then
					toggled = option:GetState()
				end
				data[index] = {
					Key = option:Get(),
					Mode = option.Mode,
					Modifiers = option.Modifiers,
					Toggled = toggled,
				}
			elseif option.Type == "ColorPicker" then
				local color, trans = option:Get()
				data[index] = { color.R, color.G, color.B, trans or 0 }
			else
				data[index] = { option:Get() }
			end
		end
	end

	for index, toggle in pairs(Library.Toggles) do
		if self:IsAllowedIndex(index) and toggle.Get and _configurableTypes[toggle.Type] then
			data[index] = { toggle:Get() }
		end
	end
	return data
end

function SaveManager:Save(name, overrideData)
	if not self.Library and type(overrideData) ~= "table" then
		return false, "Library is not set!"
	end

	if type(name) ~= "string" or name:match("^%s*$") then
		return false, "Config name cannot be empty!"
	end
	if name:lower() == "autoload" then
		return false, "Config name 'autoload' is reserved!"
	end

	local target = fileName(name)
	for existingName in pairs(self._data) do
		if existingName ~= name and fileName(existingName) == target then
			return false, "Config filename conflicts with " .. tostring(existingName) .. "!"
		end
	end
	if target ~= name .. ".txt" and self._data[name] == nil and isfile(ConfigFolder .. "/" .. target) then
		return false, "Config filename conflicts with an existing file!"
	end

	local data = type(overrideData) == "table" and overrideData or collectData(self)

	local ok, err = writeTable(ConfigFolder .. "/" .. target, data)
	if not ok then
		return false, err
	end
	self._data[name] = data

	return true
end

local function normalizeData(self, data)
	local objects = data.objects
	local first = type(objects) == "table" and objects[1] or nil
	local upstream = type(objects) == "table" and (type(data.timestamp) == "string" or type(data.name) == "string"
		or (type(first) == "table" and type(first.idx) == "string" and type(first.type) == "string"))
	if not upstream then return data end
	if data.keybindMenu ~= nil and type(data.keybindMenu) ~= "table" then return nil, "Invalid Obsidian keybind menu!" end
	local count = 0
	for index in pairs(objects) do
		if type(index) ~= "number" or index < 1 or index % 1 ~= 0 then return nil, "Invalid Obsidian config objects!" end
		count = count + 1
	end
	if count ~= #objects then return nil, "Invalid Obsidian config objects!" end
	local converted, layouts, seenLayouts = {}, {}, {}
	for _, entry in ipairs(objects) do
		if type(entry) ~= "table" or type(entry.idx) ~= "string" or entry.idx == "" then
			return nil, "Invalid Obsidian config entry!"
		end
		local index, kind, value = entry.idx, entry.type, entry.value
		if kind == "Groupbox" or kind == "Tabbox" then
			if type(entry.tabIdx) ~= "string" or entry.tabIdx == "" then return nil, "Invalid Obsidian layout tab: " .. index .. "!" end
			local layoutKey = kind .. "\0" .. entry.tabIdx .. "\0" .. index
			if seenLayouts[layoutKey] then return nil, "Duplicate Obsidian layout: " .. index .. "!" end
			seenLayouts[layoutKey] = true
			if self:IsAllowedIndex(index) then layouts[#layouts + 1] = entry end
			continue
		end
		if converted[index] ~= nil then return nil, "Duplicate Obsidian config index: " .. index .. "!" end
		if kind == "Toggle" then
			if type(value) ~= "boolean" then return nil, "Invalid Obsidian toggle: " .. index .. "!" end
			converted[index] = { value }
		elseif kind == "Slider" then
			local number = tonumber(value)
			if not number or number ~= number or number == math.huge or number == -math.huge then return nil, "Invalid Obsidian slider: " .. index .. "!" end
			converted[index] = { number }
		elseif kind == "Dropdown" then
			local valueType = type(value)
			if value ~= nil and valueType ~= "string" and valueType ~= "number" and valueType ~= "boolean" and valueType ~= "table" then
				return nil, "Invalid Obsidian dropdown: " .. index .. "!"
			end
			converted[index] = { value }
		elseif kind == "Input" then
			if type(entry.text) ~= "string" then return nil, "Invalid Obsidian input: " .. index .. "!" end
			converted[index] = { entry.text }
		elseif kind == "ColorPicker" then
			if type(value) ~= "string" or not value:match("^#?%x%x%x%x%x%x$") then return nil, "Invalid Obsidian color: " .. index .. "!" end
			local alpha = entry.transparency
			if alpha ~= nil and (type(alpha) ~= "number" or alpha < 0 or alpha > 1) then return nil, "Invalid Obsidian transparency: " .. index .. "!" end
			local color = Color3.fromHex(value)
			converted[index] = { color.R, color.G, color.B, alpha or 0 }
		elseif kind == "KeyPicker" then
			if type(entry.mode) ~= "string" or (entry.key ~= nil and type(entry.key) ~= "string" and type(entry.key) ~= "number")
				or (entry.modifiers ~= nil and type(entry.modifiers) ~= "table")
				or (entry.toggled ~= nil and type(entry.toggled) ~= "boolean") then return nil, "Invalid Obsidian keybind: " .. index .. "!" end
			converted[index] = { Key = entry.key, Mode = entry.mode, Modifiers = entry.modifiers, Toggled = entry.toggled }
		else
			return nil, "Unsupported Obsidian config item: " .. tostring(kind) .. "!"
		end
		local option, toggle = self.Library.Options[index], self.Library.Toggles[index]
		if option and toggle then return nil, "Ambiguous Obsidian config index: " .. index .. "!" end
		local target
		if kind == "Toggle" then target = toggle else target = option end
		if self:IsAllowedIndex(index) and not target then return nil, "Obsidian config target not found: " .. index .. "!" end
		if target and target.Type ~= kind and not (kind == "KeyPicker" and target.Type == "Keybind") then
			return nil, "Obsidian config type mismatch: " .. index .. "!"
		end
	end
	return converted, nil, layouts, data.keybindMenu
end

local function isFiniteNumber(value)
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function validateData(data, self)
	local Library = self and self.Library
	for index, values in pairs(data) do
		if type(values) ~= "table" then return false, "Invalid config entry: " .. tostring(index) .. "!" end
		if Library and (not self.IsAllowedIndex or self:IsAllowedIndex(index)) then
			local object = Library.Options[index] or Library.Toggles[index]
			if object then
				local kind = object.Type
				if kind == "ColorPicker" then
					if not (isFiniteNumber(values[1]) and isFiniteNumber(values[2]) and isFiniteNumber(values[3])) then
						return false, "Invalid ColorPicker value: " .. tostring(index) .. "!"
					end
					if values[4] ~= nil and not isFiniteNumber(values[4]) then
						return false, "Invalid ColorPicker transparency: " .. tostring(index) .. "!"
					end
				elseif kind == "Toggle" then
					if type(values[1]) ~= "boolean" then
						return false, "Invalid Toggle value: " .. tostring(index) .. "!"
					end
				elseif kind == "Slider" then
					if not isFiniteNumber(values[1]) then
						return false, "Invalid Slider value: " .. tostring(index) .. "!"
					end
				elseif kind == "Input" then
					if values[1] ~= nil and type(values[1]) ~= "string" then
						return false, "Invalid Input value: " .. tostring(index) .. "!"
					end
				elseif kind == "KeyPicker" or kind == "Keybind" then
					local key = values.Key ~= nil and values.Key or values[1]
					local keyType = type(key)
					if key ~= nil and keyType ~= "string" and keyType ~= "number" then
						return false, "Invalid KeyPicker key: " .. tostring(index) .. "!"
					end
					local mode = values.Mode ~= nil and values.Mode or values[2]
					if mode ~= nil and type(mode) ~= "string" then
						return false, "Invalid KeyPicker mode: " .. tostring(index) .. "!"
					end
					if values.Modifiers ~= nil and type(values.Modifiers) ~= "table" then
						return false, "Invalid KeyPicker modifiers: " .. tostring(index) .. "!"
					end
					if values.Toggled ~= nil and type(values.Toggled) ~= "boolean" then
						return false, "Invalid KeyPicker toggled state: " .. tostring(index) .. "!"
					end
				end
			end
		end
	end
	return true
end

local function resolvePosition(pos, label)
	if pos == nil then return nil end
	if type(pos) ~= "table" or type(pos.X) ~= "table" or type(pos.Y) ~= "table" then return nil, "Invalid Obsidian position: " .. label .. "!" end
	local function finite(value)
		return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
	end
	local xScale, xOffset, yScale, yOffset = pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset
	if not finite(xScale) or not finite(xOffset) or not finite(yScale) or not finite(yOffset) then return nil, "Invalid Obsidian position: " .. label .. "!" end
	local viewport
	if xScale ~= 0 or yScale ~= 0 then
		local camera = workspace.CurrentCamera
		viewport = camera and camera.ViewportSize
		if not viewport then return nil, "Viewport unavailable for Obsidian position: " .. label .. "!" end
	end
	return { X = xOffset + (viewport and xScale * viewport.X or 0), Y = yOffset + (viewport and yScale * viewport.Y or 0) }
end

local function resolveLayouts(self, layouts)
	local actions = {}
	for _, entry in ipairs(layouts or {}) do
		local tab = self.Library.Tabs[entry.tabIdx]
		local registry = tab and (entry.type == "Groupbox" and tab.Groupboxes or tab.Tabboxes)
		local target = registry and registry[entry.idx]
		if not target or target.Destroyed then return nil, "Obsidian layout target not found: " .. entry.type .. " " .. entry.idx .. "!" end
		if type(target.SetPoppedOut) ~= "function" or (entry.type == "Groupbox" and type(target.SetCollapsed) ~= "function") then
			return nil, "Unsupported Obsidian layout target: " .. entry.idx .. "!"
		end
		if (entry.collapsed ~= nil and type(entry.collapsed) ~= "boolean") or (entry.poppedOut ~= nil and type(entry.poppedOut) ~= "boolean") then
			return nil, "Invalid Obsidian layout state: " .. entry.idx .. "!"
		end
		if entry.poppedOut == true and target.PopOutEnabled == false then return nil, "Obsidian popout is disabled: " .. entry.idx .. "!" end
		if entry.collapsed == true and target.disableCollapsing == true then return nil, "Obsidian collapse is disabled: " .. entry.idx .. "!" end
		local position, positionError = resolvePosition(entry.popoutPos, entry.idx)
		if positionError then return nil, positionError end
		actions[#actions + 1] = { target = target, kind = entry.type, collapsed = entry.collapsed == true,
			poppedOut = entry.poppedOut == true, position = position }
	end
	return actions
end

local function resolveKeybindMenu(self, menu)
	if menu == nil then return nil end
	if type(menu) ~= "table" then return nil, "Invalid Obsidian keybind menu!" end
	local window = self.Library.ActiveWindow
	if not window or window.Destroyed or type(window.SetKeybindMenuVisible) ~= "function"
		or type(window.SetKeybindMenuPosition) ~= "function" then return nil, "Obsidian keybind menu window is unavailable!" end
	if (menu.visible ~= nil and type(menu.visible) ~= "boolean") or (menu.collapsed ~= nil and type(menu.collapsed) ~= "boolean")
		or (menu.settingsOpen ~= nil and type(menu.settingsOpen) ~= "boolean") then return nil, "Invalid Obsidian keybind menu state!" end
	if menu.collapsed == true or menu.settingsOpen == true then
		return nil, "Obsidian keybind menu collapse or settings state is not supported!"
	end
	if menu.hidden ~= nil and type(menu.hidden) ~= "table" then return nil, "Invalid Obsidian hidden keybinds!" end
	local hidden = menu.hidden or {}
	for index, value in pairs(hidden) do
		if type(index) ~= "string" or type(value) ~= "boolean" then return nil, "Invalid Obsidian hidden keybinds!" end
		local option = self.Library.Options[index]
		if not option or (option.Type ~= "KeyPicker" and option.Type ~= "Keybind") or type(option.SetMenuVisibility) ~= "function" then
			return nil, "Obsidian hidden keybind not found: " .. index .. "!"
		end
	end
	local position, positionError = resolvePosition(menu.position, "keybind menu")
	if positionError then return nil, positionError end
	return { window = window, visible = menu.visible == true, position = position, hidden = hidden }
end

local function applyData(self, data, actions, menu)
	local Library = self.Library
	if not Library then return false, "Library is not set!" end
	local valid, reason = validateData(data, self)
	if not valid then return false, reason end

	local function applyEntry(index, values)
		if not self:IsAllowedIndex(index) then return end
		local object = Library.Options[index] or Library.Toggles[index]
		if not object then return end

		if object.Type == "ColorPicker" and object.SetValueRGB then
			object:SetValueRGB(Color3.new(values[1], values[2], values[3]), values[4] or 0)
		elseif object.Set then
			if object.Type == "KeyPicker" or object.Type == "Keybind" or values.Key ~= nil or values[2] ~= nil or values.Modifiers ~= nil then
				object:Set(values)
				if values.Toggled ~= nil and object.Mode == "Toggle" and object.Widget then
					local keybind = object.Widget
					keybind._state = values.Toggled == true
					local parent = keybind.parent
					if keybind.syncToggleState and parent and (parent.type == "toggle" or parent.type == "checkbox")
						and not parent.disabled and parent.value ~= keybind._state then
						local parentHandle = assert(Library.Toggles[parent.id], "Synchronized keybind parent is unavailable!")
						parentHandle:SetValue(keybind._state)
					end
				end
			else
				object:Set(values[1])
			end
		end
	end

	if self.UseLoadingOrder and type(self.LoadingOrder) == "table" then
		local applied = {}
		for _, orderItem in ipairs(self.LoadingOrder) do
			if _configurableTypes[orderItem] then
				for index, values in pairs(data) do
					if not applied[index] then
						local obj = Library.Options[index] or Library.Toggles[index]
						if obj and obj.Type == orderItem then
							applyEntry(index, values)
							applied[index] = true
						end
					end
				end
			elseif data[orderItem] ~= nil and not applied[orderItem] then
				applyEntry(orderItem, data[orderItem])
				applied[orderItem] = true
			end
		end
		for index, values in pairs(data) do
			if not applied[index] then
				applyEntry(index, values)
			end
		end
	else
		for index, values in pairs(data) do
			applyEntry(index, values)
		end
	end
	for _, action in ipairs(actions or {}) do
		if action.target.Destroyed then return false, "Obsidian layout target was destroyed!" end
		if action.kind == "Groupbox" then action.target:SetCollapsed(action.collapsed) end
		action.target:SetPoppedOut(action.poppedOut, action.position)
	end
	if menu then
		if menu.window.Destroyed then return false, "Obsidian keybind menu window was destroyed!" end
		menu.window:SetKeybindMenuVisible(menu.visible)
		if menu.position then menu.window:SetKeybindMenuPosition(menu.position.X, menu.position.Y) end
		for index, option in pairs(Library.Options) do
			if (option.Type == "KeyPicker" or option.Type == "Keybind") and not option.NoUI and option.SetMenuVisibility then
				option:SetMenuVisibility(menu.hidden[index] ~= true)
			end
		end
	end

	return true
end

function SaveManager:Load(name)
	if not self.Library then return false, "Library is not set!" end
	if type(name) ~= "string" or name:match("^%s*$") then return false, "Config name cannot be empty!" end
	local path = ConfigFolder .. "/" .. fileName(name)
	local data, readErr
	if isfile(path) then
		data, readErr = readTable(path)
		if not data then return false, readErr end
	else
		data = self._data[name]
	end
	if not data then return false, "Config not found!" end
	local normalized, normalizeError, layouts, menu = normalizeData(self, data)
	if not normalized then return false, normalizeError end
	local valid, reason = validateData(normalized, self)
	if not valid then return false, reason end
	local actions, layoutError = resolveLayouts(self, layouts)
	if not actions then return false, layoutError end
	local menuAction, menuError = resolveKeybindMenu(self, menu)
	if menuError then return false, menuError end
	self._data[name] = data
	return applyData(self, normalized, actions, menuAction)
end

function SaveManager:Delete(name)
	if type(name) ~= "string" or name:match("^%s*$") then
		return false, "Config name cannot be empty!"
	end

	local path = ConfigFolder .. "/" .. fileName(name)
	if not isfile(path) then
		return false, "Config file does not exist!"
	end
	local okDel, errDel = pcall(delfile, path)
	if not okDel then
		return false, tostring(errDel)
	end
	self._data[name] = nil
	if self._autoload == name then
		local cleared, clearErr = self:DeleteAutoLoadConfig()
		if not cleared then
			return false, clearErr
		end
	end
	return true
end

function SaveManager:RefreshConfigList()
	ensureFolder(ConfigFolder)
	local fresh = {}

	for _, path in ipairs(listfiles(ConfigFolder) or {}) do
		local pathText = tostring(path)
		local baseName = pathText:match("([^/\\]+)$") or pathText
		if baseName:sub(1, 2) ~= "__" and baseName:match("%.txt$") then
			local data, err = readTable(pathText)
			local name = baseName:gsub("%.txt$", "")
			if data then
				fresh[name] = data
			elseif err then
				warn("SaveManager: " .. tostring(err))
			end
		end
	end

	self._data = fresh
	local names = {}

	for name in pairs(self._data) do
		names[#names + 1] = name
	end

	table.sort(names)
	return names
end

function SaveManager:SaveAutoloadConfig(name)
	if type(name) ~= "string" or name:match("^%s*$") then
		return false, "Config name cannot be empty!"
	end
	local path = ConfigFolder .. "/" .. fileName(name)
	if not isfile(path) and not self._data[name] then
		return false, "Config not found!"
	end

	self._autoload = name
	return writeTable(DefaultConfigFile, { Name = self._autoload })
end

function SaveManager:DeleteAutoLoadConfig()
	self._autoload = ""
	local ok, err = writeTable(DefaultConfigFile, {})
	if not ok then
		return false, err
	end
	return true
end

function SaveManager:GetAutoloadConfig()
	if isfile(DefaultConfigFile) then
		local saved, readErr = readTable(DefaultConfigFile)
		if not saved and readErr then
			return "none", false, readErr
		end
		if saved and saved.Name ~= nil then
			self._autoload = tostring(saved.Name)
		end
	end

	if self._autoload ~= "" then
		local path = ConfigFolder .. "/" .. fileName(self._autoload)
		if not isfile(path) then
			local cleared, clearErr = self:DeleteAutoLoadConfig()
			if not cleared then
				return "none", false, clearErr
			end
			return "none", true
		end
		return self._autoload, true
	end

	return "none", true
end

function SaveManager:LoadAutoloadConfig()
	local name, ok, err = self:GetAutoloadConfig()
	if not ok then
		if self.Library then
			self.Library:Notify("Failed to read autoload config: " .. tostring(err), 4)
		end
		return false, err
	end

	if name ~= "none" and name ~= "" then
		local loaded, loadErr = self:Load(name)
		if not loaded then
			if self.Library then
				self.Library:Notify("Failed to load autoload config '" .. name .. "': " .. tostring(loadErr), 4)
			end
			return false, loadErr
		end
		if self.Library then
			self.Library:Notify(string.format("Auto loaded config %q", name), 4)
		end
	end
	return true
end

function SaveManager:BuildConfigSection(tab, iconName)
	local Library = self.Library
	if not Library then
		assert(false, "SaveManager:BuildConfigSection requires Library (call SetLibrary first)!")
	end

	local Options = Library.Options
	local groupbox = tab:AddRightGroupbox("Configuration", iconName or "folder")

	groupbox:AddInput("SaveManager_ConfigName", {
		Text = "Config name",
	})

	groupbox:AddButton("Create config", function()
		local name = Options.SaveManager_ConfigName and Options.SaveManager_ConfigName.Value

		if type(name) ~= "string" or name:match("^%s*$") then
			Library:Notify("Invalid config name!", 4)
			return
		end

		local ok, err = self:Save(name)
		if not ok then
			Library:Notify("Failed: " .. tostring(err), 4)
			return
		end

		Library:Notify(string.format("Config created: %q", name), 4)
		Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
		Options.SaveManager_ConfigList:SetValue(nil)
	end)

	groupbox:AddDivider()

	local function formatConfigName(value)
		if value ~= nil and value ~= "" and value == self._autoload then
			return string.format("%s (autoload)", tostring(value))
		end
		return value
	end

	groupbox:AddDropdown("SaveManager_ConfigList", {
		Text = "Config list",
		Values = self:RefreshConfigList(),
		AllowNull = true,
		FormatDisplayValue = formatConfigName,
		FormatListValue = formatConfigName,
	})

	groupbox:AddButton("Load config", function()
		local name = Options.SaveManager_ConfigList:Get()
		local ok, err = self:Load(name)

		if not ok then
			Library:Notify("Failed: " .. tostring(err), 4)
			return
		end

		Library:Notify(string.format("Loaded config: %q", name), 4)
	end)

	groupbox:AddButton("Overwrite config", function()
		local name = Options.SaveManager_ConfigList:Get()
		local ok, err = self:Save(name)

		if not ok then
			Library:Notify("Failed: " .. tostring(err), 4)
			return
		end

		Library:Notify(string.format("Overwrote config: %q", name), 4)
	end)

	groupbox:AddButton({
		Text = "Delete config",
		DoubleClick = true,
		Func = function()
			local name = Options.SaveManager_ConfigList:Get()
			local ok, err = self:Delete(name)

			if not ok then
				Library:Notify("Failed: " .. tostring(err), 4)
				return
			end

			Library:Notify(string.format("Deleted config: %q", name), 4)
			Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
			Options.SaveManager_ConfigList:SetValue(nil)
			if self.AutoloadConfigLabel then
				self.AutoloadConfigLabel:SetText("Current autoload config: " .. tostring(self:GetAutoloadConfig()))
			end
		end
	})

	groupbox:AddButton("Refresh list", function()
		Options.SaveManager_ConfigList:SetValues(self:RefreshConfigList())
		Options.SaveManager_ConfigList:SetValue(nil)
	end)

	groupbox:AddButton("Set as autoload", function()
		local name = Options.SaveManager_ConfigList:Get()
		if not name then
			Library:Notify("No config selected", 4)
			return
		end

		local ok, err = self:SaveAutoloadConfig(name)
		if not ok then
			Library:Notify("Failed: " .. tostring(err), 4)
			return
		end

		Library:Notify(string.format("Autoload config set: %q", name), 4)
		if self.AutoloadConfigLabel then
			self.AutoloadConfigLabel:SetText("Current autoload config: " .. name)
		end
	end)

	groupbox:AddButton("Reset autoload", function()
		local ok, err = self:DeleteAutoLoadConfig()
		if not ok then
			Library:Notify("Failed: " .. tostring(err), 4)
			return
		end
		Library:Notify("Autoload reset", 4)
		if self.AutoloadConfigLabel then
			self.AutoloadConfigLabel:SetText("Current autoload config: none")
		end
	end)

	groupbox:AddDivider()

	groupbox:AddInput("SaveManager_JSON", {
		Text = "Config JSON",
	})

	groupbox:AddButton("Import config", function()
		local raw = Options.SaveManager_JSON and Options.SaveManager_JSON.Value or ""
		if raw:match("^%s*$") then
			Library:Notify("Configuration JSON cannot be empty!", 4)
			return
		end
		local ok, err = self:LoadJSON(raw)
		if not ok then
			Library:Notify("Failed to import config: " .. tostring(err), 4)
			return
		end
		Library:Notify("Successfully imported config", 4)
	end)

	groupbox:AddButton("Export current config", function()
		local encoded, ok, err = self:SaveJSON()
		if not ok then
			Library:Notify("Failed to export config: " .. tostring(err), 4)
			return
		end
		if Options.SaveManager_JSON then
			Options.SaveManager_JSON:SetValue(encoded)
		end
		if setclipboard then
			pcall(setclipboard, encoded)
			Library:Notify("Copied config to clipboard", 4)
		end
	end)

	self:SetIgnoreIndexes({
		"SaveManager_ConfigName",
		"SaveManager_ConfigList",
		"SaveManager_JSON",
	})

	self.AutoloadConfigLabel = groupbox:AddLabel("Current autoload config: " .. tostring(self:GetAutoloadConfig()))
	return groupbox
end

function SaveManager:BuildFolderTree(skipWhenCreated)
	if skipWhenCreated and isfolder(SettingsFolder) and isfolder(ConfigFolder) then
		return false
	end
	ensureFolder(SettingsFolder)
	ensureFolder(ConfigFolder)
	return isfolder(SettingsFolder) and isfolder(ConfigFolder)
end

function SaveManager:CheckFolderTree()
	if not isfolder(SettingsFolder) or not isfolder(ConfigFolder) then
		self:BuildFolderTree()
	end
end

function SaveManager:CheckSubFolder(create)
	if self.SubFolder == "" then return false end
	if not isfolder(ConfigFolder) then
		if create then
			ensureFolder(ConfigFolder)
		else
			return false
		end
	end
	return isfolder(ConfigFolder)
end

function SaveManager:GetPaths()
	return { SettingsFolder, ConfigFolder }
end

function SaveManager:SaveJSON()
	if not self.Library then return "", false, "Library is not set!" end
	local data = collectData(self)
	if next(data) == nil then return "{}", true end
	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
	if not ok then return "", false, tostring(encoded) end
	return encoded, true
end

function SaveManager:LoadJSON(name, jsonStr)
	if jsonStr == nil then jsonStr, name = name, nil end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, jsonStr)
	if not ok or type(data) ~= "table" then return false, "Invalid JSON!" end
	if not self.Library then return false, "Library is not set!" end
	local normalized, normalizeError, layouts, menu = normalizeData(self, data)
	if not normalized then return false, normalizeError end
	local valid, reason = validateData(normalized, self)
	if not valid then return false, reason end
	local actions, layoutError = resolveLayouts(self, layouts)
	if not actions then return false, layoutError end
	local menuAction, menuError = resolveKeybindMenu(self, menu)
	if menuError then return false, menuError end
	if name ~= nil then
		local saved, err = self:Save(name, data)
		if not saved then return false, err end
		return self:Load(name)
	end
	return applyData(self, normalized, actions, menuAction)
end

function SaveManager:Add(name, data)
	if type(name) ~= "string" or name == "" then
		return false, "Config name is required!"
	end
	if type(data) == "table" then
		return self:Save(name, data)
	end
	if isfile(ConfigFolder .. "/" .. fileName(name)) then
		return self:Load(name)
	end
	local url = CommunityRepo .. "configs/" .. tostring(name) .. ".txt"
	local ok, source = pcall(game.HttpGet, game, url)
	if ok and type(source) == "string" and source ~= "" then
		return self:LoadJSON(name, source)
	end
	return false, "Config not found!"
end

_G.Onyx = _G.Onyx or {}
_G.Onyx["addons/SaveManager.lua"] = SaveManager
_G.Onyx.SaveManager = SaveManager

_G.community = _G.community or {}

_G.community.loadConfig = function(name)
	if type(name) ~= "string" or name == "" then
		warn("community.loadConfig: name is required!")
		return
	end
	task.spawn(function()
		local url = CommunityRepo .. "configs/" .. tostring(name) .. ".txt"
		local ok, source = pcall(game.HttpGet, game, url)
		if not ok or type(source) ~= "string" or source == "" then
			warn("community.loadConfig: failed to download '" .. name .. "'!")
			return
		end
		local loaded, reason = SaveManager:LoadJSON(name, source)
		if not loaded then warn("community.loadConfig: " .. tostring(reason)) end
	end)
end

return SaveManager
