local HttpService = game:GetService("HttpService")

local EssentialsManager = {
	Library = nil,
	Folder = "Onyx/Settings",
	Settings = {
		KeybindMenuOpen = false,
		StartMinimized = false,
		InputBlock = true,
		NotificationSide = "Right",
		DPIScale = "100%",
		MenuKeybind = 0x70,
	},
}

local validNotifySides = {
	Left = true,
	Right = true,
	TopLeft = true,
	TopRight = true,
	BottomLeft = true,
	BottomRight = true,
}

local function isValidSetting(key, value)
	if key == "KeybindMenuOpen" or key == "StartMinimized" or key == "InputBlock" then
		return type(value) == "boolean"
	elseif key == "NotificationSide" then
		return type(value) == "string" and validNotifySides[value] == true
	elseif key == "DPIScale" then
		if type(value) ~= "string" then return false end
		local pct = tonumber(value:match("^(%d+)%%$"))
		return pct ~= nil and pct >= 50 and pct <= 250
	elseif key == "MenuKeybind" then
		return (type(value) == "number" and value > 0 and value == value)
			or (type(value) == "string" and value ~= "" and value ~= "None")
	end
	return false
end

local function ensureFolder(path)
	local current = ""
	for part in tostring(path):gmatch("[^/\\]+") do
		current = current == "" and part or (current .. "/" .. part)
		if not isfolder(current) then
			makefolder(current)
		end
	end
end

local function getFilePath()
	return EssentialsManager.Folder .. "/Essentials.json"
end

function EssentialsManager:SetLibrary(library)
	self.Library = library
end

function EssentialsManager:SetFolder(folder)
	assert(type(folder) == "string", "EssentialsManager folder must be a string!")
	folder = folder:gsub("\\", "/"):gsub("/+$", "")
	assert(folder ~= "", "EssentialsManager folder is required!")
	self.Folder = folder
	ensureFolder(self.Folder)
end

function EssentialsManager:Save()
	ensureFolder(self.Folder)
	local filePath = getFilePath()
	local ok, json = pcall(HttpService.JSONEncode, HttpService, self.Settings)
	if not ok or type(json) ~= "string" then
		warn("EssentialsManager: failed to encode settings: " .. tostring(json) .. "!")
		return false, tostring(json)
	end
	local okWrite, errWrite = pcall(writefile, filePath, json)
	if not okWrite then
		warn("EssentialsManager: failed to write settings: " .. tostring(errWrite) .. "!")
		return false, tostring(errWrite)
	end
	return true
end

function EssentialsManager:AutoSave()
	self:Save()
end

function EssentialsManager:Load()
	local filePath = getFilePath()
	if not isfile(filePath) then
		return false
	end
	local ok, content = pcall(readfile, filePath)
	if not ok or type(content) ~= "string" then
		warn("EssentialsManager: failed to read " .. filePath .. "!")
		return false
	end
	if content:match("^%s*$") then
		warn("EssentialsManager: " .. filePath .. " is empty, using defaults!")
		return false
	end
	local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, content)
	if not okDec or type(decoded) ~= "table" then
		warn("EssentialsManager: corrupt " .. filePath .. ", using defaults!")
		if self.Library and self.Library.Notify then
			self.Library:Notify("Essentials.json is corrupt, using defaults!", 4)
		end
		return false
	end
	for k, v in pairs(decoded) do
		if isValidSetting(k, v) then
			self.Settings[k] = v
		else
			warn("EssentialsManager: ignoring invalid setting '" .. tostring(k) .. "'!")
		end
	end
	return true
end

function EssentialsManager:BuildSection(tab)
	local Library = self.Library
	assert(Library, "EssentialsManager: call SetLibrary first!")

	ensureFolder(self.Folder)
	self:Load()

	local MenuGroup = tab:AddLeftGroupbox("Menu", "wrench")
	local s = self.Settings

	MenuGroup:AddToggle("KeybindMenuOpen", {
		Default = s.KeybindMenuOpen == true,
		Text = "Open Keybind Menu",
		Callback = function(Value)
			s.KeybindMenuOpen = Value == true
			if Library.ActiveWindow then
				Library.ActiveWindow:SetKeybindMenuVisible(Value)
			end
			self:AutoSave()
		end,
	})

	MenuGroup:AddToggle("StartMinimized", {
		Default = s.StartMinimized == true,
		Text = "Start Minimized",
		Callback = function(Value)
			s.StartMinimized = Value == true
			self:AutoSave()
		end,
	})
	if s.StartMinimized == true and Library.ActiveWindow then
		Library.ActiveWindow:SetVisible(false)
	end

	MenuGroup:AddToggle("InputBlock", {
		Default = s.InputBlock ~= false,
		Text = "Input Block",
		Callback = function(Value)
			s.InputBlock = Value == true
			if Library.ActiveWindow then
				Library.ActiveWindow:SetInputBlocking(Value)
			end
			self:AutoSave()
		end,
	})

	MenuGroup:AddDropdown("NotificationSide", {
		Values = { "Left", "Right" },
		Default = s.NotificationSide or "Right",
		Text = "Notification Side",
		Callback = function(Value)
			s.NotificationSide = Value
			Library:SetNotifySide(Value)
			self:AutoSave()
		end,
	})

	MenuGroup:AddDropdown("DPIDropdown", {
		Values = { "50%", "75%", "100%", "125%", "150%", "175%", "200%" },
		Default = s.DPIScale or "100%",
		Text = "DPI Scale",
		Callback = function(Value)
			s.DPIScale = Value
			if Library.ActiveWindow then
				local pct = tonumber(Value:match("%d+")) or 100
				Library.ActiveWindow:SetDPIScale(pct)
			end
			self:AutoSave()
		end,
	})

	MenuGroup:AddDivider()

	MenuGroup:AddLabel("Menu bind")
		:AddKeyPicker("MenuKeybind", {
			Default = s.MenuKeybind or 0x70,
			Mode = "Toggle",
			Popup = false,
			NoUI = true,
			Text = "Menu keybind",
		})

	if Library.Options.MenuKeybind then
		Library.Options.MenuKeybind:OnChanged(function(Value)
			if not Value or Value == 0 or Value == "None" then
				Library.Options.MenuKeybind:SetValue(0x70)
				return
			end
			s.MenuKeybind = Value
			Library.ToggleKeybind = Value
			if Library.ActiveWindow then
				Library.ActiveWindow.MenuKey = Value
			end
			self:AutoSave()
		end)
	end

	Library.ToggleKeybind = s.MenuKeybind or 0x70

	if Library.ActiveWindow then
		Library.ActiveWindow:SetKeybindMenuVisible(s.KeybindMenuOpen == true)
		Library.ActiveWindow:SetInputBlocking(s.InputBlock ~= false)
		if s.NotificationSide then Library:SetNotifySide(s.NotificationSide) end
		if s.MenuKeybind then Library.ActiveWindow.MenuKey = s.MenuKeybind end
		if s.DPIScale then
			local pct = tonumber(tostring(s.DPIScale):match("%d+")) or 100
			Library.ActiveWindow:SetDPIScale(pct)
		end
	end

	MenuGroup:AddButton("Unload", {
		Text = "Unload",
		DoubleClick = true,
		Callback = function()
			Library:Unload()
		end,
	})

	return MenuGroup
end

_G.Onyx = _G.Onyx or {}
_G.Onyx["addons/EssentialsManager.lua"] = EssentialsManager
_G.Onyx.EssentialsManager = EssentialsManager

return EssentialsManager
