local Onyx = {}
local Players = game:GetService("Players")
Onyx.Repo = "https://raw.githubusercontent.com/WhyMayko/Onyx/main/"
local drawingMeta = setmetatable({}, { __mode = "k" })

local function clamp(value, minValue, maxValue)
    if value < minValue then return minValue end
    if value > maxValue then return maxValue end
    return value
end

Onyx.Version = "1.0.0"
Onyx.ImageCache = Onyx.ImageCache or {}
Onyx.ImageManager = { Cache = Onyx.ImageCache }

Onyx.TransparencyTextureUrl =
    "https://raw.githubusercontent.com/WhyMayko/Onyx/main/assets/TransparencyTexture.png"
Onyx.SaturationTextureUrl =
    "https://raw.githubusercontent.com/WhyMayko/Onyx/main/assets/SaturationMap.png"
Onyx.LucideIconUrl =
    "https://raw.githubusercontent.com/WhyMayko/Onyx/main/assets/icons/lucide/"
Onyx.LucideDarkIconUrl =
    "https://raw.githubusercontent.com/WhyMayko/Onyx/main/assets/icons/lucide-dark/"
Onyx.GalaxLogoUrl =
    "https://raw.githubusercontent.com/WhyMayko/Onyx/main/assets/galax/logo.png"
Onyx.GalaxIconUrl =
    "https://raw.githubusercontent.com/WhyMayko/Onyx/main/assets/galax/star.png"
Onyx.GalaxIconDarkUrl =
    "https://raw.githubusercontent.com/WhyMayko/Onyx/main/assets/galax/star-dark.png"
Onyx.GalaxWordmarkUrl =
    "https://raw.githubusercontent.com/WhyMayko/Onyx/main/assets/galax/wordmark.png"
Onyx.GalaxWordmarkDarkUrl =
    "https://raw.githubusercontent.com/WhyMayko/Onyx/main/assets/galax/wordmark-dark.png"

Onyx.Options = {}
Onyx.Toggles = {}
Onyx.Labels = {}
Onyx.Buttons = {}
Onyx.Tabs = {}
Onyx.Dialogues = {}
Onyx.Signals = {}
Onyx.UnloadCallbacks = {}
Onyx.DraggableElements = {}
Onyx.ActiveTab = nil
Onyx.PreviousTab = nil
Onyx.LastSearchTab = nil
Onyx.ActiveDialog = nil
Onyx.ActiveLoading = nil
Onyx.LocalPlayer = Players and Players.LocalPlayer or nil
Onyx.IsRobloxFocused = (type(isrbxactive) == "function" and isrbxactive() == true) or true
Onyx.SearchText = ""
Onyx.Searching = false
Onyx.GlobalSearch = false

Onyx.Unloaded = false
Onyx.Destroyed = false
Onyx.Toggled = false
Onyx.Window = nil
Onyx.ToggleKeybind = 0x70
Onyx.ForceCheckbox = false
Onyx.OriginalMinSize = Vector2.new(480, 360)
Onyx.MinSize = Vector2.new(480, 360)
Onyx.MaxSize = Vector2.new(1200, 900)
Onyx.IsLightTheme = false
Onyx.NotifyOnError = false
Onyx.ShowCustomCursor = false
Onyx.CantDragForced = false
Onyx.PopOutSnapDistance = 16
Onyx.PopOutDragThreshold = 10
Onyx.PopOutHoldTime = 0.25
local uiStateKey = "onyx_ui_state"

Onyx.NotifySide = "Right"
Onyx.CornerRadius = 4
Onyx.DPIScale = 100
Onyx.ShowToggleFrameInKeybinds = true
Onyx.Font = Drawing.Fonts.SystemBold
Onyx.FontSize = 14

local blackColor = Color3.new(0, 0, 0)
local whiteColor = Color3.new(1, 1, 1)
local hueSegments = 48
local hueColors = {}
for i = 0, hueSegments - 1 do
    hueColors[i] = Color3.fromHSV(i / hueSegments, 1, 1)
end

local Theme
local Layers = {
    Window = 1000,
    Floating = 1110,
    PopOut = 1140,
    Popup = 1300,
    Notification = 1400,
    Tooltip = 1450,
    Dialog = 1500,
}

local TextManager = { TextChars = {} }
local keyNames = {
    [1] = "M1", [2] = "M2", [3] = "Cancel", [4] = "M3", [5] = "M4", [6] = "M5",
    [8] = "Back", [9] = "Tab", [13] = "Enter", [16] = "Shift", [17] = "Ctrl", [18] = "Alt",
    [19] = "Pause", [20] = "CapsLock", [27] = "Esc", [32] = "Space",
    [33] = "PageUp", [34] = "PageDown", [35] = "End", [36] = "Home",
    [37] = "Left", [38] = "Up", [39] = "Right", [40] = "Down",
    [44] = "PrintScreen", [45] = "Insert", [46] = "Delete",
    [91] = "LWin", [92] = "RWin",
    [96] = "Num0", [97] = "Num1", [98] = "Num2", [99] = "Num3", [100] = "Num4",
    [101] = "Num5", [102] = "Num6", [103] = "Num7", [104] = "Num8", [105] = "Num9",
    [106] = "Num*", [107] = "Num+", [108] = "NumSep", [109] = "Num-", [110] = "Num.", [111] = "Num/",
    [144] = "NumLock", [145] = "ScrollLock",
    [160] = "LShift", [161] = "RShift", [162] = "LCtrl", [163] = "RCtrl", [164] = "LAlt", [165] = "RAlt",
    [186] = ";", [187] = "=", [188] = ",", [189] = "-", [190] = ".", [191] = "/", [192] = "`",
    [219] = "[", [220] = "\\", [221] = "]", [222] = "'",
}
for key = 48, 57 do TextManager.TextChars[key] = string.char(key); keyNames[key] = string.char(key) end
for key = 65, 90 do TextManager.TextChars[key] = string.char(key + 32); keyNames[key] = string.char(key) end
-- Calibrated proportional character widths for Drawing.Fonts.SystemBold
local fontWidthScale = 0.989
local charWidths = {
    [" "] = 0.250,
    ["i"] = 0.223, ["j"] = 0.227, ["l"] = 0.223, ["I"] = 0.227,
    ["!"] = 0.227, [";"] = 0.227, [":"] = 0.223, ["'"] = 0.223, [","] = 0.227, ["."] = 0.223, ["|"] = 0.227,
    ["f"] = 0.303, ["r"] = 0.303, ["t"] = 0.303, ["("] = 0.303, [")"] = 0.303,
    ["["] = 0.306, ["]"] = 0.303, ["/"] = 0.303, ["\\"] = 0.303,
    ["1"] = 0.378, ["^"] = 0.378, ["*"] = 0.378, ["-"] = 0.375, ["_"] = 0.382,
    ["{"] = 0.378, ["}"] = 0.378, ['"'] = 0.382, ["`"] = 0.371,
    ["a"] = 0.458, ["c"] = 0.458, ["e"] = 0.458, ["k"] = 0.458, ["o"] = 0.458, ["s"] = 0.458,
    ["v"] = 0.458, ["x"] = 0.454, ["y"] = 0.458, ["z"] = 0.454, ["7"] = 0.458,
    ["E"] = 0.458, ["F"] = 0.458, ["J"] = 0.458, ["L"] = 0.458, ["?"] = 0.458, ["~"] = 0.458,
    ["b"] = 0.533, ["d"] = 0.533, ["g"] = 0.533, ["h"] = 0.533, ["n"] = 0.533,
    ["p"] = 0.533, ["q"] = 0.537, ["u"] = 0.533,
    ["0"] = 0.533, ["2"] = 0.530, ["3"] = 0.533, ["4"] = 0.533, ["5"] = 0.533,
    ["6"] = 0.533, ["8"] = 0.533, ["9"] = 0.533,
    ["B"] = 0.533, ["K"] = 0.533, ["P"] = 0.533, ["R"] = 0.533, ["S"] = 0.533,
    ["T"] = 0.533, ["V"] = 0.537, ["Y"] = 0.533, ["Z"] = 0.533,
    ["#"] = 0.533, ["$"] = 0.533, ["="] = 0.530, ["+"] = 0.530, ["<"] = 0.530, [">"] = 0.530,
    ["A"] = 0.609, ["C"] = 0.609, ["D"] = 0.609, ["G"] = 0.609, ["H"] = 0.609,
    ["N"] = 0.609, ["O"] = 0.613, ["Q"] = 0.613, ["U"] = 0.609, ["X"] = 0.609, ["&"] = 0.609,
    ["w"] = 0.688, ["%"] = 0.688,
    ["m"] = 0.764, ["M"] = 0.764, ["@"] = 0.764,
    ["W"] = 0.840,
}
-- Pure-Lua UTF-8 byte-sequence decoder (Matcha omits the utf8 global)
local function nextUtf8Char(str, idx)
    local len = #str
    if idx > len then return nil, idx end
    local b = string.byte(str, idx)
    local step = 1
    if b >= 0xF0 and b < 0xF5 then
        step = 4
    elseif b >= 0xE0 and b < 0xF0 then
        step = 3
    elseif b >= 0xC2 and b < 0xE0 then
        step = 2
    end
    local nextIdx = idx + step
    if nextIdx - 1 > len then
        nextIdx = idx + 1
    end
    return string.sub(str, idx, nextIdx - 1), nextIdx
end
local function resolvedTextSize(size, scale)
    return math.max(1, scale and math.floor((size or Onyx.FontSize or 14) * scale + 0.5) or math.floor(size or Onyx.FontSize or 14))
end
local function glyphWidthFactor(ch, font)
    if Drawing and Drawing.Fonts and font == Drawing.Fonts.Monospace then
        return 0.5
    end
    return (charWidths[ch] or 0.458) * fontWidthScale
end
local fnMouse2 = type(ismouse2pressed) == "function" and ismouse2pressed or nil
local fnMouse3 = type(ismouse3pressed) == "function" and ismouse3pressed or nil
local fnMouse4 = type(ismouse4pressed) == "function" and ismouse4pressed or nil
local fnMouse5 = type(ismouse5pressed) == "function" and ismouse5pressed or nil
local fnKeyPressed = type(iskeypressed) == "function" and iskeypressed or nil

local measureCache = {}
local measureCacheCount = 0
local fitCache = {}
local fitCacheCount = 0

function TextManager:MeasureBounds(text, size, font, scale)
    local content = tostring(text or "")
    local s = resolvedTextSize(size, scale)
    if content == "" then return 0, s end
    local fKey = font or 0
    local cacheKey = fKey .. "\0" .. s .. "\0" .. content
    local cached = measureCache[cacheKey]
    if cached then return cached[1], cached[2] end
    local maxW, lineW, lineCount = 0, 0, 1
    local idx = 1
    while idx <= #content do
        local ch, nextIdx = nextUtf8Char(content, idx)
        idx = nextIdx
        if ch == "\n" then
            if lineW > maxW then maxW = lineW end
            lineW = 0
            lineCount = lineCount + 1
        elseif ch ~= "\r" then
            lineW = lineW + s * glyphWidthFactor(ch, font)
        end
    end
    if lineW > maxW then maxW = lineW end
    local w, h = math.floor(maxW + 0.5), s * lineCount
    if measureCacheCount >= 1024 then
        measureCache = {}
        measureCacheCount = 0
    end
    measureCacheCount = measureCacheCount + 1
    measureCache[cacheKey] = { w, h }
    return w, h
end
function TextManager:Measure(text, size, font, scale)
    local w = self:MeasureBounds(text, size, font, scale)
    return w
end
function TextManager:AlignCenter(boxX, boxY, boxW, boxH, text, size, scale)
    local w, h = self:MeasureBounds(text, size, Theme and Theme.Font, scale)
    return boxX + math.floor((boxW - w) * 0.5), boxY + math.floor((boxH - h) * 0.5)
end
function TextManager:AlignRight(boxX, boxW, text, size, pad, scale)
    local w = self:MeasureBounds(text, size, Theme and Theme.Font, scale)
    return boxX + boxW - (pad or 0) - w
end
function TextManager:Fit(text, maxWidth, size, font, scale)
    text = tostring(text or "")
    if text == "" or not maxWidth or maxWidth <= 0 then return "" end
    local s = resolvedTextSize(size, scale)
    local maxWInt = math.floor(maxWidth)
    local cacheKey = (font or 0) .. "\0" .. s .. "\0" .. maxWInt .. "\0" .. text
    local cached = fitCache[cacheKey]
    if cached ~= nil then return cached end
    local fullW = self:MeasureBounds(text, size, font, scale)
    local result
    if fullW <= maxWidth then
        result = text
    else
        local ellipsisW = s * glyphWidthFactor(".", font) * 3
        if maxWidth <= ellipsisW then
            result = ""
        else
            local targetW = maxWidth - ellipsisW
            local acc, cut, idx = 0, 0, 1
            while idx <= #text do
                local ch, nextIdx = nextUtf8Char(text, idx)
                local cw = (ch == "\n" or ch == "\r") and 0 or (s * glyphWidthFactor(ch, font))
                if acc + cw > targetW then
                    break
                end
                acc = acc + cw
                cut = nextIdx - 1
                idx = nextIdx
            end
            result = cut <= 0 and "" or (text:sub(1, cut) .. "...")
        end
    end
    if fitCacheCount >= 1024 then
        fitCache = {}
        fitCacheCount = 0
    end
    fitCacheCount = fitCacheCount + 1
    fitCache[cacheKey] = result
    return result
end
function TextManager:KeyName(key)
    local number = tonumber(key)
    if not number then return tostring(key or "None") end
    if number < 1 or number > 255 then return "None" end
    if number >= 112 and number <= 135 then return "F" .. tostring(number - 111) end
    return keyNames[number] or string.format("0x%02X", number)
end
function TextManager:FormatKeybind(key, label, mode)
    local text = "[" .. self:KeyName(key) .. "]"
    if label and label ~= "" then text = text .. " " .. tostring(label) end
    if mode and mode ~= "" then text = text .. " (" .. tostring(mode) .. ")" end
    return text
end
function TextManager:RenderInput(window, value, placeholder, x, y, width, options)
    options = options or {}
    local empty = value == nil or value == ""
    local showPlaceholder = empty and options.ShowPlaceholderWhenFocused ~= false
    local text = showPlaceholder and tostring(placeholder or "") or (empty and "" or tostring(value))
    local size = options.Size or Onyx.FontSize or 14
    local font = options.Font or (window.Theme and window.Theme.Font) or Onyx.Font or Drawing.Fonts.SystemBold
    local scale = window:GetScale()
    local fitted = self:Fit(text, width, size, font, scale)
    local color = options.Disabled and options.DisabledColor or (showPlaceholder and options.PlaceholderColor or options.Color)
    local textWidth = self:Measure(fitted, size, font, scale)
    local align = tostring(options.Align or options.align or "Left"):lower()
    local edgePad = math.floor(2 * scale)
    local tx = align == "right" and (x + width - textWidth - edgePad) or ((align == "center" or align == "centre") and (x + math.floor((width - textWidth) * 0.5)) or x)
    window:_text(fitted, tx, y, color, size, font, false, options.Outline ~= false, options.ZIndex or 1)
    if options.Focused and not options.Disabled and math.floor(tick() * 2) % 2 == 0 then
        local caretPad = math.max(1, math.floor(2 * scale + 0.5))
        local caretX
        if empty then
            if align == "right" then
                caretX = x + width - caretPad
            elseif align == "center" or align == "centre" then
                caretX = x + math.floor(width * 0.5)
            else
                caretX = tx + caretPad
            end
        else
            caretX = tx + math.min(width, textWidth + caretPad)
        end
        local caretH = math.floor(size * scale + 0.5)
        window:_line(caretX, y + 1, caretX, y + caretH + 1, color, 1, (options.ZIndex or 1) + 1)
    end
    return fitted
end


local function safeCall(callback, ...)
    if type(callback) ~= "function" then
        return
    end
    local ok, result = pcall(callback, ...)
    if ok then
        return result
    end
    assert(false, "safeCall: " .. tostring(result) .. "!")
end

local wrapTextLines, widestLineWidth
local DialogManager = {}

local function normalizeDialogButton(key, button, index)
	return {
		Id = button.Id or button.Index or (key ~= nil and tostring(key) or button.Title or button.Text or tostring(index)),
		Text = button.Title or button.Text or button.Id or (type(key) == "string" and key or "OK"),
		Callback = button.Callback or button.Func,
		Variant = button.Variant,
		Primary = button.Primary == true,
		Risky = button.Risky == true,
		Disabled = button.Disabled == true,
		Close = button.Close,
		Order = tonumber(button.Order) or index,
	}
end

local function normalizeDialogButtons(rawButtons)
	local normalized = {}
	if type(rawButtons) == "table" then
		if #rawButtons > 0 then
			for index, button in ipairs(rawButtons) do
				if type(button) == "table" then
					normalized[#normalized + 1] = normalizeDialogButton(nil, button, index)
				end
			end
		else
			local idx = 0
			for key, button in pairs(rawButtons) do
				if type(button) == "table" then
					idx = idx + 1
					normalized[#normalized + 1] = normalizeDialogButton(key, button, idx)
				end
			end
		end
	end
	if #normalized == 0 then
		normalized = { { Id = "OK", Text = "OK", Callback = function() end, Primary = true, Order = 1 } }
	end
	table.sort(normalized, function(left, right)
		return (left.Order or 0) < (right.Order or 0)
	end)
	return normalized
end

function DialogManager:SetLibrary(library)
	self.Library = library
	self.TextManager = library and library.TextManager
end

function DialogManager:Dialog(options)
	options = options or {}
	local Library = self.Library
	local win = Library and Library.ActiveWindow
	if not win then
		assert(false, "DialogManager: no active window!")
	end

	local rawButtons = options.FooterButtons or options.Buttons or options.buttons or {}
	local normalizedButtons = normalizeDialogButtons(rawButtons)

	local closable = options.Closable ~= false
	if options.OutsideClickDismiss ~= nil then
		closable = options.OutsideClickDismiss == true
	end
	local dialog = {
		id = options.Index or options.Id or options.id,
		title = options.Title or options.title or "Dialog",
		message = options.Description or options.Message or options.message or "",
		buttons = normalizedButtons,
		_dirtySort = false,
		width = options.Width or options.width or 320,
		closable = closable,
		autoDismiss = options.AutoDismiss ~= false,
		closed = false,
		onClose = options.OnClose or options.onClose,
		z = 200,
	}

	win.Dialogs = win.Dialogs or {}
	win.Dialogs[#win.Dialogs + 1] = dialog
	Library.Dialogues = Library.Dialogues or {}
	if dialog.id ~= nil then
		Library.Dialogues[dialog.id] = dialog
	else
		Library.Dialogues[#Library.Dialogues + 1] = dialog
	end
	Library.ActiveDialog = dialog
	if win._activateModal then
		win:_activateModal(dialog)
	end

	function dialog:Destroy()
		self.closed = true
		if win.InputFocus == self then win.InputFocus = nil end
		if Library and Library.ActiveDialog == self then
			Library.ActiveDialog = win:_topDialog()
		end
	end

	function dialog:SetTitle(text)
		self.title = text or ""
	end

	function dialog:SetMessage(text)
		self.message = text or ""
	end

	function dialog:SetDescription(text)
		self.message = text or ""
	end

	function dialog:AddFooterButton(id, info)
		info = type(info) == "table" and info or { Text = tostring(info or id) }
		local button = normalizeDialogButton(id, info, #self.buttons + 1)
		button.Id = tostring(id)
		self.buttons[#self.buttons + 1] = button
		self._dirtySort = true
		return button
	end

	function dialog:RemoveFooterButton(id)
		for index = #self.buttons, 1, -1 do
			if tostring(self.buttons[index].Id) == tostring(id) then
				table.remove(self.buttons, index)
				return true
			end
		end
		return false
	end

	function dialog:SetButtonDisabled(id, state)
		for _, button in ipairs(self.buttons) do
			if tostring(button.Id) == tostring(id) then
				button.Disabled = state == true
				return true
			end
		end
		return false
	end

	function dialog:SetButtonOrder(id, order)
		order = tonumber(order)
		assert(order, "Dialog button order must be a number!")
		for _, button in ipairs(self.buttons) do
			if tostring(button.Id) == tostring(id) then
				button.Order = order
				self._dirtySort = true
				return true
			end
		end
		return false
	end

	function dialog:Dismiss()
		self:Destroy()
	end

	return dialog
end

function DialogManager:RenderDialogs(window)
	if not window.Dialogs or #window.Dialogs == 0 then
		if self.Library then self.Library.ActiveDialog = nil end
		return nil
	end

	local textManager = self.TextManager
	if not textManager then
		assert(false, "DialogManager: TextManager not set (call SetLibrary first)!")
	end
	local Library = self.Library
	local scale = window:GetScale()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
	for i = #window.Dialogs, 1, -1 do
		local dialog = window.Dialogs[i]
		if dialog.closed then
			table.remove(window.Dialogs, i)
			if Library and Library.Dialogues then
				if dialog.id ~= nil and Library.Dialogues[dialog.id] == dialog then
					Library.Dialogues[dialog.id] = nil
				else
					for j = #Library.Dialogues, 1, -1 do
						if Library.Dialogues[j] == dialog then
							table.remove(Library.Dialogues, j)
						end
					end
				end
			end
			if Library then
				Library.ActiveDialog = window:_topDialog()
			end
			if dialog.onClose then
				safeCall(dialog.onClose)
			end
		end
	end

	local topDialog = window.Dialogs[#window.Dialogs]
	if Library then
		Library.ActiveDialog = topDialog
	end
	if not topDialog then
		window.ModalOwner = nil
		if window.InputFocus and window.InputFocus.closed then window.InputFocus = nil end
		return nil
	end
	window.ModalOwner = topDialog
	window.InputFocus = topDialog

	for dialogIndex, dialog in ipairs(window.Dialogs) do
		local z = Layers.Dialog + (dialogIndex - 1) * 16
		if dialog._dirtySort then
			table.sort(dialog.buttons, function(left, right)
				return (left.Order or 0) < (right.Order or 0)
			end)
			dialog._dirtySort = false
		end
		local dw = math.floor(dialog.width * scale)
		local pad = math.floor(12 * scale)
		local lineH = math.floor(16 * scale)
		local textFont = window.Theme.Font or Onyx.Font or Drawing.Fonts.SystemBold
		local msgLines = wrapTextLines(dialog.message or "", math.max(40, dw - pad * 2), 14, 16, textFont)
		local contentH = math.floor(34 * scale) + (#msgLines * lineH) + math.floor(46 * scale)
		local maxDh = math.max(math.floor(120 * scale), vp.Y - 32)
		local dh = math.min(maxDh, math.max(math.floor(120 * scale), contentH + pad * 2))
		local dx = math.floor((vp.X - dw) / 2)
		local dy = math.floor((vp.Y - dh) / 2)
		local backdropColor = blackColor
		local panelColor = window.Theme.Background
		local panelOutline = window.Theme.Outline

		window:_square(0, 0, vp.X, vp.Y, backdropColor, true, 0.6, 0, z)
		window:_square(dx, dy, dw, dh, panelColor, true, 1, 8, z + 1)
		window:_square(dx, dy, dw, dh, panelOutline, false, 1, 8, z + 2)

		local titleY = dy + pad
		window:_text(
			textManager:Fit(dialog.title, dw - pad * 2, 18, textFont, scale),
			dx + pad, titleY,
			window.Theme.Text, 18,
			textFont, false, false, z + 3
		)

		window:_line(dx + pad, titleY + math.floor(22 * scale), dx + dw - pad, titleY + math.floor(22 * scale), window.Theme.Outline, 1, z + 3)

		local btnY = dy + dh - math.floor(36 * scale)
		local msgY = titleY + math.floor(30 * scale)
		for lineIdx, lineText in ipairs(msgLines) do
			local lineY = msgY + (lineIdx - 1) * lineH
			if lineY + lineH > btnY - math.floor(4 * scale) then break end
			window:_text(lineText, dx + pad, lineY, window.Theme.Muted, 14, textFont, false, false, z + 3)
		end

		local btnGap = math.floor(8 * scale)
		local btnH = math.floor(28 * scale)
		local btnWidths = {}
		local totalBtnW = 0

		for i, btn in ipairs(dialog.buttons) do
			local btnLabel = btn.Title or btn.Text or "OK"
			local bw = math.max(math.floor(60 * scale), math.floor(textManager:Measure(btnLabel, 14, textFont, scale) + math.floor(24 * scale)))
			btnWidths[i] = bw
			totalBtnW = totalBtnW + bw + (i > 1 and btnGap or 0)
		end

		local bx = dx + math.floor((dw - totalBtnW) / 2)
		if dialog == topDialog and window.Mouse1Clicked and not window:_over(dx, dy, dw, dh) then
			if dialog.closable then dialog:Destroy() end
			window.Mouse1Clicked = false
		end
		for i, btn in ipairs(dialog.buttons) do
			local bw = btnWidths[i]
			local btnLabel = btn.Title or btn.Text or "OK"
			local variant = tostring(btn.Variant or (btn.Risky and "Destructive" or (btn.Primary and "Primary" or "Secondary")))
			local primary = variant == "Primary"
			local destructive = variant == "Destructive"
			local ghost = variant == "Ghost"
			local btnColor = destructive and Color3.fromRGB(220, 38, 38) or (primary and window.Theme.Text or (ghost and window.Theme.Background or window.Theme.Surface))
			local hovered = window:_hover(bx, btnY, bw, btnH, dialog)
			if btn.Disabled then
				btnColor = window.Theme.Main
			elseif hovered then
				btnColor = destructive and Color3.fromRGB(235, 70, 85) or (primary and window.Theme.Text or window.Theme.Surface2)
			end
			local outlineColor = btn.Disabled and window.Theme.SoftOutline or (primary and window.Theme.Text or (destructive and Color3.fromRGB(220, 38, 38) or (ghost and window.Theme.Background or (hovered and window.Theme.Outline2 or window.Theme.Outline))))
			local textColor = btn.Disabled and window.Theme.DimText or (primary and window.Theme.Background or window.Theme.Text)

			window:_square(bx, btnY, bw, btnH, btnColor, true, 1, 5, z + 4)
			window:_square(bx, btnY, bw, btnH, outlineColor, false, 1, 5, z + 5)
			window:_textCenter(
				textManager:Fit(btnLabel, bw - math.floor(12 * scale), 14, textFont, scale),
				bx, btnY, bw, btnH,
				textColor, 14, z + 6
			)

			if dialog == topDialog and not btn.Disabled and hovered and window:_click(bx, btnY, bw, btnH, dialog) then
				if btn.Callback then
					safeCall(btn.Callback, dialog)
				end
				if btn.Close == true or (btn.Close ~= false and dialog.autoDismiss ~= false) then
					dialog:Destroy()
				end
				window.Mouse1Clicked = false
			end
			bx = bx + bw + btnGap
		end
	end
end

local NotificationManager = {}

local slideTime = 0.3
local validNotifySides = {
	Left = "Left",
	Right = "Right",
	TopLeft = "TopLeft",
	TopRight = "TopRight",
	BottomLeft = "BottomLeft",
	BottomRight = "BottomRight",
}
local function normalizeNotifySide(side)
	return validNotifySides[tostring(side or "Right")] or "Right"
end

function NotificationManager:SetLibrary(library)
	self.Library = library
	self.TextManager = library and library.TextManager
end

function NotificationManager:Notify(message, title, duration, extra)
	local Library = self.Library
	local win = Library and Library.ActiveWindow
	if not win then
		assert(false, "NotificationManager: no active window!")
	end

	local persist = false
	local onClickCb = nil
	local titleColor = nil
	local descColor = nil
	local soundId = nil
	local volume = nil
	if type(message) == "table" then
		local info = message
		title = info.Title or info.title or title
		duration = info.Time or info.Duration or info.duration or duration
		persist = info.Persist == true
		onClickCb = info.Callback
		titleColor = info.TitleColor
		descColor = info.DescriptionColor
		soundId = info.SoundId
		volume = info.Volume
		message = info.Description or info.Text or info.Message or info.description or ""
	elseif type(title) == "number" then
		soundId = duration
		volume = extra
		duration = title
		title = nil
	end

	local life = tonumber(duration) or 5
	local notif = {
		message = tostring(message or ""),
		title = title,
		titleColor = titleColor,
		descColor = descColor,
		soundId = soundId,
		volume = volume,
		persist = persist,
		created = tick(),
		duration = life,
		expires = persist and math.huge or (tick() + life),
		onClick = nil,
		onDismiss = nil,
		_onClick = onClickCb,
		closed = false,
	}

	notif.destroy = function()
		if notif.closed then return end
		notif.closed = true
		if not notif._dismissed and type(notif._onDismiss) == "function" then
			notif._dismissed = true
			safeCall(notif._onDismiss)
		end
	end
	notif.Destroy = notif.destroy

	notif.setTitle = function(text)
		notif.title = text or ""
		notif._cacheKey = nil
	end
	notif.ChangeTitle = function(_, text)
		notif.setTitle(text)
	end

	notif.setMessage = function(text)
		notif.message = text or ""
		notif._cacheKey = nil
	end
	notif.ChangeDescription = function(_, text)
		notif.setMessage(text)
	end
	notif._isNotification = true
	notif.hitbox = { x = 0, y = 0, w = 0, h = 0 }

	notif.onClick = function(cb)
		notif._onClick = cb
		return notif
	end

	notif.onDismiss = function(cb)
		notif._onDismiss = cb
		return notif
	end

	win.Notifications = win.Notifications or {}
	win.Notifications[#win.Notifications + 1] = notif
	return notif
end

function NotificationManager:Progress(title, message, duration)
	local notif = self:Notify(message, title, duration or 5)
	notif.progress = 0
	notif.setProgress = function(value)
		notif.progress = clamp(value, 0, 1)
	end
	return notif
end

function NotificationManager:RenderNotifications(window)
	if not window.Notifications or #window.Notifications == 0 then
		return nil
	end

	local textManager = self.TextManager
	local scale = window:GetScale()
	local now = tick()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
	local margin = math.floor(10 * scale)
	local stackY = 0
	local notifW = math.floor(280 * scale)
	local side = normalizeNotifySide(window.NotifySide)
	local isLeft = side == "Left" or side == "TopLeft" or side == "BottomLeft"
	local isBottom = side == "BottomLeft" or side == "BottomRight"
	local textFont = window.Theme.Font or Onyx.Font or Drawing.Fonts.SystemBold

	for i = #window.Notifications, 1, -1 do
		local notif = window.Notifications[i]
		if notif.closed or now >= notif.expires + slideTime then
			if not notif._dismissed and type(notif._onDismiss) == "function" then
				notif._dismissed = true
				safeCall(notif._onDismiss)
			end
			table.remove(window.Notifications, i)
		end
	end

	for _, notif in ipairs(window.Notifications) do
		local textSize = 14
		local scaledTextSize = math.floor(textSize * scale + 0.5)
		local pad = math.floor(10 * scale)
		local lineH = math.floor(15 * scale)
		local fullText = notif.title and notif.title ~= "" and (notif.title .. "\n" .. notif.message)
			or notif.message
		local msgWidth = notifW - pad * 2
		local cacheKey = tostring(scale) .. "\0" .. tostring(notifW) .. "\0" .. tostring(textFont) .. "\0" .. fullText
		local lines = notif._lines
		local widestW = notif._widestW
		if notif._cacheKey ~= cacheKey or not lines then
			lines = {}
			local maxLines = 6
			local truncated = false

			local function pushLine(line)
				if #lines >= maxLines then
					truncated = true
					return false
				end
				lines[#lines + 1] = line
				return true
			end

			local function pushWordChunks(word)
				local idx = 1
				local chunkStart = 1
				local chunkW = 0
				while idx <= #word do
					local ch, nextIdx = nextUtf8Char(word, idx)
					local cw = scaledTextSize * glyphWidthFactor(ch, textFont)
					if chunkW + cw > msgWidth and idx > chunkStart then
						if not pushLine(word:sub(chunkStart, idx - 1)) then
							return ""
						end
						chunkStart = idx
						chunkW = cw
					else
						chunkW = chunkW + cw
					end
					idx = nextIdx
				end
				return word:sub(chunkStart)
			end

			for rawLine in (fullText .. "\n"):gmatch("(.-)\n") do
				if truncated then break end
				if rawLine == "" then
					pushLine("")
				else
					local current = ""
					for word in rawLine:gmatch("%S+") do
						local nextLine = current == "" and word or (current .. " " .. word)
						if textManager:Measure(nextLine, scaledTextSize, textFont) <= msgWidth then
							current = nextLine
						else
							if current ~= "" then
								if not pushLine(current) then
									current = ""
									break
								end
							end
							if textManager:Measure(word, scaledTextSize, textFont) > msgWidth then
								current = pushWordChunks(word)
								if truncated then break end
							else
								current = word
							end
						end
					end
					if current ~= "" then
						pushLine(current)
					end
				end
			end

			if truncated and #lines == maxLines then
				local lastLine = lines[maxLines]
				local ellFitted = textManager:Fit(lastLine .. "...", msgWidth, scaledTextSize, textFont)
				if ellFitted == "" then
					lines[maxLines] = "..."
				elseif ellFitted == lastLine .. "..." then
					lines[maxLines] = ellFitted
				else
					lines[maxLines] = textManager:Fit(lastLine .. " ", msgWidth, scaledTextSize, textFont)
				end
			end

			widestW = 0
			for _, line in ipairs(lines) do
				local lw = textManager:Measure(line, scaledTextSize, textFont)
				if lw > widestW then
					widestW = lw
				end
			end
			notif._lines = lines
			notif._widestW = widestW
			notif._cacheKey = cacheKey
		end
		local currentNotifW = math.max(math.floor(60 * scale), math.min(notifW, math.floor(widestW + pad * 2 + math.floor(10 * scale))))
		local notifH = pad * 2 + (#lines * lineH) + math.floor(7 * scale)

		local finalX = isLeft and margin or (vp.X - currentNotifW - margin)
		local hiddenX = isLeft and (-currentNotifW - math.floor(8 * scale)) or (vp.X + math.floor(8 * scale))
		local enter = clamp((now - notif.created) / slideTime, 0, 1)
		local leave = (not notif.persist and now > notif.expires) and (1 - clamp((now - notif.expires) / slideTime, 0, 1)) or 1
		local slide = math.min(enter, leave)
		slide = 1 - ((1 - slide) * (1 - slide))
		local x = hiddenX + (finalX - hiddenX) * slide
		local y = isBottom and (vp.Y - margin - stackY - notifH) or (margin + stackY)
		local safeDuration = math.max(notif.duration, 0.001)
		local barFill = notif.progress ~= nil and clamp(notif.progress, 0, 1) or (notif.persist and 1 or clamp((notif.expires - now) / safeDuration, 0, 1))

		local hb = notif.hitbox
		hb.x, hb.y, hb.w, hb.h = x, y, currentNotifW, notifH
		local over = window:_hover(x, y, currentNotifW, notifH, notif)
		if over and window.Mouse1Clicked then
			if notif._onClick then
				safeCall(notif._onClick)
			end
			window.Mouse1Clicked = false
		end

		window:_drawDropShadow(x, y, currentNotifW, notifH, 7, Layers.Notification)
		window:_square(x, y, currentNotifW, notifH, window.Theme.Background, true, 1, 7, Layers.Notification)
		window:_square(x, y, currentNotifW, notifH, window.Theme.SoftOutline, false, 1, 7, Layers.Notification + 1)
		for lineIndex, line in ipairs(lines) do
			window:_text(
				line,
				x + pad,
				y + pad + (lineIndex - 1) * lineH,
				lineIndex == 1 and (notif.titleColor or window.Theme.Text) or (notif.descColor or window.Theme.Muted),
				textSize,
				textFont,
				false,
				false,
				Layers.Notification + 3
			)
		end
		local barPad = math.floor(8 * scale)
		local barW = currentNotifW - barPad * 2
		local barH = math.max(2, math.floor(2 * scale))
		local barY = y + notifH - barH - math.floor(4 * scale)
		local accentColor = notif.accent or window.Accent or window.Theme.Accent
		window:_square(x + barPad, barY, barW, barH, window.Theme.Main, true, 0.6, 1, Layers.Notification + 2)
		if barFill > 0 then
			window:_square(x + barPad, barY, math.max(2, math.floor(barW * barFill + 0.5)), barH, accentColor, true, 1, 1, Layers.Notification + 4)
		end
		stackY = stackY + notifH + math.floor(10 * scale)
	end
end

local IconAssets = (_G.Onyx and _G.Onyx.Assets) or {}
local IconAliases = {
    chevron = "chevron-down",
    chevrondown = "chevron-down",
    chevronup = "chevron-up",
    drag = "move",
    resize = "move-diagonal-2",
    sliders = "sliders-horizontal",
    ["sliders-vertical"] = "sliders-horizontal",
    ["alert-triangle"] = "triangle-alert",
    ["alert-circle"] = "circle-alert",
    ["help-circle"] = "circle-question-mark",
    ["more-horizontal"] = "ellipsis",
    ["more-vertical"] = "ellipsis-vertical",
    filter = "funnel",
    unlock = "lock-open",
    boxes = "layout-grid",
    box = "square",
    paintbrush = "palette",
    ["folder-cog"] = "folder",
    ["panel-left"] = "layout-panel-left",
    ["panel-right"] = "layout-panel-right",
    ["panel-top"] = "layout-panel-top",
    ["panel-bottom"] = "layout-panel-bottom",
    sidebar = "layout-panel-left",
}
local IconData = {
    check = IconAssets["assets/icons/check.png"],
    ["chevron-down"] = IconAssets["assets/icons/chevron-down.png"],
    ["chevron-up"] = IconAssets["assets/icons/chevron-up.png"],
    gift = IconAssets["assets/icons/gift.png"],
    key = IconAssets["assets/icons/key.png"],
    move = IconAssets["assets/icons/move.png"],
    ["move-diagonal-2"] = IconAssets["assets/icons/move-diagonal-2.png"],
    search = IconAssets["assets/icons/search.png"],
    settings = IconAssets["assets/icons/settings.png"],
    user = IconAssets["assets/icons/user.png"],
}

local IconDataDark = {}
local function isLightTheme()
    local bg = Theme and Theme.Background
    return bg ~= nil and (bg.R + bg.G + bg.B) > 1.5
end

Onyx.TextManager = TextManager
Onyx.DialogManager = DialogManager
Onyx.NotificationManager = NotificationManager

local function rgbToHsv(color)
    local r, g, b
    local colorType = type(color)
    if colorType == "table" or typeof(color) == "Color3" then
        r, g, b = color.R, color.G, color.B
    end
    if r == nil and (colorType == "table" or typeof(color) == "Color3") then
        r, g, b = color.r, color.g, color.b
    end
    if r == nil then
        local str = tostring(color)
        r, g, b = str:match("([%d%.]+)%D+([%d%.]+)%D+([%d%.]+)")
    end
    if r == nil then
        r, g, b = 0, 0, 0
    end
    r, g, b = tonumber(r), tonumber(g), tonumber(b)
    if math.max(r, g, b) > 1 then
        r, g, b = r / 255, g / 255, b / 255
    end
    local maxValue = math.max(r, g, b)
    local minValue = math.min(r, g, b)
    local delta = maxValue - minValue
    local hue = 0
    if delta > 0 then
        if maxValue == r then
            hue = ((g - b) / delta) % 6
        elseif maxValue == g then
            hue = ((b - r) / delta) + 2
        else
            hue = ((r - g) / delta) + 4
        end
        hue = hue / 6
    end
    local saturation = 0
    if maxValue > 0 then
        saturation = delta / maxValue
    end
    return hue, saturation, maxValue
end

local function roundNumber(value, decimals)
    decimals = tonumber(decimals) or 0
    if decimals <= 0 then
        return math.floor(value + 0.5)
    end
    local mult = 10 ^ decimals
    return math.floor(value * mult + 0.5) / mult
end

local function formatNumber(value, decimals)
    if decimals == false then
        return tostring(value)
    end
    decimals = tonumber(decimals) or 0
    local num = roundNumber(tonumber(value) or 0, decimals)
    if num == 0 then
        num = 0
    end
    if decimals <= 0 then
        return string.format("%.0f", num)
    end
    return string.format("%." .. tostring(decimals) .. "f", num)
end
local function _scaled(x, s) return math.floor(x * s + 0.5) end
local function _isToggle(w) return w.type == "toggle" or w.type == "checkbox" end
local function invalidateWindowSearch(window)
    if window and window.SearchText and window.SearchText ~= "" then
        window._lastSearchText = nil
        window._searchRevision = (window._searchRevision or 0) + 1
    end
end
local function invalidateSearch(widget)
    invalidateWindowSearch(widget._window or Onyx.ActiveWindow)
end
local function _fire(w, ...)
    if w.disabled == true then return end
    if _isToggle(w) or w.type == "dropdown" or w.type == "multidropdown" then invalidateSearch(w) end
    safeCall(w.callback, ...)
    safeCall(w.changed, ...)
end
local function finishDropdownDrag(widget, notify)
    if not widget._dragSelect then return end
    widget._dragSelect = nil
    if notify and not widget.destroyed then _fire(widget, widget.selected) end
end
local function isDropdownDivider(value)
    return type(value) == "table" and value.DropdownDivider == true
end
function Onyx:DropdownDivider(title)
    return { DropdownDivider = true, Title = title }
end
local function dropdownOptionKey(val)
    if typeof(val) == "Instance" then
        return "__inst:" .. tostring(val.Address)
    end
    return val
end
local function hasOption(options, value)
    local targetKey = dropdownOptionKey(value)
    for _, option in ipairs(options) do
        if not isDropdownDivider(option) and dropdownOptionKey(option) == targetKey then return true end
    end
    return false
end
local function appendUnique(list, seen, option)
    local kind = type(option)
    if kind == "string" or kind == "number" or kind == "boolean" or typeof(option) == "Instance" then
        local key = dropdownOptionKey(option)
        if seen[key] then return end
        seen[key] = true
    elseif hasOption(list, option) then
        return
    end
    list[#list + 1] = option
end
local function isDropdownArray(values)
    for key in pairs(values) do
        if type(key) ~= "number" or key < 1 or key % 1 ~= 0 then return false end
    end
    return true
end
local function normalizeDropdownValues(values)
    values = values or {}
    if isDropdownArray(values) then
        local count, maxIndex = 0, 0
        for key in pairs(values) do count = count + 1; maxIndex = math.max(maxIndex, key) end
        if maxIndex == count then return values, nil, nil end
        local keys = {}
        for key in pairs(values) do keys[#keys + 1] = key end
        table.sort(keys)
        local dense = {}
        for _, key in ipairs(keys) do dense[#dense + 1] = values[key] end
        return dense, nil, values
    end
    local keys = {}
    for key, value in pairs(values) do if not isDropdownDivider(value) then keys[#keys + 1] = key end end
    return keys, values, nil
end
local function normalizeOptionMap(values)
    if type(values) ~= "table" then return values end
    local normalized = {}
    for k, v in pairs(values) do
        normalized[dropdownOptionKey(k)] = v
    end
    return normalized
end
local function setDropdownOptions(widget, values)
    local options, labels, source = normalizeDropdownValues(values)
    widget.options = options
    widget._optionLabelSource = labels
    widget.optionLabels = labels and normalizeOptionMap(labels) or nil
    widget.optionSource = source
end
local function dropdownLabel(widget, value)
    if widget.optionLabels then
        local mapped = widget.optionLabels[dropdownOptionKey(value)]
        if mapped ~= nil then return mapped end
        return widget.optionLabels[value]
    end
    return value
end
local function dropdownListLabel(widget, value)
    local label = dropdownLabel(widget, value)
    if widget.formatListValue then
        local formatted = widget.formatListValue(label)
        if formatted ~= nil and formatted ~= false then label = formatted end
    end
    return tostring(label)
end
local function isDropdownOptionDisabled(widget, value)
    local label = dropdownLabel(widget, value)
    for _, disabledValue in ipairs(widget.disabledValues or {}) do
        if disabledValue == value or disabledValue == label then return true end
    end
    return false
end
local function dropdownSelection(options, value)
    local selected = {}
    if type(value) == "table" then
        if #value > 0 and type(value[1]) ~= "boolean" then
            for _, item in ipairs(value) do
                if hasOption(options, item) then selected[dropdownOptionKey(item)] = true end
            end
        else
            for item, active in pairs(value) do
                if active == true and hasOption(options, item) then selected[dropdownOptionKey(item)] = true end
            end
        end
    elseif value ~= nil and hasOption(options, value) then
        selected[dropdownOptionKey(value)] = true
    end
    return selected
end
local function sameSelection(left, right)
    for value in pairs(left) do if not right[value] then return false end end
    for value in pairs(right) do if not left[value] then return false end end
    return true
end
local function updateDropdownOptions(widget, values)
    local endedDrag = widget._dragSelect ~= nil
    widget._dragSelect = nil
    setDropdownOptions(widget, values)
    invalidateSearch(widget)
    local available = {}
    for _, value in ipairs(widget.options) do
        if not isDropdownDivider(value) then available[dropdownOptionKey(value)] = true end
    end
    local changed = false
    if widget.type == "multidropdown" then
        for key in pairs(widget.selected) do
            if not available[key] then widget.selected[key] = nil; changed = true end
        end
    elseif widget.value ~= nil and not available[dropdownOptionKey(widget.value)] then
        widget.value = nil
        changed = true
    end
    if changed or endedDrag then _fire(widget, widget.type == "multidropdown" and widget.selected or widget.value) end
end
local function setDrawingValue(object, meta, key, value)
    if key == "Color" then
        local r, g, b = value.R, value.G, value.B
        if meta.colorR ~= r or meta.colorG ~= g or meta.colorB ~= b then
            object.Color = value
            meta.colorR, meta.colorG, meta.colorB = r, g, b
        end
        return
    end
    if meta[key] ~= value then
        object[key] = value
        meta[key] = value
    end
end
local function setDrawingPosition(object, meta, x, y)
    if meta.positionX ~= x or meta.positionY ~= y then
        object.Position = Vector2.new(x, y)
        meta.positionX, meta.positionY = x, y
    end
end
local function setDrawingSize(object, meta, x, y)
    if meta.sizeX ~= x or meta.sizeY ~= y then
        object.Size = Vector2.new(x, y)
        meta.sizeX, meta.sizeY = x, y
    end
end
local function setDrawingLine(object, meta, x1, y1, x2, y2)
    if meta.fromX ~= x1 or meta.fromY ~= y1 then
        object.From = Vector2.new(x1, y1)
        meta.fromX, meta.fromY = x1, y1
    end
    if meta.toX ~= x2 or meta.toY ~= y2 then
        object.To = Vector2.new(x2, y2)
        meta.toX, meta.toY = x2, y2
    end
end

local function normalizeColorInput(value)
    if typeof(value) == "Color3" then return value end
    if type(value) == "table" then
        local r = value.R ~= nil and value.R or value.r
        local g = value.G ~= nil and value.G or value.g
        local b = value.B ~= nil and value.B or value.b
        if r ~= nil and g ~= nil and b ~= nil then
            r, g, b = tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0
            if math.max(r, g, b) > 1 then
                return Color3.fromRGB(clamp(r, 0, 255), clamp(g, 0, 255), clamp(b, 0, 255))
            end
            return Color3.new(clamp(r, 0, 1), clamp(g, 0, 1), clamp(b, 0, 1))
        end
        if value[1] ~= nil then
            return Color3.fromHSV(clamp(tonumber(value[1]) or 0, 0, 1), clamp(tonumber(value[2]) or 0, 0, 1), clamp(tonumber(value[3]) or 0, 0, 1))
        end
    end
    return nil
end
local function normalizeTransparency(value)
    if value == nil then return 0 end
    assert(type(value) == "number" and value == value and value >= 0 and value <= 1, "ColorPicker Transparency must be between 0 and 1!")
    return value
end
local function makeHandle(widget)
    local handle = {}
    handle.Widget = widget
    handle.__index = handle

    function handle:Get()
        if _isToggle(widget) then
            return widget.value == true
        elseif widget.type == "slider" then
            return widget.value
        elseif widget.type == "dropdown" then
            return widget.value
        elseif widget.type == "multidropdown" then
            return widget.selected
        elseif widget.type == "colorpicker" then
            return widget.value, widget.transparency
        elseif widget.type == "keybind" then
            return widget.value
        elseif widget.type == "textbox" or widget.type == "keybox" then
            return widget.value
        elseif widget.type == "label" then
            return widget.text
        end
        return widget.value
    end
    function handle:GetState()
        if widget.type == "keybind" then
            return widget._state == true
        end
        return widget.value == true
    end

    function handle:Set(value)
        if _isToggle(widget) then
            widget.value = value == true
            _fire(widget, widget.value)
        elseif widget.type == "slider" then
            local v = tonumber(value)
            assert(v, "Slider value must be a number!")
            v = clamp(v, widget.min, widget.max)
            if widget.rounding ~= false then v = roundNumber(v, widget.rounding) end
            widget.value = clamp(v, widget.min, widget.max)
            widget.Value = widget.value
            _fire(widget, widget.value)
        elseif widget.type == "dropdown" then
            if value == nil then
                if not widget.allowNull then return end
                widget.value = nil
                _fire(widget, nil)
            elseif hasOption(widget.options, value) then
                widget.value = value
                _fire(widget, widget.value)
            end
        elseif widget.type == "multidropdown" then
            widget.selected = dropdownSelection(widget.options, value)
            _fire(widget, widget.selected)
        elseif widget.type == "colorpicker" then
            local color = normalizeColorInput(value)
            if color then
                handle:SetValueRGB(color, widget.transparency)
            end
        elseif widget.type == "textbox" or widget.type == "keybox" then
            widget.value = tostring(value or "")
            _fire(widget, widget.value)
        elseif widget.type == "keybind" then
            local function normKey(k)
                if k == nil or k == 0 or k == "None" or k == "" then return nil end
                return k
            end
            if type(value) == "table" then
                if value[1] ~= nil then
                    widget.value = normKey(value[1])
                elseif value.Key ~= nil or value.key ~= nil then
                    widget.value = normKey(value.Key ~= nil and value.Key or value.key)
                elseif value.Mode ~= nil or value.mode ~= nil then
                    widget.value = nil
                end
                widget.mode = value[2] or value.Mode or value.mode or widget.mode
                if value.Modifiers ~= nil or value.modifiers ~= nil then
                    widget.modifiers = value.Modifiers or value.modifiers
                end
            else
                widget.value = normKey(value)
            end
            safeCall(widget.changed, widget.value, widget.modifiers)
        end
    end
    function handle:SetValue(value, extra)
        if widget.type == "colorpicker" and value ~= nil then
            local color = normalizeColorInput(value)
            if color then
                return handle:SetValueRGB(color, extra ~= nil and extra or widget.transparency)
            end
        elseif widget.type == "keybind" and extra ~= nil and type(value) ~= "table" then
            widget.mode = extra
        end
        return handle:Set(value)
    end
    function handle:SetValueRGB(color, transparency)
        if widget.type == "colorpicker" then
            local resolved = normalizeColorInput(color)
            assert(resolved, "ColorPicker color must be a Color3 or RGB table!")
            widget.value = resolved
            widget.transparency = widget.transparencyEnabled and clamp(tonumber(transparency) or 0, 0, 1) or 0
            widget.hue, widget.sat, widget.vib = rgbToHsv(resolved)
            _fire(widget, widget.value, widget.transparency)
        end
    end
    function handle:SetHSVFromRGB(color)
        if widget.type == "colorpicker" and color then
            handle:SetValueRGB(color, widget.transparency)
        end
    end
    function handle:RunChanged(...)
        if _isToggle(widget) then
            _fire(widget, widget.value)
        elseif widget.type == "slider" then
            _fire(widget, widget.value)
        elseif widget.type == "dropdown" then
            _fire(widget, widget.value)
        elseif widget.type == "multidropdown" then
            _fire(widget, widget.selected)
        elseif widget.type == "colorpicker" then
            _fire(widget, widget.value, widget.transparency)
        elseif widget.type == "keybind" then
            _fire(widget, widget.value, widget.mode)
        elseif widget.type == "textbox" or widget.type == "keybox" then
            _fire(widget, widget.value)
        end
    end
    function handle:DoClick(...)
        if widget.type == "keybind" then
            if widget.mode == "Toggle" then
                widget._state = not widget._state
                _fire(widget, widget._state)
            else
                _fire(widget, true)
            end
        elseif widget.callback then
            safeCall(widget.callback, ...)
        end
    end

    function handle:OnChanged(cb)
        widget.changed = cb
    end
    function handle:OnClick(cb)
        if widget.type == "keybind" then
            if widget.callback then
                local old = widget.callback
                widget.callback = function(v)
                    old(v)
                    if type(cb) == "function" then cb(v) end
                end
            else
                widget.callback = cb
            end
        else
            widget.callback = cb
        end
    end
    function handle:SetText(text)
        widget.label = tostring(text or "")
        widget.text = tostring(text or "")
        invalidateSearch(widget)
    end
    function handle:SetColor(color)
        widget.color = color
    end
    function handle:SetVisible(visible)
        widget.visible = visible == true
        invalidateSearch(widget)
        if not widget.visible then
            local win = widget._window or Onyx.ActiveWindow
            if win and win._closeClippedWidget then
                win:_closeClippedWidget(widget)
            end
        end
    end
    function handle:Destroy()
        if widget.destroyed then return end
        finishDropdownDrag(widget, false)
        widget.destroyed = true
        widget.visible = false
        invalidateSearch(widget)
        widget.popup = nil
        local win = widget._window or Onyx.ActiveWindow
        if win and win._closeClippedWidget then
            win:_closeClippedWidget(widget)
        end
        if widget._parentPair then
            local pair = widget._parentPair
            if pair.left == widget then
                pair.left = nil
            elseif pair.right == widget then
                pair.right = nil
            end
            widget._parentPair = nil
            if not pair.left and not pair.right then
                pair.destroyed = true
                pair.visible = false
                local pairContainer = pair._container or (pair._section and pair._section.widgets)
                if pairContainer then
                    for i = #pairContainer, 1, -1 do
                        if pairContainer[i] == pair then
                            table.remove(pairContainer, i)
                            break
                        end
                    end
                end
            end
        end
        local container = widget._container or (widget._section and widget._section.widgets)
        if container then
            for i = #container, 1, -1 do
                if container[i] == widget then
                    table.remove(container, i)
                    break
                end
            end
        end
        if widget.addons then
            for _, addon in ipairs(widget.addons) do
                addon.destroyed = true
                addon.visible = false
                if addon.id then
                    local registered = Onyx.Options[addon.id]
                    if registered and registered.Widget == addon then Onyx.Options[addon.id] = nil end
                end
            end
            widget.addons = {}
        end
        if widget.id then
            for _, registry in ipairs({ Onyx.Options, Onyx.Toggles, Onyx.Labels, Onyx.Buttons }) do
                local registered = registry[widget.id]
                if registered and registered.Widget == widget then registry[widget.id] = nil end
            end
        end
    end
    function handle:SetDisabled(disabled)
        widget.disabled = disabled == true
        invalidateSearch(widget)
        if widget.disabled then
            local win = widget._window or Onyx.ActiveWindow
            if win and win._closeClippedWidget then
                win:_closeClippedWidget(widget)
            end
        end
        return handle
    end
    function handle:Lock(tier)
        self:SetDisabled(true)
        widget.disabledTooltip = tier and ("Requires " .. tostring(tier)) or "Locked"
        return handle
    end
    function handle:SetTooltip(tooltip)
        widget.tooltip = tooltip and tostring(tooltip) or nil
        invalidateSearch(widget)
    end
    function handle:SetMenuVisibility(visible)
        assert(widget.type == "keybind" and type(visible) == "boolean", "Keybind menu visibility must be a boolean!")
        widget.menuVisible = visible
    end
    function handle:SetKey(key)
        local resolved = (key ~= 0 and key ~= "None" and key ~= "") and key or nil
        if widget.type == "keybind" then
            widget.value = resolved
        else
            widget.keybind = resolved
        end
    end
    function handle:SetPlaceholder(text)
        widget.placeholder = tostring(text or "")
    end
    function handle:GetId()
        return widget.id
    end

    function handle:SetMin(value)
        if widget.type == "slider" then
            value = tonumber(value)
            assert(value and value < widget.max, "Slider minimum must be lower than maximum!")
            widget.min, widget.Min = value, value
            if widget.value < value then handle:Set(value) end
        end
    end
    function handle:SetMax(value)
        if widget.type == "slider" then
            value = tonumber(value)
            assert(value and value > widget.min, "Slider maximum must be greater than minimum!")
            widget.max, widget.Max = value, value
            if widget.value > value then handle:Set(value) end
        end
    end
    function handle:SetPrefix(value)
        if widget.type == "slider" then
            widget.prefix = tostring(value or "")
        end
    end
    function handle:SetSuffix(value)
        if widget.type == "slider" then
            widget.suffix = tostring(value or "")
        end
    end
    function handle:SetCompact(value)
        if widget.type == "slider" then widget.compact = value == true end
    end
    function handle:SetHideMax(value)
        if widget.type == "slider" then widget.hideMax = value == true end
    end
    function handle:Refresh(newOptions, newDefault)
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            if newDefault == nil then
                updateDropdownOptions(widget, newOptions)
                return
            end
            local endedDrag = widget._dragSelect ~= nil
            widget._dragSelect = nil
            setDropdownOptions(widget, newOptions)
            invalidateSearch(widget)
            if widget.type == "multidropdown" then
                local selected = dropdownSelection(widget.options, newDefault)
                local changed = not sameSelection(widget.selected, selected)
                widget.selected = selected
                if changed or endedDrag then _fire(widget, selected) end
            else
                local value
                if hasOption(widget.options, newDefault) then value = newDefault end
                local changed = widget.value ~= value
                widget.value = value
                if changed or endedDrag then _fire(widget, value) end
            end
        end
    end
    function handle:SetValues(values)
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            updateDropdownOptions(widget, values)
        end
    end
    function handle:AddValues(values)
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            if type(values) == "string" then values = { values } end
            values = values or {}
            local isArray = isDropdownArray(values)
            local additions = values
            if isArray then additions = normalizeDropdownValues(values) end
            if widget.optionLabels then
                local labelSource = widget._optionLabelSource or widget.optionLabels
                local function setLabelEntry(key, val)
                    local norm = dropdownOptionKey(key)
                    for existingKey in pairs(labelSource) do
                        if dropdownOptionKey(existingKey) == norm then
                            labelSource[existingKey] = val
                            return
                        end
                    end
                    labelSource[key] = val
                end
                if isArray then
                    for _, value in ipairs(additions) do
                        setLabelEntry(value, value)
                    end
                else
                    for key, value in pairs(additions) do
                        setLabelEntry(key, value)
                    end
                end
                setDropdownOptions(widget, labelSource)
            elseif widget.optionSource then
                local source = widget.optionSource
                if isArray then
                    for _, value in ipairs(additions) do table.insert(source, value) end
                else
                    for _, value in pairs(additions) do table.insert(source, value) end
                end
                setDropdownOptions(widget, source)
            else
                if isArray then
                    for _, value in ipairs(additions) do widget.options[#widget.options + 1] = value end
                else
                    for _, value in pairs(additions) do widget.options[#widget.options + 1] = value end
                end
            end
            invalidateSearch(widget)
        end
    end
    function handle:SetDisabledValues(values)
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            widget.disabledValues = values or {}
        end
    end
    function handle:AddDisabledValues(values)
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            if type(values) == "string" then values = { values } end
            for _, value in ipairs(values or {}) do
                widget.disabledValues[#widget.disabledValues + 1] = value
            end
        end
    end
    function handle:SetValueImages(values)
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            widget.valueImages = normalizeOptionMap(values or {})
            widget._valueImageData = {}
            widget._valueImageLoading = {}
            widget._valueImageUrls = {}
            widget._valueImageRetry = {}
        end
    end
    function handle:AddValueImages(values)
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            widget.valueImages = widget.valueImages or {}
            widget._valueImageData = widget._valueImageData or {}
            widget._valueImageLoading = widget._valueImageLoading or {}
            widget._valueImageUrls = widget._valueImageUrls or {}
            widget._valueImageRetry = widget._valueImageRetry or {}
            for value, image in pairs(values or {}) do
                local key = dropdownOptionKey(value)
                if widget.valueImages[key] ~= image then
                    widget._valueImageData[key] = nil
                    widget._valueImageLoading[key] = nil
                    widget._valueImageUrls[key] = nil
                    widget._valueImageRetry[key] = nil
                end
                widget.valueImages[key] = image
            end
        end
    end
    function handle:SetDragSelect(state)
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            widget.dragSelect = state == true
            if not widget.dragSelect then finishDropdownDrag(widget, true) end
        end
    end
    function handle:AddOption(value)
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            handle:AddValues({ value })
        end
    end
    function handle:RemoveOption(value)
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            local targetKey = dropdownOptionKey(value)
            for i = #widget.options, 1, -1 do
                if dropdownOptionKey(widget.options[i]) == targetKey then
                    local endedDrag = widget._dragSelect ~= nil
                    widget._dragSelect = nil
                    if widget.optionSource then
                        local source, sourceIndex = widget.optionSource, 0
                        for key, candidate in pairs(source) do if dropdownOptionKey(candidate) == targetKey and key > sourceIndex then sourceIndex = key end end
                        source[sourceIndex] = nil
                        setDropdownOptions(widget, source)
                    else
                        table.remove(widget.options, i)
                        if widget.optionLabels then widget.optionLabels[targetKey] = nil; widget.optionLabels[value] = nil end
                        if widget._optionLabelSource then
                            for existingKey in pairs(widget._optionLabelSource) do
                                if dropdownOptionKey(existingKey) == targetKey then widget._optionLabelSource[existingKey] = nil end
                            end
                        end
                    end
                    invalidateSearch(widget)
                    local changed = false
                    if widget.type == "multidropdown" then
                        if widget.selected[targetKey] and not hasOption(widget.options, value) then
                            widget.selected[targetKey] = nil
                            changed = true
                        end
                    elseif dropdownOptionKey(widget.value) == targetKey and not hasOption(widget.options, value) then
                        widget.value = nil
                        for _, candidate in ipairs(widget.options) do
                            if not isDropdownDivider(candidate) and not isDropdownOptionDisabled(widget, candidate) then widget.value = candidate; break end
                        end
                        changed = true
                    end
                    if changed or endedDrag then _fire(widget, widget.type == "multidropdown" and widget.selected or widget.value) end
                    break
                end
            end
        end
    end
    function handle:GetActiveValues(countOnly)
        if widget.type == "multidropdown" then
            local result, seen = {}, {}

            for _, v in ipairs(widget.options) do
                if widget.selected[dropdownOptionKey(v)] then
                    appendUnique(result, seen, v)
                end
            end
            return countOnly and #result or result
        end
        if widget.value == nil or widget.value == "" then
            return countOnly and 0 or {}
        end
        return countOnly and 1 or { widget.value }
    end
    function handle:Select(value)
        if (widget.type == "dropdown" or widget.type == "multidropdown") and not hasOption(widget.options, value) then
            return
        end
        if widget.type == "dropdown" then
            widget.value = value
            _fire(widget, widget.value)
        elseif widget.type == "multidropdown" then
            widget.selected[dropdownOptionKey(value)] = true
            _fire(widget, widget.selected)
        end
    end
    function handle:Deselect(value)
        if widget.type == "multidropdown" then
            widget.selected[dropdownOptionKey(value)] = nil
            _fire(widget, widget.selected)
        elseif widget.type == "dropdown" and widget.allowNull then
            widget.value = nil
            _fire(widget, widget.value)
        end
    end
    function handle:GetOptions()
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            local copy = {}

            for _, v in ipairs(widget.options) do
                copy[#copy + 1] = v
            end
            return copy
        end
        return {}
    end
    function handle:Clear()
        if widget.type == "dropdown" or widget.type == "multidropdown" then
            local endedDrag = widget._dragSelect ~= nil
            widget._dragSelect = nil
            local changed = widget.type == "multidropdown" and next(widget.selected) ~= nil or widget.type == "dropdown" and widget.value ~= nil
            widget.options = {}
            if widget.optionLabels then table.clear(widget.optionLabels) end
            if widget._optionLabelSource then table.clear(widget._optionLabelSource) end
            widget.optionSource = nil
            invalidateSearch(widget)
            if widget.type == "multidropdown" then
                widget.selected = {}
            else
                widget.value = nil
            end
            if changed or endedDrag then _fire(widget, widget.type == "multidropdown" and widget.selected or widget.value) end
        end
    end
    function handle:Reset()
        if widget._default ~= nil then
            if widget.type == "multidropdown" then
                local sel = {}
                if type(widget._default) == "table" then
                    if #widget._default > 0 and type(widget._default[1]) ~= "boolean" then
                        for _, v in ipairs(widget._default) do
                            local resolved = v
                            if not widget.optionLabels and type(v) == "number" and not hasOption(widget.options, v) and widget.options[v] ~= nil then
                                resolved = widget.options[v]
                            end
                            sel[resolved] = true
                        end
                    else
                        for k, v in pairs(widget._default) do
                            if v == true then sel[k] = true end
                        end
                    end
                elseif not widget.optionLabels and type(widget._default) == "number" and widget.options[widget._default] ~= nil then
                    sel[widget.options[widget._default]] = true
                else
                    sel[widget._default] = true
                end
                handle:Set(sel)
            elseif widget.type == "dropdown" then
                if hasOption(widget.options, widget._default) then handle:Set(widget._default) else widget.value = nil; _fire(widget, nil) end
            elseif widget.type == "colorpicker" then
                handle:SetValueRGB(widget._default, widget._defaultTransparency or 0)
            elseif widget.type == "slider" then
                handle:Set(widget._default)
            else
                widget.value = widget._default
                _fire(widget, widget.value)
            end
        end
    end

    setmetatable(handle, {
        __index = function(t, k)
            if k == "Value" then
                return t:Get()
            end
            if k == "Disabled" then
                return widget.disabled == true
            end
            if k == "Values" and (widget.type == "dropdown" or widget.type == "multidropdown") then
                if widget.optionLabels then return widget.optionLabels end
                if widget.optionSource then return widget.optionSource end
                return widget.options
            end
            if k == "KeepDisabledValuePosition" and (widget.type == "dropdown" or widget.type == "multidropdown") then return widget.keepDisabledValuePosition == true end
            if widget.type == "slider" then
                if k == "Min" then return widget.min end
                if k == "Max" then return widget.max end
                if k == "Prefix" then return widget.prefix end
                if k == "Suffix" then return widget.suffix end
            end
            if k == "MenuVisible" and widget.type == "keybind" then return widget.menuVisible ~= false end
            if k == "NoUI" and widget.type == "keybind" then return widget.noUI == true end
            if k == "Transparency" and widget.type == "colorpicker" then
                return widget.transparency
            end
            if k == "Modifiers" then
                return widget.modifiers
            end
            if k == "Mode" then
                return widget.mode
            end
            return rawget(t, k)
        end,
        __newindex = function(t, k, v)
            if k == "Value" then
                return t:Set(v)
            end
            if k == "Values" and (widget.type == "dropdown" or widget.type == "multidropdown") then return t:SetValues(v) end
            if k == "KeepDisabledValuePosition" and (widget.type == "dropdown" or widget.type == "multidropdown") then widget.keepDisabledValuePosition = v == true; return end
            if widget.type == "slider" then
                if k == "Min" then return t:SetMin(v) end
                if k == "Max" then return t:SetMax(v) end
                if k == "Prefix" then return t:SetPrefix(v) end
                if k == "Suffix" then return t:SetSuffix(v) end
            end
            if k == "Mode" then
                widget.mode = v
                return
            end
            rawset(t, k, v)
        end,
    })
    return handle
end

local function estimateTextWidth(text, size, font)
    local scale = Onyx.ActiveWindow and Onyx.ActiveWindow:GetScale() or clamp((Onyx.DPIScale or 100) / 100, 0.5, 2.5)
    return TextManager:Measure(text, size or Onyx.FontSize or 14, font or (Theme and Theme.Font) or Onyx.Font, scale)
end
local function fitTextToWidth(text, maxWidth, size, font)
    local scale = Onyx.ActiveWindow and Onyx.ActiveWindow:GetScale() or clamp((Onyx.DPIScale or 100) / 100, 0.5, 2.5)
    return TextManager:Fit(text, maxWidth, size or Onyx.FontSize or 14, font or (Theme and Theme.Font) or Onyx.Font, scale)
end

function Onyx:SetWatermark(text)
    self.WatermarkText = tostring(text or "")
    if self.ActiveWindow and self.ActiveWindow.SetWatermark then
        self.ActiveWindow:SetWatermark(text)
    end
end
function Onyx:SetWatermarkVisibility(visible)
    self.WatermarkVisible = visible == true
    if self.ActiveWindow and self.ActiveWindow.SetWatermarkVisibility then
        self.ActiveWindow:SetWatermarkVisibility(visible)
    end
end
function Onyx:SetKeybindMenuVisible(state)
    if self.ActiveWindow then
        self.ActiveWindow:SetKeybindMenuVisible(state)
    end
end
local validFontNames = { "UI", "System", "SystemBold", "Minecraft", "Monospace", "Pixel", "Fortnite", "ProximaSoftBold" }
local function resolveFont(font)
    local fonts = Drawing and Drawing.Fonts
    if not fonts then return Onyx.Font end
    if type(font) == "string" then
        for _, name in ipairs(validFontNames) do
            if name:lower() == font:lower() and fonts[name] ~= nil then
                return fonts[name]
            end
        end
    elseif font ~= nil then
        for _, name in ipairs(validFontNames) do
            if fonts[name] == font then
                return font
            end
        end
    end
    return fonts.SystemBold or Onyx.Font
end
local function syncThemeScheme()
    Onyx.IsLightTheme = isLightTheme()
    if Onyx.Scheme then
        Onyx.Scheme.BackgroundColor = Theme.Background
        Onyx.Scheme.MainColor = Theme.Main
        Onyx.Scheme.AccentColor = Theme.Accent
        Onyx.Scheme.OutlineColor = Theme.Outline
        Onyx.Scheme.FontColor = Theme.Text
        Onyx.Scheme.RedColor = Theme.Red
        Onyx.Scheme.DestructiveColor = Theme.Destructive
        Onyx.Scheme.DarkColor = Theme.Dark
        Onyx.Scheme.WhiteColor = whiteColor
        Onyx.Scheme.Font = Theme.Font
    end
end
function Onyx:SetFont(font)
    local resolved = resolveFont(font)
    self.Font = resolved
    if Theme then Theme.Font = resolved end
    syncThemeScheme()
    local win = self.ActiveWindow
    if win and win._onFontChanged then
        win:_onFontChanged(resolved)
    end
end
function Onyx:GetTextBounds(text, font, size, width)
    local scale = clamp((self.DPIScale or 100) / 100, 0.5, 2.5)
    local resolved = font ~= nil and resolveFont(font) or (Theme and Theme.Font) or self.Font
    local textSize = size or self.FontSize or 14
    if width and width > 0 then
        local lines = wrapTextLines(text, width, textSize, 100, resolved)
        return widestLineWidth(lines, textSize, resolved), #lines * resolvedTextSize(textSize, scale)
    end
    return TextManager:MeasureBounds(text, textSize, resolved, scale)
end
function Onyx:GetBetterColor(color, add)
    add = tonumber(add) or 0
    local delta = self.IsLightTheme and (-add * 4) or (add * 2)
    return Color3.fromRGB(
        clamp(math.floor(color.R * 255 + delta + 0.5), 0, 255),
        clamp(math.floor(color.G * 255 + delta + 0.5), 0, 255),
        clamp(math.floor(color.B * 255 + delta + 0.5), 0, 255)
    )
end
function Onyx:GetLighterColor(color)
    local h, s, v = Color3.toHSV(color)
    return Color3.fromHSV(h, clamp(s - 0.1, 0, 1), clamp(v + 0.1, 0, 1))
end
function Onyx:GetDarkerColor(color)
    local h, s, v = Color3.toHSV(color)
    return Color3.fromHSV(h, s, clamp(v * 0.5, 0, 1))
end
function Onyx:UpdateDependencyBoxes(immediate)
    local window = self.ActiveWindow
    if window then
        window:_refreshDependencyInteractions()
        if immediate == true then
            window._lastSearchText = nil
        end
        if window.SearchText ~= "" then self:UpdateSearch(window.SearchText) end
    end
end
function Onyx:UpdateAddons()
    local window = self.ActiveWindow
    if not window then return end
    if window._refreshDependencyInteractions then
        window:_refreshDependencyInteractions()
    end
    if window._syncToggleKeypickerAddons then
        for _, toggle in pairs(self.Toggles) do
            if toggle and toggle.Widget then
                window:_syncToggleKeypickerAddons(toggle.Widget)
            end
        end
    end
    if window.SearchText and window.SearchText ~= "" then
        self:UpdateSearch(window.SearchText)
    end
end
function Onyx:UpdateSearch(searchText)
    assert(type(searchText) == "string", "Search text must be a string!")
    self.SearchText = searchText
    local window = self.ActiveWindow
    self.Searching = searchText:find("%S") ~= nil and (self.GlobalSearch or not (window and window.ActiveTab and window.ActiveTab.IsKeyTab))
    if window then
        window.SearchText = searchText
        window._lastSearchText = nil
        window:_selectSearchTab()
    end
end
function Onyx:SetNotifySide(side)
    self.NotifySide = normalizeNotifySide(side)
    if self.ActiveWindow then
        self.ActiveWindow.NotifySide = self.NotifySide
    end
end
function Onyx:SetDPIScale(percent)
    percent = tonumber(percent) or 100
    percent = math.floor(clamp(percent, 50, 250) + 0.5)
    self.DPIScale = percent
    if self.ActiveWindow and self.ActiveWindow.SetDPIScale then
        self.ActiveWindow:SetDPIScale(percent)
    end
end
function Onyx:SafeCallback(func, ...)
    if type(func) ~= "function" then return end
    local results = table.pack(pcall(func, ...))
    if not results[1] then
        local msg = tostring(results[2])
        if type(warn) == "function" then
            warn("[Onyx] Callback error: " .. msg)
        end
        if self.NotifyOnError and self.Notify and self.ActiveWindow then
            self:Notify(msg, "Callback Error", 4)
        end
        return nil
    end
    return table.unpack(results, 2, results.n)
end
function Onyx:Validate(tbl, template)
    if type(tbl) ~= "table" then return template end
    for k, v in pairs(template) do
        if type(k) ~= "number" then
            if type(v) == "table" then
                tbl[k] = self:Validate(tbl[k], v)
            elseif tbl[k] == nil then
                tbl[k] = v
            end
        end
    end
    return tbl
end
function Onyx:GetKeyString(keyCode)
    return TextManager:KeyName(keyCode)
end
function Onyx:SetBackgroundImage(image)
    if self.Scheme then
        self.Scheme.BackgroundImage = (type(image) == "string" or type(image) == "number") and image or ""
    end
    if self.ActiveWindow and self.ActiveWindow.SetBackgroundImage then
        self.ActiveWindow:SetBackgroundImage(image)
    end
end

Theme = {
    Background = Color3.fromRGB(15, 15, 15),
    Topbar = Color3.fromRGB(13, 13, 13),
    Sidebar = Color3.fromRGB(15, 15, 15),
    Bottombar = Color3.fromRGB(23, 23, 23),
    BottombarBorder = Color3.fromRGB(40, 40, 40),
    FooterText = Color3.fromRGB(185, 185, 185),
    Main = Color3.fromRGB(25, 25, 25),
    Surface = Color3.fromRGB(25, 25, 25),
    Surface2 = Color3.fromRGB(33, 33, 33),
    Outline = Color3.fromRGB(40, 40, 40),
    Outline2 = Color3.fromRGB(50, 50, 50),
    SoftOutline = Color3.fromRGB(40, 40, 40),
    DimText = Color3.fromRGB(76, 76, 76),
    PopupHover = Color3.fromRGB(25, 25, 25),
    Accent = Color3.fromRGB(125, 85, 255),
    Text = Color3.fromRGB(255, 255, 255),
    Muted = Color3.fromRGB(130, 130, 130),
    Dark = Color3.fromRGB(0, 0, 0),
    Red = Color3.fromRGB(255, 50, 50),
    Destructive = Color3.fromRGB(220, 38, 38),
    Font = Onyx.Font,
}

Onyx.Scheme = {
    BackgroundColor = Theme.Background,
    MainColor = Theme.Main,
    AccentColor = Theme.Accent,
    OutlineColor = Theme.Outline,
    FontColor = Theme.Text,
    RedColor = Theme.Red,
    DestructiveColor = Theme.Destructive,
    DarkColor = Theme.Dark,
    WhiteColor = whiteColor,
    Font = Theme.Font,
    BackgroundImage = "",
}
Onyx.IsLightTheme = isLightTheme()

local themeColor, getMouse
Onyx.Cursor = {
    CrossColor = whiteColor,
    Icon = nil,
    IconData = nil,
    IconColor = whiteColor,
    IconSize = 16,
    CrossSize = 8,
}
function Onyx.Cursor:ResetCross()
    self.CrossColor = Theme.Text or whiteColor
end
function Onyx.Cursor:ResetIcon()
    self.Icon = nil
    self.IconData = nil
end
function Onyx.Cursor:ResetCursor()
    self:ResetCross()
    self:ResetIcon()
    self.IconColor = whiteColor
    self.IconSize = 16
end
function Onyx.Cursor:ChangeCrossColor(color)
    if color ~= nil then self.CrossColor = themeColor(color) end
end
function Onyx.Cursor:ChangeIcon(icon)
    self.Icon = icon
    self.IconData = nil
end
function Onyx.Cursor:ChangeIconColor(color)
    if color ~= nil then self.IconColor = themeColor(color) end
end
function Onyx.Cursor:ChangeIconSize(size)
    local n = tonumber(size)
    if n and n > 0 then self.IconSize = n end
end
function Onyx.Cursor:Render(window)
    if not Onyx.ShowCustomCursor or not window or not window.Open then return end
    local curMouse = getMouse()
    if not curMouse then return end
    local scale = window:GetScale()
    local mx, my = curMouse.X, curMouse.Y
    local z = Layers.Dialog + 80
    if self.Icon and self.Icon ~= "" then
        local sz = math.max(8, math.floor((self.IconSize or 16) * scale))
        if window:_drawIcon(self.Icon, mx + math.floor(sz * 0.5), my + math.floor(sz * 0.5), sz, true, z, 1) then
            return
        end
    end
    local arm = math.max(4, math.floor((self.CrossSize or 8) * scale))
    local col = self.CrossColor or Theme.Text
    window:_line(mx - arm, my, mx + arm, my, col, 1.5, z)
    window:_line(mx, my - arm, mx, my + arm, col, 1.5, z)
end

local function renderLoadingOverlay(window)
    local loading = Onyx.ActiveLoading
    if not loading or loading.closed or not window then return end
    local scale = window:GetScale()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    local lw = math.floor(340 * scale)
    local pad = math.floor(14 * scale)
    local lineH = math.floor(16 * scale)
    local textFont = window.Theme.Font or Onyx.Font or Drawing.Fonts.SystemBold
    local z = Layers.Dialog + 40
    local bodyText = loading.errorMode and loading.errorMessage or loading.description
    local bodyLines = bodyText ~= "" and wrapTextLines(bodyText, lw - pad * 2, 13, 8, textFont) or {}
    local lh = math.floor(loading.errorMode and (96 * scale + #bodyLines * lineH) or (88 * scale + #bodyLines * lineH))
    local lx = math.floor((vp.X - lw) * 0.5)
    local ly = math.floor((vp.Y - lh) * 0.5)
    window:_square(0, 0, vp.X, vp.Y, blackColor, true, 0.55, 0, z)
    window:_square(lx, ly, lw, lh, Theme.Background, true, 1, 8, z + 1)
    window:_square(lx, ly, lw, lh, Theme.Outline, false, 1, 8, z + 2)
    window:_text(TextManager:Fit(loading.title, lw - pad * 2, 17, textFont, scale), lx + pad, ly + pad, Theme.Text, 17, textFont, false, false, z + 3)
    local msgY = ly + pad + math.floor(24 * scale)
    if loading.errorMode then
        window:_text("Error", lx + pad, msgY, Theme.Red, 14, textFont, false, false, z + 3)
        for i, line in ipairs(bodyLines) do
            window:_text(line, lx + pad, msgY + math.floor(20 * scale) + (i - 1) * lineH, Theme.Muted, 13, textFont, false, false, z + 3)
        end
        local btns = loading.errorButtons or {}
        if #btns == 0 then
            btns = { { Id = "Close", Text = "Close", Primary = true, Callback = function() loading:Destroy() end } }
        end
        local btnH = math.floor(26 * scale)
        local btnY = ly + lh - pad - btnH
        local bx = lx + pad
        for _, btn in ipairs(btns) do
            local bw = math.max(math.floor(64 * scale), TextManager:Measure(btn.Text, 13, textFont, scale) + math.floor(20 * scale))
            local over = window:_over(bx, btnY, bw, btnH)
            window:_square(bx, btnY, bw, btnH, over and Theme.Surface2 or Theme.Surface, true, 1, 4, z + 4)
            window:_square(bx, btnY, bw, btnH, Theme.Outline, false, 1, 4, z + 5)
            window:_textCenter(btn.Text, bx, btnY, bw, btnH, Theme.Text, 13, z + 6)
            if window.Mouse1Clicked and over then
                window.Mouse1Clicked = false
                if btn.Callback then safeCall(btn.Callback, loading) end
                if btn.Close ~= false then loading:Destroy() end
                break
            end
            bx = bx + bw + math.floor(8 * scale)
        end
    else
        window:_text(TextManager:Fit(loading.message, lw - pad * 2, 14, textFont, scale), lx + pad, msgY, Theme.Muted, 14, textFont, false, false, z + 3)
        for i, line in ipairs(bodyLines) do
            window:_text(line, lx + pad, msgY + math.floor(20 * scale) + (i - 1) * lineH, Theme.DimText, 13, textFont, false, false, z + 3)
        end
        local barY = ly + lh - pad - math.floor(10 * scale)
        local barW = lw - pad * 2
        local barH = math.max(4, math.floor(6 * scale))
        local ratio = clamp(loading.currentStep / math.max(1, loading.totalSteps), 0, 1)
        window:_square(lx + pad, barY, barW, barH, Theme.Main, true, 1, 3, z + 3)
        if ratio > 0 then
            window:_square(lx + pad, barY, math.max(4, math.floor(barW * ratio + 0.5)), barH, window.Accent or Theme.Accent, true, 1, 3, z + 4)
        end
    end
end

function Onyx:CreateLoading(info)
    info = type(info) == "table" and info or {}
    if self.ActiveLoading and not self.ActiveLoading.closed then
        self.ActiveLoading:Destroy()
    end
    local loading = {
        title = tostring(info.Title or "Loading"),
        message = tostring(info.Message or "Loading..."),
        description = tostring(info.Description or ""),
        currentStep = tonumber(info.CurrentStep) or 0,
        totalSteps = math.max(1, tonumber(info.TotalSteps) or 1),
        errorMode = false,
        errorMessage = tostring(info.ErrorMessage or ""),
        errorButtons = info.ErrorButtons and normalizeDialogButtons(info.ErrorButtons) or {},
        onContinue = info.OnContinue or info.Callback,
        closed = false,
    }
    function loading:SetMessage(msg) self.message = tostring(msg or "") end
    function loading:SetDescription(desc) self.description = tostring(desc or "") end
    function loading:SetCurrentStep(step) self.currentStep = math.max(0, tonumber(step) or 0) end
    function loading:SetTotalSteps(total) self.totalSteps = math.max(1, tonumber(total) or 1) end
    function loading:SetErrorMessage(msg) self.errorMessage = tostring(msg or "") end
    function loading:SetErrorButtons(buttons) self.errorButtons = normalizeDialogButtons(buttons) end
    function loading:ShowErrorPage(msg, buttons)
        self.errorMode = true
        if msg ~= nil then self.errorMessage = tostring(msg) end
        if buttons ~= nil then self.errorButtons = normalizeDialogButtons(buttons) end
    end
    function loading:Continue()
        self.errorMode = false
        if self.onContinue then safeCall(self.onContinue, self) end
        self:Destroy()
    end
    function loading:Destroy()
        self.closed = true
        if Onyx.ActiveLoading == self then Onyx.ActiveLoading = nil end
        if Onyx.ActiveWindow and Onyx.ActiveWindow.LoadingOverlay == self then
            Onyx.ActiveWindow.LoadingOverlay = nil
        end
    end
    self.ActiveLoading = loading
    if self.ActiveWindow then self.ActiveWindow.LoadingOverlay = loading end
    return loading
end

local ChromeOffsets = {}
local TextOffsets = {}
do
    local bg = Theme.Background
    for _, field in ipairs({ "Topbar", "Sidebar", "Bottombar", "BottombarBorder", "Main", "Surface", "Surface2", "Outline", "Outline2", "SoftOutline", "PopupHover" }) do
        local val = Theme[field]
        if val and bg then
            ChromeOffsets[field] = {
                R = val.R - bg.R,
                G = val.G - bg.G,
                B = val.B - bg.B,
            }
        end
    end
    local text = Theme.Text
    for _, field in ipairs({ "DimText", "FooterText", "Muted" }) do
        local val = Theme[field]
        if val and text then
            TextOffsets[field] = {
                R = val.R - text.R,
                G = val.G - text.G,
                B = val.B - text.B,
            }
        end
    end
end

local function dependencyVisible(widget)
    local box = widget and widget.dependencyBox
    while box do
        if box.destroyed then return false end
        for _, dependency in ipairs(box.dependencies) do
            local source = dependency[1]
            local expected = dependency[2]
            local value
            if source then
                if source.Disabled == true then return false end
                if source.Get then
                    value = source:Get()
                else
                    value = source.Value
                end
            end
            if type(value) == "table" and type(expected) ~= "table" then
                if value[expected] ~= true then return false end
            elseif value ~= expected then
                return false
            end
        end
        box = rawget(box, "parent")
    end
    return true
end

local function applyChromeOffsets(base, skip)
    local sign = ((base.R + base.G + base.B) > 1.5) and -1 or 1
    for field, offset in pairs(ChromeOffsets) do
        if not (skip and skip[field]) then
            Theme[field] = Color3.new(
                clamp(base.R + offset.R * sign, 0, 1),
                clamp(base.G + offset.G * sign, 0, 1),
                clamp(base.B + offset.B * sign, 0, 1)
            )
        end
    end
end

local function applyTextOffsets(base, skip)
    local sign = ((base.R + base.G + base.B) < 1.5) and -1 or 1
    for field, offset in pairs(TextOffsets) do
        if not (skip and skip[field]) then
            Theme[field] = Color3.new(
                clamp(base.R + offset.R * sign, 0, 1),
                clamp(base.G + offset.G * sign, 0, 1),
                clamp(base.B + offset.B * sign, 0, 1)
            )
        end
    end
end

function Onyx:AddDraggableLabel(...)
    local win = self.ActiveWindow
    assert(win, "AddDraggableLabel requires an active window!")
    return win:AddDraggableLabel(...)
end

function Onyx:AddDraggableButton(...)
    local win = self.ActiveWindow
    assert(win, "AddDraggableButton requires an active window!")
    return win:AddDraggableButton(...)
end

function Onyx:AddDraggableImageButton(...)
    local win = self.ActiveWindow
    assert(win, "AddDraggableImageButton requires an active window!")
    return win:AddDraggableImageButton(...)
end

function Onyx:AddDraggableMenu(...)
    local win = self.ActiveWindow
    assert(win, "AddDraggableMenu requires an active window!")
    return win:AddDraggableMenu(...)
end

local TextChars = TextManager.TextChars
local function keyName(key)
    return TextManager:KeyName(key)
end
local KeyAliasMap = {
    MB1 = 1,
    M1 = 1,
    MOUSE1 = 1,
    MOUSEBUTTON1 = 1,
    MB2 = 2,
    M2 = 2,
    MOUSE2 = 2,
    MOUSEBUTTON2 = 2,
    MB3 = 4,
    M3 = 4,
    MOUSE3 = 4,
    MOUSEBUTTON3 = 4,
    MB4 = 5,
    M4 = 5,
    MOUSE4 = 5,
    MOUSEBUTTON4 = 5,
    MB5 = 6,
    M5 = 6,
    MOUSE5 = 6,
    MOUSEBUTTON5 = 6,
    BACK = 8,
    BACKSPACE = 8,
    TAB = 9,
    ENTER = 13,
    RETURN = 13,
    SHIFT = 16,
    LSHIFT = 16,
    LEFTSHIFT = 16,
    RSHIFT = 16,
    RIGHTSHIFT = 16,
    CTRL = 17,
    CONTROL = 17,
    LCTRL = 17,
    LEFTCONTROL = 17,
    RCTRL = 17,
    RIGHTCONTROL = 17,
    ALT = 18,
    LALT = 18,
    LEFTALT = 18,
    RALT = 18,
    RIGHTALT = 18,
    PAUSE = 19,
    CAPS = 20,
    CAPSLOCK = 20,
    ESC = 27,
    ESCAPE = 27,
    SPACE = 32,
    PAGEUP = 33,
    PGUP = 33,
    PAGEDOWN = 34,
    PGDN = 34,
    END = 35,
    HOME = 36,
    LEFT = 37,
    UP = 38,
    RIGHT = 39,
    DOWN = 40,
    PRINTSCREEN = 44,
    PRTSC = 44,
    INSERT = 45,
    INS = 45,
    DELETE = 46,
    DEL = 46,
    LWIN = 91,
    LEFTWIN = 91,
    RWIN = 92,
    RIGHTWIN = 92,
    NUM0 = 96, NUMPAD0 = 96,
    NUM1 = 97, NUMPAD1 = 97,
    NUM2 = 98, NUMPAD2 = 98,
    NUM3 = 99, NUMPAD3 = 99,
    NUM4 = 100, NUMPAD4 = 100,
    NUM5 = 101, NUMPAD5 = 101,
    NUM6 = 102, NUMPAD6 = 102,
    NUM7 = 103, NUMPAD7 = 103,
    NUM8 = 104, NUMPAD8 = 104,
    NUM9 = 105, NUMPAD9 = 105,
    ["NUM*"] = 106, MULTIPLY = 106,
    ["NUM+"] = 107, ADD = 107,
    NUMSEP = 108, SEPARATOR = 108,
    ["NUM-"] = 109, SUBTRACT = 109,
    ["NUM."] = 110, DECIMAL = 110,
    ["NUM/"] = 111, DIVIDE = 111,
    NUMLOCK = 144,
    SCROLLLOCK = 145,
    SEMICOLON = 186, [";"] = 186,
    EQUALS = 187, EQUAL = 187, ["="] = 187,
    COMMA = 188, [","] = 188,
    MINUS = 189, ["-"] = 189,
    PERIOD = 190, ["."] = 190,
    SLASH = 191, ["/"] = 191,
    BACKQUOTE = 192, GRAVE = 192, TILDE = 192, ["`"] = 192,
    LEFTBRACKET = 219, ["["] = 219,
    BACKSLASH = 220, ["\\"] = 220,
    RIGHTBRACKET = 221, ["]"] = 221,
    QUOTE = 222, APOSTROPHE = 222, ["'"] = 222,
}
KeyAliasMap.LSHIFT = 0xA0
KeyAliasMap.LEFTSHIFT = 0xA0
KeyAliasMap.RSHIFT = 0xA1
KeyAliasMap.RIGHTSHIFT = 0xA1
KeyAliasMap.LCTRL = 0xA2
KeyAliasMap.LEFTCONTROL = 0xA2
KeyAliasMap.LCONTROL = 0xA2
KeyAliasMap.RCTRL = 0xA3
KeyAliasMap.RIGHTCONTROL = 0xA3
KeyAliasMap.RCONTROL = 0xA3
KeyAliasMap.LALT = 0xA4
KeyAliasMap.LEFTALT = 0xA4
KeyAliasMap.RALT = 0xA5
KeyAliasMap.RIGHTALT = 0xA5
local function keyCodeFromName(key)
    if key == nil or key == false or key == "" or key == "None" then
        return nil
    end
    if type(key) == "number" then
        return key >= 1 and key <= 255 and key or nil
    end
    local text = tostring(key)
    local enumName = text:match("^Enum%.KeyCode%.(.+)$") or text:match("^Enum%.UserInputType%.(.+)$")
    if enumName then
        text = enumName
    end
    local numberKey = tonumber(text)
    if numberKey then
        return numberKey >= 1 and numberKey <= 255 and numberKey or nil
    end
    local upper = text:upper():gsub("%s+", "")
    if KeyAliasMap[upper] then
        return KeyAliasMap[upper]
    end
    if upper:match("^F%d+$") then
        local n = tonumber(upper:sub(2))
        if n and n >= 1 and n <= 24 then
            return 111 + n
        end
    end
    if #upper == 1 then
        local byte = string.byte(upper)
        if byte and byte >= 32 and byte <= 126 then
            return byte
        end
    end
    return nil
end

function Onyx:KeyCode(key)
    return keyCodeFromName(key)
end

local function isImageData(data)
    if type(data) ~= "string" or #data < 12 then
        return false
    end
    local b1, b2, b3, b4, b5, b6, b7, b8 = string.byte(data, 1, 8)
    if b1 == 137 and b2 == 80 and b3 == 78 and b4 == 71 and b5 == 13 and b6 == 10 and b7 == 26 and b8 == 10 then
        return true
    end
    if b1 == 255 and b2 == 216 and b3 == 255 then
        return true
    end
    if string.sub(data, 1, 4) == "RIFF" and string.sub(data, 9, 12) == "WEBP" then
        return true
    end
    return false
end

local hasDiskCache = type(isfolder) == "function"
    and type(makefolder) == "function"
    and type(isfile) == "function"
    and type(readfile) == "function"
    and type(writefile) == "function"
local diskCacheFolder = "Onyx/cache"
local diskCacheReady = false

local function ensureDiskCache()
    if not hasDiskCache or diskCacheReady then return hasDiskCache end
    if not isfolder("Onyx") then pcall(makefolder, "Onyx") end
    if not isfolder(diskCacheFolder) then pcall(makefolder, diskCacheFolder) end
    diskCacheReady = isfolder(diskCacheFolder) == true
    return diskCacheReady
end

local function urlCachePath(url)
    local h = 5381
    for i = 1, #url do
        h = (h * 33 + string.byte(url, i)) % 4294967296
    end
    local tail = url:match("([^/%?&]+)$") or "img"
    tail = tail:gsub("[^%w_%-]", "_"):sub(1, 24)
    return string.format("%s/%s_%08x.txt", diskCacheFolder, tail, h)
end

local function readDiskImage(url)
    if not ensureDiskCache() then return nil end
    local path = urlCachePath(url)
    if not isfile(path) then return nil end
    local ok, data = pcall(readfile, path)
    if ok and isImageData(data) then return data end
    return nil
end

local function writeDiskImage(url, data)
    if not ensureDiskCache() or not isImageData(data) then return end
    pcall(writefile, urlCachePath(url), data)
end

local wrapCache = {}
local wrapCacheCount = 0
wrapTextLines = function(text, maxWidth, size, maxLines, font)
    text = tostring(text or "")
    if text == "" then return { "" } end
    maxLines = maxLines or 8
    local scale = Onyx.ActiveWindow and Onyx.ActiveWindow:GetScale() or clamp((Onyx.DPIScale or 100) / 100, 0.5, 2.5)
    local wrapKey = tostring(font or "") .. "\0" .. tostring(size or 14) .. "\0" .. tostring(scale) .. "\0" .. tostring(math.floor(maxWidth)) .. "\0" .. tostring(maxLines) .. "\0" .. text
    local cached = wrapCache[wrapKey]
    if cached ~= nil then
        return cached
    end
    if wrapCacheCount >= 512 then
        wrapCache = {}
        wrapCacheCount = 0
    end
    local lines = {}
    local function push(line)
        if #lines >= maxLines then
            return nil
        end
        lines[#lines + 1] = line
    end
    for rawLine in (text .. "\n"):gmatch("(.-)\n") do
        if rawLine == "" then
            push("")
        else
            local current = ""
            for word in rawLine:gmatch("%S+") do
                local nextLine = current == "" and word or (current .. " " .. word)
                if estimateTextWidth(nextLine, size, font) <= maxWidth then
                    current = nextLine
                else
                    if current ~= "" then
                        push(current)
                    end
                    current = word
                    while current ~= "" and #lines < maxLines and estimateTextWidth(current, size, font) > maxWidth do
                        local split, pos = 0, 1
                        while pos <= #current do
                            local nextPos = pos + 1
                            while nextPos <= #current do
                                local byte = string.byte(current, nextPos)
                                if byte < 128 or byte > 191 then break end
                                nextPos = nextPos + 1
                            end
                            if split > 0 and estimateTextWidth(current:sub(1, nextPos - 1), size, font) > maxWidth then break end
                            split, pos = nextPos - 1, nextPos
                        end
                        push(current:sub(1, split))
                        current = current:sub(split + 1)
                    end
                end
                if #lines >= maxLines then
                    break
                end
            end
            if current ~= "" and #lines < maxLines then
                push(current)
            end
        end
        if #lines >= maxLines then
            break
        end
    end
    if #lines == 0 then
        lines[1] = ""
    end
    wrapCache[wrapKey] = lines
    wrapCacheCount = wrapCacheCount + 1
    return lines
end
widestLineWidth = function(lines, size, font)
    local width = 0
    for _, line in ipairs(lines) do
        width = math.max(width, estimateTextWidth(line, size, font))
    end
    return width
end

themeColor = function(value)
    if type(value) == "table" and value.R ~= nil then
        return value
    end
    if type(value) == "string" then
        local hex = value:gsub("#", "")
        if #hex == 6 or #hex == 8 then
            local r = tonumber(hex:sub(1, 2), 16)
            local g = tonumber(hex:sub(3, 4), 16)
            local b = tonumber(hex:sub(5, 6), 16)
            if r and g and b then
                return Color3.fromRGB(r, g, b)
            end
        end
    end
    return value
end

local function colorToHexAlpha(color, alpha)
    local r = math.floor(clamp(color.R * 255 + 0.5, 0, 255))
    local g = math.floor(clamp(color.G * 255 + 0.5, 0, 255))
    local b = math.floor(clamp(color.B * 255 + 0.5, 0, 255))
    if alpha and alpha > 0 then
        local a = math.floor(clamp((1 - alpha) * 255 + 0.5, 0, 255))
        return string.format("#%02X%02X%02X%02X", r, g, b, a)
    end
    return string.format("#%02X%02X%02X", r, g, b)
end

local function robloxThumbnailUrl(assetId)
    return string.format(
        "https://thumbnails.roblox.com/v1/assets?assetIds=%s&size=150x150&format=Png&isCircular=false",
        tostring(assetId)
    )
end
local function imageUrl(value)
    if value == nil or value == "" then
        return nil
    end
    if type(value) == "number" then
        return robloxThumbnailUrl(value)
    end
    if type(value) == "string" then
        local lower = value:lower()
        if lower == "galax" or lower == "galaxhub" or lower == "logo" then
            return Onyx.GalaxIconUrl
        end
        if value:match("^%d+$") then
            return robloxThumbnailUrl(value)
        elseif value:match("^[%w%-]+$") and not value:find("://") then
            return Onyx.LucideIconUrl .. lower .. ".png"
        end
    end
    return value
end
local function parsePngDimensions(data)
    if data and type(data) == "string" and data:sub(2, 4) == "PNG" and #data >= 24 then
        local b1, b2, b3, b4, b5, b6, b7, b8 = string.byte(data, 17, 24)
        local w = b1 * 16777216 + b2 * 65536 + b3 * 256 + b4
        local h = b5 * 16777216 + b6 * 65536 + b7 * 256 + b8
        if w > 0 and h > 0 then
            return w, h
        end
    end
    return nil, nil
end
local function thumbnailImageUrl(data)
    if type(data) ~= "string" then
        return nil
    end
    local url = data:match('"imageUrl"%s*:%s*"(.-)"')
    if not url or url == "" then
        return nil
    end
    url = url:gsub("\\/", "/")
    return url
end

getMouse = function()
    if not Players or not Players.LocalPlayer then
        return nil
    end
    return Players.LocalPlayer:GetMouse()
end

local DefaultKeybindModePopupModes = { "Always", "Toggle", "Hold", "Press" }

local function normalizeKeybindModePopupConfig(config, fallbackModes)
    if config == false then
        return false, {}
    end

    local modes = fallbackModes or DefaultKeybindModePopupModes
    local enabled = true

    if type(config) == "table" then
        if config.Enabled ~= nil then
            enabled = config.Enabled == true
        elseif config.Enabled == false then
            enabled = false
        end

        if #config > 0 then
            modes = config
        elseif type(config.Modes) == "table" then
            modes = config.Modes
        end
    elseif config == true or config == nil then
        enabled = true
    end

    local clean = {}
    local seen = {}

    for _, mode in ipairs(modes or {}) do
        mode = tostring(mode)
        if (mode == "Always" or mode == "Toggle" or mode == "Hold" or mode == "Press") and not seen[mode] then
            clean[#clean + 1] = mode
            seen[mode] = true
        end
    end

    if #clean == 0 then
        clean = { "Always", "Toggle", "Hold", "Press" }
    end

    return enabled ~= false, clean
end

local function resolveKeybindPopupConfig(popupConfig)
    if popupConfig == nil then
        return nil, nil
    end
    local enabled, modes = normalizeKeybindModePopupConfig(popupConfig)
    return enabled, modes
end

local windowHelpers = {
    IconAliases = IconAliases,
    IconDataDark = IconDataDark,
    TextChars = TextChars,
    isLightTheme = isLightTheme,
    normalizeTransparency = normalizeTransparency,
    applyChromeOffsets = applyChromeOffsets,
    applyTextOffsets = applyTextOffsets,
    getMouse = getMouse,
    syncThemeScheme = syncThemeScheme,
    thumbnailImageUrl = thumbnailImageUrl,
}

function Onyx:CreateWindow(options)
    if self.ActiveWindow or _G.OnyxActiveWindow then
        self:Unload()
    end
    self.Unloaded = false
    self.Destroyed = false
    options = options or {}
    self.GlobalSearch = options.GlobalSearch == true
    local uiStateToken = "running:" .. tostring(os.clock()) .. ":" .. tostring(math.random(1000, 9999))
    if UI and UI.SetValue then
        UI.SetValue(uiStateKey, uiStateToken)
    end
    local mouse = windowHelpers.getMouse()
    assert(mouse, "CreateWindow: no LocalPlayer or mouse available!")
    local function resolveVec2(val, fallback)
        if val == nil then return fallback end
        local kind = typeof(val)
        if kind == "Vector2" then
            return val
        elseif kind == "UDim2" then
            return Vector2.new(val.X.Offset, val.Y.Offset)
        elseif type(val) == "table" then
            if val.X ~= nil and val.Y ~= nil then
                return Vector2.new(val.X, val.Y)
            elseif #val >= 2 then
                return Vector2.new(val[1], val[2])
            end
        end
        return fallback
    end
    local resolvedSize = resolveVec2(options.Size, Vector2.new(720, 600))
    local resolvedMinSize = resolveVec2(options.MinSize or options.MinimumSize, Vector2.new(480, 360))
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize
    if viewport and viewport.X > 0 and viewport.Y > 0 then
        local maxX = viewport.X - 64
        local maxY = viewport.Y - 64
        resolvedMinSize = Vector2.new(math.min(resolvedMinSize.X, maxX), math.min(resolvedMinSize.Y, maxY))
        resolvedSize = Vector2.new(clamp(resolvedSize.X, resolvedMinSize.X, maxX), clamp(resolvedSize.Y, resolvedMinSize.Y, maxY))
    end

    local keybindMenuOptions = options.KeybindMenu or {}
    local initialDPIScale = clamp(tonumber(options.DPIScale) or tonumber(Onyx.DPIScale) or 100, 50, 250)
    Onyx.DPIScale = initialDPIScale
    local initialScale = initialDPIScale / 100
    local Window = {
        _uiStateToken = uiStateToken,
        WheelDelta = 0,
        Title = options.Title or "Onyx",
        Footer = options.Footer or "",
        Profile = options.Profile,
        _profilePopoverOpen = false,
        _profileAvatarRequested = false,
        _profileAvatarRequestId = 0,
        _profileAvatarData = nil,
        _iconRequestId = 0,
        _startTime = os.clock(),
        _cornerRadius = tonumber(options.CornerRadius) or Onyx.CornerRadius or 4,
        Snapping = options.Snapping ~= false,
        SnapDistance = tonumber(options.SnapDistance) or 16,
        SnapMargin = tonumber(options.SnapMargin) or 8,
        SnapAvoidCoreGui = options.SnapAvoidCoreGui == true,
        IconName = (type(options.Icon) == "string" and options.Icon:match("^[%w%-]+$")) and options.Icon:lower() or nil,
        IconUrl = imageUrl(options.IconUrl or options.Icon or options.LogoUrl),
        IconData = options.IconData,
        IconReady = options.IconData ~= nil,
        IconSize = options.IconSize or 20,
        WordmarkUrl = imageUrl(options.Wordmark),
        WordmarkDarkUrl = imageUrl(options.WordmarkDark),
        ImagesEnabled = options.EnableImages ~= false,
        _preloadEnabled = options.Preload ~= false,
        _preloadTimeout = tonumber(options.PreloadTimeout) or 2.5,
        _pendingImages = 0,
        _ready = options.Preload == false or options.EnableImages == false,
        _frameId = 0,
        TransparencyTextureData = Onyx.ImageCache[Onyx.TransparencyTextureUrl],
        SaturationTextureData = Onyx.ImageCache[Onyx.SaturationTextureUrl],
        LogicalSize = resolvedSize,
        Size = Vector2.new(
            math.max(math.floor(resolvedMinSize.X * initialScale + 0.5), math.floor(resolvedSize.X * initialScale + 0.5)),
            math.max(math.floor(resolvedMinSize.Y * initialScale + 0.5), math.floor(resolvedSize.Y * initialScale + 0.5))
        ),
        MinSize = resolvedMinSize,
        DPIScale = initialDPIScale,
        _activeFontKey = Theme.Font or Drawing.Fonts.SystemBold,
        UITransparency = clamp(tonumber(options.Transparency) or 1, 0.1, 1),
        Resizable = options.Resizable ~= false,
        MenuKey = keyCodeFromName(options.ToggleKeybind or options.MenuKey) or 0x70,
        Position = (function()
            local posVec = resolveVec2(options.Position, nil)
            local initX = options.X or (posVec and posVec.X)
            local initY = options.Y or (posVec and posVec.Y)
            if options.Center == true or options.AutoCenter == true or (initX == nil and initY == nil and options.Center ~= false) then
                local cam = workspace.CurrentCamera
                local vp = cam and cam.ViewportSize
                if vp and vp.X > 0 and vp.Y > 0 then
                    initX = math.floor((vp.X - resolvedSize.X * initialScale) / 2)
                    initY = math.floor((vp.Y - resolvedSize.Y * initialScale) / 2)
                end
            end
            return Vector2.new(initX or 180, initY or 130)
        end)(),
        Accent = options.Accent or Theme.Accent,
        SearchPlaceholder = options.SearchPlaceholder or "Search",
        SearchText = Onyx.SearchText,
        SearchFocused = false,
        ShowSearch = (options.DisableSearch ~= true) and (options.ShowSearch ~= false),
        ShowKeybindMenu = options.ShowKeybindMenu == true,
        Watermark = {
            text = Onyx.WatermarkText or "",
            visible = Onyx.WatermarkVisible == true,
            px = 20,
            py = 20,
            dragging = false,
            doffX = 0,
            doffY = 0,
        },
        BlockRobloxInput = options.BlockRobloxInput ~= false,
        KeybindMenuX = options.KeybindMenuX or keybindMenuOptions.X,
        KeybindMenuY = options.KeybindMenuY or keybindMenuOptions.Y,
        KeybindMenuWidth = options.KeybindMenuWidth or keybindMenuOptions.Width,
        NotifySide = options.NotifySide or "Right",
        SidebarWidth = tonumber(options.SidebarWidth) or 200,
        Compact = options.SidebarCompacted == true or options.Compact == true,
        Open = (options.AutoShow ~= false) and (options.StartMinimized ~= true),
        Running = true,
        Tabs = {},
        ActiveTab = nil,
        TabScroll = {},
        ScrollTarget = nil,
        ScrollDragOffset = 0,
        Notifications = {},
        Pool = { Square = {}, Text = {}, Line = {}, Circle = {}, Image = {} },
        Index = { Square = 0, Text = 0, Line = 0, Circle = 0, Image = 0 },
        HighWater = { Square = 0, Text = 0, Line = 0, Circle = 0, Image = 0 },
        Theme = Theme,

        PrevKeys = {},
        PrevMouse1 = false,
        PrevMouse2 = false,
        HoldKey = nil,
        HoldStarted = 0,
        HoldLastRepeat = 0,
        Mouse1Clicked = false,
        Mouse1Held = false,
        Mouse2Clicked = false,
        Mouse2Held = false,
        PrevMouse3 = false,
        PrevMouse4 = false,
        PrevMouse5 = false,
        DragOffset = nil,
        ResizeOffset = nil,
        SliderTarget = nil,
        DropdownTarget = nil,
        ColorPickerTarget = nil,
        ColorPickerDrag = nil,
        KeyListenTarget = nil,
        KeyListenStarted = 0,
        KeybindModeTarget = nil,
        KeybindModePopup = nil,
        TextTarget = nil,
        DropdownSearch = nil,
        TooltipText = nil,
        InputFocus = nil,
        ModalOwner = nil,
        KeybindMenuDrag = nil,
        DraggableLabels = {},
        DraggableButtons = {},
        DraggableMenus = {},
        PoppedOutSections = {},
        PopOutDrag = nil,
        PopOutMove = nil,
        _iconRequests = {},
        LastRobloxInputBlocked = nil,
        BlockClicks = false,
        _lastActivity = tick(),
        _lastMouseX = mouse.X,
        _lastMouseY = mouse.Y,
        _layout = {},
        _searchHitbox = { x = 0, y = 0, w = 0, h = 0 },
        _profilePopoverRect = { x = 0, y = 0, w = 0, h = 0 },
        Options = Onyx.Options,
        Toggles = Onyx.Toggles,
    }

    Onyx.ActiveWindow = Window
    local ImageLoading = {}
    local function RequestImage(url, callback, onFail)
        if not url or url == "" then
            if type(onFail) == "function" then onFail() end
            return nil
        end
        local cached = Onyx.ImageCache[url]
        if not cached then
            cached = readDiskImage(url)
            if cached then
                Onyx.ImageCache[url] = cached
            end
        end
        if cached then
            if type(callback) == "function" then
                local ok, err = pcall(callback, cached)
                if not ok then assert(false, "RequestImage callback: " .. tostring(err) .. "!") end
            end
            return cached
        end
        if ImageLoading[url] then
            if type(callback) == "function" then
                ImageLoading[url].ok[#ImageLoading[url].ok + 1] = callback
            end
            if type(onFail) == "function" then
                ImageLoading[url].fail[#ImageLoading[url].fail + 1] = onFail
            end
            return nil
        end
        local entry = { ok = {}, fail = {} }
        ImageLoading[url] = entry
        Window._pendingImages = (Window._pendingImages or 0) + 1

        if type(callback) == "function" then
            entry.ok[#entry.ok + 1] = callback
        end
        if type(onFail) == "function" then
            entry.fail[#entry.fail + 1] = onFail
        end
        task.spawn(function()
            local ok, data = pcall(function()
                return game:HttpGet(url)
            end)
            if ok and not isImageData(data) then
                local resolvedUrl = windowHelpers.thumbnailImageUrl(data)
                if resolvedUrl then
                    local diskResolved = readDiskImage(resolvedUrl)
                    if diskResolved then
                        ok, data = true, diskResolved
                    else
                        ok, data = pcall(function()
                            return game:HttpGet(resolvedUrl)
                        end)
                        if ok and isImageData(data) then
                            writeDiskImage(resolvedUrl, data)
                        end
                    end
                    if ok and isImageData(data) then
                        Onyx.ImageCache[resolvedUrl] = data
                    end
                end
            end
            local imageReady = ok and isImageData(data)
            ImageLoading[url] = nil
            Window._pendingImages = math.max(0, (Window._pendingImages or 1) - 1)
            local callbacks = imageReady and entry.ok or entry.fail
            local callbackError
            local callbackFailed = false
            if imageReady then
                Onyx.ImageCache[url] = data
                writeDiskImage(url, data)
            end
            for _, cb in ipairs(callbacks) do
                local okCb, err
                if imageReady then okCb, err = pcall(cb, data) else okCb, err = pcall(cb) end
                if not okCb and not callbackFailed then
                    callbackFailed = true
                    callbackError = err
                end
            end
            if callbackFailed then assert(false, "ImageLoading callback: " .. tostring(callbackError) .. "!") end
        end)
        return nil
    end
    Window._requestImage = RequestImage
    function Window:_preloadIcon(rawIcon)
        if not self.ImagesEnabled or rawIcon == nil or rawIcon == "" then return end
        local raw = tostring(rawIcon)
        local lowerRaw = raw:lower()
        local isRemote = lowerRaw:match("^https?://") ~= nil or lowerRaw:match("^rbxassetid://%d+$") ~= nil or raw:match("^%d+$") ~= nil
        local name = isRemote and raw or (windowHelpers.IconAliases[lowerRaw] or lowerRaw)
        local dark = windowHelpers.isLightTheme()
        local store = dark and windowHelpers.IconDataDark or IconData
        if store[name] then return end
        if not dark and not isRemote then
            local embedded = _G.Onyx and _G.Onyx.Assets and (_G.Onyx.Assets[name] or _G.Onyx.Assets["assets/icons/lucide/" .. name .. ".png"])
            if embedded then
                store[name] = embedded
                return
            end
        end
        local url, reqKey
        if isRemote then
            local assetId = lowerRaw:match("^rbxassetid://(%d+)$")
            url = assetId and robloxThumbnailUrl(assetId) or (raw:match("^%d+$") and robloxThumbnailUrl(raw) or raw)
            reqKey = "u:" .. url
        elseif name:match("^[%w%-]+$") then
            url = (dark and Onyx.LucideDarkIconUrl or Onyx.LucideIconUrl) .. name .. ".png"
            reqKey = (dark and "d:" or "l:") .. name
        else
            return
        end
        local cached = Onyx.ImageCache[url] or readDiskImage(url)
        if cached then
            Onyx.ImageCache[url] = cached
            store[name] = cached
            return
        end
        local state = self._iconRequests[reqKey]
        if type(state) == "table" and state.pending then return end
        local tries = (type(state) == "table" and state.tries or 0) + 1
        self._iconRequests[reqKey] = { pending = true, tries = tries, retryAt = 0 }
        RequestImage(url, function(downloaded)
            store[name] = downloaded
            self._iconRequests[reqKey] = nil
        end, function()
            self._iconRequests[reqKey] = { pending = false, tries = tries, retryAt = os.clock() + 1.0 }
        end)
    end
    function Window:_preloadProfileAvatar()
        local prof = self.Profile
        if not self.ImagesEnabled or type(prof) ~= "table" or prof.Enabled ~= true or prof.Avatar == false or self._profileAvatarRequested then
            return
        end
        local lp = Players and Players.LocalPlayer
        local url
        if type(prof.Avatar) == "string" and prof.Avatar ~= "" then
            url = imageUrl(prof.Avatar)
        elseif type(prof.Avatar) == "number" and prof.Avatar > 0 then
            url = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. tostring(prof.Avatar) .. "&size=150x150&format=Png&isCircular=true"
        elseif lp and lp.UserId and lp.UserId > 0 then
            url = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. tostring(lp.UserId) .. "&size=150x150&format=Png&isCircular=true"
        end
        if not url then return end
        self._profileAvatarRequested = true
        local reqId = (self._profileAvatarRequestId or 0) + 1
        self._profileAvatarRequestId = reqId
        RequestImage(url, function(data)
            if self._profileAvatarRequestId == reqId and not self.Destroyed then
                self._profileAvatarData = data
                self._profileAvatarRetry = nil
            end
        end, function()
            if self._profileAvatarRequestId == reqId then
                self._profileAvatarRetry = self:_nextImageRetry(self._profileAvatarRetry, os.clock())
                self._profileAvatarRequested = self._profileAvatarRetry.tries >= 3
            end
        end)
    end
    function Window:WaitReady(timeout)
        local limit = tonumber(timeout) or self._preloadTimeout or 2.5
        local start = os.clock()
        while self.Running and not self.Destroyed and (self._pendingImages or 0) > 0 and (os.clock() - start) < limit do
            task.wait(0.02)
        end
        self._ready = true
        return (self._pendingImages or 0) == 0
    end
    function Window:_imageRetryReady(state, now)
        return state == nil or (state.tries < 3 and now >= state.retryAt)
    end
    function Window:_nextImageRetry(state, now)
        local tries = (state and state.tries or 0) + 1
        return { tries = tries, retryAt = now + math.min(2 ^ (tries - 1), 8) }
    end
    if Window.ImagesEnabled and Window.IconUrl and not Window.IconReady then
        local initIconUrl = Window.IconUrl
        local initIconReqId = (Window._iconRequestId or 0) + 1
        Window._iconRequestId = initIconReqId
        RequestImage(initIconUrl, function(data)
            if Window._iconRequestId == initIconReqId and Window.IconUrl == initIconUrl and not Window.Destroyed then
                Window.IconData = data
                Window.IconNativeW, Window.IconNativeH = parsePngDimensions(data)
                Window.IconReady = true
            end
        end, function()
            if Window._iconRequestId == initIconReqId then
                Window.IconReady = false
            end
        end)
    end
    if Window.ImagesEnabled and not Window.TransparencyTextureData then
        RequestImage(Onyx.TransparencyTextureUrl, function(data)
            Window.TransparencyTextureData = data
        end)
    end
    if Window.ImagesEnabled and not Window.SaturationTextureData then
        RequestImage(Onyx.SaturationTextureUrl, function(data)
            Window.SaturationTextureData = data
        end)
    end
    if Window.ImagesEnabled and Window.WordmarkUrl then
        RequestImage(Window.WordmarkUrl, function(data)
            if not Window.Destroyed then
                Window.WordmarkData = data
                Window.WordmarkNativeW, Window.WordmarkNativeH = parsePngDimensions(data)
            end
        end)
    end
    if Window.ImagesEnabled and Window.WordmarkDarkUrl then
        RequestImage(Window.WordmarkDarkUrl, function(data)
            if not Window.Destroyed then
                Window.WordmarkDarkData = data
                Window.WordmarkDarkNativeW, Window.WordmarkDarkNativeH = parsePngDimensions(data)
            end
        end)
    end
    Window:_preloadProfileAvatar()

    Window.MaxPoolSize = Window.MaxPoolSize or {
        Square = 4000,
        Text = 2000,
        Line = 1000,
        Circle = 1000,
        Image = 500,
    }
    function Window:_resetPool()
        self._frameId = (self._frameId or 0) + 1
        self.Index.Square = 0
        self.Index.Text = 0
        self.Index.Line = 0
        self.Index.Circle = 0
        self.Index.Image = 0
    end
    function Window:_hideUnused()
        local fid = self._frameId
        for kind, list in pairs(self.Pool) do
            local count = #list
            if kind == "Image" then
                for i = 1, count do
                    local object = list[i]
                    local meta = object and drawingMeta[object]
                    if object and object.Visible and (not meta or meta._frameId ~= fid) then
                        object.Visible = false
                    end
                end
                self.HighWater.Image = count
            else
                for i = self.Index[kind] + 1, count do
                    local object = list[i]
                    if object and object.Visible then
                        object.Visible = false
                    end
                end
                self.HighWater[kind] = self.Index[kind]
            end
        end
    end

    -- Prefer reusing a Drawing.Image whose .Data already matches to avoid D3D texture re-uploads on tab switch.
    function Window:_getImage(data)
        if not self.Running or self.Destroyed then
            return nil
        end
        local list = self.Pool.Image
        local fid = self._frameId
        local fallback = nil
        local count = #list
        for i = 1, count do
            local obj = list[i]
            local meta = obj and drawingMeta[obj]
            if obj and (not meta or meta._frameId ~= fid) then
                if meta and meta.Data == data then
                    meta._frameId = fid
                    meta.mainWindow = self._renderingMainWindow == true
                    if not obj.Visible then obj.Visible = true end
                    self.Index.Image = self.Index.Image + 1
                    return obj
                elseif not fallback then
                    fallback = obj
                end
            end
        end
        local softCap = math.min(120, self.MaxPoolSize.Image or 500)
        if count < softCap or (not fallback and count < (self.MaxPoolSize.Image or 500)) then
            local obj = Drawing.new("Image")
            count = count + 1
            list[count] = obj
            local meta = { _frameId = fid, mainWindow = self._renderingMainWindow == true }
            drawingMeta[obj] = meta
            obj.Visible = true
            self.Index.Image = self.Index.Image + 1
            self.HighWater.Image = math.max(self.HighWater.Image, count)
            return obj
        end
        if not fallback then return nil end
        local meta = drawingMeta[fallback]
        if not meta then
            meta = {}
            drawingMeta[fallback] = meta
        end
        meta._frameId = fid
        meta.mainWindow = self._renderingMainWindow == true
        if not fallback.Visible then fallback.Visible = true end
        self.Index.Image = self.Index.Image + 1
        return fallback
    end

    function Window:_shiftWindowVisible(dx, dy)
        if dx == 0 and dy == 0 then return end
        for kind, list in pairs(self.Pool) do
            for i = 1, self.HighWater[kind] do
                local object = list[i]
                local meta = object and drawingMeta[object]
                if object and object.Visible and meta and meta.mainWindow then
                    if kind == "Line" then
                        meta.fromX, meta.fromY = meta.fromX + dx, meta.fromY + dy
                        meta.toX, meta.toY = meta.toX + dx, meta.toY + dy
                        object.From = Vector2.new(meta.fromX, meta.fromY)
                        object.To = Vector2.new(meta.toX, meta.toY)
                    else
                        meta.positionX, meta.positionY = meta.positionX + dx, meta.positionY + dy
                        object.Position = Vector2.new(meta.positionX, meta.positionY)
                    end
                end
            end
        end
    end

    function Window:_get(kind)
        if not self.Running or self.Destroyed then
            return nil
        end
        self.Index[kind] = self.Index[kind] + 1
        if self.Index[kind] > #self.Pool[kind] then
            local object = Drawing.new(kind)
            self.Pool[kind][self.Index[kind]] = object
            local meta = {}
            drawingMeta[object] = meta
            meta.mainWindow = self._renderingMainWindow == true
            object.Visible = true
            self.HighWater[kind] = math.max(self.HighWater[kind], self.Index[kind])
            return object
        end
        local object = self.Pool[kind][self.Index[kind]]
        if not object then
            object = Drawing.new(kind)
            self.Pool[kind][self.Index[kind]] = object
        end
        local meta = drawingMeta[object]
        if not meta then
            meta = {}
            drawingMeta[object] = meta
        end
        meta.mainWindow = self._renderingMainWindow == true
        if not object.Visible then
            object.Visible = true
        end
        self.HighWater[kind] = math.max(self.HighWater[kind], self.Index[kind])
        return object
    end
    function Window:_onFontChanged(font)
        self.TextPools = self.TextPools or {}
        if self._activeFontKey == nil then
            self._activeFontKey = Theme.Font or Drawing.Fonts.SystemBold
        end
        if self.Pool.Text then
            for _, object in ipairs(self.Pool.Text) do
                if object and object.Visible then
                    object.Visible = false
                end
            end
            if not self.TextPools[self._activeFontKey] then
                self.TextPools[self._activeFontKey] = self.Pool.Text
            end
        end
        local key = font or Theme.Font or Drawing.Fonts.SystemBold
        self._activeFontKey = key
        if not self.TextPools[key] then
            self.TextPools[key] = {}
        end
        self.Pool.Text = self.TextPools[key]
        self.Index.Text = 0
        self.HighWater.Text = #self.Pool.Text
    end

    function Window:_clipAllowsBox(y, h)
        if not self._clipTop or not self._clipBottom then
            return true
        end
        if not y or not h then
            return true
        end
        local minY = self._maskTop or self._clipTop
        local maxY = self._maskBottom or self._clipBottom
        return y + h > self._clipTop and y < self._clipBottom and y >= minY and y + h <= maxY
    end
    function Window:_clipAllowsLine(y1, y2)
        if not self._clipTop or not self._clipBottom then
            return true
        end
        local top = math.min(y1 or 0, y2 or 0)
        local bottom = math.max(y1 or 0, y2 or 0)
        local minY = self._maskTop or self._clipTop
        local maxY = self._maskBottom or self._clipBottom
        return bottom > self._clipTop and top < self._clipBottom and top >= minY and bottom <= maxY
    end
    function Window:_zIndex(z, default)
        local base = z or default or 1
        if base >= Layers.Window then
            return base
        end
        return Layers.Window + math.max(0, base)
    end
    function Window:_uiTransparency(value)
        return (value or 1) * self.UITransparency
    end

    function Window:_square(x, y, w, h, color, filled, transparency, corner, z)
        if not w or not h or w <= 0 or h <= 0 then
            return nil
        end
        if not self:_clipAllowsBox(y, h) then
            return nil
        end
        local object = self:_get("Square")
        if not object then return nil end
        local meta = drawingMeta[object]
        setDrawingPosition(object, meta, x, y)
        setDrawingSize(object, meta, w, h)
        if color then
            setDrawingValue(object, meta, "Color", color)
        end
        setDrawingValue(object, meta, "Filled", filled ~= false)
        setDrawingValue(object, meta, "Corner", corner or 0)
        setDrawingValue(object, meta, "Transparency", self:_uiTransparency(transparency))
        setDrawingValue(object, meta, "ZIndex", self:_zIndex(z, 1))
        return object
    end
    function Window:_drawDropShadow(x, y, w, h, corner, z)
        local baseZ = z or 1
        local shadowZ = baseZ >= Layers.Window and math.max(Layers.Window, baseZ - 1) or math.max(0, baseZ - 1)
        self:_square(x - 3, y - 3, w + 6, h + 6, blackColor, false, 0.08, (corner or 0) + 2, shadowZ)
        self:_square(x - 2, y - 2, w + 4, h + 4, blackColor, false, 0.15, (corner or 0) + 1, shadowZ)
        self:_square(x - 1, y - 1, w + 2, h + 2, blackColor, false, 0.25, corner or 0, shadowZ)
    end
    function Window:_text(text, x, y, color, size, font, center, outline, z, scaleOverride)
        local content = tostring(text or "")
        local scale = scaleOverride or self:GetScale()
        local textSize = resolvedTextSize(size, scale)
        if not self:_clipAllowsBox(y, textSize) then
            return nil
        end
        local object = self:_get("Text")
        if not object then return nil end
        local meta = drawingMeta[object]
        local resolved = font or Theme.Font or Drawing.Fonts.SystemBold
        setDrawingValue(object, meta, "Center", false)
        setDrawingValue(object, meta, "Text", content)
        setDrawingValue(object, meta, "Size", textSize)
        setDrawingValue(object, meta, "Font", resolved)
        local textX = x
        if center == true or center == "native" then
            local measuredW = TextManager:MeasureBounds(content, size, resolved, scale)
            textX = x - math.floor(measuredW * 0.5)
        end
        setDrawingPosition(object, meta, math.floor(textX + 0.5), math.floor(y + 0.5))
        if color then
            setDrawingValue(object, meta, "Color", color)
        end
        setDrawingValue(object, meta, "Outline", false)
        setDrawingValue(object, meta, "Transparency", self:_uiTransparency(1))
        setDrawingValue(object, meta, "ZIndex", self:_zIndex(z, 5))
        return object
    end
    function Window:_textCenter(text, boxX, boxY, boxW, boxH, color, size, z)
        local scale = self:GetScale()
        local tx, ty = TextManager:AlignCenter(boxX, boxY, boxW, boxH, text, size, scale)
        return self:_text(text, tx, ty, color, size, Theme.Font, false, false, z)
    end
    function Window:_textRight(text, boxX, boxW, y, pad, color, size, z)
        local scale = self:GetScale()
        local tx = TextManager:AlignRight(boxX, boxW, text, size, pad, scale)
        return self:_text(text, tx, y, color, size, Theme.Font, false, false, z)
    end

    function Window:_line(x1, y1, x2, y2, color, thickness, z)
        if not self:_clipAllowsLine(y1, y2) then
            return nil
        end
        local object = self:_get("Line")
        if not object then return nil end
        local meta = drawingMeta[object]
        setDrawingLine(object, meta, x1, y1, x2, y2)
        if color then
            setDrawingValue(object, meta, "Color", color)
        end
        setDrawingValue(object, meta, "Thickness", thickness or 1)
        setDrawingValue(object, meta, "Transparency", self:_uiTransparency(1))
        setDrawingValue(object, meta, "ZIndex", self:_zIndex(z, 4))
        return object
    end
    function Window:_circle(x, y, radius, color, filled, thickness, z)
        radius = radius or 0
        if not self:_clipAllowsBox(y - radius, radius * 2) then
            return nil
        end
        local object = self:_get("Circle")
        if not object then return nil end
        local meta = drawingMeta[object]
        setDrawingPosition(object, meta, x, y)
        setDrawingValue(object, meta, "Radius", radius)
        if color then
            setDrawingValue(object, meta, "Color", color)
        else
            setDrawingValue(object, meta, "Color", Theme.Accent)
        end
        setDrawingValue(object, meta, "Filled", filled ~= false)
        setDrawingValue(object, meta, "Thickness", thickness or 1)
        setDrawingValue(object, meta, "NumSides", 24)
        setDrawingValue(object, meta, "Transparency", self:_uiTransparency(1))
        setDrawingValue(object, meta, "ZIndex", self:_zIndex(z, 5))
        return object
    end

    function Window:_image(data, x, y, w, h, rounding, z, transparency)
        if self.ImagesEnabled ~= true then
            return nil
        end
        if type(data) ~= "string" or #data < 12 or w <= 0 or h <= 0 then
            return nil
        end
        if not self:_clipAllowsBox(y, h) then
            return nil
        end
        local object = self:_getImage(data)
        if not object then return nil end
        local meta = drawingMeta[object]
        setDrawingValue(object, meta, "Data", data)
        setDrawingPosition(object, meta, x, y)
        setDrawingSize(object, meta, w, h)
        setDrawingValue(object, meta, "Color", whiteColor)
        setDrawingValue(object, meta, "Rounding", rounding or 0)
        setDrawingValue(object, meta, "Transparency", self:_uiTransparency(transparency))
        setDrawingValue(object, meta, "ZIndex", self:_zIndex(z, 6))
        return object
    end


    function Window:_over(x, y, w, h)
        return mouse.X >= x and mouse.X <= x + w and mouse.Y >= y and mouse.Y <= y + h
    end
    function Window:_clampToViewport(x, y, w, h, margin, screenOnly)
        margin = margin or 8
        if not screenOnly and self.Open and self.Position and self.Size then
            local minX = self.Position.X + margin
            local minY = self.Position.Y + margin
            local maxX = self.Position.X + self.Size.X - w - margin
            local maxY = self.Position.Y + self.Size.Y - h - margin
            if maxX < minX then
                maxX = minX
            end
            if maxY < minY then
                maxY = minY
            end
            return clamp(x, minX, maxX), clamp(y, minY, maxY)
        end
        local camera = workspace.CurrentCamera
        if not camera or not camera.ViewportSize then
            return x, y
        end
        local viewport = camera.ViewportSize
        local maxX = viewport.X - w - margin
        local maxY = viewport.Y - h - margin
        if maxX < margin then
            maxX = margin
        end
        if maxY < margin then
            maxY = margin
        end
        return clamp(x, margin, maxX), clamp(y, margin, maxY)
    end
    function Window:_placeNearMouse(w, h, offsetX, offsetY, margin, screenOnly)
        local scale = self:GetScale()
        margin = margin or math.floor(6 * scale)
        offsetX = offsetX or math.floor(12 * scale)
        offsetY = offsetY or math.floor(14 * scale)
        local x = mouse.X + offsetX
        local y = mouse.Y + offsetY
        local boundX, boundY = nil, nil
        if not screenOnly and self.Open and self.Position and self.Size then
            boundX = self.Position.X + self.Size.X
            boundY = self.Position.Y + self.Size.Y
        else
            local camera = workspace.CurrentCamera
            if camera and camera.ViewportSize then
                boundX = camera.ViewportSize.X
                boundY = camera.ViewportSize.Y
            end
        end
        if boundX and x + w > boundX - margin then
            x = mouse.X - w - math.floor(10 * scale)
        end
        if boundY and y + h > boundY - margin then
            y = mouse.Y - h - math.floor(10 * scale)
        end
        return self:_clampToViewport(x, y, w, h, margin, screenOnly)
    end

    function Window:SetInputFocus(owner)
        if owner == nil then
            return self.InputFocus
        end
        if owner == false then
            if self.InputFocus then
                self.InputFocus = nil
                self.Mouse1Clicked = false
            end
            return nil
        end
        local modal = self:_topDialog()
        if modal and owner ~= modal then
            return false
        end
        if self.DropdownTarget and owner ~= self.DropdownTarget then
            return false
        end
        if self.ColorPickerTarget and owner ~= self.ColorPickerTarget then
            return false
        end
        if self.KeybindModeTarget and owner ~= self.KeybindModeTarget then
            return false
        end
        if self.InputFocus and self.InputFocus ~= owner then
            return false
        end
        self.InputFocus = owner
        self.Mouse1Clicked = false
        return true
    end
    function Window:MouseFocus(owner)
        return self:SetInputFocus(owner)
    end
    function Window:_topDialog()
        local dialogs = self.Dialogs
        if not dialogs then return nil end
        for index = #dialogs, 1, -1 do
            if not dialogs[index].closed then return dialogs[index] end
        end
        return nil
    end
    function Window:_canInteract(owner)
        if self.BlockClicks then return false end
        local modal = self:_topDialog()
        if modal and modal ~= owner then return false end
        if not modal and (self._popOutInputBlocked or (self._renderingMainWindow and self._mouseOverPopOut)) then return false end
        if not modal and self._mouseOverNotification and (not owner or owner._isNotification ~= true) then
            return false
        end
        return not self.InputFocus or self.InputFocus == owner
    end
    function Window:_cancelPointerCapture()
        self.DragOffset = nil
        self.ResizeOffset = nil
        self.ScrollTarget = nil
        self.SliderTarget = nil
        self.ColorPickerDrag = nil
        self.KeybindMenuDrag = nil
        self.PopOutDrag = nil
        self.PopOutMove = nil
        if self.Watermark then self.Watermark.dragging = false end
        for _, label in ipairs(self.DraggableLabels or {}) do label.dragging = false end
        for _, button in ipairs(self.DraggableButtons or {}) do button.pressed = false end
        for _, menu in ipairs(self.DraggableMenus or {}) do menu.dragging = false end
    end
    function Window:_activateModal(dialog)
        self:_closeFloating()
        self:_cancelPointerCapture()
        if self.KeyListenTarget then self.KeyListenTarget.listening = false end
        self.KeyListenTarget = nil
        self.KeyListenStarted = 0
        self.ModalOwner = dialog
        self.InputFocus = dialog
        self.Mouse1Clicked = false
        self.Mouse2Clicked = false
    end
    function Window:_hover(x, y, w, h, owner)
        if not self:_clipAllowsBox(y, h) then
            return false
        end
        if self._clipTop and self._clipBottom and (mouse.Y < self._clipTop or mouse.Y > self._clipBottom) then
            return false
        end
        return self:_canInteract(owner) and self:_over(x, y, w, h)
    end
    function Window:_tooltip(widget, x, y, w, h, owner)
        if self:_hotInteraction() then
            return nil
        end
        if widget and self:_hover(x, y, w, h, owner) then
            local tip = widget.disabled and widget.disabledTooltip or widget.tooltip
            if tip then
                self.TooltipText = tip
            end
        end
    end

    function Window:_click(x, y, w, h, owner)
        if not self.Mouse1Clicked or not self:_canInteract(owner) then
            return false
        end
        local scale = self:GetScale()
        local dropdown = self.DropdownTarget
        local popup = dropdown and dropdown.popup
        if dropdown and dropdown ~= owner and popup then
            local popupH = popup.h or (math.floor(4 * scale) + math.min(#dropdown.options, dropdown.maxVisible or 6) * math.floor(21 * scale))
            if self:_over(popup.x, popup.y - math.floor(22 * scale), popup.w, popupH + math.floor(22 * scale)) then
                return false
            end
        end
        local picker = self.ColorPickerTarget
        local pickerPopup = picker and picker.popup
        if picker and picker ~= owner and pickerPopup then
            if self:_over(pickerPopup.x, pickerPopup.y - math.floor(22 * scale), pickerPopup.w, pickerPopup.h + math.floor(22 * scale)) then
                return false
            end
        end
        return self:_hover(x, y, w, h, owner)
    end
    function Window:_focusClick(x, y, w, h, owner)
        if not self:_clipAllowsBox(y, h) then
            return false
        end
        if self._clipTop and self._clipBottom and (mouse.Y < self._clipTop or mouse.Y > self._clipBottom) then
            return false
        end
        local scale = self:GetScale()
        local dropdown = self.DropdownTarget
        local popup = dropdown and dropdown.popup
        if dropdown and dropdown ~= owner and popup then
            local popupH = popup.h or (math.floor(4 * scale) + math.min(#dropdown.options, dropdown.maxVisible or 6) * math.floor(21 * scale))
            if self:_over(popup.x, popup.y - math.floor(22 * scale), popup.w, popupH + math.floor(22 * scale)) then
                return false
            end
        end
        local picker = self.ColorPickerTarget
        local pickerPopup = picker and picker.popup
        if picker and picker ~= owner and pickerPopup then
            if self:_over(pickerPopup.x, pickerPopup.y - math.floor(22 * scale), pickerPopup.w, pickerPopup.h + math.floor(22 * scale)) then
                return false
            end
        end
        return self.Mouse1Clicked and self:_canInteract(owner) and self:_over(x, y, w, h)
    end
    function Window:_clickFor(owner, x, y, w, h)
        return self:_click(x, y, w, h, owner)
    end

    function Window:_commitTextTarget(target)
        if not target then return end
        if target.allowEmpty == false and (target.value == nil or target.value == "") then
            target.value = tostring(target.emptyReset or target._default or "")
        end
        if type(target.verifyValue) == "function" then
            local ok = safeCall(target.verifyValue, target.value)
            if ok == false then
                target.value = tostring(target._lastValid or target._default or "")
            else
                target._lastValid = target.value
            end
        else
            target._lastValid = target.value
        end
        _fire(target, target.value)
    end
    function Window:_blurTextTarget(target)
        if not target then return end
        if target.clearTextOnBlur then
            target.value = ""
            if target.finished then
                self:_commitTextTarget(target)
            end
        elseif target.finished then
            target.value = tostring(target._lastValid or target._default or "")
        end
    end

    function Window:_consumeOutsideFloatingClick()
        if not self.Mouse1Clicked then
            return false
        end
        local scale = self:GetScale()
        local dropdown = self.DropdownTarget
        local dropdownPopup = dropdown and dropdown.popup
        if dropdown and dropdownPopup then
            local popupH = dropdownPopup.h or (math.floor(4 * scale) + math.min(#dropdown.options, dropdown.maxVisible or 6) * math.floor(21 * scale))
            local insidePopup = self:_over(dropdownPopup.x, dropdownPopup.y, dropdownPopup.w, popupH)
            local insideBox
            if dropdownPopup.boxX ~= nil then
                insideBox = self:_over(dropdownPopup.boxX, dropdownPopup.boxY, dropdownPopup.boxW, dropdownPopup.boxH)
            else
                insideBox = self:_over(dropdownPopup.x, dropdownPopup.y - math.floor(22 * scale), dropdownPopup.w, math.floor(22 * scale))
            end
            if not insidePopup and not insideBox then
                dropdown._searchText = ""
                finishDropdownDrag(dropdown, true)
                self.DropdownTarget = nil
                self.DropdownSearch = nil
                self:_releaseInteraction(dropdown)
                self.Mouse1Clicked = false
                return true
            end
            return false
        end
        local picker = self.ColorPickerTarget
        local pickerPopup = picker and picker.popup
        if picker and pickerPopup then
            local insidePopup = self:_over(pickerPopup.x, pickerPopup.y, pickerPopup.w, pickerPopup.h)
            local insideSwatch
            if pickerPopup.swatchX ~= nil then
                insideSwatch = self:_over(pickerPopup.swatchX, pickerPopup.swatchY, pickerPopup.swatchSize, pickerPopup.swatchSize)
            else
                insideSwatch = self:_over(pickerPopup.x, pickerPopup.y - math.floor(22 * scale), pickerPopup.w, math.floor(22 * scale))
            end
            if not insidePopup and not insideSwatch then
                if picker._colorEdit then self:_commitColorEdit(picker) end
                picker._colorEdit = nil
                self.ColorPickerTarget = nil
                self.ColorPickerDrag = nil
                self:_releaseInteraction(picker)
                self.Mouse1Clicked = false
                return true
            end
            return false
        end
        if self.TextTarget and self.TextTarget.hitbox then
            local hitbox = self.TextTarget.hitbox
            if not self:_over(hitbox.x, hitbox.y, hitbox.w, hitbox.h) then
                local target = self.TextTarget
                self.TextTarget = nil
                self:_blurTextTarget(target)
                self:_releaseInteraction(target)
                self.Mouse1Clicked = false
                return true
            end
        end
        if self.SearchFocused and self.SearchHitbox then
            local hitbox = self.SearchHitbox
            if not self:_over(hitbox.x, hitbox.y, hitbox.w, hitbox.h) then
                self.SearchFocused = false
                self:_releaseInteraction("Search")
                self.Mouse1Clicked = false
                return true
            end
        end
        return false
    end
    function Window:_updateInputBlock()
        local shouldBlock = self.Open == true and self.BlockRobloxInput ~= false
        if shouldBlock == self.LastRobloxInputBlocked then
            return nil
        end
        local wasBlocked = self.LastRobloxInputBlocked == true
        if type(setrobloxinput) == "function" then
            setrobloxinput(not shouldBlock)
        end
        if not shouldBlock and wasBlocked then
            task.spawn(function()
                task.wait(0.1)
                if not self.Destroyed and self.LastRobloxInputBlocked == false and type(mouse1click) == "function" then
                    mouse1click()
                end
            end)
        end
        self.Mouse1Clicked = false
        self.Mouse1Held = false
        self.LastRobloxInputBlocked = shouldBlock
    end

    function Window:_drawIcon(name, x, y, size, active, z, opacityOverride)
        local raw = tostring(name or "")
        local lowerRaw = raw:lower()
        size = size or 14
        local isRemote = lowerRaw:match("^https?://") ~= nil or lowerRaw:match("^rbxassetid://%d+$") ~= nil or raw:match("^%d+$") ~= nil
        name = isRemote and raw or lowerRaw
        if not isRemote then name = windowHelpers.IconAliases[name] or name end
        local dark = windowHelpers.isLightTheme()
        local store = dark and windowHelpers.IconDataDark or IconData
        local data = store[name]
        if not data and not dark and not isRemote then
            data = _G.Onyx and _G.Onyx.Assets and (_G.Onyx.Assets[name] or _G.Onyx.Assets["assets/icons/lucide/" .. name .. ".png"])
            if data then
                store[name] = data
            end
        end
        if not data and isRemote then
            local assetId = lowerRaw:match("^rbxassetid://(%d+)$")
            local url = assetId and robloxThumbnailUrl(assetId) or (raw:match("^%d+$") and robloxThumbnailUrl(raw) or raw)
            local cached = Onyx.ImageCache[url]
            if cached then
                store[name] = cached
                data = cached
            else
                local reqKey = "u:" .. url
                local state = self._iconRequests[reqKey]
                local nowT = os.clock()
                local canRequest = (state == nil) or (type(state) == "table" and not state.pending and state.tries < 3 and nowT >= state.retryAt)
                if canRequest then
                    local tries = (type(state) == "table" and state.tries or 0) + 1
                    self._iconRequests[reqKey] = { pending = true, tries = tries, retryAt = 0 }
                    RequestImage(url, function(downloaded)
                        store[name] = downloaded
                        self._iconRequests[reqKey] = nil
                    end, function()
                        self._iconRequests[reqKey] = { pending = false, tries = tries, retryAt = os.clock() + 1.0 }
                    end)
                end
            end
        elseif not data and name:match("^[%w%-]+$") then
            local baseUrl = dark and Onyx.LucideDarkIconUrl or Onyx.LucideIconUrl
            local url = baseUrl .. name .. ".png"
            local reqKey = (dark and "d:" or "l:") .. name
            local cached = Onyx.ImageCache[url]
            if cached then
                store[name] = cached
                data = cached
            else
                local state = self._iconRequests[reqKey]
                local nowT = os.clock()
                local canRequest = (state == nil) or (type(state) == "table" and not state.pending and state.tries < 3 and nowT >= state.retryAt)
                if canRequest then
                    local tries = (type(state) == "table" and state.tries or 0) + 1
                    self._iconRequests[reqKey] = { pending = true, tries = tries, retryAt = 0 }
                    RequestImage(url, function(downloaded)
                        store[name] = downloaded
                        self._iconRequests[reqKey] = nil
                    end, function()
                        self._iconRequests[reqKey] = { pending = false, tries = tries, retryAt = os.clock() + 1.0 }
                    end)
                end
            end
        end
        if not data and dark then
            data = IconData[name]
        end
        if not data then return false end
        local opacity = opacityOverride or (active == true and 0.95 or (dark and 0.72 or 0.55))
        return self:_image(data, math.floor(x - size / 2), math.floor(y - size / 2), size, size, 0, z, opacity) ~= nil
    end
    function Window:_hotInteraction()
        return self.DragOffset ~= nil or self.ResizeOffset ~= nil or self.ScrollTarget ~= nil
    end
    function Window:_openKeybindModePopup(widget, x, y, w)
        if not widget or widget.disabled == true then
            return nil
        end
        local popupEnabled = widget.popupEnabled
        if popupEnabled == nil then
            popupEnabled = true
        end
        if not popupEnabled then
            return nil
        end
        local modes = widget.popupModes or DefaultKeybindModePopupModes
        if #modes <= 0 then
            return nil
        end
        local scale = self:GetScale()
        self:_closeFloating("keybindMode")
        self.KeybindModeTarget = widget
        self.KeybindModePopup = { x = x, y = y + math.floor(23 * scale), w = math.max(math.floor(82 * scale), w), h = math.floor(6 * scale) + #modes * math.floor(20 * scale), z = Layers.Popup + 40 }
        self:_claimInteraction(widget)
        self.Mouse2Clicked = false
    end
    function Window:_keyPressed(key)
        if not isrbxactive() then
            return false
        end
        key = keyCodeFromName(key)
        if key == nil then
            return false
        end
        local current = iskeypressed(key) == true
        local previous = self.PrevKeys[key] == true
        self.PrevKeys[key] = current
        return current and not previous
    end
    function Window:_updateInput()
        local active = isrbxactive()
        local moved = active and (mouse.X ~= self._lastMouseX or mouse.Y ~= self._lastMouseY)
        if active then
            self._lastMouseX = mouse.X
            self._lastMouseY = mouse.Y
        end
        local down = active and ismouse1pressed() == true
        self.Mouse1Clicked = down and not self.PrevMouse1
        self.Mouse1Held = down
        self.PrevMouse1 = down
        local down2 = active and fnMouse2 ~= nil and fnMouse2() == true or false
        self.Mouse2Clicked = down2 and not self.PrevMouse2
        self.Mouse2Held = down2
        self.PrevMouse2 = down2
        local down3 = active and ((fnMouse3 ~= nil and fnMouse3() == true)
            or (fnKeyPressed ~= nil and fnKeyPressed(4) == true))
        self.Mouse3Clicked = down3 and not self.PrevMouse3
        self.Mouse3Held = down3
        self.PrevMouse3 = down3
        local down4 = active and ((fnMouse4 ~= nil and fnMouse4() == true)
            or (fnKeyPressed ~= nil and fnKeyPressed(5) == true))
        self.Mouse4Clicked = down4 and not self.PrevMouse4
        self.Mouse4Held = down4
        self.PrevMouse4 = down4
        local down5 = active and ((fnMouse5 ~= nil and fnMouse5() == true)
            or (fnKeyPressed ~= nil and fnKeyPressed(6) == true))
        self.Mouse5Clicked = down5 and not self.PrevMouse5
        self.Mouse5Held = down5
        self.PrevMouse5 = down5
        if moved or down or down2 or down3 or down4 or down5 or self.DragOffset or self.ResizeOffset or self.ScrollTarget then
            self._lastActivity = tick()
        end
    end

    function Window:_readListenKey()
        if self.Mouse3Clicked then
            return 4
        end
        if self.Mouse4Clicked then
            return 5
        end
        if self.Mouse5Clicked then
            return 6
        end
        if tick() - self.KeyListenStarted > 0.15 then
            if self.Mouse1Clicked then
                return 1
            end
            if self.Mouse2Clicked then
                return 2
            end
        end
        for key = 3, 255 do
            if key ~= 4 and key ~= 5 and key ~= 6 and self:_keyPressed(key) then
                return key
            end
        end
        return nil
    end
    function Window:_readTextInput()
        if self:_keyPressed(0x08) then
            return "backspace"
        end
        if self:_keyPressed(0x0D) then
            return "enter"
        end
        if self:_keyPressed(0x20) then
            return " "
        end
        if type(iskeypressed) == "function" and iskeypressed(0x11) and self:_keyPressed(0x5A) then
            return "clear"
        end
        local shiftHeld = iskeypressed(0x10) or iskeypressed(0xA0) or iskeypressed(0xA1)
        if self:_keyPressed(0xBD) then return shiftHeld and "_" or "-" end
        if self:_keyPressed(0xBB) then return shiftHeld and "+" or "=" end
        if self:_keyPressed(0xBC) then return shiftHeld and "<" or "," end
        if self:_keyPressed(0xBE) then return shiftHeld and ">" or "." end
        if self:_keyPressed(0xBF) then return shiftHeld and "?" or "/" end
        if self:_keyPressed(0xBA) then return shiftHeld and ":" or ";" end
        if self:_keyPressed(0xDB) then return shiftHeld and "{" or "[" end
        if self:_keyPressed(0xDD) then return shiftHeld and "}" or "]" end
        if self:_keyPressed(0xDE) then return shiftHeld and '"' or "'" end
        if self:_keyPressed(0xDC) then return shiftHeld and "|" or "\\" end
        if self:_keyPressed(0xC0) then return shiftHeld and "~" or "`" end
        if self:_keyPressed(0x6D) then return "-" end
        if self:_keyPressed(0x6E) then return "." end
        for key = 0x60, 0x69 do
            if self:_keyPressed(key) then
                return tostring(key - 0x60)
            end
        end
        local shiftDigits = { [48] = ")", [49] = "!", [50] = "@", [51] = "#", [52] = "$", [53] = "%", [54] = "^", [55] = "&", [56] = "*", [57] = "(" }
        for key, char in pairs(windowHelpers.TextChars) do
            if self:_keyPressed(key) then
                if shiftHeld then
                    return shiftDigits[key] or string.upper(char)
                end
                return char
            end
        end
        return nil
    end
    function Window:_renderTextInputValue(value, placeholder, x, y, w, size, focused, disabled, z, outline, align)
        return TextManager:RenderInput(
            self,
            value,
            placeholder,
            x,
            y,
            w,
            {
                Size = size,
                Font = Theme.Font,
                Focused = focused and not self:_hotInteraction(),
                Disabled = disabled,
                Color = Theme.Text,
                PlaceholderColor = Theme.Muted,
                DisabledColor = Theme.DimText,
                Outline = outline ~= false,
                Align = align,
                ZIndex = z,
                ShowPlaceholderWhenFocused = not focused,
            }
        )
    end
    function Window:_readBackspaceRepeat()
        local down = isrbxactive() and iskeypressed(0x08) == true
        if not down then
            if self.HoldKey == 0x08 then
                self.HoldKey = nil
                self.HoldStarted = 0
                self.HoldLastRepeat = 0
            end
            return false
        end
        local now = tick()
        if self.HoldKey ~= 0x08 then
            self.HoldKey = 0x08
            self.HoldStarted = now
            self.HoldLastRepeat = now
            return false
        end
        if now - self.HoldStarted >= 0.35 and now - self.HoldLastRepeat >= 0.1 then
            self.HoldLastRepeat = now
            return true
        end
        return false
    end

    function Window:_setAllVisible(visible)
        for _, list in pairs(self.Pool) do
            for _, object in ipairs(list) do
                if object then
                    object.Visible = visible
                end
            end
        end
    end
    function Window:_cancelKeyListen(target)
        local active = self.KeyListenTarget
        if not active or (target and active ~= target) then return false end
        active.listening = false
        self.KeyListenTarget = nil
        self.KeyListenStarted = 0
        if self.InputFocus == active then self.InputFocus = nil end
        return true
    end
    function Window:_clearInteraction()
        if self.DropdownTarget then
            self.DropdownTarget._searchText = ""
            finishDropdownDrag(self.DropdownTarget, not self.Destroyed)
        end
        self.DropdownTarget = nil
        if self.ColorPickerTarget then self.ColorPickerTarget._colorEdit = nil end
        self.ColorPickerTarget = nil
        self.ColorPickerDrag = nil
        self:_cancelKeyListen()
        self.KeybindModeTarget = nil
        self.KeybindModePopup = nil
        if self.TextTarget then
            local target = self.TextTarget
            self.TextTarget = nil
            if not self.Destroyed then self:_blurTextTarget(target) end
        end
        self.TooltipText = nil
        self.SearchFocused = false
        self.DropdownSearch = nil
        self.SliderTarget = nil
        self.HoldKey = nil
        self.HoldStarted = 0
        self.HoldLastRepeat = 0
        self.InputFocus = nil
        self.ModalOwner = nil
        self.DragOffset = nil
        self.ResizeOffset = nil
        self.KeybindMenuDrag = nil
        self.PopOutDrag = nil
        self.PopOutMove = nil
        self._profilePopoverOpen = false
        if self.Watermark then self.Watermark.dragging = false end
        self.BlockClicks = false
    end
    function Window:_claimInteraction(owner)
        self:SetInputFocus(owner)
    end
    function Window:_releaseInteraction(owner, keepClick)
        if owner == nil or self.InputFocus == owner then
            self.InputFocus = nil
            if keepClick ~= true then
                self.Mouse1Clicked = false
            end
        end
    end

    function Window:_clearKeybind(widget)
        if not widget then
            return nil
        end
        if _isToggle(widget) then
            widget.keybind = nil
            widget.value = false
            _fire(widget, false)
        else
            widget.value = nil
            widget._state = false
            widget._prevHeld = false
            safeCall(widget.changed, nil)
            safeCall(widget.callback, false)
            if widget.syncToggleState == true and widget.parent and _isToggle(widget.parent) then
                widget.parent.value = false
                _fire(widget.parent, false)
            end
        end
        widget._keybindCleared = true
        widget.listening = false
        if self.KeyListenTarget == widget then
            self.KeyListenTarget = nil
            self.KeyListenStarted = 0
        end
        self:_releaseInteraction(widget)
    end

    function Window:_handleKeybindHoldClear(widget)
        if
            widget
            and widget.listening == true
            and self.KeyListenTarget == widget
            and self.Mouse1Held
            and tick() - self.KeyListenStarted >= 1
        then
            self:_clearKeybind(widget)
            return true
        end
        return false
    end

    function Window:_syncToggleKeypickerAddons(toggleWidget)
        for _, addon in ipairs(toggleWidget.addons or {}) do
            if addon.type == "keybind" and addon.syncToggleState then
                addon._state = toggleWidget.value == true
            end
        end
    end

    function Window:_startListening(target)
        target.listening = true
        target._keybindCleared = false
        self.KeyListenTarget = target
        self.KeyListenStarted = tick()
        self.BlockClicks = true
        self:_claimInteraction(target)
    end

    function Window:_flipWidget(w)
        w.value = not w.value
        self:_syncToggleKeypickerAddons(w)
        _fire(w, w.value)
    end

    function Window:_closeFloating(except)
        if except ~= "dropdown" then
            local old = self.DropdownTarget
            if old then
                old._searchText = ""
                finishDropdownDrag(old, true)
            end
            self.DropdownTarget = nil
            self.DropdownSearch = nil
            if old then
                self:_releaseInteraction(old)
            end
        end
        if except ~= "colorpicker" then
            local old = self.ColorPickerTarget
            if old then old._colorEdit = nil end
            self.ColorPickerTarget = nil
            self.ColorPickerDrag = nil
            if old then
                self:_releaseInteraction(old)
            end
        end
        if except ~= "textbox" then
            local old = self.TextTarget
            self.TextTarget = nil
            if old then
                self:_blurTextTarget(old)
                self:_releaseInteraction(old)
            end
        end
        if except ~= "search" then
            self.SearchFocused = false
            self:_releaseInteraction("Search")
        end
        if except ~= "keybindMode" then
            if self.KeybindModeTarget then
                self:_releaseInteraction(self.KeybindModeTarget)
            end
            self.KeybindModeTarget = nil
            self.KeybindModePopup = nil
        end
    end

    function Window:_setOpen(state)
        self.Open = state == true
        Onyx.Toggled = self.Open
        self:_clearInteraction()
        self:_updateInputBlock()
    end

    function Window:_beginColorEdit(widget, mode, value)
        assert(mode == "hex" or mode == "rgb", "Invalid color input mode!")
        widget._colorEdit = { mode = mode, value = value, selectAll = true, invalid = false }
    end
    function Window:_commitColorEdit(widget)
        local edit = widget._colorEdit
        local r, g, b, alpha
        if edit.mode == "hex" then
            local hex = edit.value:match("^#?(%x+)$")
            if hex and (#hex == 6 or (#hex == 8 and widget.transparencyEnabled)) then
                r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
                if #hex == 8 then alpha = 1 - tonumber(hex:sub(7, 8), 16) / 255 end
            end
        else
            local red, green, blue = edit.value:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$")
            if red then r, g, b = tonumber(red), tonumber(green), tonumber(blue) end
            if r and (r > 255 or g > 255 or b > 255) then r = nil end
        end
        if r == nil then edit.invalid = true; return false end
        local old, oldAlpha = widget.value, widget.transparency
        local color = Color3.fromRGB(r, g, b)
        widget.value = color
        widget.hue, widget.sat, widget.vib = rgbToHsv(color)
        widget._lastSyncColor = color
        if alpha ~= nil then widget.transparency = alpha end
        widget._colorEdit = nil
        if old.R ~= color.R or old.G ~= color.G or old.B ~= color.B or oldAlpha ~= widget.transparency then _fire(widget, widget.value, widget.transparency) end
        return true
    end
    function Window:_handleGlobalInput()
        if self.KeyListenTarget then
            if self:_handleKeybindHoldClear(self.KeyListenTarget) then
                return nil
            end
            if self:_keyPressed(0x1B) then
                self.KeyListenTarget.listening = false
                self.KeyListenTarget = nil
                self.KeyListenStarted = 0
                self:_releaseInteraction()
                return nil
            end
            local key = self:_readListenKey()
            if key then
                if _isToggle(self.KeyListenTarget) then
                    self.KeyListenTarget.keybind = key
                else
                    self.KeyListenTarget.value = key
                    safeCall(self.KeyListenTarget.changed, key)
                end
                self.KeyListenTarget._keybindCleared = false
                self.KeyListenTarget.listening = false
                self.KeyListenTarget = nil
                self.KeyListenStarted = 0
                self:_releaseInteraction()
            elseif self.Mouse1Clicked and tick() - self.KeyListenStarted > 0.1 then
                self.KeyListenTarget.listening = false
                self.KeyListenTarget = nil
                self.KeyListenStarted = 0
                self:_releaseInteraction()
            end
            return nil
        end
        if self:_keyPressed(self.MenuKey) then
            self:_setOpen(not self.Open)
        end
        local picker = self.ColorPickerTarget
        if picker and picker._colorEdit then
            local edit = picker._colorEdit
            if self:_keyPressed(0x1B) then picker._colorEdit = nil; return end
            local char = self:_readTextInput()
            if char == "enter" then
                self:_commitColorEdit(picker)
            elseif char == "clear" then
                edit.value, edit.selectAll, edit.invalid = "", false, false
            elseif char == "backspace" or self:_readBackspaceRepeat() then
                edit.value = edit.selectAll and "" or edit.value:sub(1, math.max(0, #edit.value - 1))
                edit.selectAll, edit.invalid = false, false
            elseif char then
                local allowed = edit.mode == "hex" and char:match("^[%x#]$") or edit.mode == "rgb" and char:match("^[%d,%s]$")
                local current = edit.selectAll and "" or edit.value
                local limit = edit.mode == "hex" and 9 or 16
                if allowed and #current < limit and (char ~= "#" or #current == 0) then
                    edit.value, edit.selectAll, edit.invalid = current .. char, false, false
                end
            end
            return
        end
        if self.SearchFocused then
            if self:_keyPressed(0x1B) then
                self.SearchFocused = false
                self:_releaseInteraction("Search", true)
                return nil
            end
            local char = self:_readTextInput()
            if char == "backspace" or self:_readBackspaceRepeat() then
                self.SearchText = string.sub(self.SearchText, 1, math.max(0, #self.SearchText - 1))
            elseif char == "clear" then
                self.SearchText = ""
            elseif char == "enter" then
                self.SearchFocused = false
                self:_releaseInteraction("Search", true)
            elseif char then
                self.SearchText = self.SearchText .. char
            end
            return nil
        end
        if self.DropdownSearch then
            if self:_keyPressed(0x1B) then
                local widget = self.DropdownSearch
                self.DropdownSearch = nil
                self:_releaseInteraction(widget)
                return nil
            end
            local char = self:_readTextInput()
            if char == "backspace" or self:_readBackspaceRepeat() then
                self.DropdownSearch._searchText = string.sub(
                    self.DropdownSearch._searchText or "",
                    1,
                    math.max(0, #(self.DropdownSearch._searchText or "") - 1)
                )
                self.DropdownSearch._dropdownScroll = 0
            elseif char == "clear" then
                self.DropdownSearch._searchText = ""
                self.DropdownSearch._dropdownScroll = 0
            elseif char == "enter" then
                local widget = self.DropdownSearch
                self.DropdownSearch = nil
                self:_releaseInteraction(widget)
            elseif char then
                self.DropdownSearch._searchText = (self.DropdownSearch._searchText or "") .. char
                self.DropdownSearch._dropdownScroll = 0
            end
            return nil
        end
        if self.TextTarget then
            if self:_keyPressed(0x1B) then
                local target = self.TextTarget
                self.TextTarget = nil
                self:_blurTextTarget(target)
                self:_releaseInteraction(target, true)
                return nil
            end
            local char = self:_readTextInput()
            local target = self.TextTarget
            if char == "backspace" or self:_readBackspaceRepeat() then
                target.value = string.sub(target.value, 1, math.max(0, #target.value - 1))
                if target.type ~= "keybox" and not target.finished then
                    _fire(target, target.value)
                end
            elseif char == "clear" then
                target.value = ""
                if target.type ~= "keybox" and not target.finished then
                    _fire(target, target.value)
                end
            elseif char == "enter" then
                self:_commitTextTarget(target)
                self.TextTarget = nil
                self:_releaseInteraction(target, true)
            elseif char then
                if not target.maxLength or #target.value < target.maxLength then
                    if target.numeric then
                        if char:match("^[%d%-]$") then
                            target.value = target.value .. char
                        elseif char == "." and not target.value:find("%.") then
                            target.value = target.value .. char
                        end
                    else
                        target.value = target.value .. char
                    end
                    if target.type ~= "keybox" and not target.finished then
                        _fire(target, target.value)
                    end
                end
            end
        end
        self:_processHotkeys()
    end
    function Window:_visitSections(callback)
        local function visit(tab)
            for _, section in ipairs(tab.Sections or {}) do
                if section.destroyed ~= true then callback(section) end
            end
            for _, subtab in ipairs(tab.SubTabs or {}) do visit(subtab) end
        end
        for _, tab in ipairs(self.Tabs) do visit(tab) end
    end

    function Window:_releaseStuckHoldKeybinds()
        local function visit(widget)
            if widget.destroyed == true then return end
            if widget.type == "sectiontabs" then
                for _, tab in ipairs(widget.tabs or {}) do
                    for _, child in ipairs(tab.widgets or {}) do visit(child) end
                end
                return
            end
            for _, addon in ipairs(widget.addons or {}) do visit(addon) end
            if widget.type ~= "keybind" or tostring(widget.mode or "Hold") ~= "Hold" or widget._state ~= true then return end
            local resolvedKey = keyCodeFromName(widget.value)
            local modifiersHeld = true
            if type(widget.modifiers) == "table" and #widget.modifiers > 0 then
                for _, mod in ipairs(widget.modifiers) do
                    local modCode = keyCodeFromName(mod)
                    if modCode and (not isrbxactive() or iskeypressed(modCode) ~= true) then
                        modifiersHeld = false
                        break
                    end
                end
            end
            local held = false
            if isrbxactive() and modifiersHeld and resolvedKey ~= nil then
                if resolvedKey == 1 then held = (not self.Open) and (self.Mouse1Held == true)
                elseif resolvedKey == 2 then held = (not self.Open) and (self.Mouse2Held == true)
                elseif resolvedKey == 4 then held = (not self.Open) and (self.Mouse3Held == true)
                elseif resolvedKey == 5 then held = (not self.Open) and (self.Mouse4Held == true)
                elseif resolvedKey == 6 then held = (not self.Open) and (self.Mouse5Held == true)
                else held = iskeypressed(resolvedKey) == true end
            end
            local disabledNow = widget.disabled == true or (widget.parent and widget.parent.disabled == true)
            if not held or disabledNow then
                widget._state = false
                widget._prevHeld = false
                if widget.syncToggleState == true and widget.parent and _isToggle(widget.parent) then
                    widget.parent.value = false
                    self:_syncToggleKeypickerAddons(widget.parent)
                    _fire(widget.parent, false)
                end
                safeCall(widget.callback, false)
            end
        end
        self:_visitSections(function(section)
            for _, widget in ipairs(section.widgets or {}) do visit(widget) end
        end)
    end

    function Window:_processHotkeys()
        if self.SearchFocused or self.TextTarget or self.KeyListenTarget or self.DropdownSearch then
            self:_releaseStuckHoldKeybinds()
            return nil
        end
        if #self.Tabs <= 0 then
            return nil
        end
        local function processWidget(widget)
            if widget.destroyed == true or (widget.parent and widget.parent.destroyed == true) then return end
            if widget.type == "sectiontabs" then
                for _, tab in ipairs(widget.tabs or {}) do
                    for _, child in ipairs(tab.widgets or {}) do
                        processWidget(child)
                    end
                end
                return nil
            end
            if widget.type == "label" then
                local addons = widget.addons or {}
                for _, addon in ipairs(addons) do
                    if addon.type == "keybind" then
                        processWidget(addon)
                    end
                end
                return nil
            end
            if
                (_isToggle(widget))
                and widget.keybind
                and widget.disabled ~= true
                and widget.listening ~= true
            then
                if self:_keyPressed(widget.keybind) then
                    self:_flipWidget(widget)
                end
            end
            if _isToggle(widget) then
                local addons = widget.addons or {}
                for _, addon in ipairs(addons) do
                    if addon.type == "keybind" then
                        processWidget(addon)
                    end
                end
            end
            if widget.type == "keybind" and tostring(widget.mode or "Hold") == "Hold" and widget._state == true then
                if widget.disabled == true or (widget.parent and widget.parent.disabled == true) then
                    widget._state = false
                    widget._prevHeld = false
                    if widget.syncToggleState == true and widget.parent and _isToggle(widget.parent) then
                        widget.parent.value = false
                        self:_syncToggleKeypickerAddons(widget.parent)
                        _fire(widget.parent, false)
                    end
                    safeCall(widget.callback, false)
                    return nil
                end
            end
            if
                widget.type == "keybind"
                and (widget.value or widget.mode == "Always")
                and widget.disabled ~= true
                and (not widget.parent or widget.parent.disabled ~= true)
                and widget.listening ~= true
            then
                local mode = tostring(widget.mode or "Hold")
                local syncParent = widget.syncToggleState == true and widget.parent and _isToggle(widget.parent)
                if mode == "Always" then
                    local prevState = widget._state == true
                    widget._state = true
                    if syncParent and widget.parent.value ~= true then
                        widget.parent.value = true
                        self:_syncToggleKeypickerAddons(widget.parent)
                        _fire(widget.parent, true)
                    end
                    if not prevState then
                        safeCall(widget.callback, true)
                    end
                    widget._prevHeld = true
                    return nil
                end
                local resolvedKey = keyCodeFromName(widget.value)
                local modifiersHeld = true
                if type(widget.modifiers) == "table" and #widget.modifiers > 0 then
                    for _, mod in ipairs(widget.modifiers) do
                        local modCode = keyCodeFromName(mod)
                        if modCode and (not isrbxactive() or iskeypressed(modCode) ~= true) then
                            modifiersHeld = false
                            break
                        end
                    end
                end
                local keyHeld = false
                if isrbxactive() and modifiersHeld then
                    if resolvedKey == 1 then
                        keyHeld = (not self.Open) and (self.Mouse1Held == true)
                    elseif resolvedKey == 2 then
                        keyHeld = (not self.Open) and (self.Mouse2Held == true)
                    elseif resolvedKey == 4 then
                        keyHeld = (not self.Open) and (self.Mouse3Held == true)
                    elseif resolvedKey == 5 then
                        keyHeld = (not self.Open) and (self.Mouse4Held == true)
                    elseif resolvedKey == 6 then
                        keyHeld = (not self.Open) and (self.Mouse5Held == true)
                    else
                        keyHeld = resolvedKey ~= nil and iskeypressed(resolvedKey) == true
                    end
                end
                local wasHeld = widget._prevHeld == true
                if mode == "Hold" then
                    if widget._state ~= keyHeld then
                        widget._state = keyHeld
                        if syncParent then
                            widget.parent.value = keyHeld
                            self:_syncToggleKeypickerAddons(widget.parent)
                            _fire(widget.parent, keyHeld)
                        end
                        safeCall(widget.callback, keyHeld)
                    end
                elseif mode == "Toggle" then
                    if keyHeld and not wasHeld then
                        widget._state = not widget._state
                        if syncParent then
                            widget.parent.value = widget._state
                            self:_syncToggleKeypickerAddons(widget.parent)
                            _fire(widget.parent, widget.parent.value)
                        end
                        safeCall(widget.callback, widget._state)
                    end
                elseif mode == "Press" then
                    if keyHeld and not wasHeld then
                        widget._state = true
                        safeCall(widget.callback, true)
                        widget._state = false
                    end
                end
                widget._prevHeld = keyHeld
            end
        end
        self:_visitSections(function(section)
            for _, widget in ipairs(section.widgets or {}) do
                processWidget(widget)
            end
        end)
    end

    local function makeColorPickerAddon(name, info)
        info = info or {}
        local default = info.Default or Color3.new(1, 1, 1)
        local hue, sat, vib = rgbToHsv(default)
        return {
            type = "colorpicker",
            isAddon = true,
            id = name,
            label = info.Text or info.Label or info.Title or tostring(name or "Color"),
            title = info.Title,
            value = default,
            hue = hue,
            sat = sat,
            vib = vib,
            transparency = info.Transparency or 0,
            transparencyEnabled = info.Transparency ~= nil,
            callback = info.Callback,
            changed = info.Changed,
            tooltip = info.Tooltip,
            disabled = info.Disabled == true,
            visible = info.Visible ~= false,
            popup = nil,
        }
    end

    local function makeKeybindAddon(name, info, parent)
        info = info or {}
        local addon = {
            type = "keybind",
            isAddon = true,
            id = name,
            label = info.Text or info.Label or tostring(name or "Keybind"),
            value = (info.Default ~= 0 and info.Default ~= "None" and info.Default ~= "") and info.Default or nil,
            mode = info.Mode or "Hold",
            syncToggleState = info.SyncToggleState == true,
            noUI = info.NoUI == true,
            menuVisible = info.MenuVisible ~= false,
            callback = info.Callback,
            changed = info.Changed or info.ChangedCallback,
            tooltip = info.Tooltip,
            disabled = info.Disabled == true,
            visible = info.Visible ~= false,
            _state = false,
            _prevHeld = false,
            popup = nil,
            parent = parent,
        }
        if info.Popup ~= nil then
            local enabled, modes = resolveKeybindPopupConfig(info.Popup)
            addon.popupEnabled = enabled
            addon.popupModes = modes
        elseif type(info.Modes) == "table" then
            addon.popupModes = info.Modes
        end
        return addon
    end

    local function makeAddKeyPickerClosure(widget, keybindGetters)
        return function(selfHandle, name, info)
            info = info or {}
            local owner = widget.parent or widget
            if info.Mode == "Press" then
                assert(owner.type == "label", "KeyPicker with mode 'Press' can only be applied on Labels!")
                info.SyncToggleState = false
                info.Modes = { "Press" }
            end
            owner.addons = owner.addons or {}
            local addon = makeKeybindAddon(name, info, owner)
            addon.parent = owner
            addon.mode = info.Mode or "Toggle"
            owner.addons[#owner.addons + 1] = addon
            if keybindGetters then
                Window:_widgetHandle(addon, {
                    SetKey = function(h, val, mode)
                        return h:SetValue(val, mode)
                    end,
                })
            else
                Window:_widgetHandle(addon)
            end
            return selfHandle
        end
    end

    local function makeAddColorPickerClosure(widget, colorpickerGetters)
        return function(selfHandle, name, info)
            local owner = widget.parent or widget
            owner.addons = owner.addons or {}
            local addon = makeColorPickerAddon(name, info)
            addon.parent = owner
            owner.addons[#owner.addons + 1] = addon
            if colorpickerGetters then
                Window:_widgetHandle(addon, {
                    Get = function()
                        return addon.value, addon.transparency
                    end,
                    SetValueRGB = function(_, color, transparency)
                        addon.value = color
                        addon.transparency = addon.transparencyEnabled and (transparency or 0) or 0
                        addon.hue, addon.sat, addon.vib = rgbToHsv(color)
                        addon._lastSyncColor = color
                        _fire(addon, addon.value, addon.transparency)
                    end,
                })
            else
                Window:_widgetHandle(addon)
            end
            return selfHandle
        end
    end

    function Window:_widgetHandle(widget, getters)
        local handle = makeHandle(widget)
        if getters then
            for k, v in pairs(getters) do
                handle[k] = v
            end
        end
        do
            local TypeMap = {
                toggle = "Toggle",
                checkbox = "Toggle",
                slider = "Slider",
                dropdown = "Dropdown",
                multidropdown = "Dropdown",
                colorpicker = "ColorPicker",
                keybind = "KeyPicker",
                keybox = "Input",
                textbox = "Input",
            }
            handle.Type = TypeMap[widget.type] or widget.type:sub(1, 1):upper() .. widget.type:sub(2)
        end
        handle.AddColorPicker = makeAddColorPickerClosure(widget, false)
        handle.AddKeyPicker = makeAddKeyPickerClosure(widget, false)
        if widget.id then
            if _isToggle(widget) then
                self.Toggles[widget.id] = handle
            elseif widget.type == "label" then
                Onyx.Labels[widget.id] = handle
            elseif widget.type == "button" then
                Onyx.Buttons[widget.id] = handle
            elseif widget.type ~= "divider" and widget.type ~= "image" then
                self.Options[widget.id] = handle
            end
        end
        return handle
    end

    local function isPairChildActive(child)
        return child ~= nil and child.destroyed ~= true and child.visible ~= false and dependencyVisible(child)
    end

    local function isWidgetActive(widget)
        if not widget or widget.destroyed == true or widget.visible == false or not dependencyVisible(widget) then
            return false
        end
        if widget.type == "colorpair" or widget.type == "buttonpair" then
            return isPairChildActive(widget.left) or isPairChildActive(widget.right)
        end
        return true
    end

    local function lowerSearchText(value)
        if value == nil then value = "" end
        local text = string.lower(tostring(value))
        return (text:gsub("[\195\206\208][\128-\191]", function(character)
            local first, second = string.byte(character, 1, 2)
            local offset = 0
            if first == 195 and second >= 128 and second <= 158 and second ~= 151 then offset = 32 end
            if first == 206 and second >= 145 and second <= 171 then offset = 32 end
            if first == 208 and second >= 144 and second <= 175 then offset = 32 end
            if first == 208 and second >= 128 and second <= 143 then offset = 80 end
            if offset == 0 then return character end
            second = second + offset
            if second > 191 then first = first + 1; second = second - 64 end
            return string.char(first, second)
        end))
    end

    local function normalizeSearch(value)
        return (lowerSearchText(value):gsub("%s+", ""))
    end

    local function effectiveSearch(window)
        if window._searchBypass then return "" end
        return normalizeSearch(window.SearchText)
    end

    local function nextSearchCharacter(text, pos)
        local nextPos = pos + 1
        while nextPos <= #text do
            local byte = string.byte(text, nextPos)
            if byte < 128 or byte > 191 then break end
            nextPos = nextPos + 1
        end
        return text:sub(pos, nextPos - 1), nextPos
    end

    local function searchTextScore(value, search)
        if value == nil then return nil end
        local text = normalizeSearch(value)
        if text == "" then return nil end
        local exact = string.find(text, search, 1, true)
        if exact then
            local previous = exact > 1 and text:sub(exact - 1, exact - 1) or ""
            local boundary = exact == 1 or previous:match("[%s%p_]") ~= nil
            return 100000 - exact + (boundary and 500 or 0) + #search * 5 + (text == search and 1000 or 0)
        end
        local queryPos, textPos, index, lastMatch, run, count, score = 1, 1, 0, 0, 0, 0, 0
        local wanted, nextQuery = nextSearchCharacter(search, queryPos)
        local previous = ""
        while textPos <= #text do
            local character, nextText = nextSearchCharacter(text, textPos)
            index = index + 1
            if character == wanted then
                local boundary = index == 1 or previous:match("[%s%p_]") ~= nil
                run = lastMatch == index - 1 and run + 1 or 1
                score = score + 1 + (boundary and 6 or 0) + math.min(run - 1, 5) * 3
                lastMatch, count, queryPos = index, count + 1, nextQuery
                if queryPos > #search then return score - (lastMatch - count) * 0.05 end
                wanted, nextQuery = nextSearchCharacter(search, queryPos)
            end
            previous, textPos = character, nextText
        end
        return nil
    end

    local function bestSearchScore(left, right)
        if left == nil then return right end
        if right == nil then return left end
        return math.max(left, right)
    end

    local function widgetSearchScore(window, widget, search)
        if not isWidgetActive(widget) then
            return nil
        end
        local cache = window._searchCache
        if not cache then cache = setmetatable({}, { __mode = "k" }); window._searchCache = cache end
        local revision = window._searchRevision or 0
        local previous = cache[widget]
        if previous and previous.search == search and previous.revision == revision then return previous.score end
        local score
        if widget.type == "colorpair" or widget.type == "buttonpair" then
            if widget.left then score = widgetSearchScore(window, widget.left, search) end
            if widget.right then score = bestSearchScore(score, widgetSearchScore(window, widget.right, search)) end
        elseif widget.type == "sectiontabs" then
            for _, tab in ipairs(widget.tabs) do
                local hasActive = false
                for _, child in ipairs(tab.widgets) do
                    if isWidgetActive(child) then
                        hasActive = true
                        score = bestSearchScore(score, widgetSearchScore(window, child, search))
                    end
                end
                if hasActive then score = bestSearchScore(score, searchTextScore(tab.name, search)) end
            end
        else
            score = searchTextScore(widget.label or widget.text, search)
            if score == nil and (searchTextScore(widget.tooltip, search) ~= nil or searchTextScore(widget.disabledTooltip, search) ~= nil) then
                score = 0
            end
            if score == nil and (widget.type == "dropdown" or widget.type == "multidropdown") then
                for i, value in ipairs(widget.options) do
                    if i > 200 then break end
                    if not isDropdownDivider(value) and (searchTextScore(value, search) ~= nil or searchTextScore(dropdownLabel(widget, value), search) ~= nil) then score = 0; break end
                end
            end
        end
        cache[widget] = { search = search, revision = revision, score = score }
        return score
    end

    local function searchContainerScore(section, search)
        if not section then return nil end
        local score
        local sectionName = section.Name or ""
        if sectionName:sub(1, 2) ~= "__" then score = searchTextScore(sectionName, search) end
        score = bestSearchScore(score, searchTextScore(section.description, search))
        local tab = section._tab
        if tab then
            score = bestSearchScore(score, searchTextScore(tab.Name, search))
            score = bestSearchScore(score, searchTextScore(tab.Description, search))
        end
        return score
    end

    function Window:_matchesSearch(widget, section)
        if not isWidgetActive(widget) then
            return false
        end
        local search = effectiveSearch(self)
        if search == "" then
            return true
        end
        if widget.type == "sectiontabs" then
            local hasActive = false
            for _, tab in ipairs(widget.tabs) do
                for _, child in ipairs(tab.widgets) do
                    if isWidgetActive(child) then hasActive = true; break end
                end
                if hasActive then break end
            end
            if not hasActive then return false end
        end
        if searchContainerScore(section, search) ~= nil then return true end
        return widgetSearchScore(self, widget, search) ~= nil
    end

    function Window:_selectSearchTab()
        local search = normalizeSearch(self.SearchText)
        self._searchBestTab = nil
        if search == "" or (not Onyx.GlobalSearch and self.ActiveTab and self.ActiveTab.IsKeyTab) then return end
        local function scoreTab(tab)
            if tab.IsKeyTab then return nil end
            local score
            for _, section in ipairs(tab.Sections) do
                if section.visible ~= false and not section.destroyed then
                    local containerScore = searchContainerScore(section, search)
                    for _, widget in ipairs(section.widgets) do
                        if isWidgetActive(widget) then
                            score = bestSearchScore(score, bestSearchScore(containerScore, widgetSearchScore(self, widget, search)))
                        end
                    end
                end
            end
            return score
        end
        local best, bestScore, activeScore
        local function consider(tab)
            local score = scoreTab(tab)
            if tab == self.ActiveTab then activeScore = score end
            if score ~= nil and (bestScore == nil or score > bestScore) then best, bestScore = tab, score end
        end
        for _, tab in ipairs(self.Tabs) do
            if tab.HasSubTabs then
                for _, subtab in ipairs(tab.SubTabs) do
                    consider(subtab)
                end
            else
                consider(tab)
            end
        end
        self._searchBestTab = best
        if activeScore ~= nil and (bestScore == nil or activeScore >= bestScore) then return end
        if best then best:Select(true) end
    end

    function Window:_selectTabbox(widget, index)
        if widget.active == index then return end
        local previous = widget.tabs[widget.active]
        if previous then
            if self.ScrollTarget == previous then self.ScrollTarget = nil; self:_releaseInteraction(previous) end
            for _, child in ipairs(previous.widgets) do self:_closeClippedWidget(child) end
        end
        widget.active = index
    end

    local function tabboxShowsAll(window, widget, tab)
        local search = effectiveSearch(window)
        if search == "" then return true end
        if searchContainerScore(widget._section, search) ~= nil then return true end
        return searchTextScore(tab.name, search) ~= nil
    end

    local function tabboxChildVisible(window, widget, tab, child)
        return isWidgetActive(child) and (tabboxShowsAll(window, widget, tab) or window:_matchesSearch(child))
    end

    local function tabboxActiveForSearch(window, widget)
        local active = widget.tabs[widget.active or 1]
        local search = effectiveSearch(window)
        if search == "" then return active end
        local containerScore = searchContainerScore(widget._section, search)
        local function scoreTab(tab)
            local score, hasActive
            for _, child in ipairs(tab.widgets) do
                if isWidgetActive(child) then
                    hasActive = true
                    score = bestSearchScore(score, widgetSearchScore(window, child, search))
                end
            end
            if hasActive then score = bestSearchScore(score, bestSearchScore(containerScore, searchTextScore(tab.name, search))) end
            return score
        end
        local best, bestScore, activeScore
        for i, tab in ipairs(widget.tabs) do
            local score = scoreTab(tab)
            if tab == active then activeScore = score end
            if score ~= nil and (bestScore == nil or score > bestScore) then best, bestScore = i, score end
        end
        if activeScore ~= nil and (bestScore == nil or activeScore >= bestScore) then return active end
        if best then window:_selectTabbox(widget, best); return widget.tabs[best] end
        return active
    end

    function Window:_labelAddonMetrics(widget, scale)
        local addons = widget.addons
        if not addons or #addons == 0 then
            return 0, 0, nil
        end
        local addonSize = math.floor(18 * scale)
        local addonGap = math.floor(6 * scale)
        local addonTextSize = 14
        local addonCount = 0
        local addonTotalW = 0
        local addonWidths = {}
        for i, a in ipairs(addons) do
            if a.visible ~= false then
                local aw = addonSize
                if a.type == "keybind" then
                    local keyLabel = a.listening and "..." or (a.value and keyName(a.value) or "?")
                    local textW = estimateTextWidth(keyLabel, addonTextSize, Theme.Font)
                    aw = math.max(addonSize, textW + math.floor(12 * scale))
                end
                addonWidths[i] = aw
                addonTotalW = addonTotalW + aw
                addonCount = addonCount + 1
            end
        end
        local addonAreaW = addonCount > 0 and (addonTotalW + (addonCount - 1) * addonGap) or 0
        return addonCount, addonAreaW, addonWidths
    end

    function Window:_tabboxContentHeight(widget, active, width, scale)
        local height, count = math.floor(49 * scale) - math.floor(34 * scale), 0
        local innerW = math.max(1, width - math.floor(7 * scale) * 2)
        for _, child in ipairs(active.widgets) do
            if tabboxChildVisible(self, widget, active, child) then
                child._calcWidth = innerW
                height = height + self:_widgetHeight(child)
                count = count + 1
            end
        end
        return height + math.max(0, count - 1) * math.floor(8 * scale)
    end
    function Window:_widgetHeight(widget)
        if widget.visible == false or not dependencyVisible(widget) then
            return 0
        end
        local scale = self:GetScale()
        local base = 30
        if widget.type == "divider" then
            base = 6 + (widget.marginTop or 0) + (widget.marginBottom or 0)
        elseif widget.type == "colorpicker" then
            base = 18
        elseif widget.type == "colorpair" then
            if not isPairChildActive(widget.left) and not isPairChildActive(widget.right) then
                return 0
            end
            base = 18
        elseif widget.type == "buttonpair" then
            if not isPairChildActive(widget.left) and not isPairChildActive(widget.right) then
                return 0
            end
            base = 21
        elseif widget.type == "sectiontabs" then
            local active = tabboxActiveForSearch(self, widget)
            local barH = math.floor(34 * scale)
            local height = active and (barH + self:_tabboxContentHeight(widget, active, widget._calcWidth or math.floor(200 * scale), scale)) or math.floor(49 * scale)
            local maxHeight = active and (active.MaxHeight or widget.maxHeight) or widget.maxHeight
            if maxHeight then height = math.min(height, math.max(barH, math.floor(maxHeight * scale))) end
            return height
        elseif widget.type == "label" then
            local textSize = widget.size or 14
            if widget.doesWrap ~= false then
                local labelWidth = widget._calcWidth or math.floor(200 * scale)
                local addonCount, addonAreaW = self:_labelAddonMetrics(widget, scale)
                local availWidth = addonCount > 0 and math.max(1, labelWidth - addonAreaW - math.floor(6 * scale)) or math.max(1, labelWidth)
                local lines = wrapTextLines(widget.text or "", availWidth, textSize, math.huge, Theme.Font)
                base = math.max(18, #lines * textSize + 4)
            else
                base = math.max(18, textSize + 4)
            end
        elseif widget.type == "slider" then
            base = widget.compact and 15 or 33
        elseif widget.type == "image" then
            base = widget.height or 120
        elseif _isToggle(widget) then
            base = 18
        elseif widget.type == "dropdown" or widget.type == "multidropdown" then
            base = 39
        elseif widget.type == "textbox" then
            base = 39
        elseif widget.type == "keybox" or widget.type == "keybind" then
            base = 24
        elseif widget.type == "button" then
            base = 21
        end
        return math.floor(base * scale + 0.5)
    end
    function Window:_sectionHeight(section)
        local scale = self:GetScale()
        local isHiddenHeader = section.Name and section.Name:sub(1, 2) == "__"
        if section.collapsed and not isHiddenHeader then
            return math.floor(35 * scale)
        end
        local isTabboxOnly = isHiddenHeader and #section.widgets == 1 and section.widgets[1].type == "sectiontabs"
        local function measure()
            local height = isTabboxOnly and 0 or (isHiddenHeader and math.floor(14 * scale) or math.floor(49 * scale))
            local count = 0
            for _, widget in ipairs(section.widgets) do
                if self:_matchesSearch(widget, section) then
                    height = height + self:_widgetHeight(widget)
                    count = count + 1
                end
            end
            return height + math.max(0, count - 1) * math.floor(8 * scale)
        end
        local height = measure()
        local limit = not isHiddenHeader and section.maxHeight and math.max(math.floor(42 * scale), math.floor(section.maxHeight * scale)) or nil
        section._boundedOverflow = limit ~= nil and height > limit
        if section._boundedOverflow and section._fullWidgetWidth then
            local width = math.max(1, section._fullWidgetWidth - math.max(2, math.floor(8 * scale)) - math.floor(6 * scale))
            for _, widget in ipairs(section.widgets) do widget._calcWidth = width end
            height = measure()
        end
        section._fullHeight = height
        return limit and math.min(height, limit) or height
    end

    function Window:_sectionVisible(section)
        if section.destroyed or section.visible == false then
            return false
        end
        for _, widget in ipairs(section.widgets) do
            if self:_matchesSearch(widget, section) then
                return true
            end
        end
        return effectiveSearch(self) == ""
    end

    function Window:_renderKeybindButton(widget, x, y, w, h, label, ts, z, pfx, bg, ol)
        self:_handleKeybindHoldClear(widget)
        local sc = self:GetScale()
        self:_square(x, y, w, h, bg, true, 1, 2, z + 1)
        self:_square(x, y, w, h, widget.listening and self.Accent or ol, false, 1, 2, z + 2)
        self:_textCenter(fitTextToWidth(label, w - math.floor(10 * sc), ts, Theme.Font), x, y, w, h, Theme.Text, ts, z + 3)
        if widget.disabled ~= true and self:_click(x, y, w, h) then self:_startListening(widget) end
    end

    function Window:_renderAddonKeybind(addon, ax, y, aw, asz, ts, z, fc)
        local l = addon.listening and "..." or ((addon.value and addon.value ~= 0 and addon.value ~= "None") and keyName(addon.value) or "?")
        self:_handleKeybindHoldClear(addon)
        local sc = self:GetScale()
        self:_square(ax, y, aw, asz, Theme.Surface, true, 1, 2, z + 1)
        self:_square(ax, y, aw, asz, addon.listening and self.Accent or Theme.Outline, false, 1, 2, z + 2)
        self:_textCenter(fitTextToWidth(l, aw - math.floor(10 * sc), ts, Theme.Font), ax, y, aw, asz, Theme.Text, ts, z + 3)
        if addon.disabled ~= true and self.Mouse2Clicked and (not fc or self:_canInteract(addon)) and self:_over(ax, y, aw, asz) then
            self:_openKeybindModePopup(addon, ax, y, aw)
        end
        if addon.disabled ~= true and self:_click(ax, y, aw, asz) then
            self:_startListening(addon)
        end
    end

    function Window:_renderCheckbox(widget, x, y, w, z)
        local scale = self:GetScale()
        local boxX = x
        local disabled = widget.disabled == true
        local keyLabel = (widget._hasKeyPicker or widget.listening or widget._keybindCleared)
            and (widget.listening and "..." or ((widget.keybind and widget.keybind ~= 0 and widget.keybind ~= "None") and keyName(widget.keybind) or "?"))
            or nil
        local keyTextSize = 14
        local keyH = math.floor(18 * scale)
        local keyW = keyLabel and math.max(math.floor(40 * scale), math.floor(estimateTextWidth(keyLabel, keyTextSize, Theme.Font) + math.floor(26 * scale))) or 0
        local addons = widget.addons or {}
        local addonSize = math.floor(18 * scale)
        local addonGap = math.floor(6 * scale)
        local addonCount, addonTotalW, addonWidths = 0, 0, {}
        for i, a in ipairs(addons) do
            if a.visible ~= false then
                local aw = addonSize
                if a.type == "keybind" then
                    local kLabel = a.listening and "..." or ((a.value and a.value ~= 0 and a.value ~= "None") and keyName(a.value) or "?")
                    aw = math.max(addonSize, estimateTextWidth(kLabel, keyTextSize, Theme.Font) + math.floor(12 * scale))
                end
                addonWidths[i] = aw
                addonTotalW = addonTotalW + aw
                addonCount = addonCount + 1
            end
        end
        local addonAreaW = addonCount > 0 and (addonTotalW + (addonCount - 1) * addonGap) or 0
        local rightUsed = addonAreaW + (keyLabel and (keyW + addonGap) or 0)
        local keyX = keyLabel and (x + w - addonAreaW - (addonCount > 0 and addonGap or 0) - keyW) or nil
        local labelMaxW = math.max(20, w - rightUsed - math.floor(28 * scale))
        local boxSize = math.floor(18 * scale)
        local overBox = not disabled and self:_hover(x, y, w - rightUsed, boxSize, widget)
        local checkBoxBg = overBox and Theme.Surface2 or Theme.Main
        local checkBoxOutline = (widget.value or overBox) and Theme.Outline2 or Theme.Outline
        local checkText = widget.risky and Color3.fromRGB(220, 60, 60) or (widget.value and Theme.Text or Theme.Muted or Theme.DimText)
        self:_tooltip(widget, x, y, w, math.floor(21 * scale), widget)
        self:_square(boxX, y, boxSize, boxSize, checkBoxBg, true, disabled and 0.55 or 1, 3, z + 1)
        self:_square(boxX, y, boxSize, boxSize, checkBoxOutline, false, disabled and 0.55 or 1, 3, z + 2)
        if widget.value then
            self:_drawIcon("check", boxX + math.floor(boxSize * 0.5), y + math.floor(boxSize * 0.5), math.floor(12 * scale), true, z + 4)
        end
        local _, th = TextManager:MeasureBounds(widget.label or "", 14, nil, scale)
        self:_text(
            fitTextToWidth(widget.label, labelMaxW, 14, Theme.Font),
            x + boxSize + math.floor(7 * scale),
            y + math.floor((boxSize - th) * 0.5),
            checkText,
            14,
            Drawing.Fonts.SystemBold,
            false,
            false,
            z + 2
        )
        if keyLabel then
            local ok = self:_hover(keyX, y, keyW, keyH, widget)
            self:_renderKeybindButton(widget, keyX, y, keyW, keyH, keyLabel, keyTextSize, z, "checkbox.",
                ok and Theme.Surface2 or Theme.Surface,
                ok and Theme.Outline2 or Theme.Outline)
        end
        if addonCount > 0 then
            local ax = x + w - addonAreaW
            for i, addon in ipairs(addons) do
                if addon.visible ~= false then
                    local aw = addonWidths[i]
                    if addon.type == "colorpicker" then
                        self:_renderColorSwatch(addon, ax, y, addonSize, z)
                    elseif addon.type == "keybind" then
                        self:_renderAddonKeybind(addon, ax, y, aw, addonSize, keyTextSize, z, true)
                    end
                    ax = ax + aw + addonGap
                end
            end
        end
        if not disabled and self:_click(x, y, w - rightUsed, boxSize) then
            self:_flipWidget(widget)
        end
    end

    function Window:_renderToggle(widget, x, y, w, z)
        local disabled = widget.disabled == true
        local scale = self:GetScale()
        local switchW = math.floor(32 * scale)
        local switchH = math.floor(18 * scale)
        local switchX = x + w - switchW
        local switchY = y + math.floor(0 * scale)
        local keyLabel = (widget._hasKeyPicker or widget.listening or widget._keybindCleared)
            and (widget.listening and "..." or ((widget.keybind and widget.keybind ~= 0 and widget.keybind ~= "None") and keyName(widget.keybind) or "?"))
            or nil
        local keyTextSize = 14
        local keyH = math.floor(18 * scale)
        local keyW = keyLabel and math.max(math.floor(40 * scale), math.floor(estimateTextWidth(keyLabel, keyTextSize, Theme.Font) + math.floor(26 * scale))) or 0
        local addons = widget.addons or {}
        local addonSize = math.floor(18 * scale)
        local addonGap = math.floor(6 * scale)
        local addonCount = 0
        local addonTotalW = 0
        local addonWidths = {}
        for i, a in ipairs(addons) do
            if a.visible ~= false then
                local aw = addonSize
                if a.type == "keybind" then
                    local kLabel = a.listening and "..." or ((a.value and a.value ~= 0 and a.value ~= "None") and keyName(a.value) or "?")
                    local textW = estimateTextWidth(kLabel, keyTextSize, Theme.Font)
                    aw = math.max(addonSize, textW + math.floor(12 * scale))
                end
                addonWidths[i] = aw
                addonTotalW = addonTotalW + aw
                addonCount = addonCount + 1
            end
        end
        local addonAreaW = addonCount > 0 and (addonTotalW + (addonCount - 1) * addonGap) or 0
        local addonStartX = switchX - addonAreaW - math.floor(6 * scale)
        local keyX = addonStartX - keyW - math.floor(6 * scale)
        local toggleText = (widget.value and Theme.Text or Theme.Muted or Theme.DimText)
        self:_tooltip(widget, x, y, w, math.floor(21 * scale), widget)
        self:_text(
            fitTextToWidth(widget.label, w - switchW - keyW - addonAreaW - math.floor(18 * scale), 14, Theme.Font),
            x,
            y + math.floor(2 * scale),
            toggleText,
            14,
            Drawing.Fonts.SystemBold,
            false,
            true,
            z + 2
        )
        if keyLabel then
            self:_renderKeybindButton(widget, keyX, y, keyW, keyH, keyLabel, keyTextSize, z, "toggle.",
                Theme.Surface, Theme.Outline)
        end
        if addonCount > 0 and addonStartX then
            local ax = addonStartX
            for i, addon in ipairs(addons) do
                if addon.visible ~= false then
                    local aw = addonWidths[i] or addonSize
                    if addon.type == "keybind" then
                        self:_renderAddonKeybind(addon, ax, y, aw, addonSize, keyTextSize, z, false)
                    else
                        self:_renderColorSwatch(addon, ax, y + math.floor(0 * scale), addonSize, z + 1)
                    end
                    ax = ax + aw + addonGap
                end
            end
        end
        local thumbR = math.floor(switchH / 2) - math.floor(2 * scale)
        local targetTrack = widget.value and self.Accent or Theme.Surface
        local targetBorder = widget.value and self.Accent or Theme.Outline
        local targetThumb = whiteColor
        local thumbMinX = switchX + thumbR + math.floor(3 * scale)
        local thumbMaxX = switchX + switchW - thumbR - math.floor(3 * scale)
        local thumbProgress =
            (widget.value and 1 or 0)
        local thumbX = thumbMinX + (thumbMaxX - thumbMinX) * thumbProgress
        local trackColor = targetTrack
        local borderColor = targetBorder
        local thumbColor = targetThumb
        self:_square(switchX, switchY, switchW, switchH, trackColor, true, disabled and 0.55 or 1, switchH, z + 1)
        self:_square(switchX, switchY, switchW, switchH, borderColor, false, disabled and 0.55 or 1, switchH, z + 2)
        self:_circle(thumbX, switchY + switchH / 2, thumbR, thumbColor, true, 1, z + 3)
        local clickInAddon = (addonCount > 0 and self:_over(addonStartX, y, addonAreaW, addonSize))
            or (keyLabel ~= nil and self:_over(keyX, y, keyW, keyH))
        if not disabled and not clickInAddon and self:_focusClick(x, y, w, math.floor(21 * scale), widget) then
            self:_flipWidget(widget)
            self:_releaseInteraction(widget)
        end
    end

    function Window:_renderSlider(widget, x, y, w, z)
        local disabled = widget.disabled == true
        local compact = widget.compact == true
        local currentText = formatNumber(widget.value, widget.rounding)
        local maxText = formatNumber(widget.max or 0, widget.rounding)
        if widget.formatDisplayValue then
            local custom = widget.formatDisplayValue(widget, widget.value)
            if custom ~= nil then
                currentText = tostring(custom)
                maxText = ""
            end
        end
        local prefix = tostring(widget.prefix or "")
        local suffix = tostring(widget.suffix or "")
        local currentDisplay = prefix .. currentText .. suffix
        local maxDisplay = prefix .. maxText .. suffix
        local valueText
        if widget.formatDisplayValue and maxText == "" then
            valueText = currentText
        elseif compact then
            valueText = tostring(widget.label or "Slider") .. ": " .. currentDisplay
        elseif widget.hideMax then
            valueText = currentDisplay
        else
            valueText = currentDisplay .. "/" .. maxDisplay
        end
        local scale = self:GetScale()
                local valueW = estimateTextWidth(valueText, 14)
        local scaledValTextSize = math.floor(14 * scale + 0.5)
        local sliderValueText = (disabled and Theme.DimText or Theme.Text)
        if not compact then
            self:_tooltip(widget, x, y, w, math.floor(33 * scale), widget)
            local sliderLabelText =
                (disabled and Theme.DimText or Theme.Text)
            local maxValW = math.max(0, w - math.floor(10 * scale))
            if valueW > maxValW then
                valueText = fitTextToWidth(valueText, maxValW, 14)
                valueW = estimateTextWidth(valueText, 14)
            end
            local valX = math.max(x, x + w - valueW - math.floor(2 * scale))
            local labelMaxW = math.max(0, valX - x - math.floor(8 * scale))
            local fittedLabel = fitTextToWidth(widget.label, labelMaxW, 14)
            self:_text(
                fittedLabel,
                x,
                y + math.floor(2 * scale),
                sliderLabelText,
                14,
                Drawing.Fonts.SystemBold,
                false,
                true,
                z + 2
            )
            self:_text(
                valueText,
                valX,
                y + math.floor(2 * scale),
                sliderValueText,
                14,
                Drawing.Fonts.SystemBold,
                false,
                true,
                z + 2
            )
        end
        local labelH = compact and 0 or math.floor(18 * scale)
        local barH = math.floor(15 * scale)
        local barX, barY, barW = x, y + labelH, w
        if compact then
            barY = y
            self:_tooltip(widget, x, y, w, barH, widget)
        end
        local percent = 0
        if widget.max ~= widget.min then
            percent = clamp((widget.value - widget.min) / (widget.max - widget.min), 0, 1)
        end
        local fillW = math.floor(barW * percent + 0.5)
        local sliderFillColor = (disabled and Theme.Outline2 or self.Accent)
        self:_square(barX, barY, barW, barH, Theme.Main, true, disabled and 0.45 or 1, 3, z + 1)
        self:_square(barX, barY, barW, barH, Theme.Outline, false, disabled and 0.45 or 1, 3, z + 2)
        if fillW > 0 then
            self:_square(barX, barY, fillW, barH, sliderFillColor, true, 1, 3, z + 3)
        end
        local sliderInput = widget._input
        local inputFocused = sliderInput and self.TextTarget == sliderInput
        if inputFocused then
            local hb = sliderInput.hitbox
            if not hb then hb = {}; sliderInput.hitbox = hb end
            hb.x, hb.y, hb.w, hb.h = barX, barY, barW, barH
            self:_renderTextInputValue(sliderInput.value, "", barX + math.floor(6 * scale), barY + math.floor((barH - scaledValTextSize) / 2), barW - math.floor(12 * scale), 14, true, false, z + 4, true, "center")
        elseif compact then
            local displayCompact = fitTextToWidth(valueText, barW - math.floor(10 * scale), 14, Drawing.Fonts.SystemBold)
            local compW = estimateTextWidth(displayCompact, 14, Drawing.Fonts.SystemBold)
            local compX = math.max(barX + math.floor(4 * scale), barX + math.floor((barW - compW) / 2))
            self:_text(displayCompact, compX, barY + math.floor((barH - scaledValTextSize) / 2), sliderValueText, 14, Drawing.Fonts.SystemBold, false, true, z + 4)
        end
        if not disabled and widget.allowRightClickInput and self.Mouse2Clicked and self:_canInteract(widget) and self:_over(barX, barY, barW, barH) then
            local input = widget._input or { type = "sliderinput", numeric = true, finished = true }
            input.value = formatNumber(widget.value, widget.rounding)
            input.callback = function(value)
                local numeric = tonumber(value)
                if numeric then
                    numeric = clamp(numeric, widget.min, widget.max)
                    if widget.rounding ~= false then numeric = roundNumber(numeric, widget.rounding) end
                    numeric = clamp(numeric, widget.min, widget.max)
                    if widget.value ~= numeric then widget.value = numeric; _fire(widget, widget.value) end
                end
            end
            widget._input = input
            self.TextTarget = input
            self:_closeFloating("textbox")
            self:_claimInteraction(input)
            self.Mouse2Clicked = false
        end
        if not disabled and self:_click(barX, barY - math.floor(4 * scale), barW, barH + math.floor(8 * scale)) then
            self.SliderTarget = widget
            self:_claimInteraction(widget)
        end
        if self.SliderTarget == widget and self.Mouse1Held then
            local nextPercent = clamp((mouse.X - barX) / barW, 0, 1)
            local nextValue = widget.min + (widget.max - widget.min) * nextPercent
            if widget.rounding ~= false then
                nextValue = roundNumber(nextValue, widget.rounding)
            end
            if widget.integer then
                nextValue = math.floor(nextValue)
            end
            nextValue = clamp(nextValue, widget.min, widget.max)
            if widget.value ~= nextValue then
                widget.value = nextValue
                widget.Value = nextValue
                _fire(widget, widget.value)
            end
        elseif self.SliderTarget == widget then
            self.SliderTarget = nil
            self:_releaseInteraction(widget)
        end
    end

    function Window:_renderDropdown(widget, x, y, w, z, multi)
        local disabled = widget.disabled == true
        local searchable = widget.searchable == true
        local isOpen = self.DropdownTarget == widget
        local searchActive = isOpen and searchable and self.DropdownSearch == widget
        local display = widget.value
        if multi then
            local list = {}

            for _, option in ipairs(widget.options) do
                if widget.selected[dropdownOptionKey(option)] then
                    local label = dropdownLabel(widget, option)
                    if widget.formatDisplayValue then
                        local formatted = widget.formatDisplayValue(label)
                        if formatted ~= nil then label = formatted end
                    end
                    list[#list + 1] = tostring(label)
                end
            end
            display = #list > 0 and table.concat(list, ", ") or "---"
        elseif display == nil or display == "" then
            display = widget.placeholder or "---"
        else
            display = dropdownLabel(widget, display)
        end
        if widget.formatDisplayValue and not multi then
            local formatted = widget.formatDisplayValue(display)
            if formatted ~= nil then
                display = formatted
            end
        end
        local searchText = widget._searchText or ""
        local showSearchText = searchable and isOpen
        local buttonDisplay = showSearchText and searchText or display
        local buttonPlaceholder = showSearchText and "Search..." or ""
        local dropdownBg = Theme.Surface
        local dropdownOutline =
            Theme.Outline
        local dropdownLabel = (disabled and Theme.Muted or Theme.Text)
        local scale = self:GetScale()
        local boxY = y + math.floor(18 * scale)
        local boxH = math.floor(21 * scale)
        local textY = y + math.floor(22 * scale)
        local iconY = y + math.floor(29 * scale)
        local popupY = y + math.floor(39 * scale)
        self:_tooltip(widget, x, y, w, math.floor(39 * scale), widget)
        self:_text(
            fitTextToWidth(widget.label, w, 14, Theme.Font),
            x,
            y + math.floor(2 * scale),
            dropdownLabel,
            14,
            Drawing.Fonts.SystemBold,
            false,
            true,
            z + 2
        )
        self:_square(x, boxY, w, boxH, dropdownBg, true, 1, 3, z + 1)
        self:_square(x, boxY, w, boxH, dropdownOutline, false, disabled and 0.45 or 1, 3, z + 2)
        self:_renderTextInputValue(
            buttonDisplay,
            buttonPlaceholder,
            x + math.floor(7 * scale),
            textY,
            w - math.floor(42 * scale),
            14,
            searchActive,
            disabled,
            z + 3,
            true
        )
        self:_drawIcon(isOpen and "chevron-up" or "chevron-down", x + w - math.floor(14 * scale), iconY, math.floor(14 * scale), isOpen, z + 3)
        widget.popup = { x = x, y = popupY, w = w, z = Layers.Popup, multi = multi, boxX = x, boxY = boxY, boxW = w, boxH = boxH }

        if not disabled and self:_focusClick(x, boxY, w, boxH, widget) then
            if self.DropdownTarget == widget then
                local overChevron = mouse.X >= x + w - math.floor(24 * scale)
                if searchable and not overChevron then
                    self.DropdownSearch = widget
                    self:_claimInteraction(widget)
                else
                    widget._searchText = ""
                    finishDropdownDrag(widget, true)
                    self.DropdownTarget = nil
                    self.DropdownSearch = nil
                    self:_releaseInteraction(widget)
                end
            else
                self:_closeFloating("dropdown")
                self.DropdownTarget = widget
                widget._dropdownScroll = 0
                widget._searchText = ""
                self.DropdownSearch = nil
                self:_claimInteraction(widget)
            end
        end
    end

    function Window:_renderKeybind(widget, x, y, w, z)
        local disabled = widget.disabled == true
        local label = widget.listening and "..." or (widget.value and keyName(widget.value) or "?")
        local scale = self:GetScale()
        local keyTextSize = 14
        local scaledKeyTextSize = math.floor(keyTextSize * scale + 0.5)
        local keyH = math.floor(18 * scale)
        local keyBtnY = y + math.floor(3 * scale)
        local keyW = math.max(math.floor(40 * scale), math.floor(estimateTextWidth(label, keyTextSize, Theme.Font) + math.floor(26 * scale)))
        local keyX = x + w - keyW
        local overKey = not disabled and self:_hover(keyX, keyBtnY, keyW, keyH, widget)
        local keyBg = (overKey and Theme.Surface2 or Theme.Surface)
        local keyOutline = (widget.listening and self.Accent or (overKey and Theme.Outline2 or Theme.Outline))
        self:_tooltip(widget, x, y, w, math.floor(24 * scale), widget)
        local labelTextSize = 14
        local scaledLabelTextSize = math.floor(labelTextSize * scale + 0.5)
        local widgetH = math.floor(24 * scale)
        self:_text(
            fitTextToWidth(widget.label, w - keyW - math.floor(10 * scale), labelTextSize, Theme.Font),
            x,
            y + math.floor(widgetH / 2) - math.floor(scaledLabelTextSize / 2),
            Theme.Text,
            labelTextSize,
            Drawing.Fonts.SystemBold, false, true,
            z + 2
        )
        self:_square(keyX, keyBtnY, keyW, keyH, keyBg, true, 1, 2, z + 1)
        self:_square(keyX, keyBtnY, keyW, keyH, keyOutline, false, 1, 2, z + 2)
        self:_textCenter(
            fitTextToWidth(label, keyW - math.floor(10 * scale), keyTextSize, Theme.Font),
            keyX,
            keyBtnY,
            keyW,
            keyH,
            Theme.Text,
            keyTextSize,
            z + 3
        )
        self:_handleKeybindHoldClear(widget)
        if not disabled and self.Mouse2Clicked and self:_hover(keyX, keyBtnY, keyW, keyH, widget) then
            self:_openKeybindModePopup(widget, keyX, keyBtnY, keyW)
        end
        if not disabled and self:_click(keyX, keyBtnY, keyW, keyH) then
            self:_startListening(widget)
        end
    end

    function Window:_renderTextbox(widget, x, y, w, z)
        local scale = self:GetScale()
        local boxY = y + math.floor(18 * scale)
        local boxH = math.floor(21 * scale)
        local textSize = 14
        local textY = boxY + math.floor((boxH - math.floor(textSize * scale + 0.5)) / 2)
        local focused = self.TextTarget == widget
        local disabled = widget.disabled == true
        local hb = widget.hitbox
        if not hb then hb = {}; widget.hitbox = hb end
        hb.x, hb.y, hb.w, hb.h = x, boxY, w, boxH
        local overBox = not disabled and self:_hover(x, boxY, w, boxH, widget)
        local boxBg = (overBox and Theme.Surface2 or Theme.Surface)
        local boxOutline = (focused and self.Accent or (overBox and Theme.Outline2 or Theme.Outline))
        self:_tooltip(widget, x, y, w, math.floor(39 * scale), widget)
        self:_text(
            fitTextToWidth(widget.label or widget.text or "", w, 14, Theme.Font),
            x,
            y + math.floor(2 * scale),
            Theme.Text,
            textSize,
            Drawing.Fonts.SystemBold,
            false,
            true,
            z + 2
        )
        self:_square(x, boxY, w, boxH, boxBg, true, 1, 3, z + 1)
        self:_square(x, boxY, w, boxH, boxOutline, false, disabled and 0.45 or 1, 3, z + 2)
        self:_renderTextInputValue(
            widget.value,
            widget.placeholder,
            x + math.floor(7 * scale),
            textY,
            w - math.floor(14 * scale),
            14,
            focused,
            disabled,
            z + 3,
            false
        )
        if not disabled and self:_focusClick(x, boxY, w, boxH, widget) then
            if not focused then
                if widget.clearTextOnFocus then
                    widget.value = ""
                end
            end
            self.TextTarget = widget
            self:_closeFloating("textbox")
            self:_claimInteraction(widget)
            if widget.finished then
                self.Mouse1Clicked = false
            end
        elseif self.Mouse1Clicked and not self.BlockClicks and not self:_over(x, boxY, w, boxH) and focused then
            self.TextTarget = nil
            self:_blurTextTarget(widget)
            self:_releaseInteraction(widget, true)
        end
    end

    function Window:_renderKeyBox(widget, x, y, w, z)
        local scale = self:GetScale()
        local buttonW = math.floor(68 * scale)
        local gap = math.floor(8 * scale)
        local boxW = w - buttonW - gap
        local boxH = math.floor(18 * scale)
        local boxY = y + math.floor(3 * scale)
        local keyboxTextSize = 14
        local scaledKeyboxTextSize = math.floor(keyboxTextSize * scale + 0.5)
        local textY = boxY + math.floor((boxH - scaledKeyboxTextSize) / 2)
        local focused = self.TextTarget == widget
        local hb = widget.hitbox
        if not hb then hb = {}; widget.hitbox = hb end
        hb.x, hb.y, hb.w, hb.h = x, boxY, boxW, boxH
        self:_square(x, boxY, boxW, boxH, Theme.Surface, true, 1, 3, z + 1)
        self:_square(x, boxY, boxW, boxH, focused and self.Accent or Theme.Outline, false, 1, 3, z + 2)
        self:_renderTextInputValue(
            widget.value,
            widget.placeholder,
            x + math.floor(7 * scale),
            textY,
            boxW - math.floor(14 * scale),
            keyboxTextSize,
            focused,
            false,
            z + 3,
            true
        )
        local bx = x + boxW + gap
        local over = self:_hover(bx, boxY, buttonW, boxH, widget)
        self:_square(bx, boxY, buttonW, boxH, over and Theme.Surface2 or Theme.Surface, true, 1, 3, z + 1)
        self:_square(bx, boxY, buttonW, boxH, over and Theme.Outline2 or Theme.Outline, false, 1, 3, z + 2)
        self:_text(
            fitTextToWidth("Execute", buttonW - math.floor(10 * scale), keyboxTextSize, Theme.Font),
            bx + buttonW / 2,
            textY,
            Theme.Text,
            keyboxTextSize,
            Drawing.Fonts.SystemBold,
            true,
            true,
            z + 3
        )
        if self:_focusClick(x, boxY, boxW, boxH, widget) then
            self.TextTarget = widget
            self:_closeFloating("textbox")
            self:_claimInteraction(widget)
        elseif self:_click(bx, boxY, buttonW, boxH, widget) then
            safeCall(widget.executeCallback, widget.value)
            self:_releaseInteraction(widget)
        elseif self.Mouse1Clicked and focused and not self:_over(x, boxY, boxW, boxH) then
            self.TextTarget = nil
            self:_blurTextTarget(widget)
            self:_releaseInteraction(widget, true)
        end
    end

    function Window:_renderColorSwatch(widget, swatchX, swatchY, swatchSize, z)
        local disabled = widget.disabled == true
        local scale = self:GetScale()
        if widget.transparencyEnabled and self.TransparencyTextureData then
            self:_image(self.TransparencyTextureData, swatchX, swatchY, swatchSize, swatchSize, 3, z + 1)
        else
            self:_square(
                swatchX,
                swatchY,
                swatchSize,
                swatchSize,
                Theme.Background,
                true,
                disabled and 0.55 or 1,
                3,
                z + 1
            )
        end
        local swatchAlpha = widget.transparencyEnabled and (1 - clamp(widget.transparency or 0, 0, 1)) or 1
        local swatchColor = widget.value
        local swatchOver = not disabled and self:_hover(swatchX, swatchY, swatchSize, swatchSize, widget)
        local swatchOutline = swatchOver and Theme.Text or Theme.Outline
        self:_square(
            swatchX,
            swatchY,
            swatchSize,
            swatchSize,
            swatchColor,
            true,
            disabled and 0.55 or swatchAlpha,
            3,
            z + 2
        )
        self:_square(swatchX, swatchY, swatchSize, swatchSize, swatchOutline, false, disabled and 0.55 or 1, 3, z + 3)
        local popupPad = math.floor(6 * scale)
        local popupTitleH = widget.title and math.floor(16 * scale) or 0
        local popupMapSize = math.floor(200 * scale)
        local popupValueH = math.floor(20 * scale)
        local popupH = popupPad + popupTitleH + popupMapSize + math.floor(8 * scale) + popupValueH + popupPad
        widget.popup = {
            x = swatchX - (widget.transparencyEnabled and math.floor(238 * scale) or math.floor(216 * scale)),
            y = swatchY + swatchSize + math.floor(3 * scale),
            w = widget.transparencyEnabled and math.floor(256 * scale) or math.floor(234 * scale),
            h = popupH,
            z = Layers.Popup + 20,
            swatchX = swatchX,
            swatchY = swatchY,
            swatchSize = swatchSize,
        }

        if not disabled and self:_focusClick(swatchX, swatchY, swatchSize, swatchSize, widget) then
            local close = self.ColorPickerTarget == widget
            widget._colorEdit = nil
            if close then self.ColorPickerTarget = nil; self.ColorPickerDrag = nil else self.ColorPickerTarget = widget end
            self:_closeFloating("colorpicker")
            if close then
                self:_releaseInteraction(widget)
            else
                widget.hue, widget.sat, widget.vib = rgbToHsv(widget.value or Color3.new(1, 1, 1))
                self:_claimInteraction(widget)
            end
        end
	end

    function Window:_rowMetrics(y, scale, textSize)
        local ts = textSize or 14
        local rowH = math.floor(math.max(18, ts + 4) * scale + 0.5)
        local swatchSize = math.floor(18 * scale)
        local swatchY = y + math.floor((rowH - swatchSize) / 2)
        local scaledTextSize = math.floor(ts * scale + 0.5)
        local textY = y + math.floor(rowH / 2) - math.floor(scaledTextSize / 2)
        return rowH, swatchSize, swatchY, scaledTextSize, textY
    end

    function Window:_renderColorPicker(widget, x, y, w, z)
        local disabled = widget.disabled == true
        local scale = self:GetScale()
        local rowH, swatchSize, swatchY, _, textY = self:_rowMetrics(y, scale, 14)
        local swatchX = x + w - swatchSize
        local textMaxW = math.max(0, w - swatchSize - math.floor(6 * scale))
        self:_tooltip(widget, x, y, w, rowH, widget)
        self:_text(
            fitTextToWidth(widget.label or widget.title or "ColorPicker", textMaxW, 14, Theme.Font),
            x,
            textY,
            disabled and Theme.Muted or Theme.Text,
            14,
            Drawing.Fonts.SystemBold,
            false,
            true,
            z + 2
        )
        self:_renderColorSwatch(widget, swatchX, swatchY, swatchSize, z)
    end

    function Window:_renderButtonWidget(widget, x, y, w, z)
        local scale = self:GetScale()
        local disabled = widget.disabled == true
        local btnH = math.floor(21 * scale)
        local btnY = y
        local btnTextSize = 14
        local over = not disabled and self:_hover(x, btnY, w, btnH, widget)
        local buttonBg = disabled and Theme.Background or Theme.Surface
        local buttonOutline = disabled and Theme.SoftOutline or Theme.Outline
        local buttonText = disabled and Theme.DimText or (over and Theme.Text or Theme.Muted)
        self:_tooltip(widget, x, btnY, w, btnH, widget)
        self:_square(x, btnY, w, btnH, buttonBg, true, 1, 3, z + 1)
        self:_square(x, btnY, w, btnH, buttonOutline, false, 1, 3, z + 2)
        if widget._doubleConfirm and widget._confirmPending then
            self:_textCenter(fitTextToWidth("Are you sure?", w - math.floor(12 * scale), btnTextSize, Theme.Font), x, btnY, w, btnH, self.Accent, btnTextSize, z + 3)
            if not disabled and self:_click(x, btnY, w, btnH, widget) then
                widget._confirmPending = false
                self.Mouse1Clicked = false
                safeCall(widget.callback)
            end
        else
            self:_textCenter(fitTextToWidth(widget.label, w - math.floor(12 * scale), btnTextSize, Theme.Font), x, btnY, w, btnH, buttonText, btnTextSize, z + 3)
            if not disabled and self:_click(x, btnY, w, btnH, widget) then
                self.Mouse1Clicked = false
                if widget._doubleConfirm then
                    widget._confirmPending = true
                else
                    safeCall(widget.callback)
                end
            end
        end
        if
            widget._doubleConfirm
            and widget._confirmPending
            and self.Mouse1Clicked
            and not self:_over(x, btnY, w, btnH)
        then
            widget._confirmPending = false
        end
    end

    function Window:_renderBoundedScrollbar(owner, x, y, width, height, contentHeight, scroll, z)
        local maxScroll = math.max(0, contentHeight - height)
        scroll = clamp(scroll or 0, 0, maxScroll)
        if maxScroll > 0 and height > 0 then
            local thumbH = math.min(math.max(1, height - 1), math.max(math.floor(20 * self:GetScale()), math.floor(height * height / contentHeight)))
            local range = height - thumbH
            local thumbY = y + (range > 0 and math.floor(scroll / maxScroll * range + 0.5) or 0)
            local top = math.max(y, self._clipTop or y, self._maskTop or y)
            local bottom = math.min(y + height, self._clipBottom or (y + height), self._maskBottom or (y + height))
            local visibleHeight = math.max(0, bottom - top)
            if visibleHeight > 0 then
                self:_square(x, top, width, visibleHeight, Theme.Background, true, 1, 3, z)
                local thumbTop, thumbBottom = math.max(top, thumbY), math.min(bottom, thumbY + thumbH)
                if thumbBottom > thumbTop then self:_square(x + 1, thumbTop, math.max(1, width - 2), thumbBottom - thumbTop, Theme.Outline, true, 1, 3, z + 1) end
            end
            if range > 0 and visibleHeight > 0 and self:_focusClick(x, top, width, visibleHeight, owner) then
                self.ScrollTarget = owner
                self.ScrollDragOffset = clamp(mouse.Y - thumbY, 0, thumbH)
                self:_claimInteraction(owner)
                self.Mouse1Clicked = false
            end
            if self.ScrollTarget == owner and self.Mouse1Held and range > 0 then
                scroll = clamp((mouse.Y - self.ScrollDragOffset - y) / range, 0, 1) * maxScroll
            elseif self.ScrollTarget == owner then
                self.ScrollTarget = nil
                self:_releaseInteraction(owner)
            end
        elseif self.ScrollTarget == owner then
            self.ScrollTarget = nil
            self:_releaseInteraction(owner)
        end
        return scroll
    end
    function Window:_renderSectionTabs(widget, x, y, w, z)
        tabboxActiveForSearch(self, widget)
        local scale = self:GetScale()
        local tabBarH = math.floor(34 * scale)
        local barY = y
        local count = math.max(1, #widget.tabs)
        local tabW = math.floor(w / count)
        for i, tab in ipairs(widget.tabs) do
            local tx = x + (i - 1) * tabW
            local tw = (i == count) and (w - tabW * (i - 1)) or tabW
            local active = (widget.active or 1) == i
            local tabBg = active and Theme.Sidebar or Theme.Main
            local tabText = active and Theme.Text or Theme.Muted
            self:_square(tx, barY, tw, tabBarH, tabBg, true, 1, 0, z + 1)
            if not active then
                self:_line(tx, barY + tabBarH, tx + tw, barY + tabBarH, Theme.Outline, 1, z + 2)
            end
            if i > 1 then
                self:_line(tx, barY, tx, barY + tabBarH, Theme.Outline, 1, z + 2)
            end
            if tab.Icon ~= nil and self.ImagesEnabled then
                local iconSize = math.min(math.floor(16 * scale), math.max(0, tw - math.floor(8 * scale)))
                local gap = math.floor(5 * scale)
                local label = tab._unnamed and "" or fitTextToWidth(tab.name, math.max(0, tw - iconSize - gap - math.floor(12 * scale)), 14, Theme.Font)
                local textW = label ~= "" and math.min(estimateTextWidth(label, 14, Theme.Font), math.max(0, tw - iconSize - gap)) or 0
                local left = tx + math.floor((tw - iconSize - (textW > 0 and gap + textW or 0)) / 2)
                local iconX, iconY = left + math.floor(iconSize / 2), barY + math.floor(tabBarH / 2)
                if tab._iconName then
                    self:_drawIcon(tab._iconName, iconX, iconY, iconSize, active, z + 3)
                elseif tab._iconData then
                    self:_image(tab._iconData, left, iconY - math.floor(iconSize / 2), iconSize, iconSize, 0, z + 3, active and 0.95 or 0.55)
                elseif not tab._iconRequested and self:_imageRetryReady(tab._iconRetry, os.clock()) then
                    tab._iconRequested = true
                    RequestImage(tab._iconURL, function(data)
                        if not tab.destroyed and not widget.destroyed then
                            tab._iconData = data
                            tab._iconRetry = nil
                        end
                    end, function()
                        tab._iconRetry = self:_nextImageRetry(tab._iconRetry, os.clock())
                        tab._iconRequested = tab._iconRetry.tries >= 3
                        warn("Tabbox icon failed to load: " .. tostring(tab.Icon))
                    end)
                end
                if textW > 0 then self:_textCenter(label, left + iconSize + gap, barY, textW, tabBarH, tabText, 14, z + 3) end
            else
                self:_textCenter(fitTextToWidth(tab.name, tw - math.floor(12 * scale), 14, Theme.Font), tx, barY, tw, tabBarH, tabText, 14, z + 3)
            end
            if self:_click(tx, barY, tw, tabBarH, widget) then
                self:_selectTabbox(widget, i)
                self.Mouse1Clicked = false
            end
        end
        local active = widget.tabs[widget.active or 1]
        if not active then
            return nil
        end
        local padX = math.floor(7 * scale)
        local gap = math.floor(8 * scale)
        local maxHeight = active.MaxHeight or widget.maxHeight
        local contentHeight = self:_tabboxContentHeight(widget, active, w, scale)
        local viewportHeight = maxHeight and math.min(contentHeight, math.max(0, math.floor(maxHeight * scale) - tabBarH)) or contentHeight
        local overflow = contentHeight > viewportHeight
        local trackW, trackGap = math.max(2, math.floor(8 * scale)), math.floor(6 * scale)
        local innerW = math.max(1, w - padX * 2 - (overflow and trackW + trackGap or 0))
        if overflow then contentHeight = self:_tabboxContentHeight(widget, active, w - trackW - trackGap, scale) end
        local contentTop = barY + tabBarH
        local contentClipTop = math.max(contentTop, self._clipTop or contentTop)
        local contentClipBottom = math.min(contentTop + viewportHeight, self._clipBottom or (contentTop + viewportHeight))
        local previousMaskTop, previousMaskBottom = self._maskTop, self._maskBottom
        if maxHeight then
            self._maskTop = math.max(previousMaskTop or contentClipTop, contentClipTop)
            self._maskBottom = math.min(previousMaskBottom or contentClipBottom, contentClipBottom)
        end
        active._scroll = self:_renderBoundedScrollbar(active, x + w - padX - trackW, contentTop, trackW, viewportHeight, contentHeight, active._scroll, z + 5)
        local cy = contentTop + math.floor(8 * scale) - active._scroll
        local visibleCount = 0
        for _, child in ipairs(active.widgets) do
            if tabboxChildVisible(self, widget, active, child) then visibleCount = visibleCount + 1 end
        end
        local childIdx = 0
        for _, child in ipairs(active.widgets) do
            if tabboxChildVisible(self, widget, active, child) then
                child._calcWidth = innerW
                local childH = self:_widgetHeight(child)
                if maxHeight and (cy < contentClipTop or cy + childH > contentClipBottom) then self:_closeClippedWidget(child) end
                self:_renderWidget(child, x + padX, cy, innerW, z + 4, contentClipTop, maxHeight and contentClipBottom or self._clipBottom)
                childIdx = childIdx + 1
                cy = cy + childH + (childIdx < visibleCount and gap or 0)
            else
                self:_closeClippedWidget(child)
            end
        end
        self._maskTop, self._maskBottom = previousMaskTop, previousMaskBottom
    end

    function Window:_renderWidget(widget, x, y, w, z, clipTop, clipBottom)
        local previousClipTop, previousClipBottom = self._clipTop, self._clipBottom
        if clipTop ~= nil or clipBottom ~= nil then
            self._clipTop = clipTop
            self._clipBottom = clipBottom
        end
        if widget.type == "divider" then
            local scale = self:GetScale()
            local marginTop = math.floor((widget.marginTop or 0) * scale)
            local lineHeight = math.max(2, math.floor(2 * scale))
            local lineY = y + marginTop + math.floor(2 * scale)
            local text = widget.text
            local function drawDividerLine(lineX, lineWidth)
                if lineWidth <= 0 then return nil end
                self:_square(lineX, lineY, lineWidth, lineHeight, Theme.Main, true, 1, 0, z + 1)
                self:_square(lineX, lineY, lineWidth, lineHeight, Theme.Outline, false, 1, 0, z + 2)
            end
            if text and text ~= "" then
                local textWidth = estimateTextWidth(text, 14, Theme.Font)
                local halfGap = math.floor(textWidth / 2 + 10 * scale)
                local centerX = x + w / 2
                drawDividerLine(x, centerX - halfGap - x)
                drawDividerLine(centerX + halfGap, x + w - centerX - halfGap)
                self:_text(text, centerX, lineY - math.floor(6 * scale), Theme.Muted, 14, Drawing.Fonts.SystemBold, true, true, z + 3)
            else
                drawDividerLine(x, w)
            end
        elseif widget.type == "colorpicker" then
            self:_renderColorPicker(widget, x, y, w, z)
        elseif widget.type == "colorpair" then
            local scale = self:GetScale()
            local leftOn = isPairChildActive(widget.left)
            local rightOn = isPairChildActive(widget.right)
            if not leftOn and widget.left then self:_closeClippedWidget(widget.left) end
            if not rightOn and widget.right then self:_closeClippedWidget(widget.right) end
            if leftOn and rightOn then
                local gap = math.floor(14 * scale)
                local itemW = math.floor((w - gap) / 2)
                self:_renderColorPicker(widget.left, x, y, itemW, z)
                self:_renderColorPicker(widget.right, x + itemW + gap, y, w - itemW - gap, z)
            elseif leftOn then
                self:_renderColorPicker(widget.left, x, y, w, z)
            elseif rightOn then
                self:_renderColorPicker(widget.right, x, y, w, z)
            end
        elseif widget.type == "label" then
            local scale = self:GetScale()
            local addons = widget.addons or {}
            local addonSize = math.floor(18 * scale)
            local addonGap = math.floor(6 * scale)
            local addonTextSize = 14
            local addonCount, addonAreaW, addonWidths = self:_labelAddonMetrics(widget, scale)
            local addonStartX = addonCount > 0 and (x + w - addonAreaW) or nil
            local labelMaxW = addonCount > 0 and (addonStartX - x - math.floor(6 * scale)) or w
            local textSize = widget.size or 14
            local _, _, addonY, scaledLabelTextSize, baseTextY = self:_rowMetrics(y, scale, textSize)
            local lineCount
            if widget.doesWrap ~= false then
                local lines = wrapTextLines(widget.text or "", math.max(1, labelMaxW), textSize, math.huge, Theme.Font)
                lineCount = #lines
                local lineStep = math.max(1, math.floor(textSize * scale))
                local first = self._clipTop and math.max(1, math.floor((self._clipTop - baseTextY) / lineStep)) or 1
                local last = self._clipBottom and math.min(lineCount, math.ceil((self._clipBottom - baseTextY) / lineStep) + 1) or lineCount
                for i = first, last do
                    local line = lines[i]
                    self:_text(
                        fitTextToWidth(line, labelMaxW, textSize, Theme.Font),
                        x,
                        baseTextY + (i - 1) * lineStep,
                        widget.color or Theme.Text,
                        textSize,
                        Drawing.Fonts.SystemBold,
                        false,
                        true,
                        z + 2
                    )
                end
            else
                lineCount = 1
                self:_text(
                    fitTextToWidth(widget.text or "", labelMaxW, textSize, Theme.Font),
                    x, baseTextY,
                    widget.color or Theme.Text, textSize,
                    Drawing.Fonts.SystemBold, false, true, z + 2
                )
            end
            local labelTooltipH = math.floor(math.max(scaledLabelTextSize, lineCount * math.floor(textSize * scale)) + math.floor(4 * scale))
            self:_tooltip(widget, x, y, w, labelTooltipH, widget)
            if addonCount > 0 and addonStartX then
                local ax = addonStartX
                for i, addon in ipairs(addons) do
                    if addon.visible ~= false then
                        local aw = addonWidths[i] or addonSize
                        if addon.type == "keybind" then
                            self:_renderAddonKeybind(addon, ax, addonY, aw, addonSize, addonTextSize, z, true)
                        else
                            self:_renderColorSwatch(addon, ax, addonY, addonSize, z + 1)
                        end
                        ax = ax + aw + addonGap
                    end
                end
            end
        elseif widget.type == "button" then
            self:_renderButtonWidget(widget, x, y, w, z)
        elseif widget.type == "buttonpair" then
            local scale = self:GetScale()
            local leftOn = isPairChildActive(widget.left)
            local rightOn = isPairChildActive(widget.right)
            if leftOn and rightOn then
                local gap = math.floor(9 * scale)
                local itemW = math.floor((w - gap) / 2)
                self:_renderButtonWidget(widget.left, x, y, itemW, z)
                self:_renderButtonWidget(widget.right, x + itemW + gap, y, w - itemW - gap, z)
            elseif leftOn then
                self:_renderButtonWidget(widget.left, x, y, w, z)
            elseif rightOn then
                self:_renderButtonWidget(widget.right, x, y, w, z)
            end
        elseif widget.type == "sectiontabs" then
            self:_renderSectionTabs(widget, x, y, w, z)
        elseif widget.type == "checkbox" then
            self:_renderCheckbox(widget, x, y, w, z)
        elseif widget.type == "toggle" then
            self:_renderToggle(widget, x, y, w, z)
        elseif widget.type == "slider" then
            self:_renderSlider(widget, x, y, w, z)
        elseif widget.type == "image" then
            local scale = self:GetScale()
            local height = math.floor((widget.height or 120) * scale + 0.5)
            self:_image(widget.data, x, y, w, height, widget.rounding, z + 2, widget.transparency)
            self:_tooltip(widget, x, y, w, height, widget)
        elseif widget.type == "dropdown" then
            self:_renderDropdown(widget, x, y, w, z, false)
        elseif widget.type == "multidropdown" then
            self:_renderDropdown(widget, x, y, w, z, true)
        elseif widget.type == "keybind" then
            self:_renderKeybind(widget, x, y, w, z)
        elseif widget.type == "textbox" then
            self:_renderTextbox(widget, x, y, w, z)
        elseif widget.type == "keybox" then
            self:_renderKeyBox(widget, x, y, w, z)
        end
        self._clipTop, self._clipBottom = previousClipTop, previousClipBottom
    end

    function Window:_widgetContainsTarget(widget, target)
        if not widget or not target then
            return false
        end
        if widget == target then
            return true
        end
        for _, addon in ipairs(widget.addons or {}) do
            if addon == target then
                return true
            end
        end
        if widget.type == "colorpair" or widget.type == "buttonpair" then
            return self:_widgetContainsTarget(widget.left, target) or self:_widgetContainsTarget(widget.right, target)
        end
        for _, child in ipairs(widget.widgets or {}) do
            if self:_widgetContainsTarget(child, target) then return true end
        end
        if widget.type == "sectiontabs" then
            for _, tab in ipairs(widget.tabs or {}) do
                if tab == target then return true end
                for _, child in ipairs(tab.widgets or {}) do
                    if self:_widgetContainsTarget(child, target) then
                        return true
                    end
                end
            end
        end
        return false
    end
    function Window:_closeClippedWidget(widget)
        if not (self.ScrollTarget or self.DropdownTarget or self.ColorPickerTarget or self.SliderTarget or self.TextTarget or self.KeyListenTarget or self.KeybindModeTarget) then return end
        local releaseTarget
        if self:_widgetContainsTarget(widget, self.ScrollTarget) then
            releaseTarget = self.ScrollTarget
            self.ScrollTarget = nil
        end
        if self:_widgetContainsTarget(widget, self.DropdownTarget) then
            releaseTarget = self.DropdownTarget
            if releaseTarget then
                releaseTarget._searchText = ""
                finishDropdownDrag(releaseTarget, true)
            end
            self.DropdownTarget = nil
            self.DropdownSearch = nil
        end
        if self:_widgetContainsTarget(widget, self.ColorPickerTarget) then
            releaseTarget = self.ColorPickerTarget
            if releaseTarget then releaseTarget._colorEdit = nil end
            self.ColorPickerTarget = nil
            self.ColorPickerDrag = nil
        end
        if self:_widgetContainsTarget(widget, self.SliderTarget) then
            releaseTarget = self.SliderTarget
            self.SliderTarget = nil
        end
        if self:_widgetContainsTarget(widget, self.TextTarget) then
            releaseTarget = self.TextTarget
            self.TextTarget = nil
            self:_blurTextTarget(releaseTarget)
        end
        if self:_widgetContainsTarget(widget, self.KeyListenTarget) then
            releaseTarget = self.KeyListenTarget
            self:_cancelKeyListen(releaseTarget)
        end
        if self:_widgetContainsTarget(widget, self.KeybindModeTarget) then
            releaseTarget = self.KeybindModeTarget
            self.KeybindModePopup = nil
            self.KeybindModeTarget = nil
        end
        if releaseTarget then
            self:_releaseInteraction(releaseTarget)
        end
    end

    function Window:_refreshDependencyInteractions()
        if not (self.DropdownTarget or self.ColorPickerTarget or self.SliderTarget or self.TextTarget or self.KeyListenTarget or self.KeybindModeTarget) then return end
        local function visit(widget)
            if not dependencyVisible(widget) then self:_closeClippedWidget(widget); return end
            if widget.type == "sectiontabs" then
                for _, subtab in ipairs(widget.tabs) do
                    for _, child in ipairs(subtab.widgets) do visit(child) end
                end
            elseif widget.type == "colorpair" or widget.type == "buttonpair" then
                if widget.left then visit(widget.left) end
                if widget.right then visit(widget.right) end
            end
        end
        self:_visitSections(function(section)
            for _, widget in ipairs(section.widgets) do
                visit(widget)
            end
        end)
    end

    function Window:_destroyWidget(widget)
        if not widget or widget.destroyed then return end
        self:_closeClippedWidget(widget)
        if widget.type == "sectiontabs" then
            if widget._tabbox then
                local tabbox = widget._tabbox
                tabbox.Destroyed = true
                table.clear(tabbox._namedTabs)
                local registry = widget._section._tab.Tabboxes
                if tabbox.Name then
                    if registry[tabbox.Name] == tabbox then registry[tabbox.Name] = nil end
                else
                    for i = #registry, 1, -1 do
                        if registry[i] == tabbox then table.remove(registry, i); break end
                    end
                end
            end
            for _, subtab in ipairs(widget.tabs) do
                if self.ScrollTarget == subtab then self.ScrollTarget = nil; self:_releaseInteraction(subtab) end
                subtab.destroyed, subtab.Destroyed = true, true
                for i = #subtab.widgets, 1, -1 do
                    if subtab.widgets[i] then self:_destroyWidget(subtab.widgets[i]) end
                end
                table.clear(subtab.widgets)
            end
            table.clear(widget.tabs)
        elseif widget.type == "colorpair" or widget.type == "buttonpair" then
            if widget.left then self:_destroyWidget(widget.left) end
            if widget.right then self:_destroyWidget(widget.right) end
        end
        makeHandle(widget):Destroy()
    end

    function Window:_renderSections(tab, x, y, w, h, z, clipTopOverride, clipBottomOverride)
        if tab.IsKeyTab then
            local section = tab.Sections[1]
            if not section then
                return nil
            end
            local contentW = math.floor(w * 0.75)
            local sx = x + math.floor((w - contentW) / 2)
            local totalH = 0
            local visibleCount = 0
            local scale = self:GetScale()
            for _, widget in ipairs(section.widgets) do
                if isWidgetActive(widget) then
                    widget._calcWidth = contentW
                    totalH = totalH + self:_widgetHeight(widget)
                    visibleCount = visibleCount + 1
                end
            end
            if visibleCount > 1 then
                totalH = totalH + (visibleCount - 1) * math.floor(8 * scale)
            end
            local wy = y
                + math.floor((h - totalH) / 2)
                - (type(self.TabScroll[tab]) == "number" and self.TabScroll[tab] or 0)
            local clipTop = clipTopOverride or y
            local clipBottom = clipBottomOverride or (y + h)
            local widgetIdx = 0
            for _, widget in ipairs(section.widgets) do
                if isWidgetActive(widget) then
                    local wh = self:_widgetHeight(widget)
                    if wy < clipBottom and wy + wh > clipTop then
                        self:_renderWidget(widget, sx, wy, contentW, z + 5, clipTop, clipBottom)
                    else
                        self:_closeClippedWidget(widget)
                    end
                    widgetIdx = widgetIdx + 1
                    if widgetIdx < visibleCount then
                        wy = wy + wh + math.floor(8 * scale)
                    else
                        wy = wy + wh
                    end
                end
            end
            return nil
        end
        local scale = self:GetScale()
        local pad = math.floor(8 * scale)
        local columnGap = math.floor(6 * scale)
        local scrollTrackW = math.floor(8 * scale)
        local scrollGap = math.floor(6 * scale)
        local scrollSlot = scrollTrackW + scrollGap
        local columnW = math.floor((w - pad * 2 - columnGap) / 2)
        local warningBox = tab.WarningBox
        local warningH = (warningBox and warningBox.Visible == true) and math.floor(44 * scale) or 0
        local startY = y + pad + (warningH > 0 and (warningH + pad) or 0)
        local leftY = startY
        local rightY = startY
        local layouts = {}
        tab._scrollOwners = tab._scrollOwners or { Left = {}, Right = {} }
        if type(self.TabScroll[tab]) ~= "table" then
            self.TabScroll[tab] = { Left = 0, Right = 0 }
        end
        local scrollState = self.TabScroll[tab]

        local function setSectionCalcWidth(section, sw)
            local isHidden = not section.Name or section.Name:sub(1, 2) == "__"
            local isTabboxOnly = isHidden and #section.widgets == 1 and section.widgets[1].type == "sectiontabs"
            local widgetW = isTabboxOnly and math.max(1, sw - 2) or math.max(1, sw - math.floor(14 * scale))
            section._fullWidgetWidth = widgetW
            for _, widget in ipairs(section.widgets) do
                widget._calcWidth = widgetW
            end
        end

        for index, section in ipairs(tab.Sections) do
            if not section.PoppedOut and self:_sectionVisible(section) then
                local side = section.side
                if not side then
                    side = (index % 2 == 0) and "Right" or "Left"
                end
                local sideName = side == "Right" and "Right" or "Left"
                local useRight = sideName == "Right"
                local sx = useRight and (x + pad + columnW + columnGap) or (x + pad)
                local sy = useRight and rightY or leftY
                local sw = columnW
                setSectionCalcWidth(section, sw)
                local sh = self:_sectionHeight(section)
                layouts[#layouts + 1] = { section = section, side = sideName, x = sx, y = sy, w = sw, h = sh }

                if useRight then
                    rightY = rightY + sh + math.floor(8 * scale)
                else
                    leftY = leftY + sh + math.floor(8 * scale)
                end
            elseif not section.PoppedOut then
                self:_closeClippedWidget(section)
            end
        end
        local columnHeights = { Left = leftY - y, Right = rightY - y }
        local scrollMax = { Left = math.max(0, columnHeights.Left - h), Right = math.max(0, columnHeights.Right - h) }
        local nextY = { Left = startY, Right = startY }
        local sectionGap = math.floor(8 * scale)
        local anyScrolled = (scrollMax.Left or 0) > 0 or (scrollMax.Right or 0) > 0
        for _, layout in ipairs(layouts) do
            if (scrollMax[layout.side] or 0) > 0 then
                layout.w = math.max(40, columnW - scrollSlot)
                setSectionCalcWidth(layout.section, layout.w)
                layout.y = nextY[layout.side]
                layout.h = self:_sectionHeight(layout.section)
                nextY[layout.side] = layout.y + layout.h + sectionGap
            else
                layout.w = columnW
            end
        end
        if anyScrolled then
            for _, sideName in ipairs({ "Left", "Right" }) do
                if (scrollMax[sideName] or 0) > 0 then
                    columnHeights[sideName] = nextY[sideName] - y
                    scrollMax[sideName] = math.max(0, columnHeights[sideName] - h)
                end
            end
        end
        scrollState.Left = clamp(scrollState.Left or 0, 0, scrollMax.Left)
        scrollState.Right = clamp(scrollState.Right or 0, 0, scrollMax.Right)
        local animScroll = {
            Left = scrollState.Left,
            Right = scrollState.Right,
        }

        local function renderColumnScroll(sideName, trackX)
            local maxScroll = scrollMax[sideName] or 0
            local totalH = columnHeights[sideName] or 0
            local owner = tab._scrollOwners[sideName]
            if maxScroll <= 0 then
                if self.ScrollTarget == owner then
                    self.ScrollTarget = nil
                    self:_releaseInteraction(owner)
                end
                return nil
            end
            local trackW = scrollTrackW
            local trackY = y + math.floor(8 * scale)
            local trackH = h - math.floor(16 * scale)
            local thumbH = math.max(math.floor(28 * scale), math.floor(trackH * (h / totalH)))
            local thumbRange = math.max(1, trackH - thumbH)
            local visualScroll = animScroll[sideName]
            local thumbY = trackY + math.floor((visualScroll / maxScroll) * thumbRange + 0.5)
            local thumbColor =
                (self.ScrollTarget == owner and Theme.Muted or Theme.Outline)
            self:_square(trackX, trackY, trackW, trackH, Theme.Background, true, 1, 5, z + 30)
            self:_square(trackX, trackY, trackW, trackH, Theme.Outline, false, 1, 5, z + 31)
            self:_square(trackX + 1, thumbY, trackW - 2, thumbH, thumbColor, true, 1, 5, z + 32)
            if self:_focusClick(trackX - 3, trackY, trackW + 6, trackH, owner) then
                self.ScrollTarget = owner
                self.ScrollDragOffset = clamp(mouse.Y - thumbY, 0, thumbH)
                self:_claimInteraction(owner)
                self.Mouse1Clicked = false
            end
            if self.ScrollTarget == owner and self.Mouse1Held then
                local ratio = clamp((mouse.Y - self.ScrollDragOffset - trackY) / thumbRange, 0, 1)
                scrollState[sideName] = ratio * maxScroll
            elseif self.ScrollTarget == owner then
                self.ScrollTarget = nil
                self:_releaseInteraction(owner)
            end
        end
        renderColumnScroll("Left", x + pad + columnW - scrollTrackW)
        renderColumnScroll("Right", x + pad + columnW + columnGap + columnW - scrollTrackW)
        local clipTop = clipTopOverride or y
        local clipBottom = clipBottomOverride or (y + h)
        local maskTop = self._maskTop or clipTop
        local maskBottom = self._maskBottom or clipBottom
        for _, layout in ipairs(layouts) do
            local section = layout.section
            local sx = layout.x
            local sy = layout.y - (animScroll[layout.side] or 0)
            local sh = layout.h
            local inView = sy + sh > clipTop and sy < clipBottom
            local sectionTop = math.max(sy, maskTop)
            local sectionBottom = math.min(sy + sh, maskBottom)
            local sectionVisibleH = inView and (sectionBottom - sectionTop) or 0
            if sectionVisibleH > 0 then
                layout.renderX = sx
                layout.renderY = sy
                layout.renderTop = sectionTop
                layout.renderBottom = sectionBottom
                layout.renderVisibleH = sectionVisibleH
                self:_square(sx, sectionTop, layout.w, sectionVisibleH, Theme.Sidebar, true, 1, 4, z + 1)
                self:_square(sx, sectionTop, layout.w, sectionVisibleH, Theme.Outline, false, 1, 4, z + 2)
            else
                layout.renderVisibleH = 0
                self:_closeClippedWidget(section)
            end
        end
        for _, layout in ipairs(layouts) do
            if (layout.renderVisibleH or 0) > 0 then
                local section = layout.section
                local sx = layout.renderX
                local sy = layout.renderY
                local sectionTop = layout.renderTop
                local sectionBottom = layout.renderBottom
                local secHeaderH = math.floor(34 * scale)
                if section.Name and section.Name:sub(1, 2) ~= "__" and sy + secHeaderH > clipTop and sy < clipBottom then
                    local prevClipTop, prevClipBottom = self._clipTop, self._clipBottom
                    self._clipTop, self._clipBottom = clipTop, clipBottom
                    section._lastRenderPos = { X = sx, Y = sy }
                    section._lastRenderW = layout.w
                    if section.PopOutEnabled ~= false and not self.PopOutDrag and not self.PopOutMove and self.Mouse1Clicked and self:_canInteract(section) and mouse.Y >= clipTop and mouse.Y <= clipBottom and self:_over(sx, sy, layout.w, secHeaderH) then
                        self.PopOutDrag = { section = section, startX = mouse.X, startY = mouse.Y, offX = mouse.X - sx, offY = mouse.Y - sy }
                    end
                    self:_line(sx, sy + secHeaderH, sx + layout.w, sy + secHeaderH, Theme.Outline, 1, z + 3)
                    local textX = sx + math.floor(12 * scale)
                    local maxTextW = layout.w - math.floor(24 * scale)
                    local textY = sy + math.floor(10 * scale)
                    if section.Icon and section.Icon ~= "" then
                        local iconSize = math.floor(14 * scale)
                        local iconY = textY + math.floor(8 * scale)
                        self:_drawIcon(section.Icon, textX + math.floor(iconSize / 2), iconY, iconSize, false, z + 4)
                        textX = textX + iconSize + math.floor(7 * scale)
                        maxTextW = maxTextW - iconSize - math.floor(7 * scale)
                    end
                    if section.Badge and section.Badge ~= "" then
                        local bText = tostring(section.Badge)
                        local bTextW = TextManager:Measure(bText, 11, Theme.Font, scale)
                        local bPad = math.floor(4 * scale)
                        local bW = bTextW + bPad * 2
                        local bH = math.floor(14 * scale)
                        local bX = sx + layout.w - bW - math.floor(10 * scale)
                        local bY = sy + math.floor(10 * scale)
                        local bCol = section.BadgeColor or Theme.Accent
                        self:_square(bX, bY, bW, bH, bCol, true, 0.25, 3, z + 4)
                        self:_square(bX, bY, bW, bH, bCol, false, 0.7, 3, z + 5)
                        self:_text(bText, bX + bPad, bY + math.floor(1 * scale), bCol, 11, Drawing.Fonts.SystemBold, false, true, z + 6)
                        maxTextW = maxTextW - bW - math.floor(8 * scale)
                    end
                    self:_text(
                        fitTextToWidth(section.Name, maxTextW, 15, Theme.Font),
                        textX,
                        textY,
                        Theme.Text,
                        15,
                        Drawing.Fonts.SystemBold,
                        false,
                        true,
                        z + 4
                    )
                    self._clipTop, self._clipBottom = prevClipTop, prevClipBottom
                end
                local isHiddenHeader = not section.Name or section.Name:sub(1, 2) == "__"
                local isTabboxOnly = isHiddenHeader and #section.widgets == 1 and section.widgets[1].type == "sectiontabs"
                local headerH = isTabboxOnly and 0 or (isHiddenHeader and math.floor(7 * scale) or math.floor(42 * scale))
                if section.collapsed and not isHiddenHeader then
                    self:_closeClippedWidget(section)
                    continue
                end
                local gap = math.floor(8 * scale)
                local contentTop = sy + headerH
                local bounded = not isHiddenHeader and section.maxHeight ~= nil
                local bodyHeight = math.max(0, layout.h - headerH)
                local bodyContentHeight = math.max(0, (section._fullHeight or layout.h) - headerH)
                local previousMaskTop, previousMaskBottom = self._maskTop, self._maskBottom
                local previousClipTop, previousClipBottom = self._clipTop, self._clipBottom
                if bounded then
                    self._clipTop, self._clipBottom = sectionTop, sectionBottom
                    self._maskTop = math.max(previousMaskTop or sectionTop, sectionTop)
                    self._maskBottom = math.min(previousMaskBottom or sectionBottom, sectionBottom)
                    section._scroll = self:_renderBoundedScrollbar(section, sx + layout.w - math.floor(7 * scale) - math.max(2, math.floor(8 * scale)), contentTop, math.max(2, math.floor(8 * scale)), bodyHeight, bodyContentHeight, section._scroll, z + 7)
                    self._maskTop = math.max(previousMaskTop or sectionTop, sectionTop, contentTop)
                    self._maskBottom = math.min(previousMaskBottom or sectionBottom, sectionBottom)
                    self._clipTop, self._clipBottom = previousClipTop, previousClipBottom
                else
                    section._scroll = 0
                    if self.ScrollTarget == section then self.ScrollTarget = nil; self:_releaseInteraction(section) end
                end
                local wy = contentTop - (section._scroll or 0)
                local visibleCount = 0
                for _, w in ipairs(section.widgets) do
                    if self:_matchesSearch(w, section) then
                        visibleCount = visibleCount + 1
                    else
                        self:_closeClippedWidget(w)
                    end
                end
                local widgetIdx = 0
                for _, widget in ipairs(section.widgets) do
                    if self:_matchesSearch(widget, section) then
                        local wh = self:_widgetHeight(widget)
                        if wy + wh <= sectionTop then
                            self:_closeClippedWidget(widget)
                        elseif wy < sectionBottom then
                            if bounded and (wy < math.max(sectionTop, contentTop) or wy + wh > sectionBottom) then self:_closeClippedWidget(widget) end
                            if widget.type == "sectiontabs" and isTabboxOnly then
                                self:_renderWidget(widget, sx + 1, wy + 1, layout.w - 2, z + 5, sectionTop, sectionBottom)
                            else
                                self:_renderWidget(widget, sx + math.floor(7 * scale), wy, section._boundedOverflow and widget._calcWidth or layout.w - math.floor(14 * scale), z + 5, bounded and math.max(sectionTop, contentTop) or sectionTop, sectionBottom)
                            end
                        else
                            self:_closeClippedWidget(widget)
                        end
                        widgetIdx = widgetIdx + 1
                        if widgetIdx < visibleCount then
                            wy = wy + wh + gap
                        else
                            wy = wy + wh
                        end
                    end
                end
                self._maskTop, self._maskBottom = previousMaskTop, previousMaskBottom
            end
        end
        if warningBox and warningBox.Visible == true then
            local wbX = x + pad
            local wbY = y + pad
            local wbW = w - pad * 2
            local wbH = warningH
            local isNormal = warningBox.IsNormal == true
            local bgCol = isNormal and Theme.Sidebar or Color3.fromRGB(127, 0, 0)
            local outCol = isNormal and Theme.Outline or Color3.fromRGB(180, 45, 45)
            local titleCol = isNormal and Theme.Text or Color3.fromRGB(255, 90, 90)
            local textCol = isNormal and Theme.Muted or Color3.fromRGB(240, 160, 160)
            self:_square(wbX, wbY, wbW, wbH, bgCol, true, 1, 4, z + 2)
            self:_square(wbX, wbY, wbW, wbH, outCol, false, 1, 4, z + 3)
            self:_text(fitTextToWidth(tostring(warningBox.Title or "Warning"), wbW - math.floor(20 * scale), 14, Theme.Font), wbX + math.floor(10 * scale), wbY + math.floor(6 * scale), titleCol, 14, Drawing.Fonts.SystemBold, false, true, z + 4)
            self:_text(fitTextToWidth(tostring(warningBox.Text or ""), wbW - math.floor(20 * scale), 13, Theme.Font), wbX + math.floor(10 * scale), wbY + math.floor(22 * scale), textCol, 13, Drawing.Fonts.SystemBold, false, true, z + 4)
        end
    end

    function Window:_updateDropdownDrag(widget, options, current)
        local drag = widget._dragSelect
        if #drag.values ~= #options then finishDropdownDrag(widget, true); return end
        for i, value in ipairs(options) do
            if drag.values[i] ~= value then finishDropdownDrag(widget, true); return end
        end
        if drag.last == current then return end
        drag.last = current
        local first, last = math.min(drag.start, current), math.max(drag.start, current)
        local count = 0
        for _, selected in pairs(widget.selected) do if selected then count = count + 1 end end
        local minimum = math.max(widget.min or 0, widget.allowNull and 0 or 1)
        local maximum = widget.max or math.huge
        local removals, additions, seenRemovals, seenAdditions = {}, {}, {}, {}
        for i, option in ipairs(options) do
            if not isDropdownDivider(option) and not isDropdownOptionDisabled(widget, option) then
                local key = dropdownOptionKey(option)
                local desired = drag.initial[i]
                if i >= first and i <= last then desired = not desired end
                if not desired and widget.selected[key] then appendUnique(removals, seenRemovals, option) end
                if desired and not widget.selected[key] then appendUnique(additions, seenAdditions, option) end
            end
        end
        local removeCount = math.min(#removals, math.max(0, count - minimum + #additions))
        local addCount = math.min(#additions, math.max(0, maximum - count + removeCount))
        removeCount = math.min(removeCount, math.max(0, count - minimum + addCount))
        for i = 1, removeCount do widget.selected[dropdownOptionKey(removals[i])] = nil end
        for i = 1, addCount do widget.selected[dropdownOptionKey(additions[i])] = true end
    end
    function Window:_renderDropdownPopup()
        local widget = self.DropdownTarget
        if not widget or not widget.popup then
            return nil
        end
        if widget._dragSelect and not self.Mouse1Held then
            finishDropdownDrag(widget, true)
        end
        local info = widget.popup
        local disabled = widget.disabled == true
        local searchable = widget.searchable == true
        local searchText = searchable and normalizeSearch(widget._searchText or "") or ""
        local filteredOptions = {}
        local filteredLabels

        if searchText ~= "" or (not widget.keepDisabledValuePosition and #(widget.disabledValues or {}) > 0) then
            filteredLabels = {}
            local groups = { { items = {} } }
            local group = groups[1]
            for index, option in ipairs(widget.options) do
                if isDropdownDivider(option) then
                    group = { divider = option, items = {} }
                    groups[#groups + 1] = group
                else
                    local label = dropdownListLabel(widget, option)
                    local score = 0
                    if searchText ~= "" then score = searchTextScore((label:gsub("<[^>]*>", "")), searchText) end
                    if score ~= nil then
                        group.items[#group.items + 1] = { value = option, label = label, score = score, order = index, disabled = isDropdownOptionDisabled(widget, option) }
                    end
                end
            end
            local function append(entry)
                filteredOptions[#filteredOptions + 1] = entry.value
                filteredLabels[#filteredOptions] = entry.label
            end
            for _, current in ipairs(groups) do
                local items = current.items
                if searchText == "" or #items > 0 then
                    if current.divider then filteredOptions[#filteredOptions + 1] = current.divider end
                    if searchText ~= "" then
                        table.sort(items, function(a, b) return a.score == b.score and a.order < b.order or a.score > b.score end)
                    end
                    if widget.keepDisabledValuePosition then
                        for _, entry in ipairs(items) do append(entry) end
                    else
                        for _, entry in ipairs(items) do if not entry.disabled then append(entry) end end
                        for _, entry in ipairs(items) do if entry.disabled then append(entry) end end
                    end
                end
            end
        else
            filteredOptions = widget.options
        end
        local defaultMaxVisible = 6
        local maxVisible = widget.maxVisible or defaultMaxVisible
        local totalCount = #filteredOptions
        local visibleCount = math.min(totalCount, maxVisible)
        local hasScroll = totalCount > maxVisible
        local scale = self:GetScale()
        local scrollBarW = hasScroll and math.floor(7 * scale) or 0
        local itemH = math.floor(21 * scale)
        local height = visibleCount * itemH + math.floor(4 * scale)
        info.h = height
        info.x, info.y = self:_clampToViewport(info.x, info.y, info.w, height, 8, true)
        widget._dropdownScroll = math.max(0, math.min(widget._dropdownScroll or 0, totalCount - visibleCount))
        local scrollOffset = widget._dropdownScroll
        local visualDropdownScroll = scrollOffset
        if hasScroll then
            local trackX = info.x + info.w - scrollBarW - math.floor(2 * scale)
            local trackY = info.y + math.floor(2 * scale)
            local trackH = height - 4
            local thumbH = math.max(16, math.floor(trackH * visibleCount / totalCount))
            local thumbRange = math.max(1, trackH - thumbH)
            local thumbY = trackY + math.floor((visualDropdownScroll / (totalCount - visibleCount)) * thumbRange + 0.5)
            local thumbColor = (self.ScrollTarget == widget and Theme.Muted or Theme.Outline)
            self:_square(trackX, trackY, scrollBarW, trackH, Theme.Background, true, 1, 3, info.z + 1)
            self:_square(trackX + 1, thumbY, scrollBarW - 2, thumbH, thumbColor, true, 1, 3, info.z + 2)
            if self:_clickFor(widget, trackX, trackY, scrollBarW, trackH) then
                self.ScrollTarget = widget
                self.ScrollDragOffset = clamp(mouse.Y - thumbY, 0, thumbH)
                self:_claimInteraction(widget)
                self.Mouse1Clicked = false
            end
            if self.ScrollTarget == widget and self.Mouse1Held then
                local ratio = clamp((mouse.Y - self.ScrollDragOffset - trackY) / thumbRange, 0, 1)
                widget._dropdownScroll = math.floor(ratio * (totalCount - visibleCount) + 0.5)
            elseif self.ScrollTarget == widget then
                self.ScrollTarget = nil
                self:_releaseInteraction(widget)
            end
        end
        self:_drawDropShadow(info.x, info.y, info.w, height, 3, info.z)
        self:_square(info.x, info.y, info.w, height, Theme.Background, true, 1, 3, info.z)
        self:_square(info.x, info.y, info.w, height, Theme.SoftOutline, false, 1, 3, info.z + 1)
        local listPad = math.floor(2 * scale)
        local listW = info.w - scrollBarW - (hasScroll and math.floor(2 * scale) or 0)
        local listStartY = info.y + math.floor(2 * scale)
        local dragIndex
        for i = 1, visibleCount do
            local optionIndex = i + scrollOffset
            local option = filteredOptions[optionIndex]
            if option == nil then
                break
            end
            local optionLabel = dropdownLabel(widget, option)
            local oy = listStartY + (i - 1) * itemH
            if isDropdownDivider(option) then
                if widget._dragSelect and self.Mouse1Held and self:_canInteract(widget) and self:_over(info.x + listPad, oy, listW - listPad - 2, itemH) then dragIndex = optionIndex end
                local title = option.Title and tostring(option.Title) or ""
                local textX = info.x + math.floor(8 * scale)
                local textW = 0
                if title ~= "" then
                    title = fitTextToWidth(title, listW - math.floor(16 * scale), 12, Theme.Font)
                    textW = estimateTextWidth(title, 12, Theme.Font) + math.floor(6 * scale)
                    self:_text(title, textX, oy + math.floor(4 * scale), Theme.Muted, 12, Drawing.Fonts.SystemBold, false, true, info.z + 6)
                end
                local lineX = textX + textW
                self:_line(lineX, oy + math.floor(itemH / 2), info.x + listW - math.floor(8 * scale), oy + math.floor(itemH / 2), Theme.Outline, 1, info.z + 4)
                continue
            end
            local selected = false
            if info.multi then
                selected = widget.selected[dropdownOptionKey(option)] == true
            else
                selected = widget.value == option
            end
            local isDisabled = isDropdownOptionDisabled(widget, option)
            local optionX = info.x + listPad
            local optionW = listW - listPad - 2
            local localOptionKey = "dropdown.option." .. tostring(optionIndex)
            local optionBg = (selected and Theme.Surface2 or Theme.Background)
            local optionText = ((selected and not isDisabled) and Theme.Text or (isDisabled and Theme.DimText or Theme.Muted))
            self:_square(optionX, oy, optionW, itemH, optionBg, true, 1, 0, info.z + 2)
            local optionKeyId = dropdownOptionKey(option)
            local optionImage = widget.valueImages and widget.valueImages[optionKeyId]
            if optionImage == nil and widget.valueImages then optionImage = widget.valueImages[option] end
            if optionImage == nil and widget.valueImages then optionImage = widget.valueImages[optionLabel] end
            local optionTextX = info.x + math.floor(18 * scale)
            if optionImage then
                local iconX = info.x + math.floor(13 * scale)
                local iconY = oy + itemH / 2
                if isImageData(optionImage) then
                    self:_image(optionImage, iconX - math.floor(7 * scale), iconY - math.floor(7 * scale), math.floor(14 * scale), math.floor(14 * scale), 2, info.z + 6, isDisabled and 0.6 or 0.8)
                elseif tostring(optionImage):match("^https?://") then
                    local imgUrl = tostring(optionImage)
                    widget._valueImageData = widget._valueImageData or {}
                    widget._valueImageUrls = widget._valueImageUrls or {}
                    local resolved = widget._valueImageUrls[optionKeyId] == imgUrl and widget._valueImageData[optionKeyId] or nil
                    if resolved then
                        self:_image(resolved, iconX - math.floor(7 * scale), iconY - math.floor(7 * scale), math.floor(14 * scale), math.floor(14 * scale), 2, info.z + 6, isDisabled and 0.6 or 0.8)
                    elseif (not widget._valueImageLoading or not widget._valueImageLoading[optionKeyId] or widget._valueImageUrls[optionKeyId] ~= imgUrl)
                        and self:_imageRetryReady(widget._valueImageRetry and widget._valueImageRetry[optionKeyId], os.clock()) then
                        widget._valueImageLoading = widget._valueImageLoading or {}
                        widget._valueImageLoading[optionKeyId] = true
                        widget._valueImageUrls[optionKeyId] = imgUrl
                        widget._valueImageData[optionKeyId] = nil
                        RequestImage(imgUrl, function(data)
                            if not widget.destroyed and widget._valueImageUrls and widget._valueImageUrls[optionKeyId] == imgUrl then
                                widget._valueImageData[optionKeyId] = data
                                widget._valueImageLoading[optionKeyId] = nil
                                if widget._valueImageRetry then widget._valueImageRetry[optionKeyId] = nil end
                            end
                        end, function()
                            if not widget.destroyed and widget._valueImageUrls and widget._valueImageUrls[optionKeyId] == imgUrl then
                                widget._valueImageLoading[optionKeyId] = nil
                                widget._valueImageRetry = widget._valueImageRetry or {}
                                widget._valueImageRetry[optionKeyId] = self:_nextImageRetry(widget._valueImageRetry[optionKeyId], os.clock())
                            end
                        end)
                    end
                else
                    self:_drawIcon(tostring(optionImage), iconX, iconY, math.floor(14 * scale), selected, info.z + 6)
                end
                optionTextX = info.x + math.floor(25 * scale)
            end
            local displayLabel = filteredLabels and filteredLabels[optionIndex]
            if displayLabel == nil then displayLabel = dropdownListLabel(widget, option) end
            self:_text(
                fitTextToWidth(displayLabel, listW - math.floor(25 * scale), 14, Theme.Font),
                optionTextX,
                oy + math.floor(5 * scale),
                optionText,
                14,
                Drawing.Fonts.SystemBold,
                false,
                true,
                info.z + 6
            )
            local optionActivated = self:_clickFor(widget, optionX, oy, optionW, itemH)
            if widget.dragSelect and info.multi and self.Mouse1Held then
                if optionActivated and not widget._dragSelect and not disabled and not isDisabled then
                    local drag = { start = optionIndex, values = {}, initial = {} }
                    for index, value in ipairs(filteredOptions) do
                        drag.values[index] = value
                        drag.initial[index] = not isDropdownDivider(value) and widget.selected[dropdownOptionKey(value)] == true
                    end
                    widget._dragSelect = drag
                    self:_claimInteraction(widget)
                end
                if widget._dragSelect and self:_canInteract(widget) and self:_over(optionX, oy, optionW, itemH) then dragIndex = optionIndex end
                optionActivated = false
            end
            if not disabled and not isDisabled and optionActivated then
                if info.multi then
                    local key = dropdownOptionKey(option)
                    local isSelected = widget.selected[key]
                    local selectedCount = 0
                    for _, v in pairs(widget.selected) do
                        if v then
                            selectedCount = selectedCount + 1
                        end
                    end
                    local minLimit = math.max(widget.min or 0, widget.allowNull and 0 or 1)
                    local maxLimit = widget.max or math.huge
                    if isSelected and selectedCount <= minLimit then
                    elseif not isSelected and selectedCount >= maxLimit then
                    else
                        if isSelected then widget.selected[key] = nil else widget.selected[key] = true end
                        _fire(widget, widget.selected)
                    end
                else
                    if selected and widget.allowNull == true then
                        widget.value = nil
                        _fire(widget, widget.value)
                    else
                        widget.value = option
                        _fire(widget, widget.value)
                    end
                end
                self.Mouse1Clicked = false
            end
        end
        if widget._dragSelect and dragIndex then self:_updateDropdownDrag(widget, filteredOptions, dragIndex) end
        local insideDropdownPopup = self:_over(info.x, info.y, info.w, height)
        local insideDropdownBox = info.boxX ~= nil and self:_over(info.boxX, info.boxY, info.boxW, info.boxH)
            or self:_over(info.x, info.y - math.floor(22 * scale), info.w, math.floor(22 * scale))
        if
            self.Mouse1Clicked
            and not self.BlockClicks
            and self.InputFocus == widget
            and not insideDropdownPopup
            and not insideDropdownBox
        then
            widget._searchText = ""
            finishDropdownDrag(widget, true)
            self.DropdownTarget = nil
            self.DropdownSearch = nil
            self:_releaseInteraction(widget)
        end
    end

    function Window:_renderColorPickerPopup()
        local widget = self.ColorPickerTarget
        if not widget or not widget.popup or widget.destroyed == true or widget.visible == false or widget.disabled == true then
            if self.ColorPickerTarget then
                self.ColorPickerTarget._colorEdit = nil
                self:_releaseInteraction(self.ColorPickerTarget)
                self.ColorPickerTarget = nil
                self.ColorPickerDrag = nil
            end
            return nil
        end
        if not self.ColorPickerDrag then
            local curColor = widget.value or Color3.new(1, 1, 1)
            if widget._lastSyncColor ~= curColor then
                widget.hue, widget.sat, widget.vib = rgbToHsv(curColor)
                widget._lastSyncColor = curColor
            end
        end
        local scale = self:GetScale()
        local info = widget.popup
        info.x, info.y = self:_clampToViewport(info.x, info.y, info.w, info.h, 8, true)
        local x, y, z = info.x, info.y, info.z
        local pad = math.floor(6 * scale)
        local titleH = widget.title and math.floor(16 * scale) or 0
        local svX = x + pad
        local svY = y + pad + titleH
        local svSize = math.floor(200 * scale)
        local hueX = svX + svSize + math.floor(6 * scale)
        local barW = math.floor(16 * scale)
        local alphaX = hueX + barW + math.floor(6 * scale)
        local infoY = svY + svSize + math.floor(8 * scale)
        self:_drawDropShadow(x, y, info.w, info.h, 4, z)
        self:_square(x, y, info.w, info.h, Theme.Background, true, 1, 4, z)
        self:_square(x, y, info.w, info.h, Theme.Outline, false, 1, 4, z + 1)
        if widget.title then
            local titleCenter = y + pad + math.floor(titleH / 2)
            local scaledTitleSize = math.floor(14 * scale)
            self:_text(
                fitTextToWidth(widget.title, info.w - pad * 2, 14, Theme.Font),
                x + pad,
                titleCenter - math.floor(scaledTitleSize / 2),
                Theme.Text,
                14,
                Drawing.Fonts.SystemBold,
                false,
                true,
                z + 2
            )
        end
        local framePad = math.floor(2 * scale)
        local mapX = svX + framePad
        local mapY = svY + framePad
        local mapSize = svSize - framePad * 2
        local hueInnerX = hueX + framePad
        local hueInnerY = svY + framePad
        local barInnerW = barW - framePad * 2
        local barInnerH = svSize - framePad * 2
        local alphaInnerX = alphaX + framePad
        if self.Mouse1Clicked and self:_canInteract(widget) then
            if self:_over(svX, svY, svSize, svSize) then
                widget._colorEdit = nil
                self.ColorPickerDrag = "sv"
                self:_claimInteraction(widget)
            elseif self:_over(hueX, svY, barW, svSize) then
                widget._colorEdit = nil
                self.ColorPickerDrag = "hue"
                self:_claimInteraction(widget)
            elseif widget.transparencyEnabled and self:_over(alphaX, svY, barW, svSize) then
                widget._colorEdit = nil
                self.ColorPickerDrag = "alpha"
                self:_claimInteraction(widget)
            end
        end
        if not self.Mouse1Held then
            self.ColorPickerDrag = nil
        elseif self.ColorPickerDrag then
            local oldVal, oldAlpha = widget.value, widget.transparency
            if self.ColorPickerDrag == "sv" then
                widget.sat = clamp((mouse.X - mapX) / mapSize, 0, 1)
                widget.vib = clamp(1 - ((mouse.Y - mapY) / mapSize), 0, 1)
                widget.value = Color3.fromHSV(widget.hue or 0, widget.sat or 0, widget.vib or 0)
                widget._lastSyncColor = widget.value
            elseif self.ColorPickerDrag == "hue" then
                widget.hue = clamp((mouse.Y - hueInnerY) / barInnerH, 0, 1)
                widget.value = Color3.fromHSV(widget.hue or 0, widget.sat or 0, widget.vib or 0)
                widget._lastSyncColor = widget.value
            elseif self.ColorPickerDrag == "alpha" then
                widget.transparency = clamp((mouse.Y - hueInnerY) / barInnerH, 0, 1)
            end
            if widget.value ~= oldVal or widget.transparency ~= oldAlpha then
                _fire(widget, widget.value, widget.transparency)
            end
        end
        self:_square(svX, svY, svSize, svSize, Theme.Background, true, 1, 4, z + 2)
        
        self:_square(mapX, mapY, mapSize, mapSize, Color3.fromHSV(widget.hue or 0, 1, 1), true, 1, 0, z + 3)
        if self.SaturationTextureData then
            self:_image(self.SaturationTextureData, mapX, mapY, mapSize, mapSize, 0, z + 4)
        end

        self:_square(svX, svY, svSize, svSize, Theme.Background, false, 1, 4, z + 5)
        self:_square(svX - 1, svY - 1, svSize + 2, svSize + 2, Theme.Outline, false, 1, 4, z + 6)
        if not widget.sat or not widget.vib then
            widget.sat, widget.vib = 0, 0
        end
        self:_circle(mapX + widget.sat * mapSize, mapY + (1 - widget.vib) * mapSize, math.floor(5 * scale), blackColor, false, 1, z + 6)
        self:_circle(mapX + widget.sat * mapSize, mapY + (1 - widget.vib) * mapSize, math.floor(4 * scale), whiteColor, true, 1, z + 7)
        self:_square(hueX, svY, barW, svSize, Theme.Background, true, 1, 3, z + 2)
        for i = 0, hueSegments - 1 do
            local y0 = hueInnerY + math.floor(i * barInnerH / hueSegments)
            local y1 = hueInnerY + math.floor((i + 1) * barInnerH / hueSegments)
            local segH = math.max(1, y1 - y0)
            self:_square(hueInnerX, y0, barInnerW, segH, hueColors[i], true, 1, 0, z + 3)
        end
        self:_square(hueX, svY, barW, svSize, Theme.Background, false, 1, 3, z + 4)
        self:_square(hueX - 1, svY - 1, barW + 2, svSize + 2, Theme.Outline, false, 1, 3, z + 5)
        local hueY = hueInnerY + (widget.hue or 0) * barInnerH
        self:_line(hueX - 1, hueY, hueX + barW + 1, hueY, Theme.Text, 1, z + 6)
        if widget.transparencyEnabled then
            self:_square(alphaX, svY, barW, svSize, Theme.Background, true, 1, 3, z + 2)
            if self.TransparencyTextureData then
                self:_image(self.TransparencyTextureData, alphaInnerX, hueInnerY, barInnerW, barInnerH, 0, z + 3)
            end
            local alphaSegments = 48
            for i = 0, alphaSegments - 1 do
                local alpha = 1 - (i / (alphaSegments - 1))
                local y0 = hueInnerY + math.floor(i * barInnerH / alphaSegments)
                local y1 = hueInnerY + math.floor((i + 1) * barInnerH / alphaSegments)
                local segH = math.max(1, y1 - y0)
                self:_square(alphaInnerX, y0, barInnerW, segH, widget.value, true, alpha, 0, z + 4)
            end
            self:_square(alphaX, svY, barW, svSize, Theme.Background, false, 1, 3, z + 5)
            self:_square(alphaX - 1, svY - 1, barW + 2, svSize + 2, Theme.Outline, false, 1, 3, z + 6)
            local alphaY = hueInnerY + clamp(widget.transparency or 0, 0, 1) * barInnerH
            self:_line(alphaX - 1, alphaY, alphaX + barW + 1, alphaY, Theme.Text, 1, z + 7)
        end
        local boxH = math.floor(20 * scale)
        local boxW = (info.w - pad * 2 - math.floor(8 * scale)) / 2
        local boxTextSize = 14
        local scaledBoxTextSize = math.floor(boxTextSize * scale + 0.5)
        local boxTextY = infoY + math.floor(boxH / 2) - math.floor(scaledBoxTextSize / 2)
        local hexBoxX = x + pad
        local rgbBoxX = x + pad + boxW + math.floor(8 * scale)
        local hexCenterX = hexBoxX + boxW / 2
        local rgbCenterX = rgbBoxX + boxW / 2
        local displayColor = Color3.fromHSV(widget.hue or 0, widget.sat or 0, widget.vib or 0)
        local displayHex = colorToHexAlpha(
            displayColor,
            widget.transparencyEnabled and widget.transparency or nil
        )
        local displayRgb = string.format(
            "%d, %d, %d",
            math.floor(clamp(displayColor.R * 255 + 0.5, 0, 255)),
            math.floor(clamp(displayColor.G * 255 + 0.5, 0, 255)),
            math.floor(clamp(displayColor.B * 255 + 0.5, 0, 255))
        )
        local hexHovered = self:_hover(hexBoxX, infoY, boxW, boxH, widget)
        local rgbHovered = self:_hover(rgbBoxX, infoY, boxW, boxH, widget)
        if hexHovered and self:_click(hexBoxX, infoY, boxW, boxH, widget) then
            local curEdit = widget._colorEdit
            if not curEdit or curEdit.mode ~= "hex" then
                if curEdit then self:_commitColorEdit(widget) end
                self:_beginColorEdit(widget, "hex", displayHex)
            end
            self:_claimInteraction(widget)
        elseif rgbHovered and self:_click(rgbBoxX, infoY, boxW, boxH, widget) then
            local curEdit = widget._colorEdit
            if not curEdit or curEdit.mode ~= "rgb" then
                if curEdit then self:_commitColorEdit(widget) end
                self:_beginColorEdit(widget, "rgb", displayRgb)
            end
            self:_claimInteraction(widget)
        elseif self.Mouse1Clicked and widget._colorEdit and self:_canInteract(widget) and self:_over(x, y, info.w, info.h) and not hexHovered and not rgbHovered then
            self:_commitColorEdit(widget)
            widget._colorEdit = nil
        end
        if hexHovered and self.Mouse2Clicked and setclipboard then
            pcall(setclipboard, tostring(displayHex))
            self:Notify(string.format("Copied hex %s to clipboard!", displayHex), "ColorPicker", 2)
            self.Mouse2Clicked = false
        elseif rgbHovered and self.Mouse2Clicked and setclipboard then
            pcall(setclipboard, tostring(displayRgb))
            self:Notify(string.format("Copied RGB %s to clipboard!", displayRgb), "ColorPicker", 2)
            self.Mouse2Clicked = false
        end
        local edit = widget._colorEdit
        local hexEditing, rgbEditing = edit and edit.mode == "hex", edit and edit.mode == "rgb"
        self:_square(hexBoxX, infoY, boxW, boxH, hexHovered and Theme.Surface or Theme.Main, true, 1, 3, z + 2)
        self:_square(hexBoxX, infoY, boxW, boxH, hexEditing and (edit.invalid and Theme.Red or Theme.Accent) or (hexHovered and Theme.Text or Theme.Outline), false, 1, 3, z + 3)
        if hexEditing then
            self:_renderTextInputValue(edit.value, "", hexBoxX + math.floor(6 * scale), boxTextY, boxW - math.floor(12 * scale), boxTextSize, true, false, z + 4, true, "center")
        else
        self:_text(
            fitTextToWidth(displayHex, boxW - math.floor(12 * scale), boxTextSize, Theme.Font),
            hexCenterX,
            boxTextY,
            hexHovered and Theme.Text or Theme.Muted,
            boxTextSize,
            Drawing.Fonts.SystemBold,
            true,
            true,
            z + 4
        )
        end
        self:_square(rgbBoxX, infoY, boxW, boxH, rgbHovered and Theme.Surface or Theme.Main, true, 1, 3, z + 2)
        self:_square(rgbBoxX, infoY, boxW, boxH, rgbEditing and (edit.invalid and Theme.Red or Theme.Accent) or (rgbHovered and Theme.Text or Theme.Outline), false, 1, 3, z + 3)
        if rgbEditing then
            self:_renderTextInputValue(edit.value, "", rgbBoxX + math.floor(6 * scale), boxTextY, boxW - math.floor(12 * scale), boxTextSize, true, false, z + 4, true, "center")
        else
        self:_text(
            fitTextToWidth(displayRgb, boxW - math.floor(12 * scale), boxTextSize, Theme.Font),
            rgbCenterX,
            boxTextY,
            rgbHovered and Theme.Text or Theme.Muted,
            boxTextSize,
            Drawing.Fonts.SystemBold,
            true,
            true,
            z + 4
        )
        end
        local insidePickerPopup = self:_over(x, y, info.w, info.h)
        local insidePickerSwatch
        if info.swatchX ~= nil then
            insidePickerSwatch = self:_over(info.swatchX, info.swatchY, info.swatchSize, info.swatchSize)
        else
            insidePickerSwatch = self:_over(x, y - math.floor(22 * scale), info.w, math.floor(22 * scale))
        end
        if self.Mouse1Clicked and self:_canInteract(widget) and not insidePickerPopup and not insidePickerSwatch then
            widget._colorEdit = nil
            self.ColorPickerTarget = nil
            self.ColorPickerDrag = nil
            self:_releaseInteraction(widget)
        end
    end

    function Window:_collectKeybindRows()
        local rows = {}
        local function push(widget)
            if widget.destroyed == true or widget.visible == false then
                return nil
            end
            if widget.type == "keybind" and (widget.noUI == true or widget.menuVisible == false) then return end
            if widget.type == "keybind" and widget.value and widget.value ~= 0 and widget.value ~= "None" and widget.value ~= "" then
                local keyName = TextManager:KeyName(widget.value)
                if keyName and keyName ~= "None" and keyName ~= "" then
                    local mode = tostring(widget.mode or "Hold")
                    local active = mode == "Always"
                        or (widget.syncToggleState == true and widget.parent ~= nil and widget.parent.value == true)
                        or (widget._state == true)
                    rows[#rows + 1] = {
                        text = TextManager:FormatKeybind(widget.value, widget.label or "Keybind", mode),
                        toggle = (mode == "Toggle") and Onyx.ShowToggleFrameInKeybinds,
                        checked = mode == "Always" or active,
                        widget = widget,
                    }
                end
            elseif (_isToggle(widget)) and widget.keybind and widget.keybind ~= 0 and widget.keybind ~= "None" and widget.keybind ~= "" then
                local keyName = TextManager:KeyName(widget.keybind)
                if keyName and keyName ~= "None" and keyName ~= "" then
                    rows[#rows + 1] = {
                        text = TextManager:FormatKeybind(widget.keybind, widget.label or "Toggle", "Toggle"),
                        toggle = true,
                        checked = widget.value == true,
                        widget = widget,
                    }
                end
            elseif widget.type == "sectiontabs" then
                for _, tab in ipairs(widget.tabs or {}) do
                    for _, child in ipairs(tab.widgets or {}) do
                        push(child)
                    end
                end
            end
            for _, addon in ipairs(widget.addons or {}) do
                push(addon)
            end
        end
        self:_visitSections(function(section)
            for _, widget in ipairs(section.widgets) do
                push(widget)
            end
        end)
        return rows
    end
    function Window:_renderKeybindMenu()
        if not self.ShowKeybindMenu then
            return nil
        end
        local scale = self:GetScale()
        local rows = self:_collectKeybindRows()
        local rowH = math.floor(20 * scale)
        local logicalWidth = self.KeybindMenuWidth or 260
        local width = math.floor(logicalWidth * scale)
        local dragH = math.floor(32 * scale)
        local height = dragH + math.floor(12 * scale) + math.max(#rows, 1) * rowH
        if self.KeybindMenuX == nil then
            local camera = workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize
            self.KeybindMenuX = 10
            self.KeybindMenuY = viewport and math.floor((viewport.Y - height) / 2) or 120
        end
        local x, y = self.KeybindMenuX, self.KeybindMenuY
        x, y = self:_clampToViewport(x, y, width, height, 8, true)
        local overDrag = self:_hover(x, y, width, dragH, "KeybindMenuDrag")
        if overDrag and self:_click(x, y, width, dragH, "KeybindMenuDrag") then
            self.KeybindMenuDrag = { offsetX = mouse.X - x, offsetY = mouse.Y - y }
            self:_claimInteraction("KeybindMenuDrag")
        end
        if self.KeybindMenuDrag and self.Mouse1Held then
            x = mouse.X - self.KeybindMenuDrag.offsetX
            y = mouse.Y - self.KeybindMenuDrag.offsetY
            x, y = self:_clampToViewport(x, y, width, height, 8, true)
            self.KeybindMenuX, self.KeybindMenuY = x, y
        elseif self.KeybindMenuDrag then
            self.KeybindMenuDrag = nil
            self:_releaseInteraction("KeybindMenuDrag")
        end
        self.KeybindMenuX, self.KeybindMenuY = x, y
        local kmZ = Layers.Floating
        self:_square(x, y, width, height, Theme.Topbar, true, 1, 4, kmZ)
        self:_square(x, y, width, height, Theme.SoftOutline, false, 1, 4, kmZ + 1)
        self:_text("Keybinds", x + math.floor(10 * scale), y + math.floor(10 * scale), Theme.Text, 14, Drawing.Fonts.SystemBold, false, true, kmZ + 2)
        self:_line(x + math.floor(4 * scale), y + dragH - math.floor(2 * scale), x + width - math.floor(4 * scale), y + dragH - math.floor(2 * scale), Theme.Outline, 1, kmZ + 2)
        if #rows == 0 then
            self:_text(
                    "No keybinds",
                x + math.floor(10 * scale),
                y + dragH + math.floor(4 * scale),
                Theme.DimText,
                14,
                Drawing.Fonts.SystemBold,
                false,
                true,
                kmZ + 2
            )
        else
            for i, row in ipairs(rows) do
                local ry = y + dragH + math.floor(4 * scale) + (i - 1) * rowH
                local textX = x + math.floor(10 * scale)
                local rowDisabled = row.widget and (row.widget.disabled == true
                    or (row.widget.parent and row.widget.parent.disabled == true))
                if row.toggle then
                    local cbX = x + math.floor(10 * scale)
                    local cbSize = math.floor(12 * scale)
                    local cbY = ry + math.floor((rowH - cbSize) / 2)
                    local rowKey = "keybindMenu.checkbox." .. tostring(i)
                    local checkboxBg = rowDisabled and Theme.Background or (row.checked and Theme.Surface or Theme.Main)
                    local checkboxOutline = rowDisabled and Theme.SoftOutline or (row.checked and Theme.Outline2 or Theme.Outline)
                    self:_square(cbX, cbY, cbSize, cbSize, checkboxBg, true, 1, 2, kmZ + 2)
                    self:_square(cbX, cbY, cbSize, cbSize, checkboxOutline, false, 1, 2, kmZ + 3)
                    if row.checked then
                        self:_drawIcon("check", cbX + math.floor(cbSize / 2), cbY + math.floor(cbSize / 2), math.floor(10 * scale), true, kmZ + 4)
                    end
                    if not rowDisabled and self:_click(cbX, cbY, cbSize, cbSize) then
                        local target = row.widget
                        if target and _isToggle(target) then
                            self:_flipWidget(target)
                        elseif target and target.type == "keybind" then
                            if target.mode == "Always" then target.mode = "Toggle" end
                            target._state = not target._state
                            if target.syncToggleState and target.parent and _isToggle(target.parent) then
                                target.parent.value = target._state
                                self:_syncToggleKeypickerAddons(target.parent)
                                _fire(target.parent, target._state)
                            end
                            safeCall(target.callback, target._state)
                        end
                        self.Mouse1Clicked = false
                    end
                    textX = x + math.floor(28 * scale)
                end
                local textColor = rowDisabled and Theme.DimText or (row.checked and Theme.Text or Theme.Muted)
                local scaledRowTextSize = math.floor(14 * scale + 0.5)
                self:_text(
                    fitTextToWidth(row.text, width - (textX - x) - math.floor(10 * scale), 14, Theme.Font),
                    textX,
                    ry + math.floor(rowH / 2) - math.floor(scaledRowTextSize / 2),
                    textColor,
                    14,
                    Drawing.Fonts.SystemBold,
                    false,
                    true,
                    kmZ + 2
                )
                if not rowDisabled and row.widget and row.widget.type == "keybind" and self.Mouse2Clicked and self:_hover(x, ry, width, rowH, row.widget) then
                    self:_openKeybindModePopup(row.widget, mouse.X, mouse.Y - math.floor(23 * scale), math.floor(80 * scale))
                end
            end
        end
    end
    function Window:_renderKeybindModePopup()
        local popup = self.KeybindModePopup
        local target = self.KeybindModeTarget
        if not popup or not target or target.disabled == true then
            if target then
                self:_releaseInteraction(target)
            end
            self.KeybindModePopup = nil
            self.KeybindModeTarget = nil
            return nil
        end
        local popupEnabled = target.popupEnabled
        if popupEnabled == nil then
            popupEnabled = true
        end
        if not popupEnabled then
            self:_releaseInteraction(target)
            self.KeybindModePopup = nil
            self.KeybindModeTarget = nil
            return nil
        end
        local scale = self:GetScale()
        local x, y, w, h, z = popup.x, popup.y, popup.w, popup.h, popup.z or 135
        local rowH = math.floor(20 * scale)
        local modes = target.popupModes or DefaultKeybindModePopupModes
        if #modes <= 0 then
            self:_releaseInteraction(target)
            self.KeybindModePopup = nil
            self.KeybindModeTarget = nil
            return nil
        end
        h = math.floor(6 * scale) + #modes * rowH
        popup.h = h
        x, y = self:_clampToViewport(x, y, w, h, 8, true)
        popup.x, popup.y = x, y
        if (self.Mouse1Clicked or self.Mouse2Clicked) and not self.BlockClicks and not self:_over(x, y, w, h) then
            self:_releaseInteraction(target)
            self.KeybindModePopup = nil
            self.KeybindModeTarget = nil
            self.Mouse1Clicked = false
            self.Mouse2Clicked = false
            return nil
        end
        self:_square(x, y, w, h, Theme.Background, true, 1, 3, z)
        self:_square(x, y, w, h, Theme.Outline, false, 1, 3, z + 1)
        for i, mode in ipairs(modes) do
            local ry = y + math.floor(3 * scale) + (i - 1) * rowH
            local selected = tostring(target.mode or "Hold") == mode
            if selected then
                self:_square(x + math.floor(3 * scale), ry, w - math.floor(6 * scale), rowH - 1, Theme.Surface2, true, 1, 2, z + 1)
            end
            if selected then
                self:_drawIcon("check", x + math.floor(12 * scale), ry + math.floor(rowH / 2), math.floor(10 * scale), true, z + 3)
            end
            local scaledModeTextSize = math.floor(14 * scale + 0.5)
            self:_text(mode, x + math.floor(22 * scale), ry + math.floor(rowH / 2) - math.floor(scaledModeTextSize / 2), selected and Theme.Text or Theme.Muted, 14, Drawing.Fonts.SystemBold, false, true, z + 3)
            if self:_click(x + math.floor(3 * scale), ry, w - math.floor(6 * scale), rowH - 1, target) then
                target.mode = mode
                local nextState = mode == "Always"
                target._state = nextState
                if target.syncToggleState == true and target.parent and _isToggle(target.parent) and target.parent.value ~= nextState then
                    target.parent.value = nextState
                    self:_syncToggleKeypickerAddons(target.parent)
                    _fire(target.parent, nextState)
                end
                _fire(target, nextState)
                self:_releaseInteraction(target)
                self.KeybindModePopup = nil
                self.KeybindModeTarget = nil
                self.Mouse1Clicked = false
                break
            end
        end
    end

    function Window:_renderDraggableLabels()
        local labels = self.DraggableLabels
        if not labels or #labels == 0 then return nil end
        local baseScale = self:GetScale()
        for _, label in ipairs(labels) do
            local scale = label.excludeScaling and 1 or baseScale
            local text = label.text or ""
            local hasIcon = label.icon and label.icon ~= "" and label.icon ~= false
            if (text ~= "" or hasIcon) and label.visible ~= false and not label.destroyed then
                local px, py = label.px or 100, label.py or 100
                local iconSize = hasIcon and math.floor(14 * scale) or 0
                local iconGap = (hasIcon and text ~= "") and math.floor(6 * scale) or 0
                local textW = text ~= "" and TextManager:Measure(tostring(text), 14, Theme.Font, scale) or 0
                local tw = iconSize + iconGap + textW + math.floor(20 * scale)
                local th = math.floor(28 * scale)
                local bgX = math.floor(px - tw / 2)
                local bgY = math.floor(py - th / 2)

                if label.dragging then
                    if self.Mouse1Held and not label.excludeDragging then
                        px = mouse.X - label.doffX
                        py = mouse.Y - label.doffY
                        label.px, label.py = px, py
                    else
                        label.dragging = false
                        self:_releaseInteraction(label)
                    end
                elseif not label.excludeDragging and self:_click(bgX, bgY, tw, th, label) then
                    label.dragging = true
                    label.doffX = mouse.X - px
                    label.doffY = mouse.Y - py
                    self:_claimInteraction(label)
                end

                bgX, bgY = self:_clampToViewport(math.floor((label.px or 100) - tw / 2), math.floor((label.py or 100) - th / 2), tw, th, 8, true)
                label.px, label.py = bgX + tw / 2, bgY + th / 2

                local dlZ = Layers.Floating + 6
                self:_drawDropShadow(bgX, bgY, tw, th, 4, dlZ)
                self:_square(bgX, bgY, tw, th, Theme.Topbar, true, 0.95, 4, dlZ)
                self:_square(bgX, bgY, tw, th, Theme.SoftOutline, false, 1, 4, dlZ + 1)
                local textSize = 14
                local scaledTextSize = math.floor(textSize * scale + 0.5)
                local textY = bgY + math.floor(th / 2) - math.floor(scaledTextSize / 2)
                local startX = bgX + math.floor(10 * scale)
                if hasIcon then
                    if label.iconPosition == "Right" then
                        if text ~= "" then
                            self:_text(tostring(text), startX, textY, Theme.Text, textSize, Theme.Font, false, true, dlZ + 2, scale)
                        end
                        self:_drawIcon(label.icon, startX + textW + iconGap + math.floor(iconSize * 0.5), bgY + math.floor(th * 0.5), iconSize, true, dlZ + 2)
                    else
                        self:_drawIcon(label.icon, startX + math.floor(iconSize * 0.5), bgY + math.floor(th * 0.5), iconSize, true, dlZ + 2)
                        if text ~= "" then
                            self:_text(tostring(text), startX + iconSize + iconGap, textY, Theme.Text, textSize, Theme.Font, false, true, dlZ + 2, scale)
                        end
                    end
                else
                    self:_text(tostring(text), startX, textY, Theme.Text, textSize, Theme.Font, false, true, dlZ + 2, scale)
                end
            end
        end
    end

    function Window:_renderDraggableButtons()
        local baseScale = self:GetScale()
        for _, button in ipairs(self.DraggableButtons) do
            if button.visible ~= false and not button.destroyed then
                local scale = button.excludeScaling and 1 or baseScale
                local text = tostring(button.text or "")
                local hasText = text ~= ""
                local hasIcon = button.icon and button.icon ~= "" and button.icon ~= false
                local iconSize = hasIcon and math.floor((button.iconSize or 16) * scale) or 0
                local iconGap = (hasIcon and hasText) and math.floor(6 * scale) or 0
                local textSize = 14
                local scaledTextSize = math.floor(textSize * scale + 0.5)
                local textW = hasText and TextManager:Measure(text, textSize, Theme.Font, scale) or 0
                local contentW = (hasIcon and iconSize or 0) + iconGap + textW
                local width
                local height = hasIcon and not hasText and math.max(math.floor(30 * scale), iconSize + math.floor(12 * scale)) or math.floor(30 * scale)
                if hasIcon and not hasText then
                    width = height
                else
                    width = contentW + math.floor(20 * scale)
                end
                local x = math.floor((button.px or 100) - width / 2)
                local y = math.floor((button.py or 140) - height / 2)
                if button.pressed then
                    if self.Mouse1Held then
                        if not button.excludeDragging then
                            local dx = mouse.X - button.pressX
                            local dy = mouse.Y - button.pressY
                            if math.abs(dx) + math.abs(dy) > 4 then button.moved = true end
                            if button.moved then
                                button.px = mouse.X - button.doffX
                                button.py = mouse.Y - button.doffY
                            end
                        end
                    else
                        button.pressed = false
                        self:_releaseInteraction(button)
                        if not button.moved and type(button.callback) == "function" then pcall(button.callback, button) end
                    end
                elseif self:_click(x, y, width, height, button) then
                    button.pressed = true
                    button.moved = false
                    button.pressX = mouse.X
                    button.pressY = mouse.Y
                    button.doffX = mouse.X - button.px
                    button.doffY = mouse.Y - button.py
                    self:_claimInteraction(button)
                end
                x, y = self:_clampToViewport(math.floor((button.px or 100) - width / 2), math.floor((button.py or 140) - height / 2), width, height, 8, true)
                button.px, button.py = x + width / 2, y + height / 2
                local active = button.pressed or self:_hover(x, y, width, height, button)
                local dbZ = Layers.Floating + 10
                self:_drawDropShadow(x, y, width, height, 5, dbZ)
                self:_square(x, y, width, height, active and Theme.Surface2 or Theme.Topbar, true, 0.95, 5, dbZ)
                self:_square(x, y, width, height, active and (Theme.Accent or Theme.Text) or Theme.SoftOutline, false, 1, 5, dbZ + 1)
                local textY = y + math.floor(height / 2) - math.floor(scaledTextSize / 2)
                if hasIcon and not hasText then
                    local iconX = x + math.floor(width / 2)
                    self:_drawIcon(button.icon, iconX, y + height / 2, iconSize, active, dbZ + 2)
                elseif hasIcon and hasText then
                    local startContentX = x + math.floor((width - contentW) / 2)
                    if button.iconPosition == "Right" then
                        self:_text(text, startContentX, textY, Theme.Text, textSize, Theme.Font, false, true, dbZ + 2, scale)
                        local iconX = startContentX + textW + iconGap + math.floor(iconSize / 2)
                        self:_drawIcon(button.icon, iconX, y + height / 2, iconSize, active, dbZ + 2)
                    else
                        local iconX = startContentX + math.floor(iconSize / 2)
                        self:_drawIcon(button.icon, iconX, y + height / 2, iconSize, active, dbZ + 2)
                        local textX = startContentX + iconSize + iconGap
                        self:_text(text, textX, textY, Theme.Text, textSize, Theme.Font, false, true, dbZ + 2, scale)
                    end
                elseif hasText then
                    local startContentX = x + math.floor((width - contentW) / 2)
                    self:_text(text, startContentX, textY, Theme.Text, textSize, Theme.Font, false, true, dbZ + 2, scale)
                end
            end
        end
    end

    function Window:_renderDraggableMenus()
        local scale = self:GetScale()
        for _, menu in ipairs(self.DraggableMenus) do
            if menu.visible ~= false and not menu.destroyed then
                local width = math.floor((menu.width or 220) * scale)
                local rowHeight = math.floor(25 * scale)
                local headerHeight = math.floor(30 * scale)
                local height = headerHeight + math.floor(8 * scale) + #menu.items * rowHeight
                local x = math.floor(menu.x or 130)
                local y = math.floor(menu.y or 180)
                if menu.dragging then
                    if self.Mouse1Held then
                        menu.x = mouse.X - menu.doffX
                        menu.y = mouse.Y - menu.doffY
                    else
                        menu.dragging = false
                        self:_releaseInteraction(menu)
                    end
                elseif self:_click(x, y, width, headerHeight, menu) then
                    menu.dragging = true
                    menu.doffX = mouse.X - x
                    menu.doffY = mouse.Y - y
                    self:_claimInteraction(menu)
                end
                x, y = self:_clampToViewport(math.floor(menu.x or 130), math.floor(menu.y or 180), width, height, 8, true)
                menu.x, menu.y = x, y
                local dmZ = Layers.Floating + 14
                self:_drawDropShadow(x, y, width, height, 6, dmZ)
                self:_square(x, y, width, height, Theme.Background, true, 0.96, 6, dmZ)
                self:_square(x, y, width, height, Theme.Outline, false, 1, 6, dmZ + 1)
                self:_square(x, y, width, headerHeight, Theme.Topbar, true, 1, 6, dmZ + 2)
                self:_text(tostring(menu.title or "Menu"), x + math.floor(10 * scale), y + math.floor(8 * scale), Theme.Text, 14, Drawing.Fonts.SystemBold, false, true, dmZ + 3)
                for index, item in ipairs(menu.items) do
                    if item.visible ~= false and not item.destroyed then
                        local rowY = y + headerHeight + math.floor(4 * scale) + (index - 1) * rowHeight
                        local hovered = self:_hover(x + 4, rowY, width - 8, rowHeight, item)
                        if item.kind == "button" and hovered then
                            self:_square(x + 4, rowY, width - 8, rowHeight, Theme.PopupHover, true, 1, 3, dmZ + 2)
                            if self:_click(x + 4, rowY, width - 8, rowHeight, item) and type(item.callback) == "function" then pcall(item.callback, item, menu) end
                        end
                        self:_text(tostring(item.text or ""), x + math.floor(10 * scale), rowY + math.floor(6 * scale), item.kind == "value" and Theme.Muted or Theme.Text, 13, Drawing.Fonts.SystemBold, false, true, dmZ + 3)
                    end
                end
            end
        end
    end

    function Window:_renderWatermark()
        local wm = self.Watermark
        if not wm or wm.visible ~= true or not wm.text or wm.text == "" then
            return nil
        end
        local scale = self:GetScale()
        local text = tostring(wm.text)
        local textSize = 13
        local tw = estimateTextWidth(text, textSize, Drawing.Fonts.SystemBold) + math.floor(24 * scale)
        local th = math.floor(24 * scale)
        local px = wm.px or 20
        local py = wm.py or 20
        px, py = self:_clampToViewport(px, py, tw, th, 8, true)
        wm.px, wm.py = px, py

        if wm.dragging then
            if self.Mouse1Held then
                wm.px = mouse.X - wm.doffX
                wm.py = mouse.Y - wm.doffY
                px, py = self:_clampToViewport(wm.px, wm.py, tw, th, 8, true)
                wm.px, wm.py = px, py
            else
                wm.dragging = false
                self:_releaseInteraction("Watermark")
            end
        elseif self:_click(px, py, tw, th, "Watermark") then
            wm.dragging = true
            wm.doffX = mouse.X - px
            wm.doffY = mouse.Y - py
            self:_claimInteraction("Watermark")
        end

        local z = Layers.Floating + 20
        self:_drawDropShadow(px, py, tw, th, 3, z)
        self:_square(px, py, tw, th, Theme.Topbar, true, 0.95, 3, z)
        self:_square(px, py, tw, th, Theme.SoftOutline, false, 1, 3, z + 1)
        self:_line(px, py, px + tw, py, Theme.Accent, 2, z + 2)
        local scaledTextSize = math.floor(textSize * scale + 0.5)
        local curX = px + math.floor(12 * scale)
        local textY = py + math.floor(th / 2) - math.floor(scaledTextSize / 2)

        if wm.tokens and #wm.tokens > 1 then
            for idx, token in ipairs(wm.tokens) do
                local tokenStr = tostring(token)
                local col = idx == 1 and Theme.Accent or Theme.Text
                self:_text(tokenStr, curX, textY, col, textSize, Drawing.Fonts.SystemBold, false, true, z + 3)
                curX = curX + estimateTextWidth(tokenStr, textSize, Drawing.Fonts.SystemBold)
                if idx < #wm.tokens then
                    self:_text(" | ", curX, textY, Theme.Muted, textSize, Drawing.Fonts.SystemBold, false, true, z + 3)
                    curX = curX + estimateTextWidth(" | ", textSize, Drawing.Fonts.SystemBold)
                end
            end
        else
            self:_text(
                text,
                curX,
                textY,
                Theme.Text,
                textSize,
                Drawing.Fonts.SystemBold,
                false,
                true,
                z + 3
            )
        end
    end

    function Window:_renderProfileCard(x, y, h, sidebarW, bottomH, scale, chromeZ)
        local prof = self.Profile
        if type(prof) ~= "table" or prof.Enabled ~= true then
            return
        end
        local lp = Players and Players.LocalPlayer
        local displayName = prof.DisplayName or (lp and lp.DisplayName and lp.DisplayName ~= "" and lp.DisplayName) or (lp and lp.Name) or ""
        local handle = prof.Handle or (lp and lp.Name and ("@" .. lp.Name)) or ""

        if prof.Avatar ~= false and not self._profileAvatarRequested and self:_imageRetryReady(self._profileAvatarRetry, os.clock()) then
            local url
            if type(prof.Avatar) == "string" and prof.Avatar ~= "" then
                url = imageUrl(prof.Avatar)
            elseif type(prof.Avatar) == "number" and prof.Avatar > 0 then
                url = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. tostring(prof.Avatar) .. "&size=150x150&format=Png&isCircular=true"
            elseif lp and lp.UserId and lp.UserId > 0 then
                url = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. tostring(lp.UserId) .. "&size=150x150&format=Png&isCircular=true"
            end
            if url then
                self._profileAvatarRequested = true
                local reqId = (self._profileAvatarRequestId or 0) + 1
                self._profileAvatarRequestId = reqId
                RequestImage(url, function(data)
                    if self._profileAvatarRequestId == reqId and not self.Destroyed then
                        self._profileAvatarData = data
                        self._profileAvatarRetry = nil
                    end
                end, function()
                    if self._profileAvatarRequestId == reqId then
                        self._profileAvatarRetry = self:_nextImageRetry(self._profileAvatarRetry, os.clock())
                        self._profileAvatarRequested = self._profileAvatarRetry.tries >= 3
                    end
                end)
            end
        end

        local pad = math.floor(6 * scale)
        local cardH = math.floor(42 * scale)
        local cardW = sidebarW - pad * 2
        local cardX = x + pad
        local cardY = y + h - bottomH - cardH - pad
        local hovered = self:_hover(cardX, cardY, cardW, cardH, "ProfileCard")
        local cardBg = hovered and Theme.Surface2 or Theme.Main
        self:_square(cardX, cardY, cardW, cardH, cardBg, true, 1, 4, chromeZ + 3)
        self:_square(cardX, cardY, cardW, cardH, Theme.Outline, false, 1, 4, chromeZ + 4)

        local avSize = math.floor(26 * scale)
        local avX = self.Compact and (cardX + math.floor((cardW - avSize) * 0.5)) or (cardX + math.floor(7 * scale))
        local avY = cardY + math.floor((cardH - avSize) * 0.5)
        local avRadius = math.floor(avSize * 0.5)
        self:_square(avX, avY, avSize, avSize, Theme.Background, true, 1, avRadius, chromeZ + 4)
        if prof.Avatar ~= false and self._profileAvatarData and self._profileAvatarData ~= "" then
            self:_image(self._profileAvatarData, avX, avY, avSize, avSize, avRadius, chromeZ + 5, 1)
        elseif displayName ~= "" then
            self:_text(string.sub(displayName, 1, 1):upper(), avX + math.floor(avSize * 0.35), avY + math.floor(6 * scale), Theme.Text, 13, Drawing.Fonts.SystemBold, false, false, chromeZ + 5)
        end
        self:_square(avX, avY, avSize, avSize, hovered and Theme.Outline2 or Theme.Outline, false, 1, avRadius, chromeZ + 6)

        if not self.Compact then
            local tx = avX + avSize + math.floor(8 * scale)
            local maxTW = math.max(30, cardW - avSize - math.floor(22 * scale))
            self:_text(fitTextToWidth(displayName, maxTW, 13, Theme.Font), tx, cardY + math.floor(7 * scale), Theme.Text, 13, Theme.Font, false, false, chromeZ + 5)
            self:_text(fitTextToWidth(handle, maxTW, 11, Theme.Font), tx, cardY + math.floor(22 * scale), Theme.Muted, 11, Theme.Font, false, false, chromeZ + 5)
        end

        if self:_click(cardX, cardY, cardW, cardH, "ProfileCard") then
            if type(prof.Callback) == "function" then
                safeCall(prof.Callback)
            end
            if prof.Popover ~= false then
                self._profilePopoverOpen = not self._profilePopoverOpen
            end
        elseif self.Mouse1Clicked and self._profilePopoverOpen then
            local pr = self._profilePopoverRect
            if not hovered and (not pr or not self:_over(pr.x, pr.y, pr.w, pr.h)) then
                self._profilePopoverOpen = false
            end
        end

        if prof.Popover ~= false and self._profilePopoverOpen then
            local rows = {}
            if prof.ShowDate == true and os.date then rows[#rows + 1] = { "Date", os.date("%d/%m/%Y") } end
            if prof.ShowTime == true and os.date then rows[#rows + 1] = { "Time", os.date("%H:%M:%S") } end
            if prof.ShowUptime ~= false then
                local up = math.max(0, math.floor(os.clock() - (self._startTime or os.clock())))
                rows[#rows + 1] = { "Uptime", string.format("%02d:%02d:%02d", math.floor(up / 3600), math.floor((up % 3600) / 60), up % 60) }
            end
            if prof.ShowFPS == true then
                local fps = math.max(1, math.floor(1 / math.max(0.001, self._dt or 0.016) + 0.5))
                rows[#rows + 1] = { "FPS", tostring(fps) }
            end
            for _, f in ipairs(prof.Fields or {}) do
                rows[#rows + 1] = { tostring(f.Label or ""), tostring(f.Value or "") }
            end
            local pPad = math.floor(8 * scale)
            local rowH = math.floor(17 * scale)
            local headerH = math.floor(42 * scale)
            local popW = math.max(cardW, math.floor(188 * scale))
            local popH = headerH + math.floor(12 * scale) + (#rows * rowH)
            local popX, popY = self:_clampToViewport(cardX, cardY - popH - math.floor(6 * scale), popW, popH, 8, true)
            local pr = self._profilePopoverRect
            pr.x, pr.y, pr.w, pr.h = popX, popY, popW, popH
            if self.Mouse1Clicked and self:_canInteract("ProfileCard") and self:_over(popX, popY, popW, popH) then
                self.Mouse1Clicked = false
            end
            local pz = Layers.Popup + 10
            self:_square(popX, popY, popW, popH, Theme.Main, true, 1, 4, pz)
            self:_square(popX, popY, popW, popH, Theme.Outline, false, 1, 4, pz + 1)
            local tagCfg = prof.Tag
            local tagStr = type(tagCfg) == "table" and tagCfg.Text or (type(tagCfg) == "string" and tagCfg ~= "" and tagCfg or nil)
            local tagW = tagStr and (estimateTextWidth(tagStr, 11, Theme.Font) + math.floor(12 * scale)) or 0
            local nameMaxW = popW - pPad * 2 - (tagW > 0 and (tagW + math.floor(6 * scale)) or 0)
            self:_text(fitTextToWidth(displayName, nameMaxW, 13, Theme.Font), popX + pPad, popY + pPad, Theme.Text, 13, Drawing.Fonts.SystemBold, false, false, pz + 2)
            self:_text(fitTextToWidth(handle, popW - pPad * 2, 11, Theme.Font), popX + pPad, popY + math.floor(23 * scale), Theme.Muted, 11, Drawing.Fonts.SystemBold, false, false, pz + 2)
            if tagStr then
                local tagH = math.floor(18 * scale)
                local tagCol = (type(tagCfg) == "table" and tagCfg.Color) or Theme.Accent
                local tagTxtCol = (type(tagCfg) == "table" and tagCfg.TextColor) or whiteColor
                local tagX = popX + popW - tagW - pPad
                local tagY = popY + pPad
                self:_square(tagX, tagY, tagW, tagH, tagCol, true, 1, 4, pz + 2)
                self:_text(tagStr, tagX + math.floor(6 * scale), tagY + math.floor(3 * scale), tagTxtCol, 11, Drawing.Fonts.SystemBold, false, false, pz + 3)
            end
            self:_line(popX + pPad, popY + headerH, popX + popW - pPad, popY + headerH, Theme.Outline, 1, pz + 2)
            local ry = popY + headerH + math.floor(6 * scale)
            for _, r in ipairs(rows) do
                self:_text(r[1], popX + pPad, ry, Theme.Muted, 11, Drawing.Fonts.SystemBold, false, false, pz + 2)
                local vw = estimateTextWidth(r[2], 11, Theme.Font)
                self:_text(r[2], popX + popW - vw - pPad, ry, Theme.Text, 11, Drawing.Fonts.SystemBold, false, false, pz + 2)
                ry = ry + rowH
            end
        end
    end

    function Window:_renderTooltip()
        local text = self.TooltipText
        if not text or text == "" or self.Mouse1Held then
            return nil
        end
        local scale = self:GetScale()
        local pad = math.floor(6 * scale)
        local maxTextW = math.floor(220 * scale)
        local lineH = math.floor(14 * scale)
        local textSize = math.floor(14 * scale + 0.5)
        local lines = wrapTextLines(text, maxTextW, 14, 8, Theme.Font)
        local w = math.floor(widestLineWidth(lines, 14, Theme.Font) + pad * 2 + math.floor(26 * scale))
        local h = pad * 2 + #lines * lineH
        local x, y = self:_placeNearMouse(w, h, math.floor(12 * scale), math.floor(14 * scale), 8, true)
        self:_square(x, y, w, h, Theme.Background, true, 1, 3, Layers.Tooltip)
        self:_square(x, y, w, h, Theme.SoftOutline, false, 1, 3, Layers.Tooltip + 1)
        for i, line in ipairs(lines) do
            self:_text(
                fitTextToWidth(line, w - math.floor(10 * scale), 14, Drawing.Fonts.SystemBold),
                x + math.floor(5 * scale),
                y + pad + (i - 1) * lineH + math.floor((lineH - textSize) / 2),
                Theme.Text,
                14,
                Drawing.Fonts.SystemBold,
                false,
                false,
                Layers.Tooltip + 2
            )
        end
    end

    function Window:GetScale()
        return clamp((self.DPIScale or 100) / 100, 0.5, 2.5)
    end

    function Window:_windowLayout(x, y, w, h, scale)
        local sidebarW = math.floor((self.Compact and 72 or self.SidebarWidth or 200) * scale)
        local topH = math.floor(48 * scale)
        local bottomH = math.floor(20 * scale)
        local pad = math.floor(8 * scale)
        local searchH = topH - pad * 2
        local dragBox = searchH
        local dragMargin = pad
        local dragBoxX = x + w - dragMargin - dragBox
        local dragBoxY = y + pad
        local searchGap = pad
        local searchX = x + sidebarW + searchGap
        local searchY = y + pad
        local searchW = math.max(0, dragBoxX - searchGap - searchX)
        local out = self._layout
        out.sidebarW = sidebarW
        out.topH = topH
        out.bottomH = bottomH
        out.dragSize = math.floor(28 * scale)
        out.dragX = dragBoxX + dragBox / 2
        out.dragY = dragBoxY + dragBox / 2
        out.searchX = searchX
        out.searchY = searchY
        out.searchW = searchW
        out.searchH = searchH
        out.searchVisible = self.ShowSearch and searchW > 40
        return out
    end

    function Window:_render()
        if not self.Running or self.Destroyed then
            return nil
        end
        self._searchBypass = nil
        if self._lastSearchText ~= self.SearchText then
            self._lastSearchText = self.SearchText
            Onyx.SearchText = self.SearchText
            Onyx.Searching = self.SearchText:find("%S") ~= nil and (Onyx.GlobalSearch or not (self.ActiveTab and self.ActiveTab.IsKeyTab))
            self:_selectSearchTab()
        end
        self:_resetPool()
        local renderNow = os.clock()
        if self._lastRenderTime then
            local dt = renderNow - self._lastRenderTime
            if dt > 0 and dt < 1 then
                self._dt = dt
            end
        end
        self._lastRenderTime = renderNow
        self._renderingMainWindow = false
        self.BlockClicks = false
        self.TooltipText = nil
        local modal = self:_topDialog()
        self.ModalOwner = modal
        local mouseOverNotif = false
        if not modal and self.Notifications then
            for _, notif in ipairs(self.Notifications) do
                local hb = notif.hitbox
                if hb and self:_over(hb.x, hb.y, hb.w, hb.h) then
                    mouseOverNotif = true
                    break
                end
            end
        end
        self._mouseOverNotification = mouseOverNotif
        if modal then
            self.InputFocus = modal
        elseif self.InputFocus and self.InputFocus.closed then
            self.InputFocus = nil
        end
        if not self.Open then
            self:_renderKeybindMenu()
            self:_renderKeybindModePopup()
            self:_renderDraggableLabels()
            self:_renderDraggableButtons()
            self:_renderDraggableMenus()
            self:_renderWatermark()
            NotificationManager:RenderNotifications(self)
            self:_renderTooltip()
            Onyx.DialogManager:RenderDialogs(self)
            renderLoadingOverlay(self)
            self:_hideUnused()
            return nil
        end
        self._renderingMainWindow = true
        local x, y = self.Position.X, self.Position.Y
        local w, h = self.Size.X, self.Size.Y
        local prevX, prevY, prevW, prevH = x, y, w, h
        local scale = self:GetScale()
        self._scaleChanged = self._lastScale ~= nil and self._lastScale ~= scale
        self._lastScale = scale
        local layout = self:_windowLayout(x, y, w, h, scale)
        local sidebarW = layout.sidebarW
        local topH = layout.topH
        local bottomH = layout.bottomH
        local dragSize = layout.dragSize
        local dragX = layout.dragX
        local dragY = layout.dragY
        local searchX = layout.searchX
        local searchY = layout.searchY
        local searchW = layout.searchW
        local searchH = layout.searchH
        local searchVisible = layout.searchVisible
        if searchVisible then
            local sh = self._searchHitbox
            sh.x, sh.y, sh.w, sh.h = searchX, searchY, searchW, searchH
            self.SearchHitbox = sh
        else
            self.SearchHitbox = nil
        end
        self:_consumeOutsideFloatingClick()
        self._renderingMainWindow = false
        self:_renderPoppedOutSections()
        self._renderingMainWindow = true
        local overSearch = searchVisible and self:_over(searchX, searchY, searchW, searchH)
        if self:_click(x, y, w, topH, "WindowDrag") and not overSearch then
            self.DragOffset = Vector2.new(mouse.X - x, mouse.Y - y)
            self:_claimInteraction("WindowDrag")
        end
        if self.DragOffset and self.Mouse1Held then
            local margin = self.SnapMargin or 8
            local nx, ny = self:_clampToViewport(mouse.X - self.DragOffset.X, mouse.Y - self.DragOffset.Y, w, h, margin, true)
            if self.Snapping == true then
                local cam = workspace and workspace.CurrentCamera
                local vp = cam and cam.ViewportSize
                if vp and vp.X > 0 and vp.Y > 0 then
                    local snap = math.max(0, tonumber(self.SnapDistance) or 16)
                    local minX = margin
                    local maxX = math.max(minX, vp.X - w - margin)
                    local minY = self.SnapAvoidCoreGui and math.max(36, margin) or margin
                    local maxY = math.max(minY, vp.Y - h - margin)
                    if math.abs(nx - minX) <= snap then nx = minX
                    elseif math.abs(nx - maxX) <= snap then nx = maxX end
                    if math.abs(ny - minY) <= snap then ny = minY
                    elseif math.abs(ny - maxY) <= snap then ny = maxY end
                end
            end
            self.Position = Vector2.new(nx, ny)
            x, y = nx, ny
        elseif self.DragOffset then
            self.DragOffset = nil
            self:_releaseInteraction("WindowDrag")
        end
        if self.Resizable then
            local resizeHitW = math.floor(28 * scale)
            local resizeHitH = bottomH
            local resizeX = x + w - resizeHitW
            local resizeY = y + h - resizeHitH
            if self:_focusClick(resizeX, resizeY, resizeHitW, resizeHitH, "WindowResize") then
                self.ResizeOffset = Vector2.new(x + w - mouse.X, y + h - mouse.Y)
                self:_claimInteraction("WindowResize")
                self.Mouse1Clicked = false
            end
            if self.ResizeOffset and self.Mouse1Held then
                local minSizeX = math.floor((self.MinSize and self.MinSize.X or 480) * scale)
                local minSizeY = math.floor((self.MinSize and self.MinSize.Y or 360) * scale)
                local nextW = math.max(minSizeX, mouse.X - x + self.ResizeOffset.X)
                local nextH = math.max(minSizeY, mouse.Y - y + self.ResizeOffset.Y)
                self.Size = Vector2.new(math.floor(nextW + 0.5), math.floor(nextH + 0.5))
                local dpiScale = clamp((self.DPIScale or 100) / 100, 0.5, 2.5)
                self.LogicalSize = Vector2.new(self.Size.X / dpiScale, self.Size.Y / dpiScale)
                w, h = self.Size.X, self.Size.Y
            elseif self.ResizeOffset then
                self.ResizeOffset = nil
                self:_releaseInteraction("WindowResize")
            end
        end

        if x ~= prevX or y ~= prevY or w ~= prevW or h ~= prevH then
            layout = self:_windowLayout(x, y, w, h, scale)
            sidebarW = layout.sidebarW
            topH = layout.topH
            bottomH = layout.bottomH
            dragSize = layout.dragSize
            dragX = layout.dragX
            dragY = layout.dragY
            searchX = layout.searchX
            searchY = layout.searchY
            searchW = layout.searchW
            searchH = layout.searchH
            searchVisible = layout.searchVisible
            if searchVisible then
            local sh = self._searchHitbox
            sh.x, sh.y, sh.w, sh.h = searchX, searchY, searchW, searchH
            self.SearchHitbox = sh
        else
            self.SearchHitbox = nil
        end
        end

        local maxWindowCorner = math.max(0, math.floor(bottomH / 2))
        local windowCorner =
            math.min(maxWindowCorner, math.max(0, math.floor(self._cornerRadius or Onyx.CornerRadius or 0)))
        self:_drawDropShadow(x, y, w, h, windowCorner, 1)
        self:_square(x - 1, y - 1, w + 2, h + 2, Theme.SoftOutline, true, 1, windowCorner, 1)
        self:_square(x, y, w, h, Theme.Background, true, 1, windowCorner, 2)
        self:_square(x, y, w, h, Theme.SoftOutline, false, 1, windowCorner, 3)
        self:_square(x, y + topH, sidebarW, h - topH - bottomH, Theme.Sidebar, true, 1, 0, 4)
        self:_square(
            x + sidebarW + 1,
            y + topH + 1,
            w - sidebarW - 2,
            h - topH - bottomH - 2,
            Theme.Background,
            true,
            1,
            0,
            4
        )
        if self.BackgroundImageData then
            self:_image(self.BackgroundImageData, x + sidebarW + 1, y + topH + 1,
                w - sidebarW - 2, h - topH - bottomH - 2, 0, 5, 0.25)
        end
        local tabEntryH = math.floor(40 * scale)
        local subTabEntryH = math.floor(30 * scale)
        local hasProfile = type(self.Profile) == "table" and self.Profile.Enabled == true
        local maxTabBottom = y + h - bottomH - (hasProfile and math.floor(52 * scale) or 0)
        local overProfilePopover = self._profilePopoverOpen
            and self._profilePopoverRect
            and self:_over(self._profilePopoverRect.x, self._profilePopoverRect.y, self._profilePopoverRect.w, self._profilePopoverRect.h)
        local tabY = y + topH
        for _, tab in ipairs(self.Tabs) do
            if tabY + tabEntryH > maxTabBottom then break end
            if not overProfilePopover and self:_click(x, tabY, sidebarW, tabEntryH) then
                if tab.HasSubTabs and #tab.SubTabs > 0 then
                    local childActive = (self.ActiveTab == tab) or (self.ActiveTab and self.ActiveTab.ParentTab == tab)
                    if childActive then
                        tab.SubTabExpanded = not tab.SubTabExpanded
                    else
                        tab.SubTabExpanded = true
                        local target = tab.ActiveSubTab or tab.SubTabs[1]
                        target:Select()
                    end
                else
                    tab:Select()
                end
            end
            tabY = tabY + tabEntryH
            if tab.HasSubTabs and tab.SubTabExpanded ~= false and not self.Compact then
                for _, sub in ipairs(tab.SubTabs) do
                    if tabY + subTabEntryH > maxTabBottom then break end
                    if not overProfilePopover and self:_click(x, tabY, sidebarW, subTabEntryH) then
                        sub:Select()
                    end
                    tabY = tabY + subTabEntryH
                end
            end
        end
        local chromeZ = 88
        self:_square(x, y, w, topH, Theme.Topbar, true, 1, windowCorner, chromeZ)
        if windowCorner > 0 then
            self:_square(x, y + topH - windowCorner, w, windowCorner, Theme.Topbar, true, 1, 0, chromeZ)
        end
        self:_square(x, y + topH, sidebarW, h - topH - bottomH, Theme.Sidebar, true, 1, 0, chromeZ)
        self:_line(x, y + topH, x + w, y + topH, Theme.Outline, 1, chromeZ + 3)
        self:_line(x + sidebarW, y, x + sidebarW, y + h - bottomH - 1, Theme.Outline, 1, chromeZ + 1)
        self:_square(x, y + h - bottomH, w, bottomH, Theme.Bottombar, true, 1, windowCorner, chromeZ + 1)
        if windowCorner > 0 then
            self:_square(x, y + h - bottomH, w, windowCorner, Theme.Bottombar, true, 1, 0, chromeZ + 1)
        end
        self:_line(x, y + h - bottomH, x + w, y + h - bottomH, Theme.BottombarBorder, 1, chromeZ + 2)
        local footerTextSize = 14
        local scaledFooterTextSize = math.floor(footerTextSize * scale + 0.5)
        local footerText = fitTextToWidth(self.Footer or "", w - math.floor(10 * scale), footerTextSize, Drawing.Fonts.SystemBold)
        local footerX = x + math.floor((w - estimateTextWidth(footerText, footerTextSize, Drawing.Fonts.SystemBold)) / 2)
        self:_text(
            footerText,
            footerX,
                y + h - bottomH + math.floor((bottomH - scaledFooterTextSize) / 2),
            Theme.FooterText,
            footerTextSize,
            Drawing.Fonts.SystemBold,
            false,
            true,
            chromeZ + 4
        )
        if self.Resizable then
            self:_drawIcon(
                "move-diagonal-2",
                x + w - math.floor(11 * scale),
                y + h - math.floor(bottomH / 2),
                math.floor(12 * scale),
                self.ResizeOffset ~= nil,
                chromeZ + 5
            )
        end
        local isLight = windowHelpers.isLightTheme()
        local wordmarkData = not self.Compact and ((isLight and self.WordmarkDarkData) or self.WordmarkData) or nil
        if wordmarkData and wordmarkData ~= "" then
            local nw = (isLight and self.WordmarkDarkData and self.WordmarkDarkNativeW) or self.WordmarkNativeW
            local nh = (isLight and self.WordmarkDarkData and self.WordmarkDarkNativeH) or self.WordmarkNativeH
            local wmMaxW = math.floor(sidebarW * 0.62)
            local wmMaxH = math.floor(topH * 0.52)
            local wmW, wmH = wmMaxW, wmMaxH
            if nw and nh and nw > 0 and nh > 0 then
                wmH = math.floor(wmW * nh / nw)
                if wmH > wmMaxH then
                    wmH = wmMaxH
                    wmW = math.floor(wmH * nw / nh)
                end
            end
            self:_image(wordmarkData, x + math.floor((sidebarW - wmW) / 2), y + math.floor((topH - wmH) / 2), wmW, wmH, 0, chromeZ + 4, 0.9)
        else
        local chromeTitleSize = 20
        local scaledChromeTitleSize = math.floor(chromeTitleSize * scale + 0.5)
        local iconMax = math.floor(30 * scale)
        local iconW, iconH = 0, 0
        if self.IconName then
            local target = math.min(math.floor((self.IconSize or 20) * scale), iconMax)
            iconW, iconH = target, target
        elseif self.IconReady and self.IconData then
            local nativeW, nativeH = self.IconNativeW, self.IconNativeH
            local target = math.min(math.floor((self.IconSize or 30) * scale), iconMax)
            if nativeW and nativeH and nativeW > 0 and nativeH > 0 then
                local aspect = nativeW / nativeH
                if aspect >= 1 then
                    iconW = target
                    iconH = math.max(1, math.floor(iconW / aspect))
                else
                    iconH = target
                    iconW = math.max(1, math.floor(iconH * aspect))
                end
            else
                iconW, iconH = target, target
            end
        end
        local gap = iconW > 0 and math.floor(6 * scale) or 0
        local titleMaxW = math.max(0, sidebarW - math.floor(24 * scale) - iconW - gap)
        local chromeTitleText = self.Title ~= "" and fitTextToWidth(self.Title, titleMaxW, chromeTitleSize, Theme.Font) or ""
        local chromeTitleW = chromeTitleText ~= "" and estimateTextWidth(chromeTitleText, chromeTitleSize, Theme.Font) or 0
        if chromeTitleW <= 0 then
            gap = 0
        end
        local totalW = iconW + gap + chromeTitleW
        local startX = x + math.floor((sidebarW - totalW) / 2)
        if self.IconName and iconW > 0 then
            self:_drawIcon(
                self.IconName,
                startX + math.floor(iconW / 2),
                y + math.floor(topH / 2),
                iconW,
                true,
                chromeZ + 4,
                1
            )
            startX = startX + iconW + gap
        elseif iconW > 0 and self.IconData and self.IconData ~= "" then
            self:_image(
                self.IconData,
                startX,
                y + math.floor((topH - iconH) / 2),
                iconW,
                iconH,
                0,
                chromeZ + 4,
                1
            )
            startX = startX + iconW + gap
        end
        if chromeTitleW > 0 then
            self:_text(
                chromeTitleText,
                startX,
                y + math.floor((topH - scaledChromeTitleSize) / 2),
                Theme.Text,
                chromeTitleSize,
                Drawing.Fonts.SystemBold,
                false,
                true,
                chromeZ + 4
            )
        end
        end
        if searchVisible then
            self:_square(searchX, searchY, searchW, searchH, Theme.Main, true, 1, 4, chromeZ + 3)
            self:_square(
                searchX,
                searchY,
                searchW,
                searchH,
                Theme.Outline,
                false,
                1,
                4,
                chromeZ + 4
            )
            self:_drawIcon("search", searchX + math.floor(16 * scale), searchY + searchH / 2, math.floor(16 * scale), self.SearchFocused or overSearch, chromeZ + 5)
            self:_renderTextInputValue(
                self.SearchText,
                self.SearchPlaceholder,
                searchX + math.floor(40 * scale),
                searchY + math.floor((searchH - math.floor(16 * scale)) / 2),
                searchW - math.floor(70 * scale),
                16,
                self.SearchFocused,
                false,
                chromeZ + 5,
                false,
                "Center"
            )
            if self:_focusClick(searchX, searchY, searchW, searchH, "Search") then
                self.SearchFocused = true
                self:_closeFloating("search")
                self:_claimInteraction("Search")
            end
        end
        if self.Mouse1Clicked and (not searchVisible or not self:_over(searchX, searchY, searchW, searchH)) then
            self.SearchFocused = false
            self:_releaseInteraction("Search", true)
        end
        self:_drawIcon("move", dragX, dragY, dragSize, self.DragOffset ~= nil, chromeZ + 5)
        local chromeTabY = y + topH
        for _, tab in ipairs(self.Tabs) do
            if chromeTabY + tabEntryH > maxTabBottom then break end
            local active = (tab == self.ActiveTab) or (tab.HasSubTabs and self.ActiveTab and self.ActiveTab.ParentTab == tab)
            local over = self:_hover(x, chromeTabY, sidebarW, tabEntryH, tab)
            local sidebarBg = (active and Theme.Surface or Theme.Sidebar)
            if active then
                self:_square(x, chromeTabY, sidebarW, tabEntryH, sidebarBg, true, 1, 0, chromeZ + 2)
            end
            local iconX = self.Compact and (x + math.floor(sidebarW / 2)) or (x + math.floor(18 * scale))
            local iconY = chromeTabY + math.floor(tabEntryH / 2)
            local tabIconSize = math.max(12, math.floor(16 * scale))
            local targetOpacity = active and 1.0 or (over and 0.75 or 0.5)
            local tabOpacity = targetOpacity
            local tabColor = ((active or over) and Theme.Text or Theme.Muted)
            self:_drawIcon(tab.Icon or tab.Name, iconX, iconY, tabIconSize, active, chromeZ + 4, tabOpacity)
            if self.Compact then
                if over then
                    self.TooltipText = tab.Name
                end
            else
                local tabNameMaxW = sidebarW - math.floor(48 * scale)
                if tab.HasSubTabs and #tab.SubTabs > 0 then
                    self:_drawIcon(tab.SubTabExpanded ~= false and "chevron-up" or "chevron-down", x + sidebarW - math.floor(14 * scale), iconY, math.floor(12 * scale), active, chromeZ + 4, tabOpacity)
                    tabNameMaxW = tabNameMaxW - math.floor(18 * scale)
                end
                if tab.Badge and tab.Badge ~= "" then
                    local bText = tostring(tab.Badge)
                    local bTextW = TextManager:Measure(bText, 11, Theme.Font, scale)
                    local bPad = math.floor(4 * scale)
                    local bW = bTextW + bPad * 2
                    local bH = math.floor(14 * scale)
                    local bX = x + sidebarW - bW - math.floor(8 * scale)
                    local bY = chromeTabY + math.floor((tabEntryH - bH) / 2)
                    local bCol = tab.BadgeColor or Theme.Accent
                    self:_square(bX, bY, bW, bH, bCol, true, 0.25, 3, chromeZ + 4)
                    self:_square(bX, bY, bW, bH, bCol, false, 0.7, 3, chromeZ + 5)
                    self:_text(bText, bX + bPad, bY + math.floor(1 * scale), bCol, 11, Drawing.Fonts.SystemBold, false, true, chromeZ + 6)
                    tabNameMaxW = tabNameMaxW - bW - math.floor(6 * scale)
                end
                self:_text(
                    fitTextToWidth(tab.Name, tabNameMaxW, 16, Theme.Font),
                    x + math.floor(38 * scale),
                    chromeTabY + math.floor(12 * scale),
                    tabColor,
                    16,
                    Drawing.Fonts.SystemBold,
                    false,
                    true,
                    chromeZ + 5
                )
            end
            chromeTabY = chromeTabY + tabEntryH
            if tab.HasSubTabs and tab.SubTabExpanded ~= false and not self.Compact then
                for _, sub in ipairs(tab.SubTabs) do
                    if chromeTabY + subTabEntryH > maxTabBottom then break end
                    local subActive = (sub == self.ActiveTab)
                    local subOver = self:_hover(x, chromeTabY, sidebarW, subTabEntryH, sub)
                    if subActive then
                        self:_square(x, chromeTabY, sidebarW, subTabEntryH, Theme.Surface, true, 0.75, 0, chromeZ + 2)
                        self:_square(x + math.floor(14 * scale), chromeTabY + math.floor(6 * scale), 2, subTabEntryH - math.floor(12 * scale), Theme.Accent, true, 1, 1, chromeZ + 4)
                    end
                    local subIconX = x + math.floor(28 * scale)
                    local subIconY = chromeTabY + math.floor(subTabEntryH / 2)
                    local subOpacity = subActive and 1.0 or (subOver and 0.75 or 0.5)
                    local subColor = (subActive or subOver) and Theme.Text or Theme.Muted
                    self:_drawIcon(sub.Icon or sub.Name, subIconX, subIconY, math.floor(13 * scale), subActive, chromeZ + 4, subOpacity)
                    self:_text(
                        fitTextToWidth(sub.Name, sidebarW - math.floor(54 * scale), 13, Theme.Font),
                        x + math.floor(42 * scale),
                        chromeTabY + math.floor(8 * scale),
                        subColor,
                        13,
                        Drawing.Fonts.SystemBold,
                        false,
                        true,
                        chromeZ + 5
                    )
                    chromeTabY = chromeTabY + subTabEntryH
                end
            end
        end
        self:_renderProfileCard(x, y, h, sidebarW, bottomH, scale, chromeZ)
        if self.ActiveTab then
            self._maskTop = y
            self._maskBottom = y + h
            self._searchBypass = not Onyx.GlobalSearch and self.ActiveTab ~= self._searchBestTab
            self:_renderSections(self.ActiveTab, x + sidebarW, y + topH, w - sidebarW, h - topH - bottomH, 10, y + topH, y + h - bottomH)
            self._searchBypass = nil
            self._maskTop = nil
            self._maskBottom = nil
        end
        self:_square(x, y, w, h, Theme.SoftOutline, false, 1, windowCorner, chromeZ + 7)
        self._renderingMainWindow = false
        self:_renderDropdownPopup()
        self:_renderColorPickerPopup()
        self:_renderKeybindMenu()
        self:_renderKeybindModePopup()
        self:_renderDraggableLabels()
        self:_renderDraggableButtons()
        self:_renderDraggableMenus()
        self:_renderWatermark()
        NotificationManager:RenderNotifications(self)
        self:_renderTooltip()
        Onyx.DialogManager:RenderDialogs(self)
        renderLoadingOverlay(self)
        Onyx.Cursor:Render(self)
        self:_hideUnused()
    end

    function Window:_renderPoppedOutSections()
        self._mouseOverPopOut, self._popOutInputBlocked = false, false
        if self.PopOutDrag then
            if not self.Mouse1Held then
                self.PopOutDrag = nil
            else
                local dx = mouse.X - self.PopOutDrag.startX
                local dy = mouse.Y - self.PopOutDrag.startY
                if (dx * dx + dy * dy) >= 100 then
                    local sec = self.PopOutDrag.section
                    local offX, offY = self.PopOutDrag.offX, self.PopOutDrag.offY
                    self.PopOutDrag = nil
                    if sec and sec.SetPoppedOut then
                        sec:SetPoppedOut(true, { X = mouse.X - offX, Y = mouse.Y - offY })
                        self.PopOutMove = { section = sec, offsetX = offX, offsetY = offY }
                    end
                end
            end
        end
        if self.PopOutMove and (not self.PopOutMove.section or self.PopOutMove.section.destroyed or not self.PopOutMove.section.PoppedOut) then
            local prev = self.PopOutMove.section
            self.PopOutMove = nil
            if prev then self:_releaseInteraction(prev) end
        end
        if #self.PoppedOutSections == 0 then return end
        local scale = self:GetScale()
        local headerH = math.floor(34 * scale)
        local pad = math.floor(8 * scale)
        local gap = math.floor(8 * scale)
        local cam = workspace and workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
        local bringToFront = nil

        for idx = #self.PoppedOutSections, 1, -1 do
            local section = self.PoppedOutSections[idx]
            if section and section.PoppedOut and not section.destroyed and section.visible ~= false then
                self._searchBypass = not Onyx.GlobalSearch and section._tab ~= self._searchBestTab
                local popZ = Layers.PopOut + (idx - 1) * 20
                local popW = section.PopOutWidth and math.floor(section.PopOutWidth * scale) or (section._lastRenderW or math.floor(260 * scale))
                local widgetW = math.max(1, popW - math.floor(14 * scale))
                local function measure(width)
                    local height, count = 0, 0
                    for _, widget in ipairs(section.widgets) do
                        if self:_matchesSearch(widget, section) then
                            widget._calcWidth = width
                            height = height + self:_widgetHeight(widget)
                            count = count + 1
                        else
                            self:_closeClippedWidget(widget)
                        end
                    end
                    return height + math.max(0, count - 1) * gap, count
                end
                local contentH, visibleCount = measure(widgetW)
                local fullH = headerH + pad + contentH + pad
                local maxH = section.PopOutMaxHeight and math.floor(section.PopOutMaxHeight * scale) or math.floor(vp.Y * 0.75)
                local popH = math.min(fullH, math.max(headerH + math.floor(40 * scale), maxH))
                local trackW, trackGap = math.max(2, math.floor(8 * scale)), math.floor(6 * scale)
                if fullH > popH then
                    widgetW = math.max(1, widgetW - trackW - trackGap)
                    contentH, visibleCount = measure(widgetW)
                    fullH = headerH + pad + contentH + pad
                    popH = math.min(fullH, math.max(headerH + math.floor(40 * scale), maxH))
                end
                local maxScroll = math.max(0, fullH - popH)
                section.PopOutScroll = clamp(section.PopOutScroll or 0, 0, maxScroll)

                local pos = section.PopOutPos
                if not pos then
                    local winX = self.Position and self.Position.X or 120
                    local winY = self.Position and self.Position.Y or 80
                    local winW = self.Size and self.Size.X or 720
                    pos = { X = winX + winW + math.floor(14 * scale), Y = winY + (idx - 1) * math.floor(28 * scale) }
                    section.PopOutPos = pos
                end

                -- Drag active popped-out box
                if self.PopOutMove and self.PopOutMove.section == section then
                    if self.Mouse1Held then
                        pos.X = mouse.X - self.PopOutMove.offsetX
                        pos.Y = mouse.Y - self.PopOutMove.offsetY
                    else
                        self.PopOutMove = nil
                        self:_releaseInteraction(section)
                    end
                end
                pos.X, pos.Y = self:_clampToViewport(pos.X, pos.Y, popW, popH, 4, true)
                local px, py = math.floor(pos.X + 0.5), math.floor(pos.Y + 0.5)
                local overBody = self:_over(px, py, popW, popH)
                local receivesInput = overBody and not self._popOutInputBlocked

                -- Mouse wheel scroll inside popped-out box
                local wheel = self.WheelDelta or 0
                if receivesInput and self:_canInteract(section) and maxScroll > 0 and wheel ~= 0 and self:_over(px, py + headerH, popW, popH - headerH) then
                    section.PopOutScroll = clamp(section.PopOutScroll - wheel * math.floor(28 * scale), 0, maxScroll)
                end

                -- Re-dock button [x] in top-right of header
                local closeSize = math.floor(18 * scale)
                local closeX = px + popW - closeSize - math.floor(8 * scale)
                local closeY = py + math.floor((headerH - closeSize) * 0.5)
                local overClose = receivesInput and self:_canInteract(section) and self:_over(closeX, closeY, closeSize, closeSize)

                if self.Mouse1Clicked and receivesInput and self:_canInteract(section) then
                    bringToFront = section
                end
                if self.Mouse1Clicked and overClose then
                    self.Mouse1Clicked = false
                    section:SetPoppedOut(false)
                elseif receivesInput and self:_canInteract(section) and not self.PopOutMove and self.Mouse1Clicked and self:_over(px, py, popW, headerH) then
                    self.Mouse1Clicked = false
                    self.PopOutMove = { section = section, offsetX = mouse.X - px, offsetY = mouse.Y - py }
                    self:_claimInteraction(section)
                end

                if section.PoppedOut then
                    self:_drawDropShadow(px, py, popW, popH, 4, popZ)
                    self:_square(px, py, popW, popH, Theme.Sidebar, true, 1, 4, popZ)
                    self:_square(px, py, popW, popH, Theme.Outline, false, 1, 4, popZ + 1)
                    self:_line(px, py + headerH, px + popW, py + headerH, Theme.Outline, 1, popZ + 2)

                    local titleStr = (section.Name and section.Name:sub(1, 2) ~= "__") and section.Name or "Tabbox"
                    local titleX = px + math.floor(10 * scale)
                    local titleMaxW = closeX - titleX - math.floor(6 * scale)
                    local _, th = TextManager:MeasureBounds(titleStr, 14, nil, scale)
                    self:_text(fitTextToWidth(titleStr, titleMaxW, 14, Theme.Font), titleX, py + math.floor((headerH - th) * 0.5), Theme.Text, 14, Drawing.Fonts.SystemBold, false, false, popZ + 3)

                    local closeCenterX = closeX + math.floor(closeSize * 0.5)
                    local closeCenterY = closeY + math.floor(closeSize * 0.5)
                    local iconSize = math.floor(14 * scale)
                    if not self:_drawIcon("x", closeCenterX, closeCenterY, iconSize, overClose, popZ + 4, overClose and 1 or 0.55) then
                        local half = math.floor(4 * scale)
                        local col = overClose and Theme.Text or Theme.Muted
                        self:_line(closeCenterX - half, closeCenterY - half, closeCenterX + half, closeCenterY + half, col, 1, popZ + 4)
                        self:_line(closeCenterX - half, closeCenterY + half, closeCenterX + half, closeCenterY - half, col, 1, popZ + 4)
                    end

                    local clipTop = py + headerH + 2
                    local clipBottom = py + popH - 2
                    local previousClipTop, previousClipBottom, previousMaskTop, previousMaskBottom = self._clipTop, self._clipBottom, self._maskTop, self._maskBottom
                    self._clipTop, self._clipBottom, self._maskTop, self._maskBottom = clipTop, clipBottom, clipTop, clipBottom
                    section.PopOutScroll = self:_renderBoundedScrollbar(section, px + popW - math.floor(7 * scale) - trackW, clipTop, trackW, math.max(0, clipBottom - clipTop), math.max(0, fullH - headerH - 4), section.PopOutScroll, popZ + 5)
                    local wy = py + headerH + pad - section.PopOutScroll
                    local wIdx = 0
                    for _, widget in ipairs(section.widgets) do
                        if self:_matchesSearch(widget, section) then
                            local wh = self:_widgetHeight(widget)
                            if wy + wh <= clipTop then
                                self:_closeClippedWidget(widget)
                            elseif wy < clipBottom then
                                if wy < clipTop or wy + wh > clipBottom then self:_closeClippedWidget(widget) end
                                self:_renderWidget(widget, px + math.floor(7 * scale), wy, widgetW, popZ + 4, clipTop, clipBottom)
                            else
                                self:_closeClippedWidget(widget)
                            end
                            wIdx = wIdx + 1
                            wy = wy + wh + (wIdx < visibleCount and gap or 0)
                        end
                    end
                    self._clipTop, self._clipBottom, self._maskTop, self._maskBottom = previousClipTop, previousClipBottom, previousMaskTop, previousMaskBottom
                end
                self._searchBypass = nil
                if receivesInput then
                    self._mouseOverPopOut, self._popOutInputBlocked = true, true
                    if not self:_topDialog() and not self._mouseOverNotification and not self.InputFocus then
                        self.Mouse1Clicked, self.Mouse2Clicked = false, false
                    end
                end
            end
        end
        self._popOutInputBlocked = false

        if bringToFront then
            for i = 1, #self.PoppedOutSections do
                if self.PoppedOutSections[i] == bringToFront then
                    table.remove(self.PoppedOutSections, i)
                    self.PoppedOutSections[#self.PoppedOutSections + 1] = bringToFront
                    break
                end
            end
        end
    end

    function Window:SetWatermark(text)
        if type(text) == "table" then
            self.Watermark.tokens = text
            self.Watermark.text = table.concat(text, " | ")
        else
            self.Watermark.tokens = nil
            self.Watermark.text = tostring(text or "")
        end
        self.Watermark.visible = self.Watermark.text ~= ""
    end
    function Window:SetWatermarkVisibility(visible)
        self.Watermark.visible = visible == true
    end

    function Window:Notify(message, title, duration)
        return NotificationManager:Notify(message, title, duration)
    end
    function Window:AddDialog(id, options)
        if type(id) == "table" then
            options = id
        else
            options = options or {}
            options.Index = options.Index or id
        end
        return DialogManager:Dialog(options)
    end
    function Window:AddDraggableLabel(text, excludeScaling, excludeDragging, icon, iconPosition)
        local cfg = type(text) == "table" and text or nil
        if not cfg and (type(excludeScaling) == "string" or type(excludeScaling) == "number") then
            icon, iconPosition, excludeScaling, excludeDragging = excludeScaling, excludeDragging, nil, nil
        end
        local posRaw = tostring((cfg and cfg.IconPosition) or iconPosition or "Left"):lower()
        local labels = self.DraggableLabels
        local entry = {
            text = tostring(cfg and (cfg.Text or cfg.Label) or text or ""),
            px = cfg and tonumber(cfg.X) or 100,
            py = cfg and tonumber(cfg.Y) or 100,
            excludeScaling = cfg and (cfg.ExcludeScaling == true or cfg.ExcludeDPI == true) or (excludeScaling == true),
            excludeDragging = cfg and cfg.ExcludeDragging == true or (excludeDragging == true),
            icon = cfg and (cfg.Icon or cfg.Image) or icon,
            iconPosition = posRaw == "right" and "Right" or "Left",
            dragging = false,
            doffX = 0,
            doffY = 0,
            visible = not (cfg and cfg.Visible == false),
        }
        table.insert(labels, entry)
        function entry:SetText(value)
            self.text = tostring(value or "")
        end
        function entry:SetIcon(value)
            self.icon = value
        end
        function entry:SetVisible(state)
            self.visible = state == true
        end
        function entry:Destroy()
            self.destroyed = true
            self.visible = false
        end
        return entry
    end
    function Window:AddDraggableButton(text, callback, excludeScaling, excludeDragging, icon, iconPosition)
        local cfg = type(text) == "table" and text or nil
        local posRaw = tostring((cfg and cfg.IconPosition) or iconPosition or "Left"):lower()
        local entry = {
            text = tostring(cfg and (cfg.Text or cfg.Label) or text or ""),
            callback = cfg and (cfg.Callback or cfg.Func) or callback,
            px = cfg and tonumber(cfg.X) or 100,
            py = cfg and tonumber(cfg.Y) or 140,
            visible = not (cfg and cfg.Visible == false),
            excludeScaling = cfg and (cfg.ExcludeScaling == true or cfg.ExcludeDPI == true or cfg.ExcludeDpi == true) or (excludeScaling == true),
            excludeDragging = cfg and cfg.ExcludeDragging == true or (excludeDragging == true),
            icon = cfg and (cfg.Icon or cfg.Image) or icon,
            iconSize = cfg and tonumber(cfg.IconSize) or nil,
            iconPosition = posRaw == "right" and "Right" or "Left",
        }
        table.insert(self.DraggableButtons, entry)
        function entry:SetText(value) self.text = tostring(value or "") end
        function entry:SetIcon(value) self.icon = value end
        function entry:SetIconSize(value) self.iconSize = tonumber(value) end
        function entry:SetVisible(state) self.visible = state == true end
        function entry:Destroy() self.destroyed = true; self.visible = false end
        return entry
    end
    function Window:AddDraggableImageButton(image, iconSize, callback, excludeScaling, excludeDragging)
        if type(image) == "table" then
            return self:AddDraggableButton(image)
        end
        if type(iconSize) == "function" then
            callback, excludeScaling, excludeDragging, iconSize = iconSize, callback, excludeScaling, nil
        end
        return self:AddDraggableButton({
            Text = "",
            Icon = image,
            IconSize = tonumber(iconSize),
            Callback = callback,
            ExcludeScaling = excludeScaling == true,
            ExcludeDragging = excludeDragging == true,
        })
    end
    function Window:AddDraggableMenu(title, options)
        options = options or {}
        local menu = {
            title = tostring(title or "Menu"), x = tonumber(options.X) or 130,
            y = tonumber(options.Y) or 180, width = tonumber(options.Width) or 220,
            visible = true, items = {},
        }
        local container = {}
        table.insert(self.DraggableMenus, menu)
        function menu:SetTitle(value) self.title = tostring(value or "") end
        function menu:SetVisible(state) self.visible = state == true end
        function menu:SetWidth(value) self.width = math.max(120, tonumber(value) or self.width) end
        function menu:Destroy() self.destroyed = true; self.visible = false end
        local function addItem(kind, text, callback)
            local item = { kind = kind, text = tostring(text or ""), callback = callback, visible = true }
            table.insert(menu.items, item)
            function item:SetText(value) self.text = tostring(value or "") end
            function item:SetVisible(state) self.visible = state == true end
            function item:Destroy() self.destroyed = true; self.visible = false end
            return item
        end
        function container:AddLabel(text) return addItem("label", text) end
        function container:AddValue(text) return addItem("value", text) end
        function container:AddButton(text, callback) return addItem("button", text, callback) end
        return menu, container
    end

    function Window:GetMemoryUsage()
        local total = 0
        local byKind = {}
        for kind, list in pairs(self.Pool) do
            local count = #list
            byKind[kind] = count
            total = total + count
        end
        if self.TextPools then
            for _, list in pairs(self.TextPools) do
                if list ~= self.Pool.Text then
                    local count = #list
                    byKind.Text = (byKind.Text or 0) + count
                    total = total + count
                end
            end
        end
        return total, byKind
    end
    function Window:SetVisible(state)
        self:_setOpen(state == true)
    end
    function Window:SetIconUrl(url)
        url = imageUrl(url)
        self.IconUrl = url
        self.IconReady = false
        self.IconData = nil
        self.IconNativeW, self.IconNativeH = nil, nil
        local reqId = (self._iconRequestId or 0) + 1
        self._iconRequestId = reqId
        if not url or url == "" then
            return nil
        end
        RequestImage(url, function(data)
            if self._iconRequestId == reqId and self.IconUrl == url and not self.Destroyed then
                self.IconData = data
                self.IconNativeW, self.IconNativeH = parsePngDimensions(data)
                self.IconReady = true
            end
        end, function()
            if self._iconRequestId == reqId then
                self.IconReady = false
            end
        end)
    end
    function Window:SetIconData(data)
        self._iconRequestId = (self._iconRequestId or 0) + 1
        self.IconUrl = nil
        self.IconData = data
        self.IconReady = data ~= nil and data ~= ""
        self.IconNativeW, self.IconNativeH = parsePngDimensions(data)
    end
    function Window:SetNotifySide(side)
        self.NotifySide = normalizeNotifySide(side)
    end
    function Window:ChangeTitle(title)
        self.Title = tostring(title or "")
    end
    Window.SetTitle = Window.ChangeTitle
    function Window:SetFooter(footer)
        self.Footer = tostring(footer or "")
    end
    function Window:SetProfile(profileConfig)
        local prevAvatar = type(self.Profile) == "table" and self.Profile.Avatar or nil
        if profileConfig == nil or profileConfig == false then
            self._profileAvatarRequestId = (self._profileAvatarRequestId or 0) + 1
            self._profileAvatarRequested = false
            self._profileAvatarRetry = nil
            self._profileAvatarData = nil
            self.Profile = nil
            self._profilePopoverOpen = false
            return
        end
        assert(type(profileConfig) == "table", "SetProfile expects a table, false, or nil!")
        if profileConfig.Avatar ~= prevAvatar then
            self._profileAvatarRequestId = (self._profileAvatarRequestId or 0) + 1
            self._profileAvatarRequested = false
            self._profileAvatarRetry = nil
            self._profileAvatarData = nil
        end
        self.Profile = profileConfig
        if profileConfig.Enabled ~= true then
            self._profilePopoverOpen = false
        else
            self:_preloadProfileAvatar()
        end
    end
    function Window:SetSnapping(enabled, distance, margin, avoidCoreGui)
        self.Snapping = enabled == true
        if distance ~= nil then
            self.SnapDistance = math.max(0, tonumber(distance) or 16)
        end
        if margin ~= nil then
            self.SnapMargin = math.max(0, tonumber(margin) or 8)
        end
        if avoidCoreGui ~= nil then
            self.SnapAvoidCoreGui = avoidCoreGui == true
        end
    end
    function Window:GetSidebarWidth()
        return self.Compact and 72 or self.SidebarWidth
    end
    function Window:SetSidebarWidth(width)
        width = tonumber(width)
        assert(width and width >= 72 and width <= 360, "Sidebar width must be between 72 and 360!")
        self.SidebarWidth = width
    end
    function Window:SetCompact(state)
        self.Compact = state == true
    end
    function Window:IsSidebarCompacted()
        return self.Compact == true
    end
    function Window:SetKeybindMenuVisible(state)
        self.ShowKeybindMenu = state == true
        local toggle = self.Toggles["KeybindMenuOpen"]
        if toggle and toggle.Widget then
            toggle.Widget.value = self.ShowKeybindMenu
        end
    end
    function Window:SetInputBlocking(state)
        self.BlockRobloxInput = state ~= false
        self:_updateInputBlock()
    end
    function Window:SetKeybindMenuPosition(x, y)
        self.KeybindMenuX = x
        self.KeybindMenuY = y
    end
    function Window:SetKeybindMenuWidth(width)
        self.KeybindMenuWidth = width
    end
    function Window:SetDPIScale(percent)
        percent = tonumber(percent) or 100
        percent = math.floor(clamp(percent, 50, 250) + 0.5)
        local oldSize = self.Size or self.LogicalSize or Vector2.new(820, 600)
        local center = Vector2.new(self.Position.X + oldSize.X / 2, self.Position.Y + oldSize.Y / 2)
        local oldScale = clamp((self.DPIScale or 100) / 100, 0.5, 2.5)
        local logical = self.LogicalSize
        if not logical then
            logical = Vector2.new(oldSize.X / oldScale, oldSize.Y / oldScale)
        end
        local scale = clamp(percent / 100, 0.5, 2.5)
        local newSize = Vector2.new(
            math.max(math.floor((self.MinSize and self.MinSize.X or 480) * scale + 0.5), math.floor(logical.X * scale + 0.5)),
            math.max(math.floor((self.MinSize and self.MinSize.Y or 360) * scale + 0.5), math.floor(logical.Y * scale + 0.5))
        )

        self.DPIScale = percent
        self.LogicalSize = logical
        self.Size = newSize
        local cx, cy = self:_clampToViewport(
            math.floor(center.X - newSize.X / 2 + 0.5),
            math.floor(center.Y - newSize.Y / 2 + 0.5),
            newSize.X,
            newSize.Y,
            4,
            true
        )
        self.Position = Vector2.new(cx, cy)
        Onyx.DPIScale = percent
    end
    function Window:Toggle(state)
        if state == nil then
            self:SetVisible(not self.Open)
        else
            self:SetVisible(state == true)
        end
        Onyx.Toggled = self.Open == true
    end
    function Window:GetTransparency()
        return self.UITransparency
    end
    function Window:SetTransparency(value)
        value = tonumber(value)
        assert(value and value >= 0.1 and value <= 1, "UI transparency must be between 0.1 and 1!")
        self.UITransparency = value
    end
    function Window:GetCornerRadius()
        return self._cornerRadius or Onyx.CornerRadius or 4
    end
    function Window:SetCornerRadius(value)
        value = tonumber(value) or 0
        value = clamp(math.floor(value + 0.5), 0, 20)
        self._cornerRadius = value
        Onyx.CornerRadius = value
    end
    function Window:SetBackgroundImage(image)
        self._backgroundRequest = (self._backgroundRequest or 0) + 1
        local request = self._backgroundRequest
        self.BackgroundImageData = nil
        if isImageData(image) then
            self.BackgroundImageSource = nil
            self.BackgroundImageData = image
        elseif type(image) == "number" or (type(image) == "string" and image ~= "") then
            self.BackgroundImageSource = image
            RequestImage(imageUrl(image), function(data)
                if not self.Destroyed and self._backgroundRequest == request then
                    self.BackgroundImageData = data
                end
            end)
        else
            self.BackgroundImageSource = ""
        end
        if Onyx.Scheme then
            Onyx.Scheme.BackgroundImage = self.BackgroundImageSource or ""
        end
    end
    if options.BackgroundImage ~= nil then
        Window:SetBackgroundImage(options.BackgroundImage)
    end
    function Window:ShowTabInfo(name, description)
        self.TabInfo = { Name = tostring(name or ""), Description = tostring(description or "") }
    end
    function Window:HideTabInfo()
        self.TabInfo = nil
    end
    function Window:GetTheme()
        local copy = {}

        for key, value in pairs(Theme) do
            copy[key] = value
        end
        copy.Accent = self.Accent
        return copy
    end
    function Window:SetTheme(values)
        values = values or {}
        local background = themeColor(values.BackgroundColor)
        local main = themeColor(values.MainColor)
        local accent = themeColor(values.AccentColor)
        local outline = themeColor(values.OutlineColor)
        local outline2 = themeColor(values.Outline2)
        local surface2 = themeColor(values.Surface2)
        local muted = themeColor(values.Muted)
        local dimText = themeColor(values.DimText)
        local popupHover = themeColor(values.PopupHover)
        local font = themeColor(values.FontColor)
        local bottombar = themeColor(values.Bottombar)
        local bottombarBorder = themeColor(values.BottombarBorder)
        local footerText = themeColor(values.FooterText)
        local base = background
        if base then
            Theme.Background = base
        end

        local explicit = {}

        if main then
            Theme.Main = main
            Theme.Surface = main
            explicit.Main = true
        end
        if accent then
            Theme.Accent = accent
            self.Accent = accent
        end
        if outline then
            Theme.Outline = outline
            Theme.SoftOutline = outline
            explicit.Outline = true
        end
        if outline2 then
            Theme.Outline2 = outline2
            explicit.Outline2 = true
        end
        if surface2 then
            Theme.Surface2 = surface2
            explicit.Surface2 = true
        end
        if muted then
            Theme.Muted = muted
            explicit.Muted = true
        end
        if dimText then
            Theme.DimText = dimText
            explicit.DimText = true
        end
        if popupHover then
            Theme.PopupHover = popupHover
            explicit.PopupHover = true
        end
        if font then
            Theme.Text = font
        end
        if bottombar then
            Theme.Bottombar = bottombar
            explicit.Bottombar = true
        end
        if bottombarBorder then
            Theme.BottombarBorder = bottombarBorder
            explicit.BottombarBorder = true
        end
        if footerText then
            Theme.FooterText = footerText
            explicit.FooterText = true
        end
        if base then
            windowHelpers.applyChromeOffsets(base, explicit)
        end
        windowHelpers.applyTextOffsets(Theme.Text, explicit)
        windowHelpers.syncThemeScheme()
    end

    function Window:Destroy()
        if self.Destroyed then return end
        self.Destroyed = true
        self.Running = false
        self.Open = false
        self:_clearInteraction()

        if type(setrobloxinput) == "function" then
            setrobloxinput(true)
        end
        self.LastRobloxInputBlocked = nil

        if type(self.Signals) == "table" then
            for _, conn in ipairs(self.Signals) do
                if (type(conn) == "table" or type(conn) == "userdata") and type(conn.Disconnect) == "function" then
                    conn:Disconnect()
                end
            end
            self.Signals = {}
        end

        if self.TextPools then
            for _, list in pairs(self.TextPools) do
                if list ~= self.Pool.Text then
                    for _, object in ipairs(list) do
                        if object then
                            object.Visible = false
                            object:Remove()
                            drawingMeta[object] = nil
                        end
                    end
                end
            end
            self.TextPools = {}
        end
        for _, list in pairs(self.Pool) do
            for _, object in ipairs(list) do
                if object then
                    object.Visible = false
                    object:Remove()
                    drawingMeta[object] = nil
                end
            end
        end
        self.Pool = { Square = {}, Text = {}, Line = {}, Circle = {}, Image = {} }

        self.DraggableLabels = {}
        self.DraggableButtons = {}
        self.DraggableMenus = {}
        self.PoppedOutSections = {}
        self.PopOutDrag = nil
        self.PopOutMove = nil
        self.DropdownTarget = nil
        self.ColorPickerTarget = nil
        self.TextTarget = nil
        self:_cancelKeyListen()
        self.KeybindModeTarget = nil
        self.ModalOwner = nil
        self.InputFocus = nil
        self._profilePopoverOpen = false
        self._iconRequests = {}
        self.Notifications = {}
        self.Dialogs = {}
        self.Tabs = {}
        if Onyx.ActiveWindow == self then table.clear(Onyx.Tabs) end
        self.ActiveTab = nil
        self.LoadingOverlay = nil
        if self.Watermark then
            self.Watermark.visible = false
        end

        if UI and UI.GetValue and UI.SetValue and self._uiStateToken then
            if UI.GetValue(uiStateKey) == self._uiStateToken then
                UI.SetValue(uiStateKey, "")
            end
        end

        local wasActive = (Onyx.ActiveWindow == self or _G.OnyxActiveWindow == self)
        if Onyx.ActiveWindow == self then
            Onyx.ActiveWindow = nil
            Onyx.Window = nil
            Onyx.Toggled = false
        end
        if _G.OnyxActiveWindow == self then
            _G.OnyxActiveWindow = nil
        end
        if wasActive and not Onyx.Unloaded and not Onyx.Unloading then
            Onyx:_cleanupRuntime()
        end
    end
    Window.Unload = Window.Destroy

    function Window:_createTabObject(name, icon, config, parentTab)
        local tabName = name
        local tabIcon = icon
        local tabBadge = nil
        local tabBadgeColor = nil
        local hasSubTabs = false
        if type(name) == "table" then
            config = name
            tabName = name.Name or name.Title or name.Text
            tabIcon = name.Icon or name.IconName or tabIcon
        elseif type(icon) == "table" then
            config = icon
            tabIcon = config.Icon or config.IconName
        end
        if type(config) == "table" then
            tabBadge = config.Badge or config.Tag
            tabBadgeColor = config.BadgeColor or config.TagColor
            hasSubTabs = config.SubTabs == true
        end
        local Tab = {
            Name = tabName or "Tab",
            Description = type(config) == "table" and config.Description or nil,
            Icon = tabIcon,
            Badge = tabBadge,
            BadgeColor = tabBadgeColor,
            Sections = {},
            Groupboxes = {},
            Tabboxes = {},
            HasSubTabs = hasSubTabs and (parentTab == nil),
            SubTabs = {},
            ActiveSubTab = nil,
            SubTabExpanded = true,
            IsSubTab = parentTab ~= nil,
            ParentTab = parentTab,
            _Window = self,
        }
        Tab._registryKey = parentTab and (tostring(parentTab.Name) .. "/" .. tostring(Tab.Name)) or Tab.Name
        Onyx.Tabs[Tab._registryKey] = Tab
        if tabIcon ~= nil then self:_preloadIcon(tabIcon) end

        if parentTab then
            parentTab.SubTabs[#parentTab.SubTabs + 1] = Tab
            if not parentTab.ActiveSubTab then
                parentTab.ActiveSubTab = Tab
            end
            if self.ActiveTab == parentTab then
                self.ActiveTab = Tab
            end
        else
            if not self.ActiveTab then
                self.ActiveTab = Tab
            end
            self.Tabs[#self.Tabs + 1] = Tab
        end
        invalidateWindowSearch(self)

        function Tab:Select(preserveSearch)
            assert(not self.destroyed, "Tab was destroyed!")
            if self.HasSubTabs and self.SubTabs and #self.SubTabs > 0 then
                local targetSub = self.ActiveSubTab or self.SubTabs[1]
                self.ActiveSubTab = targetSub
                self.SubTabExpanded = true
                self._Window.ActiveTab = targetSub
                self._Window:_closeFloating(preserveSearch and "search" or nil)
                return
            end
            if self.ParentTab then
                self.ParentTab.ActiveSubTab = self
                self.ParentTab.SubTabExpanded = true
            end
            self._Window.ActiveTab = self
            self._Window:_closeFloating(preserveSearch and "search" or nil)
        end
        Tab.Show = Tab.Select

        function Tab:Destroy()
            if self.destroyed then return end
            self.destroyed, self.Destroyed = true, true
            if Onyx.Tabs[self._registryKey] == self then Onyx.Tabs[self._registryKey] = nil end
            local parent = self.ParentTab
            local siblings = parent and parent.SubTabs or Window.Tabs
            for i = #siblings, 1, -1 do
                if siblings[i] == self then table.remove(siblings, i); break end
            end
            if parent and parent.ActiveSubTab == self then parent.ActiveSubTab = parent.SubTabs[1] end
            for i = #self.SubTabs, 1, -1 do self.SubTabs[i]:Destroy() end
            for i = #self.Sections, 1, -1 do self.Sections[i]:Destroy() end
            Window.TabScroll[self] = nil
            if Window.ActiveTab == self then
                local replacement = parent and not parent.destroyed and (parent.ActiveSubTab or parent) or Window.Tabs[1]
                if replacement then replacement:Select(true) else Window.ActiveTab = nil end
            end
            invalidateWindowSearch(Window)
        end

        function Tab:AddSubTab(subName, subIcon, subDesc, subOrder)
            assert(not self.destroyed, "Tab was destroyed!")
            assert(self.HasSubTabs, string.format("Tab '%s' was not created with SubTabs = true!", tostring(self.Name)))
            local subCfg = type(subName) == "table" and subName or { Name = subName, Icon = subIcon, Description = subDesc, Order = subOrder }
            return self._Window:_createTabObject(subCfg, nil, nil, self)
        end

        function Tab:AddSection(sectionName, side, icon, config)
            assert(not self.destroyed, "Tab was destroyed!")
            local sectionBadge = nil
            local sectionBadgeColor = nil
            if type(sectionName) == "table" then
                config = sectionName
                side = sectionName.Side or sectionName.side or side
                icon = sectionName.Icon or sectionName.icon or sectionName.IconName or icon
                sectionName = sectionName.Name or sectionName.Text
            elseif type(icon) == "table" then
                config = icon
                icon = config.Icon or config.icon or config.IconName
            end
            if type(config) == "table" then
                sectionBadge = config.Badge or config.Tag
                sectionBadgeColor = config.BadgeColor or config.TagColor
            end
            local maxHeight
            if type(config) == "table" then maxHeight = config.MaxHeight end
            assert(maxHeight == nil or (type(maxHeight) == "number" and maxHeight > 0), "MaxHeight must be a positive number or nil!")
            local Section = {
                Name = sectionName or "Section",
                _tab = Tab,
                widgets = {},
                side = side,
                Icon = icon,
                Badge = sectionBadge,
                BadgeColor = sectionBadgeColor,
                collapsed = type(config) == "table" and config.Collapsed == true or false,
                visible = type(config) ~= "table" or config.Visible ~= false,
                disableCollapsing = type(config) == "table" and config.DisableCollapsing == true or false,
                description = type(config) == "table" and config.Description or nil,
                maxHeight = maxHeight,
                MaxHeight = maxHeight,
                PoppedOut = false,
                PopOutEnabled = type(config) ~= "table" or config.PopOut ~= false,
                PopOutMaxHeight = type(config) == "table" and tonumber(config.MaxPopOutHeight) or nil,
                PopOutWidth = type(config) == "table" and tonumber(config.PopOutWidth) or nil,
                PopOutPos = nil,
                PopOutScroll = 0,
            }
            self.Sections[#self.Sections + 1] = Section
            if Section.Name:sub(1, 2) ~= "__" then self.Groupboxes[Section.Name] = Section end
            if icon ~= nil then Window:_preloadIcon(icon) end

            local function register(widget)
                assert(not Section.destroyed, "Section was destroyed!")
                if widget.visible == nil then
                    widget.visible = true
                end
                widget._section = Section
                Section.widgets[#Section.widgets + 1] = widget
                invalidateWindowSearch(Window)
                return widget
            end
            local function resolveWidgetId(label, info)
                local explicit = info and (info.Index or info.Idx)
                if explicit ~= nil then return explicit end
                if type(label) == "string" or type(label) == "number" then return label end
                return nil
            end
            local function infoArgs(label, info)
                if type(label) == "table" then
                    return label, label
                end
                if type(info) == "table" then
                    return label, info
                end
                return label, nil
            end
            local function setImageSource(widget, source)
                assert(source ~= nil and source ~= "", "Section:AddImage requires image data or URL!")
                if isImageData(source) then
                    widget.source = source
                    widget.data = source
                    widget.loading = false
                    return
                end
                local resolved = imageUrl(source)
                assert(type(resolved) == "string" and resolved ~= "", "Section:AddImage requires valid image data or URL!")
                widget.source = resolved
                widget.data = nil
                widget.loading = true
                RequestImage(resolved, function(data)
                    if widget.source == resolved and not widget.destroyed then
                        widget.data = data
                        widget.loading = false
                    end
                end, function()
                    if widget.source == resolved and not widget.destroyed then
                        widget.loading = false
                    end
                end)
            end

            function Section:AddLabel(text, doesWrap, idx)
                local _, info = infoArgs(text, doesWrap)
                local id = idx or resolveWidgetId(text, info)
                local wrap = info and (info.DoesWrap == true) or (doesWrap == true)
                local widget = register({
                    type = "label",
                    id = id,
                    text = info and (info.Text or info.Label) or text or "",
                    tooltip = info and info.Tooltip,
                    visible = not (info and info.Visible == false),
                    size = info and info.Size or 14,
                    doesWrap = wrap,
                })
                local handle = Window:_widgetHandle(widget)
                return handle
            end

            function Section:AddImage(source, config)
                if type(source) == "table" then
                    config = source
                    source = config.Image or config.Url or config.Data
                end
                config = config or {}
                local imageId = config.Index or config.Idx
                if type(source) == "string" and (config.Image or config.Url or config.Data) then
                    imageId = imageId or source
                    source = config.Image or config.Url or config.Data
                end
                source = source or config.Image or config.Url or config.Data
                local height = tonumber(config.Height) or 120
                assert(height > 0, "Section:AddImage Height must be greater than zero!")
                local widget = register({
                    type = "image",
                    id = imageId,
                    label = config.Label or config.Text or "Image",
                    height = height,
                    rounding = math.max(0, tonumber(config.Rounding) or 0),
                    transparency = clamp(tonumber(config.Transparency) or 1, 0, 1),
                    tooltip = config.Tooltip,
                    visible = config.Visible ~= false,
                    destroyed = false,
                })
                setImageSource(widget, source)
                local handle = Window:_widgetHandle(widget)
                function handle:SetImage(value)
                    assert(not widget.destroyed, "Image widget was destroyed!")
                    setImageSource(widget, value)
                end
                function handle:SetHeight(value)
                    value = tonumber(value)
                    assert(value and value > 0, "Image height must be greater than zero!")
                    widget.height = value
                end
                function handle:SetRounding(value)
                    value = tonumber(value)
                    assert(value and value >= 0, "Image rounding must be zero or greater!")
                    widget.rounding = value
                end
                function handle:SetTransparency(value)
                    value = tonumber(value)
                    assert(value and value >= 0 and value <= 1, "Image transparency must be between zero and one!")
                    widget.transparency = value
                end
                return handle
            end

            function Section:AddButton(label, callback)
                local _, info = infoArgs(label, callback)
                local id = resolveWidgetId(label, info)
                local widget = register({
                    type = "button",
                    id = id,
                    label = info and (info.Text or info.Label) or (type(label) == "string" and label or "Button"),
                    callback = info and (info.Callback or info.Func) or (type(callback) == "function" and callback or nil),
                    tooltip = info and info.Tooltip,
                    disabled = info and info.Disabled == true,
                    visible = not (info and info.Visible == false),
                    _doubleConfirm = info and info.DoubleClick == true or nil,
                    _confirmPending = false,
                })
                local handle = Window:_widgetHandle(widget)
                handle.AddButton = function(_, subInfo, subCallback)
                    if type(subInfo) ~= "table" then
                        subInfo = { Text = tostring(subInfo or "Sub button"), Callback = subCallback }
                    end
                    local origCb = subInfo.Callback or subInfo.Func or subCallback
                    local rightWidget = {
                        type = "button",
                        id = resolveWidgetId(subInfo.Text or subInfo.Label, subInfo),
                        label = subInfo.Text or subInfo.Label or "Sub button",
                        callback = origCb,
                        tooltip = subInfo.Tooltip,
                        disabled = subInfo.Disabled == true,
                        visible = subInfo.Visible ~= false,
                        _doubleConfirm = subInfo.DoubleClick == true or nil,
                        _confirmPending = false,
                        _section = Section,
                    }
                    if widget._parentPair then
                        local existing = widget._parentPair
                        if existing.right and existing.right ~= widget then
                            existing.right.destroyed = true
                            existing.right.visible = false
                            if existing.right.id and Onyx.Buttons[existing.right.id] and Onyx.Buttons[existing.right.id].Widget == existing.right then
                                Onyx.Buttons[existing.right.id] = nil
                            end
                        end
                        rightWidget._parentPair = existing
                        existing.right = rightWidget
                        invalidateWindowSearch(Window)
                        return Window:_widgetHandle(rightWidget)
                    end
                    local container = widget._container or Section.widgets
                    local pair = {
                        type = "buttonpair",
                        left = widget,
                        right = rightWidget,
                        visible = true,
                        _section = Section,
                        _container = container,
                        dependencyBox = widget.dependencyBox,
                    }
                    local replaced = false
                    for i = 1, #container do
                        if container[i] == widget then
                            container[i] = pair
                            replaced = true
                            break
                        end
                    end
                    if not replaced then
                        container[#container + 1] = pair
                    end
                    widget._parentPair = pair
                    rightWidget._parentPair = pair
                    invalidateWindowSearch(Window)
                    return Window:_widgetHandle(rightWidget)
                end
                return handle
            end

            function Section:AddButtonPair(left, right)
                local _, leftInfo = infoArgs(left)
                local _, rightInfo = infoArgs(right)
                leftInfo = leftInfo or {}
                rightInfo = rightInfo or {}
                local leftWidget = {
                    type = "button",
                    label = leftInfo.Text or leftInfo.Label or tostring(left or "Button"),
                    callback = leftInfo.Callback or leftInfo.Func,
                    tooltip = leftInfo.Tooltip,
                    disabled = leftInfo.Disabled == true,
                    visible = leftInfo.Visible ~= false,
                    _doubleConfirm = leftInfo.DoubleClick == true or nil,
                    _confirmPending = false,
                }
                local rightWidget = {
                    type = "button",
                    label = rightInfo.Text or rightInfo.Label or tostring(right or "Sub button"),
                    callback = rightInfo.Callback or rightInfo.Func,
                    tooltip = rightInfo.Tooltip,
                    disabled = rightInfo.Disabled == true,
                    visible = rightInfo.Visible ~= false,
                    _doubleConfirm = rightInfo.DoubleClick == true or nil,
                    _confirmPending = false,
                }
                local pair = register({ type = "buttonpair", left = leftWidget, right = rightWidget, visible = true })
                leftWidget._parentPair = pair
                rightWidget._parentPair = pair
                return Window:_widgetHandle(leftWidget), Window:_widgetHandle(rightWidget)
            end

            local dependencyBox
            function Section:AddTabbox(tabNames)
                local maxHeight
                if type(tabNames) == "table" then maxHeight = tabNames.MaxHeight end
                assert(maxHeight == nil or (type(maxHeight) == "number" and maxHeight > 0), "MaxHeight must be a positive number or nil!")
                local widget = register({ type = "sectiontabs", tabs = {}, active = 1, visible = true, maxHeight = maxHeight })
                local boxName = type(tabNames) == "table" and tabNames.Name or nil
                local namedTabs, tabSerial = {}, 0
                setmetatable(widget.tabs, { __index = function(_, key)
                    if type(key) == "string" then return namedTabs[key] end
                end })
                local Tabbox = { Widget = widget, Tabs = widget.tabs, Name = boxName, MaxHeight = maxHeight, Destroyed = false, _namedTabs = namedTabs }
                setmetatable(Tabbox, { __index = function(_, key)
                    if key == "ActiveTab" then return widget.tabs[widget.active] end
                end })
                widget._tabbox = Tabbox
                function Tabbox:SetMaxHeight(height)
                    assert(not widget.destroyed, "Tabbox was destroyed!")
                    assert(height == nil or (type(height) == "number" and height > 0), "MaxHeight must be a positive number or nil!")
                    self.MaxHeight, widget.maxHeight = height, height
                end
                if boxName then Tab.Tabboxes[boxName] = Tabbox else Tab.Tabboxes[#Tab.Tabboxes + 1] = Tabbox end
                local function attachTabApi(tab)
                    function tab:SetMaxHeight(height)
                        assert(not widget.destroyed and not self.destroyed, "Tabbox tab was destroyed!")
                        assert(height == nil or (type(height) == "number" and height > 0), "MaxHeight must be a positive number or nil!")
                        self.MaxHeight = height
                    end
                    function tab:Show()
                        assert(not widget.destroyed and not self.destroyed, "Tabbox tab was destroyed!")
                        for i, candidate in ipairs(widget.tabs) do
                            if candidate == self then Window:_selectTabbox(widget, i); return end
                        end
                    end
                    function tab:Hide()
                        assert(not widget.destroyed and not self.destroyed, "Tabbox tab was destroyed!")
                        if widget.tabs[widget.active] == self then Window:_selectTabbox(widget, 0) end
                    end
                    function tab:Destroy()
                        if self.destroyed then return end
                        if Window.ScrollTarget == self then Window.ScrollTarget = nil; Window:_releaseInteraction(self) end
                        self.destroyed, self.Destroyed = true, true
                        if namedTabs[self._registryKey] == self then namedTabs[self._registryKey] = nil end
                        for i = #self.widgets, 1, -1 do
                            if self.widgets[i] then Window:_destroyWidget(self.widgets[i]) end
                        end
                        table.clear(self.widgets)
                        local active = widget.tabs[widget.active]
                        for i, candidate in ipairs(widget.tabs) do
                            if candidate == self then
                                table.remove(widget.tabs, i)
                                if active == self then
                                    widget.active = #widget.tabs > 0 and math.min(i, #widget.tabs) or 0
                                elseif active and widget.active > i then
                                    widget.active = widget.active - 1
                                end
                                break
                            end
                        end
                        invalidateWindowSearch(Window)
                    end
                    return setmetatable(tab, {
                        __index = function(_, key)
                            if key == "AddDependencyBox" or key == "AddDependencyGroupbox" then
                                return function()
                                    assert(not widget.destroyed and not tab.destroyed, "Tabbox tab was destroyed!")
                                    return dependencyBox(widget.dependencyBox, tab.widgets, tab)
                                end
                            end
                            local method = Section[key]
                            if type(method) ~= "function" then return nil end
                            return function(_, ...)
                                assert(not widget.destroyed and not tab.destroyed, "Tabbox tab was destroyed!")
                                local prevLen = #Section.widgets
                                local r1, r2 = method(Section, ...)
                                while #Section.widgets > prevLen do
                                    local moved = table.remove(Section.widgets, prevLen + 1)
                                    moved._container = tab.widgets
                                    tab.widgets[#tab.widgets + 1] = moved
                                end
                                return r1, r2
                            end
                        end,
                    })
                end
                function Tabbox:AddTab(name, icon, maxHeight)
                    assert(not widget.destroyed, "Tabbox was destroyed!")
                    assert(icon == nil or type(icon) == "string" or type(icon) == "number", "Tabbox icon must be a string or number!")
                    assert(maxHeight == nil or (type(maxHeight) == "number" and maxHeight > 0), "MaxHeight must be a positive number or nil!")
                    tabSerial = tabSerial + 1
                    local unnamed = name == nil or tostring(name):match("^%s*$") ~= nil
                    local tabName = unnamed and ("Tab " .. tostring(tabSerial)) or tostring(name)
                    local key = unnamed and tostring(tabSerial) or tabName
                    local iconName, iconURL, iconData
                    if icon ~= nil and icon ~= "" then
                        if isImageData(icon) then
                            iconData = icon
                        elseif type(icon) == "string" and icon:match("^[%a][%w%-]*$") then
                            iconName = icon
                        else
                            local assetId = type(icon) == "string" and icon:match("^rbxassetid://(%d+)$")
                            iconURL = imageUrl(assetId or icon)
                        end
                    else
                        icon = nil
                    end
                    local tab = attachTabApi({ name = tabName, Name = tabName, Icon = icon, MaxHeight = maxHeight, _unnamed = unnamed, _iconName = iconName, _iconURL = iconURL, _iconData = iconData, Type = "SubTab", widgets = {}, Destroyed = false, destroyed = false, _registryKey = key })
                    if iconName then
                        Window:_preloadIcon(iconName)
                    elseif iconURL and not iconData and Window.ImagesEnabled then
                        tab._iconRequested = true
                        RequestImage(iconURL, function(data)
                            if not tab.destroyed and not widget.destroyed then
                                tab._iconData = data
                                tab._iconRetry = nil
                            end
                        end, function()
                            tab._iconRequested = false
                        end)
                    end
                    widget.tabs[#widget.tabs + 1] = tab
                    namedTabs[key] = tab
                    if widget.active == 0 then widget.active = #widget.tabs end
                    invalidateWindowSearch(Window)
                    return tab, key
                end
                function Tabbox:GetTab(index)
                    return widget.tabs[index]
                end
                function Tabbox:SetActive(index)
                    local target = widget.tabs[index]
                    if target then target:Show() end
                end
                function Tabbox:Destroy()
                    Window:_destroyWidget(widget)
                end
                if type(tabNames) == "table" then
                    for _, name in ipairs(tabNames) do
                        Tabbox:AddTab(name)
                    end
                elseif type(tabNames) == "string" then
                    Tabbox:AddTab(tabNames)
                end
                return Tabbox
            end
            Section.AddTabs = Section.AddTabbox
            Section.AddSubButton = Section.AddButtonPair

            function Section:AddToggle(label, default, callback, keybind)
                local _, info = infoArgs(label, default)
                local id = resolveWidgetId(label, info)
                local widget = register({
                    type = Onyx.ForceCheckbox and "checkbox" or "toggle",
                    id = id,
                    label = info and (info.Text or info.Label) or (type(label) == "string" and label or "Toggle"),
                    value = info and info.Default == true or default == true,
                    _default = info and info.Default == true or default == true,
                    callback = info and info.Callback or callback,
                    changed = info and info.Changed or nil,
                    keybind = info and info.Keybind or keybind,
                    tooltip = info and info.Tooltip,
                    risky = info and info.Risky == true,
                    listening = false,
                    disabled = info and info.Disabled == true,
                    visible = not (info and info.Visible == false),
                })
                local handle = Window:_widgetHandle(widget, {
                    Get = function()
                        return widget.value
                    end,
                    Set = function(_, value)
                        widget.value = value == true
                        Window:_syncToggleKeypickerAddons(widget)
                        _fire(widget, widget.value)
                    end,
                    SetKey = function(_, key)
                        widget.keybind = key
                    end,
                    OnChanged = function(_, cb)
                        widget.changed = cb
                    end,
                })
                handle.AddColorPicker = makeAddColorPickerClosure(widget, true)
                handle.AddKeyPicker = makeAddKeyPickerClosure(widget, true)
                return handle
            end

            function Section:AddCheckbox(label, default, callback, keybind)
                local _, info = infoArgs(label, default)
                local id = resolveWidgetId(label, info)
                local widget = register({
                    type = "checkbox",
                    id = id,
                    label = info and (info.Text or info.Label) or (type(label) == "string" and label or "Checkbox"),
                    value = info and info.Default == true or default == true,
                    _default = info and info.Default == true or default == true,
                    callback = info and info.Callback or callback,
                    changed = info and info.Changed or nil,
                    keybind = info and info.Keybind or keybind,
                    tooltip = info and info.Tooltip,
                    risky = info and info.Risky == true,
                    listening = false,
                    disabled = info and info.Disabled == true,
                    visible = not (info and info.Visible == false),
                })
                local handle = Window:_widgetHandle(widget, {
                    Get = function()
                        return widget.value
                    end,
                    Set = function(_, value)
                        widget.value = value == true
                        Window:_syncToggleKeypickerAddons(widget)
                        _fire(widget, widget.value)
                    end,
                    SetKey = function(_, key)
                        widget.keybind = key
                    end,
                    OnChanged = function(_, cb)
                        widget.changed = cb
                    end,
                })
                handle.AddColorPicker = makeAddColorPickerClosure(widget, true)
                handle.AddKeyPicker = makeAddKeyPickerClosure(widget, true)
                return handle
            end

            function Section:AddSlider(label, config, callback)
                local _, info = infoArgs(label, config)
                if info then
                    config = info
                end
                config = type(config) == "table" and config or {}
                local id = resolveWidgetId(label, info or config)
                local minValue = tonumber(config.Min) or 0
                local maxValue = tonumber(config.Max) or 100
                assert(minValue <= maxValue, "Slider minimum cannot exceed maximum!")
                local rounding = config.Rounding or config.Precision or 0
                if config.Round == false then rounding = false end
                local default = config.Default
                if default == nil then
                    default = minValue
                end
                default = clamp(default, minValue, maxValue)
                if rounding ~= false then default = roundNumber(default, rounding) end
                local widget = register({
                    type = "slider",
                    id = id,
                    label = config.Text or config.Label or label or "Slider",
                    Text = config.Text or config.Label or label or "Slider",
                    min = minValue,
                    max = maxValue,
                    Min = minValue,
                    Max = maxValue,
                    value = clamp(default, minValue, maxValue),
                    Value = clamp(default, minValue, maxValue),
                    _default = clamp(default, minValue, maxValue),
                    prefix = config.Prefix or "",
                    suffix = config.Suffix or "",
                    rounding = rounding,
                    integer = config.Integer == true,
                    compact = config.Compact == true,
                    hideMax = config.HideMax == true,
                    formatDisplayValue = config.FormatDisplayValue,
                    callback = config.Callback or callback,
                    changed = config.Changed,
                    tooltip = config.Tooltip,
                    disabledTooltip = config.DisabledTooltip,
                    allowRightClickInput = config.AllowRightClickInput == true,
                    disabled = config.Disabled == true,
                    visible = config.Visible ~= false,
                })
                return Window:_widgetHandle(widget)
            end
            local function listPlayers(excludeLocal)
                local result = {}

                for _, p in ipairs(Players:GetPlayers()) do
                    if not (excludeLocal and p == Players.LocalPlayer) then
                        result[#result + 1] = p.Name
                    end
                end
                table.sort(result)
                return result
            end
            local function listTeams()
                local result = {}
                local svc = game:GetService("Teams")
                if svc then
                    for _, t in ipairs(svc:GetChildren()) do
                        if t:IsA("Team") then
                            result[#result + 1] = t.Name
                        end
                    end
                    table.sort(result)
                end
                return result
            end
            local function specialDropdownValues(config)
                if config.SpecialType == "Player" then
                    return listPlayers(config.ExcludeLocalPlayer == true)
                end
                if config.SpecialType == "Team" then
                    return listTeams()
                end
                return nil
            end
            local function refreshSpecialDropdown(widget, config)
                local specialType = config.SpecialType
                if specialType ~= "Player" and specialType ~= "Team" then
                    return
                end
                local interval = specialType == "Player" and (tonumber(config.RefreshInterval) or 2) or 5
                interval = math.max(0.25, interval)
                local specialConfig = { SpecialType = specialType, ExcludeLocalPlayer = config.ExcludeLocalPlayer == true }
                task.spawn(function()
                    while Window.Running and not Onyx.Unloaded and not widget.destroyed do
                        task.wait(interval)
                        if Window.Running and not Onyx.Unloaded and not widget.destroyed then
                            local values = specialDropdownValues(specialConfig)
                            local same = widget.optionLabels == nil and widget.optionSource == nil and #values == #widget.options
                            if same then
                                for i, value in ipairs(values) do
                                    if widget.options[i] ~= value then same = false; break end
                                end
                            end
                            if not same then updateDropdownOptions(widget, values) end
                        end
                    end
                end)
            end

            function Section:AddDropdown(label, optionsList, default, config, callback)
                local info = nil
                if type(label) == "table" then
                    info = label
                elseif
                    type(optionsList) == "table"
                    and (
                        optionsList.Values ~= nil
                        or optionsList.Options ~= nil
                        or optionsList.Text ~= nil
                        or optionsList.Label ~= nil
                        or optionsList.Default ~= nil
                        or optionsList.Multi ~= nil
                        or optionsList.SpecialType ~= nil
                    )
                then
                    info = optionsList
                end
                if info then
                    optionsList = info.Values or info.Options or {}
                    default = info.Default
                    config = info
                    callback = info.Callback
                end
                if type(config) == "function" then
                    callback = config
                    config = {}
                end
                config = config or {}

                local specialValues = specialDropdownValues(config)
                if specialValues then
                    optionsList = specialValues
                end
                if config.Multi == true then
                    return Section:AddMultiDropdown(label, optionsList, default, config, callback)
                end
                local originalOptions = optionsList or {}
                local optionLabels, optionSource
                optionsList, optionLabels, optionSource = normalizeDropdownValues(originalOptions)
                local searchable = config.Searchable == true
                local id = resolveWidgetId(label, config)
                if not optionLabels and type(default) == "number" and originalOptions[default] ~= nil then
                    default = originalOptions[default]
                end
                if default ~= nil and not hasOption(optionsList, default) then default = nil end
                local widget = register({
                    type = "dropdown",
                    id = id,
                    label = config.Text or config.Label or (type(label) == "string" and label or "Dropdown"),
                    options = optionsList,
                    optionLabels = optionLabels and normalizeOptionMap(optionLabels) or nil,
                    _optionLabelSource = optionLabels,
                    optionSource = optionSource,
                    value = default,
                    _default = default,
                    allowNull = config.AllowNull == true,
                    placeholder = config.Placeholder or "---",
                    maxVisible = config.MaxVisible or config.MaxVisibleDropdownItems or 6,
                    callback = callback,
                    changed = config.Changed,
                    tooltip = config.Tooltip,
                    disabledTooltip = config.DisabledTooltip,
                    disabled = config.Disabled == true,
                    disabledValues = config.DisabledValues or {},
                    keepDisabledValuePosition = config.KeepDisabledValuePosition == true,
                    valueImages = normalizeOptionMap(config.ValueImages or {}),
                    dragSelect = config.AllowDragSelect == true or config.DragSelect == true,
                    searchable = searchable,
                    _searchText = searchable and "" or nil,
                    specialType = config.SpecialType,
                    formatDisplayValue = config.FormatDisplayValue or config.FormatValue,
                    formatListValue = config.FormatListValue or config.FormatValue,
                    visible = config.Visible ~= false,
                    popup = nil,
                })
                refreshSpecialDropdown(widget, config)
                return Window:_widgetHandle(widget)
            end

            function Section:AddMultiDropdown(label, optionsList, default, config, callback)
                local info = nil
                if type(label) == "table" then
                    info = label
                elseif
                    type(optionsList) == "table"
                    and (
                        optionsList.Values ~= nil
                        or optionsList.Options ~= nil
                        or optionsList.Text ~= nil
                        or optionsList.Label ~= nil
                        or optionsList.Default ~= nil
                        or optionsList.Multi ~= nil
                        or optionsList.SpecialType ~= nil
                    )
                then
                    info = optionsList
                end
                if info then
                    optionsList = info.Values or info.Options or {}
                    default = info.Default
                    config = info
                    callback = info.Callback
                end
                if type(config) == "function" then
                    callback = config
                    config = {}
                end
                config = config or {}
                local specialValues = specialDropdownValues(config)
                if specialValues then
                    optionsList = specialValues
                end
                local originalOptions = optionsList or {}
                local optionLabels, optionSource
                optionsList, optionLabels, optionSource = normalizeDropdownValues(originalOptions)
                local selected = {}

                if default ~= nil then
                    if type(default) == "table" then
                        if #default > 0 and type(default[1]) ~= "boolean" then
                            for _, value in ipairs(default) do
                                local resolved = value
                                if not optionLabels and type(value) == "number" and not hasOption(optionsList, value) and originalOptions[value] ~= nil then resolved = originalOptions[value] end
                                if hasOption(optionsList, resolved) then selected[dropdownOptionKey(resolved)] = true end
                            end
                        else
                            for k, v in pairs(default) do
                                if v == true and hasOption(optionsList, k) then
                                    selected[dropdownOptionKey(k)] = true
                                end
                            end
                        end
                    elseif not optionLabels and type(default) == "number" and originalOptions[default] ~= nil then
                        selected[dropdownOptionKey(originalOptions[default])] = true
                    elseif hasOption(optionsList, default) then
                        selected[dropdownOptionKey(default)] = true
                    end
                end
                local resolvedDefault = default
                if default ~= nil then
                    resolvedDefault = {}
                    for value in pairs(selected) do resolvedDefault[value] = true end
                end
                local searchable = config.Searchable == true
                local id = resolveWidgetId(label, config)
                local widget = register({
                    type = "multidropdown",
                    id = id,
                    label = config.Text or config.Label or (type(label) == "string" and label or "MultiDropdown"),
                    options = optionsList,
                    optionLabels = optionLabels and normalizeOptionMap(optionLabels) or nil,
                    _optionLabelSource = optionLabels,
                    optionSource = optionSource,
                    selected = selected,
                    allowNull = config.AllowNull == true,
                    _default = resolvedDefault,
                    min = config.Min or 0,
                    max = config.Max or math.huge,
                    maxVisible = config.MaxVisible or config.MaxVisibleDropdownItems or 6,
                    callback = callback,
                    changed = config.Changed,
                    tooltip = config.Tooltip,
                    disabled = config.Disabled == true,
                    disabledValues = config.DisabledValues or {},
                    keepDisabledValuePosition = config.KeepDisabledValuePosition == true,
                    valueImages = normalizeOptionMap(config.ValueImages or {}),
                    dragSelect = config.AllowDragSelect == true or config.DragSelect == true,
                    searchable = searchable,
                    _searchText = searchable and "" or nil,
                    specialType = config.SpecialType,
                    formatDisplayValue = config.FormatDisplayValue or config.FormatValue,
                    formatListValue = config.FormatListValue or config.FormatValue,
                    visible = config.Visible ~= false,
                    popup = nil,
                })
                refreshSpecialDropdown(widget, config)
                return Window:_widgetHandle(widget)
            end

            function Section:AddKeybind(label, default, callback)
                local _, info = infoArgs(label, default)
                local id = resolveWidgetId(label, info)
                local rawDefault = info and info.Default or (not info and default or nil)
                local resolvedKey = (rawDefault ~= 0 and rawDefault ~= "None" and rawDefault ~= "") and rawDefault or nil
                local widget = register({
                    type = "keybind",
                    id = id,
                    label = info and (info.Text or info.Label) or (type(label) == "string" and label or "Keybind"),
                    value = resolvedKey,
                    mode = info and (info.Mode or info.ModeName) or "Hold",
                    noUI = info and info.NoUI == true,
                    menuVisible = not (info and info.MenuVisible == false),
                    callback = info and (info.Callback or info.Clicked) or callback,
                    changed = info and (info.Changed or info.ChangedCallback) or nil,
                    tooltip = info and info.Tooltip,
                    listening = false,
                    disabled = info and info.Disabled == true,
                    visible = not (info and info.Visible == false),
                    _state = false,
                    _prevHeld = false,
                })
                if info and info.Popup ~= nil then
                    local enabled, modes = resolveKeybindPopupConfig(info.Popup)
                    widget.popupEnabled = enabled
                    widget.popupModes = modes
                elseif info and type(info.Modes) == "table" then
                    widget.popupModes = info.Modes
                end
                return Window:_widgetHandle(widget)
            end

            function Section:AddColorPicker(label, info)
                local _, config = infoArgs(label, info)
                config = config or {}
                local id = resolveWidgetId(label, config)
                local default = Color3.new(1, 1, 1)
                if config.Default ~= nil then
                    default = normalizeColorInput(config.Default)
                    assert(default, "AddColorPicker: invalid Default color!")
                end
                local defaultTrans = windowHelpers.normalizeTransparency(config.Transparency)
                local hue, sat, vib = rgbToHsv(default)
                local widget = register({
                    type = "colorpicker",
                    id = id,
                    label = config.Text or config.Label or config.Title or (type(label) == "string" and label or "ColorPicker"),
                    title = config.Title,
                    value = default,
                    _default = default,
                    _defaultTransparency = defaultTrans,
                    hue = hue,
                    sat = sat,
                    vib = vib,
                    transparency = defaultTrans,
                    transparencyEnabled = config.Transparency ~= nil,
                    callback = config.Callback,
                    changed = config.Changed,
                    tooltip = config.Tooltip,
                    disabled = config.Disabled == true,
                    visible = config.Visible ~= false,
                    popup = nil,
                })
                return Window:_widgetHandle(widget)
            end

            function Section:AddColorPickerPair(leftLabel, leftInfo, rightLabel, rightInfo)
                local function makeWidget(labelValue, infoValue)
                    local _, config = infoArgs(labelValue, infoValue)
                    config = config or {}
                    local id = resolveWidgetId(labelValue, config)
                    local default = Color3.new(1, 1, 1)
                    if config.Default ~= nil then
                        default = normalizeColorInput(config.Default)
                        assert(default, "AddColorPickerPair: invalid Default color!")
                    end
                    local defaultTrans = windowHelpers.normalizeTransparency(config.Transparency)
                    local hue, sat, vib = rgbToHsv(default)
                    return {
                        type = "colorpicker",
                        id = id,
                        label = config.Text or config.Label or config.Title or (type(labelValue) == "string" and labelValue or "ColorPicker"),
                        title = config.Title,
                        value = default,
                        _default = default,
                        _defaultTransparency = defaultTrans,
                        hue = hue,
                        sat = sat,
                        vib = vib,
                        transparency = defaultTrans,
                        transparencyEnabled = config.Transparency ~= nil,
                        callback = config.Callback,
                        changed = config.Changed,
                        tooltip = config.Tooltip,
                        disabled = config.Disabled == true,
                        visible = config.Visible ~= false,
                        popup = nil,
                    }
                end
                local leftWidget = makeWidget(leftLabel, leftInfo)
                local rightWidget = makeWidget(rightLabel, rightInfo)
                local pair = register({ type = "colorpair", left = leftWidget, right = rightWidget, visible = true })
                leftWidget._parentPair = pair
                rightWidget._parentPair = pair
                return Window:_widgetHandle(leftWidget), Window:_widgetHandle(rightWidget)
            end

            function Section:AddTextbox(label, default, callback, placeholder)
                local _, info = infoArgs(label, default)
                local id = resolveWidgetId(label, info)
                local initVal = info and tostring(info.Default or "") or (default ~= nil and tostring(default) or "")
                local widget = register({
                    type = "textbox",
                    id = id,
                    label = info and (info.Text or info.Label) or (type(label) == "string" and label or "Textbox"),
                    value = initVal,
                    _default = initVal,
                    _lastValid = initVal,
                    callback = info and info.Callback or callback,
                    changed = info and info.Changed or nil,
                    tooltip = info and info.Tooltip,
                    placeholder = info and (info.Placeholder or "") or placeholder or "...",
                    numeric = info and info.Numeric == true,
                    finished = info and info.Finished == true,
                    maxLength = info and tonumber(info.MaxLength) or nil,
                    allowEmpty = not (info and info.AllowEmpty == false),
                    emptyReset = info and info.EmptyReset or nil,
                    verifyValue = info and info.VerifyValue or nil,
                    clearTextOnFocus = info and info.ClearTextOnFocus == true,
                    clearTextOnBlur = info and info.ClearTextOnBlur == true,
                    disabled = info and info.Disabled == true,
                    visible = not (info and info.Visible == false),
                })
                return Window:_widgetHandle(widget)
            end

            Section.AddInput = Section.AddTextbox
            Section.AddKeyPicker = Section.AddKeybind
            Section.AddDivider = function(_, value)
                local info = type(value) == "table" and value or { Text = type(value) == "string" and value or nil }
                local margin = tonumber(info.Margin) or 0
                return Window:_widgetHandle(register({
                    type = "divider",
                    text = info.Text and tostring(info.Text) or nil,
                    marginTop = tonumber(info.MarginTop) or margin,
                    marginBottom = tonumber(info.MarginBottom) or margin,
                    visible = info.Visible ~= false,
                }))
            end
            dependencyBox = function(parent, container, containerOwner)
                local box = { dependencies = {}, parent = parent, destroyed = false }
                local probe = { dependencyBox = box }
                local target = container or Section.widgets
                local function assertActive()
                    assert(not Section.destroyed and not (containerOwner and containerOwner.destroyed), "Dependency box container was destroyed!")
                    local current = box
                    while current do
                        assert(not current.destroyed, "Dependency box was destroyed!")
                        current = rawget(current, "parent")
                    end
                end
                function box:SetupDependencies(dependencies)
                    assertActive()
                    assert(type(dependencies) == "table", "Dependencies must be a table!")
                    for _, dependency in ipairs(dependencies) do
                        assert(type(dependency) == "table" and dependency[1] ~= nil and dependency[2] ~= nil, "Invalid dependency!")
                    end
                    self.dependencies = dependencies
                    invalidateWindowSearch(Window)
                    Onyx:UpdateDependencyBoxes(true)
                    return self
                end
                function box:Update()
                    assertActive()
                    Onyx:UpdateDependencyBoxes(true)
                    return dependencyVisible(probe)
                end
                function box:Destroy()
                    if self.destroyed then return end
                    self.destroyed = true
                    for i = #target, 1, -1 do
                        local widget = target[i]
                        local owner = widget and widget.dependencyBox
                        while owner and owner ~= self do owner = rawget(owner, "parent") end
                        if owner == self then Window:_destroyWidget(widget) end
                    end
                    invalidateWindowSearch(Window)
                end
                return setmetatable(box, {
                    __index = function(_, key)
                        if key == "Visible" then return not Section.destroyed and not (containerOwner and containerOwner.destroyed) and dependencyVisible(probe) end
                        if key == "AddDependencyBox" or key == "AddDependencyGroupbox" then
                            return function() assertActive(); return dependencyBox(box, target, containerOwner) end
                        end
                        local method = Section[key]
                        if type(method) ~= "function" then return nil end
                        return function(_, ...)
                            assertActive()
                            local prevLen = #Section.widgets
                            local r1, r2 = method(Section, ...)
                            if target == Section.widgets then
                                for i = prevLen + 1, #Section.widgets do Section.widgets[i].dependencyBox = box end
                            else
                                while #Section.widgets > prevLen do
                                    local moved = table.remove(Section.widgets, prevLen + 1)
                                    moved.dependencyBox = box
                                    moved._container = target
                                    target[#target + 1] = moved
                                end
                            end
                            if r1 and r1.Widget then r1.Widget.dependencyBox = box end
                            if r2 and r2.Widget then r2.Widget.dependencyBox = box end
                            return r1, r2
                        end
                    end,
                })
            end
            function Section:AddDependencyBox()
                return dependencyBox()
            end
            function Section:AddDependencyGroupbox()
                return dependencyBox()
            end
            function Section:SetCollapsed(collapsed)
                Section.collapsed = collapsed == true
                if Section.disableCollapsing then Section.collapsed = false end
                if Section.collapsed then Window:_closeClippedWidget(Section) end
            end
            function Section:ToggleCollapsed()
                if not Section.disableCollapsing then
                    Section.collapsed = not Section.collapsed
                    if Section.collapsed then Window:_closeClippedWidget(Section) end
                end
            end
            function Section:SetMaxHeight(height)
                assert(not Section.destroyed, "Groupbox was destroyed!")
                assert(height == nil or (type(height) == "number" and height > 0), "MaxHeight must be a positive number or nil!")
                Section.MaxHeight, Section.maxHeight = height, height
            end
            function Section:SetVisible(visible)
                Section.visible = visible == true
                if not Section.visible then Window:_closeClippedWidget(Section) end
                invalidateWindowSearch(Window)
            end
            function Section:Show()
                self:SetVisible(true)
            end
            function Section:Hide()
                self:SetVisible(false)
            end
            function Section:SetDescription(desc)
                Section.description = desc and tostring(desc) or nil
                invalidateWindowSearch(Window)
            end
            function Section:Resize()
            end
            function Section:Destroy()
                if Section.destroyed then return end
                if Section.PoppedOut then
                    Section:SetPoppedOut(false)
                end
                Section.destroyed = true
                Section.Destroyed = true
                Section.visible = false
                if Tab.Groupboxes[Section.Name] == Section then Tab.Groupboxes[Section.Name] = nil end
                invalidateWindowSearch(Window)
                Window:_closeClippedWidget(Section)
                for i = #Section.widgets, 1, -1 do
                    if Section.widgets[i] then Window:_destroyWidget(Section.widgets[i]) end
                end
                table.clear(Section.widgets)
                for i = #Tab.Sections, 1, -1 do
                    if Tab.Sections[i] == Section then table.remove(Tab.Sections, i); break end
                end
            end
            function Section:SetBadge(text, color)
                Section.Badge = text and tostring(text) or nil
                Section.BadgeColor = color
            end
            function Section:SetPoppedOut(value, floatPos)
                local want = value == true
                if want and Section.PopOutEnabled == false then return end
                if want ~= Section.PoppedOut then Window:_closeClippedWidget(Section) end
                Section.PoppedOut = want
                if want then
                    if floatPos ~= nil then
                        if type(floatPos) == "table" or typeof(floatPos) == "Vector2" then
                            local fx = type(floatPos.X) == "table" and floatPos.X.Offset or floatPos.X
                            local fy = type(floatPos.Y) == "table" and floatPos.Y.Offset or floatPos.Y
                            if type(fx) == "number" and type(fy) == "number" then
                                Section.PopOutPos = { X = fx, Y = fy }
                            end
                        end
                    elseif not Section.PopOutPos and Section._lastRenderPos then
                        Section.PopOutPos = { X = Section._lastRenderPos.X, Y = Section._lastRenderPos.Y }
                    end
                    local found = false
                    for i = 1, #Window.PoppedOutSections do
                        if Window.PoppedOutSections[i] == Section then found = true; break end
                    end
                    if not found then
                        Window.PoppedOutSections[#Window.PoppedOutSections + 1] = Section
                    end
                else
                    Section.PopOutScroll = 0
                    for i = #Window.PoppedOutSections, 1, -1 do
                        if Window.PoppedOutSections[i] == Section then
                            table.remove(Window.PoppedOutSections, i)
                        end
                    end
                end
            end
            function Section:TogglePoppedOut()
                Section:SetPoppedOut(not Section.PoppedOut)
            end
            function Section:SetMaxPopOutHeight(height)
                Section.PopOutMaxHeight = height and tonumber(height) or nil
            end
            function Section:SetPopOutWidth(width)
                Section.PopOutWidth = width and tonumber(width) or nil
            end
            function Section:RefreshPopOutPlaceholder()
            end
            return Section
        end

        Tab.AddGroupbox = Tab.AddSection
        function Tab:AddLeftGroupbox(name, icon, config)
            return Tab:AddSection(name, "Left", icon, config)
        end
        function Tab:AddRightGroupbox(name, icon, config)
            return Tab:AddSection(name, "Right", icon, config)
        end
        local function attachTabboxPopOut(tabbox, section)
            tabbox.PoppedOut = section.PoppedOut
            tabbox.PopOutEnabled = section.PopOutEnabled
            tabbox.PopOutMaxHeight = section.PopOutMaxHeight
            tabbox.PopOutWidth = section.PopOutWidth
            function tabbox:SetPoppedOut(value, floatPos)
                section:SetPoppedOut(value, floatPos)
                tabbox.PoppedOut = section.PoppedOut
            end
            function tabbox:TogglePoppedOut()
                section:TogglePoppedOut()
                tabbox.PoppedOut = section.PoppedOut
            end
            function tabbox:SetMaxPopOutHeight(height)
                section:SetMaxPopOutHeight(height)
                tabbox.PopOutMaxHeight = section.PopOutMaxHeight
            end
            function tabbox:SetPopOutWidth(width)
                section:SetPopOutWidth(width)
                tabbox.PopOutWidth = section.PopOutWidth
            end
            function tabbox:RefreshPopOutPlaceholder()
                section:RefreshPopOutPlaceholder()
            end
            function tabbox:Destroy()
                section:Destroy()
            end
            return tabbox
        end
        local function addStandaloneTabbox(side, config)
            local name = type(config) == "string" and config or (type(config) == "table" and config.Name or nil)
            local maxHeight
            if type(config) == "table" then maxHeight = config.MaxHeight end
            assert(maxHeight == nil or (type(maxHeight) == "number" and maxHeight > 0), "MaxHeight must be a positive number or nil!")
            local section = Tab:AddSection("__tabbox", side, nil, type(config) == "table" and config or nil)
            return attachTabboxPopOut(section:AddTabbox({ Name = name, MaxHeight = maxHeight }), section)
        end
        function Tab:AddLeftTabbox(config) return addStandaloneTabbox("Left", config) end
        function Tab:AddRightTabbox(config) return addStandaloneTabbox("Right", config) end
        Tab.AddTabbox = Tab.AddLeftTabbox

        function Tab:AddKeyBox(callback)
            local section = Tab.Sections[1] or Tab:AddSection("__keytab", "Left")
            local widget = {
                type = "keybox",
                value = "",
                placeholder = "Key",
                executeCallback = callback,
                visible = true,
            }
            section.widgets[#section.widgets + 1] = widget
            return Window:_widgetHandle(widget, {
                Get = function()
                    return widget.value
                end,
                Set = function(_, value)
                    widget.value = tostring(value or "")
                end,
                SetValue = function(selfHandle, value)
                    return selfHandle:Set(value)
                end,
            })
        end
        function Tab:UpdateWarningBox(info)
            info = info or {}
            self.WarningBox = self.WarningBox or {
                Visible = false,
                Title = "Warning",
                Text = "",
                IsNormal = false,
            }
            if type(info.Visible) == "boolean" then self.WarningBox.Visible = info.Visible end
            if type(info.IsNormal) == "boolean" then self.WarningBox.IsNormal = info.IsNormal end
            if type(info.Title) == "string" then self.WarningBox.Title = info.Title end
            if type(info.Text) == "string" then self.WarningBox.Text = info.Text end
            return self.WarningBox
        end
        function Tab:SetBadge(text, color)
            self.Badge = text and tostring(text) or nil
            self.BadgeColor = color
        end
        return Tab
    end

    function Window:AddTab(name, icon, config)
        return self:_createTabObject(name, icon, config, nil)
    end

    function Window:SelectTab(nameOrTab)
        if type(nameOrTab) == "string" then
            for _, tab in ipairs(self.Tabs) do
                if tab.Name == nameOrTab then
                    tab:Select()
                    return
                end
            end
        elseif type(nameOrTab) == "table" then
            nameOrTab:Select()
        end
    end

    function Window:AddKeyTab(name)
        local tab = self:AddTab(name or "Key System", "key")
        tab.IsKeyTab = true
        local section = tab:AddSection("__keytab", "Left")
        function tab:AddLabel(text)
            local info = type(text) == "table" and text or nil
            local widget = {
                type = "label",
                text = info and (info.Text or info.Label) or tostring(text or ""),
                tooltip = info and info.Tooltip,
                visible = not (info and info.Visible == false),
            }
            section.widgets[#section.widgets + 1] = widget
            return Window:_widgetHandle(widget)
        end
        return tab
    end

    task.spawn(function()
        if not Window._ready and Window._preloadEnabled and Window.ImagesEnabled then
            task.wait(0.05)
            Window:WaitReady(Window._preloadTimeout)
        else
            Window._ready = true
        end
        local nextGameCheck = tick() + 1.0
        while Window.Running and not Window.Destroyed do
            local nowTick = tick()
            if nowTick >= nextGameCheck then
                nextGameCheck = nowTick + 1.0
                local okG, inGame = pcall(function()
                    return game:IsLoaded() and Players and Players.LocalPlayer ~= nil
                end)
                if not okG or not inGame then
                    Onyx:Unload()
                    break
                end
            end
            if UI and UI.GetValue then
                local curState = UI.GetValue(uiStateKey)
                if curState == "unload" or (Window._uiStateToken and curState ~= nil and curState ~= "" and curState ~= Window._uiStateToken) then
                    Onyx:Unload()
                    break
                end
            end
            local idleTime = tick() - Window._lastActivity
            local hasNotifs = Window.Notifications ~= nil and #Window.Notifications > 0
            local busy = hasNotifs or Window.DragOffset or Window.ResizeOffset or Window.SearchFocused or Window.TextTarget or Window.KeyListenTarget or Window.PopOutMove or (idleTime <= 0.3)
            local sleepTime = busy and 0.016 or (idleTime > 2.0 and 0.066 or (idleTime > 1.0 and 0.05 or 0.033))
            task.wait(sleepTime)
            if not Window.Running or Window.Destroyed then break end
            Window:_updateInput()
            local ok, err = pcall(function()
                Window:_render()
            end)
            if not ok then
                Window:_hideUnused()
                if Window._lastRenderError ~= err then
                    warn("[Onyx] Render error: " .. tostring(err))
                    Window._lastRenderError = err
                end
            else
                Window._lastRenderError = nil
            end
            if not Window.Running or Window.Destroyed then break end
            local okInput, errInput = pcall(function()
                Window:_handleGlobalInput()
                Window:_updateInputBlock()
            end)
            if not okInput then
                if type(setrobloxinput) == "function" then setrobloxinput(true) end
                Window.LastRobloxInputBlocked = nil
                if Window._lastInputError ~= errInput then
                    warn("[Onyx] Input error: " .. tostring(errInput))
                    Window._lastInputError = errInput
                end
            else
                Window._lastInputError = nil
            end
        end
    end)
    DialogManager:SetLibrary(Onyx)
    NotificationManager:SetLibrary(Onyx)
    Onyx.ActiveWindow = Window
    Onyx.Window = Window
    Onyx.Toggled = Window.Open == true
    Onyx.ToggleKeybind = Window.MenuKey
    _G.OnyxActiveWindow = Window
    return Window
end

function Onyx:SetupSettingsTab(win)
    local target = win or self.ActiveWindow
    assert(target, "SetupSettingsTab requires an active window!")
    assert(self.EssentialsManager or self.ThemeManager or self.SaveManager, "SetupSettingsTab requires at least one manager addon!")
    local tab = target:AddTab("Settings", "settings")
    if self.EssentialsManager then
        self.EssentialsManager:SetLibrary(self)
        self.EssentialsManager:BuildSection(tab)
    end
    if self.ThemeManager then
        self.ThemeManager:SetLibrary(self)
        self.ThemeManager:ApplyToTab(tab)
    end
    if self.SaveManager then
        self.SaveManager:SetLibrary(self)
        self.SaveManager:IgnoreThemeSettings()
        self.SaveManager:BuildConfigSection(tab)
    end
    return tab
end

function Onyx:Toggle(state)
    if not self.ActiveWindow then
        return nil
    end
    if state == nil then
        self.ActiveWindow:SetVisible(not self.ActiveWindow.Open)
    else
        self.ActiveWindow:SetVisible(state == true)
    end
end
function Onyx:Notify(message, title, duration)
    if not self.ActiveWindow then
        return nil
    end
    return self.ActiveWindow:Notify(message, title, duration)
end
function Onyx:SetCornerRadius(value)
    if self.ActiveWindow then
        self.ActiveWindow:SetCornerRadius(value)
    else
        self.CornerRadius = tonumber(value) or 0
    end
end
function Onyx:GetCornerRadius()
    if self.ActiveWindow then
        return self.ActiveWindow:GetCornerRadius()
    end
    return self.CornerRadius or 4
end

Onyx.Signals = Onyx.Signals or {}
Onyx.UnloadCallbacks = Onyx.UnloadCallbacks or {}

function Onyx:IsLoaded()
    if self.Unloaded or self.Destroyed then return false end
    local win = self.ActiveWindow
    if not win or win.Destroyed or not win.Running then return false end
    if UI and UI.GetValue then
        local cur = UI.GetValue(uiStateKey)
        if cur == "unload" or (win._uiStateToken and cur ~= nil and cur ~= "" and cur ~= win._uiStateToken) then
            return false
        end
    end
    return true
end

function Onyx:GiveSignal(signal)
    if not signal then return nil end
    self.Signals = self.Signals or {}
    self.Signals[#self.Signals + 1] = signal
    if self.ActiveWindow then
        self.ActiveWindow.Signals = self.ActiveWindow.Signals or {}
        self.ActiveWindow.Signals[#self.ActiveWindow.Signals + 1] = signal
    end
    return signal
end
Onyx.GiveConnection = Onyx.GiveSignal

function Onyx:Connect(signal, fn)
    assert(signal and signal.Connect and type(fn) == "function", "Connect requires signal and callback!")
    local conn = signal:Connect(function(...)
        if not self:IsLoaded() then return end
        fn(...)
    end)
    return self:GiveSignal(conn)
end

function Onyx:OnUnload(callback)
    if type(callback) == "function" then
        self.UnloadCallbacks = self.UnloadCallbacks or {}
        self.UnloadCallbacks[#self.UnloadCallbacks + 1] = callback
    end
end

function Onyx:_cleanupRuntime()
    if self.Unloaded then return end
    self.Unloaded = true
    self.Destroyed = true
    self.Toggled = false

    if type(self.Signals) == "table" then
        for _, conn in ipairs(self.Signals) do
            if (type(conn) == "table" or type(conn) == "userdata") and type(conn.Disconnect) == "function" then
                conn:Disconnect()
            end
        end
        self.Signals = {}
    end

    if type(self.UnloadCallbacks) == "table" then
        local cbs = self.UnloadCallbacks
        self.UnloadCallbacks = {}
        for _, cb in ipairs(cbs) do
            pcall(cb)
        end
    end
end

function Onyx:Unload()
    if self.Unloading then return end
    self.Unloading = true

    -- Mark unloaded immediately so parallel script loops exit before teardown finishes
    self:_cleanupRuntime()

    local active = self.ActiveWindow
    if active then
        if type(active.Destroy) == "function" then
            active:Destroy()
        end
        self.ActiveWindow = nil
        self.Window = nil
    end

    if _G.OnyxActiveWindow and _G.OnyxActiveWindow ~= active then
        if type(_G.OnyxActiveWindow.Destroy) == "function" then
            _G.OnyxActiveWindow:Destroy()
        end
    end
    _G.OnyxActiveWindow = nil

    if type(setrobloxinput) == "function" then
        setrobloxinput(true)
    end

    if self.ActiveLoading and self.ActiveLoading.Destroy then
        self.ActiveLoading:Destroy()
    end
    self.ActiveLoading = nil
    self.ActiveDialog = nil
    if type(self.Dialogues) == "table" then table.clear(self.Dialogues) end
    if type(self.Options) == "table" then table.clear(self.Options) end
    if type(self.Toggles) == "table" then table.clear(self.Toggles) end
    if type(self.Labels) == "table" then table.clear(self.Labels) end
    if type(self.Buttons) == "table" then table.clear(self.Buttons) end
    if type(self.Tabs) == "table" then table.clear(self.Tabs) end
    if type(getgenv) == "function" and getgenv().Library == self then
        getgenv().Library = nil
    end

    self.Unloading = false
end

Onyx.Destroy = Onyx.Unload

_G.Onyx = _G.Onyx or {}
_G.Onyx["Library.lua"] = Onyx
if type(getgenv) == "function" then
    getgenv().Library = Onyx
end

return Onyx

