-- Zenith Hub | Ilegal Soccer GUI.
-- Check for shared table across re-executions.
local sharedTable = typeof(shared) == "table" and shared or _G

-- Services.
local playersService = game:GetService("Players")
local userInputService = game:GetService("UserInputService")
local tweenService = game:GetService("TweenService")
local httpService = game:GetService("HttpService")
local workspaceService = game:GetService("Workspace")

-- Constants (exact 819:1010 mockup proportions at 476x587 with responsive clamping).
local WINDOW_WIDTH = 476
local WINDOW_HEIGHT = 587
local TITLE_HEIGHT = 28
local TAB_HEIGHT = 26
local KEYBINDS_WIDTH = 192
local MIN_WIDTH = 380
local MIN_HEIGHT = 380
local MAX_WIDTH = 820
local MAX_HEIGHT = 800

local CONFIG_FOLDER = "ZenithHub"
local ASSET_FOLDER = "ZenithHub/Assets"
local CONFIG_FILE = "ZenithHub/IlegalSoccer.json"
local TAB_NAMES = { "Main", "Visuals", "Config" }
local TITLE_TEXT = "Zenith Hub | Ilegal Soccer"

-- Exact matte charcoal palette sampled from the reference mockup.
local WINDOW_TOP_COLOR = Color3.fromRGB(30, 31, 33)
local WINDOW_BOTTOM_COLOR = Color3.fromRGB(27, 28, 30)
local WINDOW_BORDER_COLOR = Color3.fromRGB(54, 56, 59)
local INNER_BG_COLOR = Color3.fromRGB(29, 30, 32)
local INNER_BORDER_COLOR = Color3.fromRGB(50, 52, 55)
local DIVIDER_COLOR = Color3.fromRGB(52, 54, 57)

local SEARCH_BG_COLOR = Color3.fromRGB(24, 25, 27)
local SEARCH_BORDER_COLOR = Color3.fromRGB(54, 56, 60)
local SEARCH_FOCUS_COLOR = Color3.fromRGB(130, 134, 142)

local TAB_BAR_COLOR = Color3.fromRGB(32, 33, 36)
local TAB_BORDER_COLOR = Color3.fromRGB(54, 56, 60)
local TAB_ACTIVE_COLOR = Color3.fromRGB(57, 58, 61)

local SECTION_BG_COLOR = Color3.fromRGB(25, 26, 28)
local SECTION_BORDER_COLOR = Color3.fromRGB(54, 56, 59)
local ROW_HOVER_COLOR = Color3.fromRGB(40, 42, 46)

local CHECK_ON_TOP = Color3.fromRGB(205, 207, 211)
local CHECK_ON_BOTTOM = Color3.fromRGB(135, 138, 143)
local CHECK_ON_BORDER = Color3.fromRGB(165, 168, 174)
local CHECK_OFF_BG = Color3.fromRGB(26, 27, 29)
local CHECK_OFF_BORDER = Color3.fromRGB(66, 68, 74)

local SLIDER_TRACK_COLOR = Color3.fromRGB(20, 21, 23)
local SLIDER_TRACK_BORDER = Color3.fromRGB(52, 54, 58)
local SLIDER_FILL_TOP = Color3.fromRGB(196, 198, 201)
local SLIDER_FILL_BOTTOM = Color3.fromRGB(132, 134, 138)

local ELEMENT_BG_COLOR = Color3.fromRGB(29, 30, 33)
local ELEMENT_HOVER_COLOR = Color3.fromRGB(36, 38, 42)
local ELEMENT_BORDER_COLOR = Color3.fromRGB(55, 57, 61)
local ELEMENT_HOVER_BORDER = Color3.fromRGB(115, 118, 125)

local TEXT_COLOR = Color3.fromRGB(255, 255, 255)
local OFF_TEXT_COLOR = Color3.fromRGB(255, 255, 255)
local OPTION_TEXT_COLOR = Color3.fromRGB(255, 255, 255)
local DIM_TEXT_COLOR = Color3.fromRGB(216, 216, 216)
local VALUE_TEXT_COLOR = Color3.fromRGB(190, 190, 189)
local KEYBIND_TEXT_COLOR = Color3.fromRGB(188, 189, 193)

local KEYBINDS_BG_COLOR = Color3.fromRGB(30, 31, 33)
local KEYBINDS_BORDER_COLOR = Color3.fromRGB(54, 56, 59)
local KEYBINDS_TOP_BAR_COLOR = Color3.fromRGB(214, 214, 215)
local KEYBINDS_OFF_DOT_COLOR = Color3.fromRGB(68, 70, 75)
local KEYBINDS_OFF_TEXT_COLOR = Color3.fromRGB(200, 199, 201)

local ACCENT_ON_COLOR = Color3.fromRGB(130, 215, 145)
local ACCENT_OFF_COLOR = Color3.fromRGB(220, 105, 105)

local TEXT_FONT = Enum.Font.SourceSans
local SEMIBOLD_FONT = Enum.Font.SourceSansSemibold
local BOLD_FONT = Enum.Font.SourceSansBold

local FAST_TWEEN = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SLIDE_TWEEN = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local MEDIUM_TWEEN = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local POP_TWEEN = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

-- Embedded cropped transparent PNG assets (Sticker 1: clean star logo, Sticker 2: transparent Zenith Hub watermark).
local LOGO_BASE64 = table.concat({
	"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",
})

local WATERMARK_BASE64 = table.concat({
	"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",
})

local BASE64_ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local BASE64_LOOKUP = {}
for index = 1, #BASE64_ALPHABET do
	BASE64_LOOKUP[string.byte(BASE64_ALPHABET, index)] = index - 1
end

local localPlayer = playersService.LocalPlayer

local ZenithHub = {
	values = {},
	defaults = {},
	setters = {},
	pages = {},
	tabButtons = {},
	tabIndex = {},
	searchables = {},
	sections = {},
	sectionBoxes = {},
	connections = {},
	keybinds = {},
	keyLabels = {},
	keybindRows = {},
	keybindOrder = {},
	listening = nil,
	cancelListening = nil,
	currentGroup = nil,
	menuKey = Enum.KeyCode.RightShift,
	selected = nil,
	dirty = false,
	responsiveScale = 1,
	keybindsContainer = nil,
	keybindsFrame = nil,
	window = nil,
	notify = nil,
}

---Decode a Base64 string using executor native APIs or pure-Luau fallback.
---@param encoded string
---@return string
local function decodeBase64(encoded)
	if typeof(crypt) == "table" and typeof(crypt.base64decode) == "function" then
		local ok, decoded = pcall(crypt.base64decode, encoded)
		if ok and typeof(decoded) == "string" and #decoded > 0 then
			return decoded
		end
	end

	if typeof(base64_decode) == "function" then
		local ok, decoded = pcall(base64_decode, encoded)
		if ok and typeof(decoded) == "string" and #decoded > 0 then
			return decoded
		end
	end

	if typeof(syn) == "table" and typeof(syn.crypt) == "table" and typeof(syn.crypt.base64) == "table" and typeof(syn.crypt.base64.decode) == "function" then
		local ok, decoded = pcall(syn.crypt.base64.decode, encoded)
		if ok and typeof(decoded) == "string" and #decoded > 0 then
			return decoded
		end
	end

	local clean = string.gsub(encoded, "[^%w%+/=]", "")
	local output = {}
	local length = #clean
	local outIndex = 1

	for i = 1, length, 4 do
		local b1, b2, b3, b4 = string.byte(clean, i, i + 3)
		if not b1 or not b2 then
			break
		end

		local v1 = BASE64_LOOKUP[b1] or 0
		local v2 = BASE64_LOOKUP[b2] or 0
		local c1 = v1 * 4 + math.floor(v2 / 16)
		output[outIndex] = string.char(c1)
		outIndex += 1

		if b3 and b3 ~= 61 then
			local v3 = BASE64_LOOKUP[b3] or 0
			local c2 = (v2 % 16) * 16 + math.floor(v3 / 4)
			output[outIndex] = string.char(c2)
			outIndex += 1

			if b4 and b4 ~= 61 then
				local v4 = BASE64_LOOKUP[b4] or 0
				local c3 = (v3 % 4) * 64 + v4
				output[outIndex] = string.char(c3)
				outIndex += 1
			end
		end
	end

	return table.concat(output)
end

---Ensure the ZenithHub workspace folders exist when executor filesystem APIs are available.
local function ensureFolders()
	if typeof(makefolder) ~= "function" then
		return
	end

	if typeof(isfolder) == "function" then
		if not isfolder(CONFIG_FOLDER) then
			pcall(makefolder, CONFIG_FOLDER)
		end
		if not isfolder(ASSET_FOLDER) then
			pcall(makefolder, ASSET_FOLDER)
		end
	else
		pcall(makefolder, CONFIG_FOLDER)
		pcall(makefolder, ASSET_FOLDER)
	end
end

---Write an embedded PNG asset and return its custom asset URI if supported.
---@param fileName string
---@param base64Data string
---@return string?
local function loadEmbeddedAsset(fileName, base64Data)
	local assetLoader = (typeof(getcustomasset) == "function" and getcustomasset)
		or (typeof(getsynasset) == "function" and getsynasset)
		or (typeof(get_custom_asset) == "function" and get_custom_asset)

	if not assetLoader or typeof(writefile) ~= "function" then
		return nil
	end

	local ok, uri = pcall(function()
		ensureFolders()
		local filePath = ASSET_FOLDER .. "/" .. fileName
		local binaryData = decodeBase64(base64Data)

		if typeof(binaryData) ~= "string" or #binaryData == 0 then
			return nil
		end

		writefile(filePath, binaryData)
		return assetLoader(filePath)
	end)

	if ok and typeof(uri) == "string" and uri ~= "" then
		return uri
	end

	return nil
end

---Create an instance with properties and optional parent.
local function create(className, properties, parent)
	local instance = Instance.new(className)

	for key, value in properties do
		instance[key] = value
	end

	instance.Parent = parent
	return instance
end

---Play a tween on an instance.
local function tween(instance, info, goal)
	local newTween = tweenService:Create(instance, info, goal)
	newTween:Play()
	return newTween
end

---Connect a global signal and register it for cleanup when unloaded.
local function connectInput(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(ZenithHub.connections, connection)
	return connection
end

---Check if an input is a primary mouse click or touch press.
local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

---Check if an input is pointer movement or touch drag.
local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

---Add a clean border stroke to an object.
local function addStroke(parent, color, transparency, thickness)
	return create("UIStroke", {
		Color = color,
		Transparency = transparency or 0,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

---Format a keybind name matching the sketch style: "[ J ]".
local function formatKeybindText(keyName)
	if not keyName or keyName == "" then
		return ""
	end
	return "[ " .. keyName .. " ]"
end

---Resolve a KeyCode enum item from its Name string.
local function resolveKeyCode(keyName)
	if typeof(keyName) ~= "string" or keyName == "" then
		return nil
	end

	for _, item in Enum.KeyCode:GetEnumItems() do
		if item.Name == keyName then
			return item
		end
	end

	return nil
end

---Create or update a row inside the Keybinds overlay for a toggle.
local function syncKeybindOverlayRow(featureName)
	local container = ZenithHub.keybindsContainer
	if not container then
		return
	end

	local keyCode = ZenithHub.keybinds[featureName]
	local keyName = keyCode and keyCode.Name or ""
	local row = ZenithHub.keybindRows[featureName]

	if keyName == "" then
		if row then
			row.frame.Visible = false
		end
		return
	end

	if not row then
		local rowFrame = create("Frame", {
			Name = featureName .. "_KB",
			Size = UDim2.new(1, 0, 0, 19),
			BackgroundTransparency = 1,
			LayoutOrder = ZenithHub.keybindOrder[featureName] or 999,
			ZIndex = 3,
		}, container)

		local dot = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = KEYBINDS_OFF_DOT_COLOR,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, rowFrame)
		create("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)

		local nameLabel = create("TextLabel", {
			Size = UDim2.new(1, -56, 1, 0),
			Position = UDim2.fromOffset(14, 0),
			BackgroundTransparency = 1,
			Text = featureName,
			TextColor3 = KEYBINDS_OFF_TEXT_COLOR,
			TextSize = 15,
			Font = TEXT_FONT,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
		}, rowFrame)

		local keyLabel = create("TextLabel", {
			Size = UDim2.fromOffset(48, 19),
			Position = UDim2.new(1, -48, 0, 0),
			BackgroundTransparency = 1,
			Text = formatKeybindText(keyName),
			TextColor3 = KEYBINDS_OFF_TEXT_COLOR,
			TextSize = 14,
			Font = TEXT_FONT,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 3,
		}, rowFrame)

		row = {
			frame = rowFrame,
			dot = dot,
			nameLabel = nameLabel,
			keyLabel = keyLabel,
		}
		ZenithHub.keybindRows[featureName] = row
	end

	local enabled = ZenithHub.values[featureName] == true
	row.frame.Visible = true
	row.keyLabel.Text = formatKeybindText(keyName)

	local targetTextColor = enabled and TEXT_COLOR or KEYBINDS_OFF_TEXT_COLOR
	local targetDotColor = enabled and Color3.new(1, 1, 1) or KEYBINDS_OFF_DOT_COLOR

	tween(row.dot, FAST_TWEEN, { BackgroundColor3 = targetDotColor })
	tween(row.nameLabel, FAST_TWEEN, { TextColor3 = targetTextColor })
	tween(row.keyLabel, FAST_TWEEN, { TextColor3 = targetTextColor })
end

---Create a clean transparent-by-default row inside a section box with subtle hover & ripple feedback.
local function createCard(className, parent, text, height)
	local sectionBox = ZenithHub.sectionBoxes[parent] or parent

	local card = create(className, {
		Name = text,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = ROW_HOVER_COLOR,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 3,
	}, sectionBox)

	create("UICorner", { CornerRadius = UDim.new(0, 4) }, card)

	local group = ZenithHub.currentGroup
	if group then
		table.insert(group.cards, card)
		card:SetAttribute("GroupHidden", group.collapsed)
		card.Visible = not group.collapsed
	end

	card.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end

		local scale = ZenithHub.responsiveScale > 0 and ZenithHub.responsiveScale or 1
		local offset = (Vector2.new(input.Position.X, input.Position.Y) - card.AbsolutePosition) / scale

		local ripple = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(offset.X, offset.Y),
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.88,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, card)

		create("UICorner", { CornerRadius = UDim.new(1, 0) }, ripple)

		local diameter = math.max(card.AbsoluteSize.X, card.AbsoluteSize.Y) * 2 / scale
		tween(ripple, MEDIUM_TWEEN, {
			Size = UDim2.fromOffset(diameter, diameter),
			BackgroundTransparency = 1,
		}).Completed:Connect(function()
			ripple:Destroy()
		end)
	end)

	card.MouseEnter:Connect(function()
		tween(card, FAST_TWEEN, { BackgroundTransparency = 0.78 })
	end)

	card.MouseLeave:Connect(function()
		tween(card, FAST_TWEEN, { BackgroundTransparency = 1 })
	end)

	return card
end

---Add a fieldset-style section box with a title straddling the top border (never overlaps other sections).
local function addSection(parent, text)
	local order = #ZenithHub.sections + 1

	local wrapper = create("Frame", {
		Name = text .. "_Wrapper",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = order,
		ZIndex = 2,
	}, parent)

	local box = create("Frame", {
		Name = text .. "_Box",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = SECTION_BG_COLOR,
		BackgroundTransparency = 0.48,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, wrapper)

	create("UICorner", { CornerRadius = UDim.new(0, 5) }, box)
	addStroke(box, SECTION_BORDER_COLOR, 0, 1)

	create("UIPadding", {
		PaddingTop = UDim.new(0, 10),
		PaddingBottom = UDim.new(0, 7),
		PaddingLeft = UDim.new(0, 7),
		PaddingRight = UDim.new(0, 7),
	}, box)

	create("UIListLayout", {
		Padding = UDim.new(0, 4.5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, box)

	-- Legend label sitting cleanly on top of the section border line.
	local legendHolder = create("Frame", {
		Name = text .. "_Legend",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(7, 0),
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, wrapper)

	-- Narrow mask hides only the 1px border line directly behind the legend title.
	create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = INNER_BG_COLOR,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, legendHolder)

	local legendLabel = create("TextLabel", {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = DIM_TEXT_COLOR,
		TextSize = 15,
		Font = TEXT_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, legendHolder)

	create("UIPadding", {
		PaddingLeft = UDim.new(0, 4),
		PaddingRight = UDim.new(0, 4),
	}, legendLabel)

	ZenithHub.sectionBoxes[parent] = box
	table.insert(ZenithHub.sections, {
		wrapper = wrapper,
		box = box,
		title = text,
	})
end

---Add a toggle row with smooth rounded gradient checkbox and optional clickable keybind.
local function addToggle(parent, text, keybind, default, onChanged)
	local holder = createCard("TextButton", parent, text, 26)
	holder.Text = ""
	holder.AutoButtonColor = false
	holder:SetAttribute("OptionName", text)

	local orderIndex = 0
	for _ in ZenithHub.keybindOrder do
		orderIndex += 1
	end
	ZenithHub.keybindOrder[text] = orderIndex + 1

	local box = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = default and Color3.new(1, 1, 1) or CHECK_OFF_BG,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, holder)

	create("UICorner", { CornerRadius = UDim.new(0, 3) }, box)
	local boxStroke = addStroke(box, default and CHECK_ON_BORDER or CHECK_OFF_BORDER, 0, 1)

	local boxGradient = create("UIGradient", {
		Color = ColorSequence.new(CHECK_ON_TOP, CHECK_ON_BOTTOM),
		Rotation = 90,
		Enabled = default == true,
	}, box)

	local label = create("TextLabel", {
		Size = UDim2.new(1, -68, 1, 0),
		Position = UDim2.fromOffset(18, 0),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = default and TEXT_COLOR or OFF_TEXT_COLOR,
		TextSize = 16,
		Font = TEXT_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, holder)

	local state = default == true
	ZenithHub.values[text] = state
	ZenithHub.defaults[text] = state

	ZenithHub.setters[text] = function(value, suppressDirty)
		state = value == true
		ZenithHub.values[text] = state
		if not suppressDirty then
			ZenithHub.dirty = true
		end

		boxGradient.Enabled = state
		tween(box, FAST_TWEEN, { BackgroundColor3 = state and Color3.new(1, 1, 1) or CHECK_OFF_BG })
		tween(boxStroke, FAST_TWEEN, { Color = state and CHECK_ON_BORDER or CHECK_OFF_BORDER })
		tween(label, FAST_TWEEN, { TextColor3 = state and TEXT_COLOR or OFF_TEXT_COLOR })

		syncKeybindOverlayRow(text)

		if onChanged then
			onChanged(state)
		end
	end

	-- Optional keybind slot: displays "[ J ]" when bound; toggles without default stay clean until hovered/bound.
	local keybindName = text .. " Keybind"
	local initialKey = typeof(keybind) == "string" and keybind or ""
	local isHoveringRow = false
	local isListeningThis = false

	local keybindButton = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -2, 0.5, 0),
		Size = UDim2.fromOffset(48, 20),
		BackgroundTransparency = 1,
		Text = initialKey ~= "" and formatKeybindText(initialKey) or "[...]",
		TextColor3 = KEYBIND_TEXT_COLOR,
		TextSize = 14,
		Font = TEXT_FONT,
		TextXAlignment = Enum.TextXAlignment.Right,
		AutoButtonColor = false,
		Visible = initialKey ~= "",
		ZIndex = 4,
	}, holder)

	local function refreshKeybindButtonVisibility()
		if isListeningThis then
			keybindButton.Visible = true
			return
		end
		local hintsOn = ZenithHub.values["Keybind Hints"] ~= false
		local hasKey = ZenithHub.keybinds[text] ~= nil
		if hasKey then
			keybindButton.Visible = hintsOn
		else
			keybindButton.Visible = hintsOn and isHoveringRow
		end
	end

	local function applyKey(keyName, suppressDirty)
		local keyCode = resolveKeyCode(keyName)
		ZenithHub.keybinds[text] = keyCode
		ZenithHub.values[keybindName] = keyCode and keyCode.Name or ""
		if not suppressDirty then
			ZenithHub.dirty = true
		end

		if keyCode then
			keybindButton.Text = formatKeybindText(keyCode.Name)
		else
			keybindButton.Text = "[...]"
		end

		refreshKeybindButtonVisibility()
		syncKeybindOverlayRow(text)
	end

	ZenithHub.defaults[keybindName] = initialKey
	ZenithHub.setters[keybindName] = applyKey
	table.insert(ZenithHub.keyLabels, {
		button = keybindButton,
		refresh = refreshKeybindButtonVisibility,
	})
	applyKey(initialKey, true)

	keybindButton.MouseEnter:Connect(function()
		tween(keybindButton, FAST_TWEEN, { TextColor3 = TEXT_COLOR })
	end)

	keybindButton.MouseLeave:Connect(function()
		if not isListeningThis then
			tween(keybindButton, FAST_TWEEN, { TextColor3 = KEYBIND_TEXT_COLOR })
		end
	end)

	keybindButton.Activated:Connect(function()
		if ZenithHub.cancelListening then
			ZenithHub.cancelListening()
		end

		local previousKey = ZenithHub.values[keybindName]
		isListeningThis = true
		keybindButton.Text = "[ ... ]"
		keybindButton.Visible = true
		tween(keybindButton, FAST_TWEEN, { TextColor3 = TEXT_COLOR })

		ZenithHub.cancelListening = function()
			isListeningThis = false
			ZenithHub.listening = nil
			ZenithHub.cancelListening = nil
			tween(keybindButton, FAST_TWEEN, { TextColor3 = KEYBIND_TEXT_COLOR })
			applyKey(previousKey, true)
		end

		ZenithHub.listening = function(keyCode)
			isListeningThis = false
			ZenithHub.listening = nil
			ZenithHub.cancelListening = nil
			tween(keybindButton, FAST_TWEEN, { TextColor3 = KEYBIND_TEXT_COLOR })
			applyKey(keyCode == Enum.KeyCode.Escape and "" or keyCode.Name)
		end
	end)

	holder.MouseEnter:Connect(function()
		isHoveringRow = true
		refreshKeybindButtonVisibility()
	end)

	holder.MouseLeave:Connect(function()
		isHoveringRow = false
		refreshKeybindButtonVisibility()
	end)

	holder.Activated:Connect(function()
		ZenithHub.setters[text](not state)
		if ZenithHub.notify then
			ZenithHub.notify(text, state)
		end
	end)

	table.insert(ZenithHub.searchables, holder)
end

---Format slider text so a trailing "(%)" suffix renders bold white like the mockup.
local function formatSliderTitle(text)
	local prefix = string.match(text, "^(.-)%s*%(%%%)$")
	if prefix then
		return prefix .. ' <font color="#FFFFFF">(%)</font>'
	end
	return text
end

---Add a thick smooth pill-bar slider matching the mockup (no protruding knob).
local function addSlider(parent, text, minValue, maxValue, default, decimals)
	local holder = createCard("Frame", parent, text, 38)
	holder:SetAttribute("OptionName", text)

	local span = maxValue - minValue
	local startAlpha = span > 0 and math.clamp((default - minValue) / span, 0, 1) or 0

	create("TextLabel", {
		Size = UDim2.new(1, -64, 0, 18),
		Position = UDim2.fromOffset(12, 6),
		BackgroundTransparency = 1,
		RichText = true,
		Text = formatSliderTitle(text),
		TextColor3 = TEXT_COLOR,
		TextSize = 16,
		Font = TEXT_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, holder)

	local valueLabel = create("TextLabel", {
		Size = UDim2.fromOffset(50, 18),
		Position = UDim2.new(1, -52, 0, 6),
		BackgroundTransparency = 1,
		Text = tostring(default),
		TextColor3 = VALUE_TEXT_COLOR,
		TextSize = 15,
		Font = TEXT_FONT,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 3,
	}, holder)

	local bar = create("Frame", {
		Size = UDim2.new(1, -4, 0, 12),
		Position = UDim2.fromOffset(2, 24),
		BackgroundColor3 = SLIDER_TRACK_COLOR,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 3,
	}, holder)

	create("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)
	addStroke(bar, SLIDER_TRACK_BORDER, 0, 1)

	local fill = create("Frame", {
		Size = UDim2.fromScale(startAlpha, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, bar)

	create("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
	create("UIGradient", {
		Color = ColorSequence.new(SLIDER_FILL_TOP, SLIDER_FILL_BOTTOM),
		Rotation = 90,
	}, fill)

	local hitbox = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		Position = UDim2.fromOffset(0, 6),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, holder)

	ZenithHub.values[text] = default
	ZenithHub.defaults[text] = default

	local dragInput = nil

	local function setValue(value, suppressDirty)
		local factor = 10 ^ (decimals or 0)
		value = math.floor(math.clamp(value, minValue, maxValue) * factor + 0.5) / factor
		local snapped = span > 0 and math.clamp((value - minValue) / span, 0, 1) or 0

		tween(fill, SLIDE_TWEEN, { Size = UDim2.fromScale(snapped, 1) })
		valueLabel.Text = tostring(value)
		ZenithHub.values[text] = value

		if not suppressDirty then
			ZenithHub.dirty = true
		end
	end

	ZenithHub.setters[text] = setValue

	local function updateFromX(positionX)
		local barWidth = bar.AbsoluteSize.X
		if barWidth <= 0 then
			return
		end
		local alpha = math.clamp((positionX - bar.AbsolutePosition.X) / barWidth, 0, 1)
		setValue(minValue + span * alpha)
	end

	hitbox.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end

		dragInput = input
		tween(valueLabel, FAST_TWEEN, { TextColor3 = TEXT_COLOR })
		updateFromX(input.Position.X)
	end)

	connectInput(userInputService.InputChanged, function(input)
		if not dragInput or not isMove(input) then
			return
		end
		if dragInput.UserInputType == Enum.UserInputType.Touch and input ~= dragInput then
			return
		end
		updateFromX(input.Position.X)
	end)

	connectInput(userInputService.InputEnded, function(input)
		if not dragInput or not isPress(input) then
			return
		end
		if dragInput.UserInputType == Enum.UserInputType.Touch and input ~= dragInput then
			return
		end

		dragInput = nil
		tween(valueLabel, FAST_TWEEN, { TextColor3 = VALUE_TEXT_COLOR })
	end)

	table.insert(ZenithHub.searchables, holder)
end

---Add a clean cycling selector box row ("Template6 / Auto", "Template14 / Legit").
local function addCycle(parent, text, options, onChanged)
	local holder = createCard("Frame", parent, text, 50)
	holder:SetAttribute("OptionName", text)

	create("TextLabel", {
		Size = UDim2.new(1, -16, 0, 18),
		Position = UDim2.fromOffset(16, 6),
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = TEXT_COLOR,
		TextSize = 16,
		Font = TEXT_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, holder)

	local button = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 24),
		Position = UDim2.fromOffset(0, 25),
		BackgroundColor3 = ELEMENT_BG_COLOR,
		BorderSizePixel = 0,
		Text = options[1],
		TextColor3 = OPTION_TEXT_COLOR,
		TextSize = 15,
		Font = TEXT_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
		ZIndex = 3,
	}, holder)

	create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, button)
	create("UICorner", { CornerRadius = UDim.new(0, 4) }, button)
	local buttonStroke = addStroke(button, ELEMENT_BORDER_COLOR, 0, 1)

	local index = 1
	ZenithHub.values[text] = options[1]
	ZenithHub.defaults[text] = options[1]

	ZenithHub.setters[text] = function(value, suppressDirty)
		local found = table.find(options, value)
		if not found then
			return
		end

		index = found
		ZenithHub.values[text] = options[index]
		button.Text = options[index]

		if not suppressDirty then
			ZenithHub.dirty = true
		end

		if onChanged then
			onChanged(options[index])
		end
	end

	button.MouseEnter:Connect(function()
		tween(buttonStroke, FAST_TWEEN, { Color = ELEMENT_HOVER_BORDER })
		tween(button, FAST_TWEEN, { BackgroundColor3 = ELEMENT_HOVER_COLOR })
	end)

	button.MouseLeave:Connect(function()
		tween(buttonStroke, FAST_TWEEN, { Color = ELEMENT_BORDER_COLOR })
		tween(button, FAST_TWEEN, { BackgroundColor3 = ELEMENT_BG_COLOR })
	end)

	button.Activated:Connect(function()
		index = index % #options + 1
		ZenithHub.values[text] = options[index]
		ZenithHub.dirty = true

		button.Text = options[index]
		button.TextTransparency = 0.65
		tween(button, FAST_TWEEN, { TextTransparency = 0 })

		if onChanged then
			onChanged(options[index])
		end
	end)

	button.MouseButton2Click:Connect(function()
		index = (index - 2) % #options + 1
		ZenithHub.values[text] = options[index]
		ZenithHub.dirty = true

		button.Text = options[index]
		button.TextTransparency = 0.65
		tween(button, FAST_TWEEN, { TextTransparency = 0 })

		if onChanged then
			onChanged(options[index])
		end
	end)

	table.insert(ZenithHub.searchables, holder)
end

---Add an action button row (used inside Config).
local function addButton(parent, text, callback)
	local holder = createCard("Frame", parent, text, 26)
	holder:SetAttribute("OptionName", text)

	local button = create("TextButton", {
		Size = UDim2.new(1, -4, 0, 22),
		Position = UDim2.fromOffset(2, 2),
		BackgroundColor3 = ELEMENT_BG_COLOR,
		BorderSizePixel = 0,
		Text = text,
		TextColor3 = TEXT_COLOR,
		TextSize = 15,
		Font = TEXT_FONT,
		AutoButtonColor = false,
		ZIndex = 3,
	}, holder)

	create("UICorner", { CornerRadius = UDim.new(0, 4) }, button)
	local buttonStroke = addStroke(button, ELEMENT_BORDER_COLOR, 0, 1)

	button.MouseEnter:Connect(function()
		tween(buttonStroke, FAST_TWEEN, { Color = ELEMENT_HOVER_BORDER })
		tween(button, FAST_TWEEN, { BackgroundColor3 = ELEMENT_HOVER_COLOR })
	end)

	button.MouseLeave:Connect(function()
		tween(buttonStroke, FAST_TWEEN, { Color = ELEMENT_BORDER_COLOR })
		tween(button, FAST_TWEEN, { BackgroundColor3 = ELEMENT_BG_COLOR })
	end)

	button.MouseButton1Down:Connect(function()
		tween(button, FAST_TWEEN, { BackgroundColor3 = TAB_ACTIVE_COLOR })
	end)

	button.MouseButton1Up:Connect(function()
		tween(button, FAST_TWEEN, { BackgroundColor3 = ELEMENT_HOVER_COLOR })
	end)

	button.Activated:Connect(callback)
	table.insert(ZenithHub.searchables, holder)
end

---Start a collapsible group of rows inside the current section.
local function beginGroup(parent, text)
	local group = { cards = {}, collapsed = true }
	local holder = createCard("Frame", parent, text .. " Options", 26)

	local button = create("TextButton", {
		Size = UDim2.new(1, -4, 0, 22),
		Position = UDim2.fromOffset(2, 2),
		BackgroundColor3 = ELEMENT_BG_COLOR,
		BorderSizePixel = 0,
		Text = "+  " .. text,
		TextColor3 = OPTION_TEXT_COLOR,
		TextSize = 14,
		Font = TEXT_FONT,
		AutoButtonColor = false,
		ZIndex = 3,
	}, holder)

	create("UICorner", { CornerRadius = UDim.new(0, 4) }, button)
	local buttonStroke = addStroke(button, ELEMENT_BORDER_COLOR, 0, 1)

	button.MouseEnter:Connect(function()
		tween(buttonStroke, FAST_TWEEN, { Color = ELEMENT_HOVER_BORDER })
	end)

	button.MouseLeave:Connect(function()
		tween(buttonStroke, FAST_TWEEN, { Color = ELEMENT_BORDER_COLOR })
	end)

	button.Activated:Connect(function()
		group.collapsed = not group.collapsed
		button.Text = (group.collapsed and "+  " or "-  ") .. text

		for _, card in group.cards do
			card:SetAttribute("GroupHidden", group.collapsed)
			card.Visible = not group.collapsed
		end
	end)

	table.insert(ZenithHub.searchables, holder)
	ZenithHub.currentGroup = group
end

---End the current collapsible group.
local function endGroup()
	ZenithHub.currentGroup = nil
end

---Create a smooth auto-sizing scrolling column inside a tab page.
local function createColumn(parent, position, padLeft, padRight)
	local column = create("ScrollingFrame", {
		Size = UDim2.new(0.5, -3, 1, 0),
		Position = position,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = DIM_TEXT_COLOR,
		ScrollBarImageTransparency = 0.35,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 2,
	}, parent)

	create("UIListLayout", {
		Padding = UDim.new(0, 11),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, column)

	create("UIPadding", {
		PaddingTop = UDim.new(0, 9),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, padLeft or 1),
		PaddingRight = UDim.new(0, padRight or 4),
	}, column)

	return column
end

---Make a UI frame draggable by a handle (respects responsive UIScale and mobile multi-touch).
local function makeDraggable(handle, target, ignoreObject)
	local dragInput = nil
	local dragStart = nil
	local startPosition = nil

	handle.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end

		if ignoreObject then
			local pos = input.Position
			local absPos = ignoreObject.AbsolutePosition
			local absSize = ignoreObject.AbsoluteSize
			if pos.X >= absPos.X and pos.X <= absPos.X + absSize.X and pos.Y >= absPos.Y and pos.Y <= absPos.Y + absSize.Y then
				return
			end
		end

		dragInput = input
		dragStart = input.Position
		startPosition = target.Position
	end)

	connectInput(userInputService.InputChanged, function(input)
		if not dragInput or not isMove(input) then
			return
		end
		if dragInput.UserInputType == Enum.UserInputType.Touch and input ~= dragInput then
			return
		end

		local scale = ZenithHub.responsiveScale > 0 and ZenithHub.responsiveScale or 1
		local delta = (input.Position - dragStart) / scale

		target.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + delta.X,
			startPosition.Y.Scale,
			startPosition.Y.Offset + delta.Y
		)

		-- Keep the dragged object fully inside the viewport so it can't be lost off-screen.
		local camera = workspaceService.CurrentCamera
		local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
		local size = target.AbsoluteSize
		local anchor = target.AnchorPoint
		local pos = target.Position
		local minX = anchor.X * size.X - pos.X.Scale * vp.X
		local maxX = vp.X - (1 - anchor.X) * size.X - pos.X.Scale * vp.X
		local minY = anchor.Y * size.Y - pos.Y.Scale * vp.Y
		local maxY = vp.Y - (1 - anchor.Y) * size.Y - pos.Y.Scale * vp.Y
		local clampedX = pos.X.Offset
		local clampedY = pos.Y.Offset
		if minX <= maxX then
			clampedX = math.clamp(pos.X.Offset, minX, maxX)
		end
		if minY <= maxY then
			clampedY = math.clamp(pos.Y.Offset, minY, maxY)
		end
		target.Position = UDim2.new(pos.X.Scale, clampedX, pos.Y.Scale, clampedY)
	end)

	connectInput(userInputService.InputEnded, function(input)
		if not dragInput or not isPress(input) then
			return
		end
		if dragInput.UserInputType == Enum.UserInputType.Touch and input ~= dragInput then
			return
		end
		dragInput = nil
	end)
end

---Switch the active tab smoothly.
local function switchTab(name)
	for pageName, page in ZenithHub.pages do
		local selected = pageName == name
		page.Visible = selected

		local button = ZenithHub.tabButtons[pageName]
		if button then
			tween(button, FAST_TWEEN, { TextColor3 = selected and TEXT_COLOR or DIM_TEXT_COLOR })
		end
	end

	ZenithHub.selected = name
	if ZenithHub.indicator and ZenithHub.tabIndex[name] then
		tween(ZenithHub.indicator, MEDIUM_TWEEN, {
			Position = UDim2.fromScale((ZenithHub.tabIndex[name] - 1) / #TAB_NAMES, 0),
		})
	end
end

---Build and initialize the entire Zenith Hub | Ilegal Soccer GUI.
local function initializeScript()
	-- Clean up any previous GUI instance on re-execution.
	if sharedTable.ZenithHubGui then
		pcall(function()
			sharedTable.ZenithHubGui:Destroy()
		end)
		sharedTable.ZenithHubGui = nil
	end

	local guiParent = localPlayer:WaitForChild("PlayerGui")
	if typeof(gethui) == "function" then
		local ok, hiddenGui = pcall(gethui)
		if ok and hiddenGui then
			guiParent = hiddenGui
		end
	end

	local logoAsset = loadEmbeddedAsset("zenith_logo.png", LOGO_BASE64)
	local watermarkAsset = loadEmbeddedAsset("zenith_watermark.png", WATERMARK_BASE64)

	local screenGui = create("ScreenGui", {
		Name = "ZenithHub",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, guiParent)

	sharedTable.ZenithHubGui = screenGui
	sharedTable.ZenithHub = ZenithHub

	screenGui.Destroying:Connect(function()
		if ZenithHub.cancelListening then
			pcall(ZenithHub.cancelListening)
		end

		for _, connection in ZenithHub.connections do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(ZenithHub.connections)
	end)

	-- Stacked toggle notifications in the bottom-right corner.
	local toastHolder = create("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(210, 280),
		BackgroundTransparency = 1,
		ZIndex = 20,
	}, screenGui)

	create("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	}, toastHolder)

	ZenithHub.notify = function(name, enabled)
		if ZenithHub.values["Notifications"] == false or not toastHolder.Parent then
			return
		end

		local toast = create("Frame", {
			Size = UDim2.fromOffset(210, 30),
			BackgroundColor3 = WINDOW_TOP_COLOR,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 20,
		}, toastHolder)

		create("UICorner", { CornerRadius = UDim.new(0, 5) }, toast)
		local toastStroke = addStroke(toast, WINDOW_BORDER_COLOR, 1, 1)

		local bar = create("Frame", {
			Size = UDim2.new(0, 3, 1, -10),
			Position = UDim2.fromOffset(6, 5),
			BackgroundColor3 = enabled and ACCENT_ON_COLOR or ACCENT_OFF_COLOR,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 21,
		}, toast)
		create("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)

		local toastTitle = create("TextLabel", {
			Size = UDim2.new(1, -64, 1, 0),
			Position = UDim2.fromOffset(16, 0),
			BackgroundTransparency = 1,
			Text = name,
			TextColor3 = TEXT_COLOR,
			TextTransparency = 1,
			TextSize = 15,
			Font = TEXT_FONT,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 21,
		}, toast)

		local toastState = create("TextLabel", {
			Size = UDim2.fromOffset(40, 30),
			Position = UDim2.new(1, -46, 0, 0),
			BackgroundTransparency = 1,
			Text = enabled and "ON" or "OFF",
			TextColor3 = enabled and ACCENT_ON_COLOR or ACCENT_OFF_COLOR,
			TextTransparency = 1,
			TextSize = 14,
			Font = BOLD_FONT,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 21,
		}, toast)

		tween(toast, FAST_TWEEN, { BackgroundTransparency = 0.05 })
		tween(toastStroke, FAST_TWEEN, { Transparency = 0 })
		tween(bar, FAST_TWEEN, { BackgroundTransparency = 0 })
		tween(toastTitle, FAST_TWEEN, { TextTransparency = 0 })
		tween(toastState, FAST_TWEEN, { TextTransparency = 0 })

		task.delay(1.8, function()
			if not toast.Parent then
				return
			end
			tween(toastStroke, MEDIUM_TWEEN, { Transparency = 1 })
			tween(bar, MEDIUM_TWEEN, { BackgroundTransparency = 1 })
			tween(toastTitle, MEDIUM_TWEEN, { TextTransparency = 1 })
			tween(toastState, MEDIUM_TWEEN, { TextTransparency = 1 })
			tween(toast, MEDIUM_TWEEN, { BackgroundTransparency = 1 }).Completed:Connect(function()
				if toast.Parent then
					toast:Destroy()
				end
			end)
		end)
	end

	-- Main menu window (exact proportions, colors, and clean border from the mockup).
	local windowWidth = WINDOW_WIDTH
	local windowHeight = WINDOW_HEIGHT

	local window = create("Frame", {
		Name = "MainWindow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(windowWidth, windowHeight),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 1,
	}, screenGui)

	ZenithHub.window = window
	create("UICorner", { CornerRadius = UDim.new(0, 8) }, window)
	addStroke(window, WINDOW_BORDER_COLOR, 0, 1)

	create("UIGradient", {
		Color = ColorSequence.new(WINDOW_TOP_COLOR, WINDOW_BOTTOM_COLOR),
		Rotation = 90,
	}, window)

	local windowScale = create("UIScale", { Scale = 0.88 }, window)

	-- Title bar: Zenith star logo (left), "Zenith Hub | Ilegal Soccer", and Search box in exact mockup position (no - or X buttons).
	local titleBar = create("Frame", {
		Name = "TitleBar",
		Size = UDim2.new(1, 0, 0, TITLE_HEIGHT),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, window)

	create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = DIVIDER_COLOR,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, titleBar)

	if logoAsset then
		create("ImageLabel", {
			Name = "LogoIcon",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, -1),
			Size = UDim2.fromOffset(22, 14),
			BackgroundTransparency = 1,
			Image = logoAsset,
			ImageColor3 = Color3.fromRGB(242, 244, 248),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 3,
		}, titleBar)
	else
		create("TextLabel", {
			Name = "LogoFallback",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 10, 0.5, -1),
			Size = UDim2.fromOffset(22, 15),
			BackgroundTransparency = 1,
			Text = "✦",
			TextColor3 = Color3.fromRGB(242, 244, 248),
			TextSize = 16,
			Font = BOLD_FONT,
			ZIndex = 3,
		}, titleBar)
	end

	create("TextLabel", {
		Name = "TitleLabel",
		Size = UDim2.new(1, -195, 1, -1),
		Position = UDim2.fromOffset(36, 0),
		BackgroundTransparency = 1,
		Text = TITLE_TEXT,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 16,
		Font = TEXT_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, titleBar)

	local searchBox = create("TextBox", {
		Name = "SearchBox",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -17, 0.5, 0),
		Size = UDim2.fromOffset(120, 22),
		BackgroundColor3 = SEARCH_BG_COLOR,
		BorderSizePixel = 0,
		PlaceholderText = "Search",
		PlaceholderColor3 = Color3.fromRGB(185, 186, 190),
		Text = "",
		TextColor3 = TEXT_COLOR,
		TextSize = 14,
		Font = TEXT_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 4,
	}, titleBar)

	create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8) }, searchBox)
	create("UICorner", { CornerRadius = UDim.new(0, 4) }, searchBox)
	local searchStroke = addStroke(searchBox, SEARCH_BORDER_COLOR, 0, 1)

	searchBox.Focused:Connect(function()
		tween(searchStroke, FAST_TWEEN, { Color = SEARCH_FOCUS_COLOR })
	end)

	searchBox.FocusLost:Connect(function()
		tween(searchStroke, FAST_TWEEN, { Color = SEARCH_BORDER_COLOR })
	end)

	makeDraggable(titleBar, window, searchBox)

	-- Inner bordered workspace container (holds watermark, segmented tabs, and content pages).
	local innerFrame = create("Frame", {
		Name = "WorkspaceFrame",
		Position = UDim2.fromOffset(5, 29),
		Size = UDim2.new(1, -10, 1, -34),
		BackgroundColor3 = INNER_BG_COLOR,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	}, window)

	create("UICorner", { CornerRadius = UDim.new(0, 6) }, innerFrame)
	addStroke(innerFrame, INNER_BORDER_COLOR, 0, 1)

	-- Transparent background watermark strictly inside the menu workspace (never outside).
	if watermarkAsset then
		create("ImageLabel", {
			Name = "BackgroundWatermark",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.52, 0, 0.54, 0),
			Size = UDim2.new(0.93, 0, 0.68, 0),
			BackgroundTransparency = 1,
			Image = watermarkAsset,
			ImageColor3 = Color3.fromRGB(220, 222, 226),
			ImageTransparency = 0.8,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 1,
		}, innerFrame)
	else
		create("TextLabel", {
			Name = "WatermarkFallback",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 1, -76),
			Size = UDim2.new(0.92, 0, 0, 60),
			BackgroundTransparency = 1,
			Text = "ZENITH HUB",
			TextColor3 = Color3.fromRGB(220, 222, 226),
			TextTransparency = 0.85,
			TextScaled = true,
			Font = BOLD_FONT,
			ZIndex = 1,
		}, innerFrame)
	end

	-- Segmented Tab Bar ("Main", "Visuals", "Config").
	local tabBar = create("Frame", {
		Name = "TabBar",
		Position = UDim2.fromOffset(6, 0),
		Size = UDim2.new(1, -12, 0, TAB_HEIGHT),
		BackgroundColor3 = TAB_BAR_COLOR,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 3,
	}, innerFrame)

	create("UICorner", { CornerRadius = UDim.new(0, 5) }, tabBar)
	addStroke(tabBar, TAB_BORDER_COLOR, 0, 1)

	local indicator = create("Frame", {
		Name = "ActiveTabPill",
		Size = UDim2.fromScale(1 / #TAB_NAMES, 1),
		Position = UDim2.fromScale(0, 0),
		BackgroundColor3 = TAB_ACTIVE_COLOR,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, tabBar)

	create("UICorner", { CornerRadius = UDim.new(0, 4) }, indicator)
	ZenithHub.indicator = indicator

	local content = create("Frame", {
		Name = "TabContent",
		Position = UDim2.fromOffset(6, 29),
		Size = UDim2.new(1, -12, 1, -29),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, innerFrame)

	for index, name in TAB_NAMES do
		local button = create("TextButton", {
			Name = name .. "_TabButton",
			Size = UDim2.fromScale(1 / #TAB_NAMES, 1),
			Position = UDim2.fromScale((index - 1) / #TAB_NAMES, 0),
			BackgroundTransparency = 1,
			Text = name,
			TextColor3 = DIM_TEXT_COLOR,
			TextSize = 15,
			Font = TEXT_FONT,
			AutoButtonColor = false,
			ZIndex = 2,
		}, tabBar)

		local page = create("Frame", {
			Name = name .. "_Page",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 2,
		}, content)

		button.MouseEnter:Connect(function()
			if ZenithHub.selected ~= name then
				tween(button, FAST_TWEEN, { TextColor3 = Color3.fromRGB(240, 241, 243) })
			end
		end)

		button.MouseLeave:Connect(function()
			if ZenithHub.selected ~= name then
				tween(button, FAST_TWEEN, { TextColor3 = DIM_TEXT_COLOR })
			end
		end)

		button.Activated:Connect(function()
			switchTab(name)
		end)

		ZenithHub.pages[name] = page
		ZenithHub.tabButtons[name] = button
		ZenithHub.tabIndex[name] = index
	end

	-- Invisible bottom-right resize corner (preserves clean border while allowing resize).
	local resizeHandle = create("TextButton", {
		Name = "ResizeCorner",
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 10,
	}, window)

	local resizeInput = nil
	local resizeStart, startWidth, startHeight

	resizeHandle.InputBegan:Connect(function(input)
		if not isPress(input) then
			return
		end
		resizeInput = input
		resizeStart = input.Position
		startWidth, startHeight = windowWidth, windowHeight
	end)

	connectInput(userInputService.InputChanged, function(input)
		if not resizeInput or not isMove(input) then
			return
		end
		if resizeInput.UserInputType == Enum.UserInputType.Touch and input ~= resizeInput then
			return
		end
		local scale = ZenithHub.responsiveScale > 0 and ZenithHub.responsiveScale or 1
		local delta = (input.Position - resizeStart) / scale

		-- Clamp the resized window so it always stays fully inside the viewport.
		local camera = workspaceService.CurrentCamera
		local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
		local maxWidth = math.max(MIN_WIDTH, math.min(MAX_WIDTH, vp.X / scale))
		local maxHeight = math.max(MIN_HEIGHT, math.min(MAX_HEIGHT, vp.Y / scale))

		windowWidth = math.clamp(startWidth + delta.X, MIN_WIDTH, maxWidth)
		windowHeight = math.clamp(startHeight + delta.Y, MIN_HEIGHT, maxHeight)
		window.Size = UDim2.fromOffset(windowWidth, windowHeight)
	end)

	connectInput(userInputService.InputEnded, function(input)
		if not resizeInput or not isPress(input) then
			return
		end
		if resizeInput.UserInputType == Enum.UserInputType.Touch and input ~= resizeInput then
			return
		end
		resizeInput = nil
	end)

	-- Keybinds Overlay window (matching keybinds panel on the left of the mockup).
	local keybindsFrame = create("Frame", {
		Name = "KeybindsOverlay",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.5, -(WINDOW_WIDTH / 2 + KEYBINDS_WIDTH + 66), 0.5, 17),
		Size = UDim2.fromOffset(KEYBINDS_WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = KEYBINDS_BG_COLOR,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	}, screenGui)

	ZenithHub.keybindsFrame = keybindsFrame
	create("UICorner", { CornerRadius = UDim.new(0, 5) }, keybindsFrame)
	addStroke(keybindsFrame, KEYBINDS_BORDER_COLOR, 0, 1)

	local keybindsScale = create("UIScale", { Scale = 0.88 }, keybindsFrame)

	-- Bright white top edge bar characteristic of the Keybinds overlay.
	create("Frame", {
		Name = "TopHighlight",
		Size = UDim2.new(1, 0, 0, 3),
		Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = KEYBINDS_TOP_BAR_COLOR,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, keybindsFrame)

	local keybindsInner = create("Frame", {
		Name = "KeybindsBody",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
	}, keybindsFrame)

	create("UIPadding", {
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
	}, keybindsInner)

	create("UIListLayout", {
		Padding = UDim.new(0, 2),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, keybindsInner)

	local keybindsHeader = create("TextLabel", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = "Keybinds",
		TextColor3 = DIM_TEXT_COLOR,
		TextSize = 15,
		Font = TEXT_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 0,
		ZIndex = 3,
	}, keybindsInner)

	ZenithHub.keybindsContainer = keybindsInner
	makeDraggable(keybindsFrame, keybindsFrame)

	-- Responsive viewport scaling so PC and Mobile keep identical 1:1 proportions without clipping.
	local function updateResponsiveScale(animateIntro)
		local camera = workspaceService.CurrentCamera
		local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
		local scale = math.clamp(math.min((vp.Y * 0.88) / WINDOW_HEIGHT, (vp.X * 0.90) / WINDOW_WIDTH), 0.55, 1)
		ZenithHub.responsiveScale = scale

		if animateIntro then
			tween(windowScale, POP_TWEEN, { Scale = scale })
			tween(keybindsScale, POP_TWEEN, { Scale = scale })
		else
			windowScale.Scale = scale
			keybindsScale.Scale = scale
		end

		-- Clamp initial Keybinds X so it never clips off the left edge on narrow screens.
		local leftEdge = vp.X * 0.5 - (WINDOW_WIDTH * 0.5 + KEYBINDS_WIDTH + 66) * scale
		if leftEdge < 10 then
			keybindsFrame.Position = UDim2.new(0, 10, 0.5, 17)
		else
			keybindsFrame.Position = UDim2.new(0.5, -(WINDOW_WIDTH * 0.5 + KEYBINDS_WIDTH + 66) * scale, 0.5, 17)
		end
	end

	updateResponsiveScale(true)
	local camera = workspaceService.CurrentCamera
	if camera then
		connectInput(camera:GetPropertyChangedSignal("ViewportSize"), function()
			updateResponsiveScale(false)
		end)
	end

	-- Main Tab (exact match to mockup: Shooting | Legit Mode & Defense).
local mainLeft = createColumn(ZenithHub.pages.Main, UDim2.fromOffset(0, 0), 2, 2)
local mainRight = createColumn(ZenithHub.pages.Main, UDim2.new(0.5, 3, 0, 0), 0, 4.5)

	addSection(mainLeft, "Shooting")
	addToggle(mainLeft, "Template1", "J", true)
	addToggle(mainLeft, "Template2", nil, true)
	addSlider(mainLeft, "Template3 (%)", 0, 100, 85, 0)
	addSlider(mainLeft, "Template4 (%)", 0, 100, 15, 0)
	addSlider(mainLeft, "Template5 (%)", 0, 100, 15, 0)
	addCycle(mainLeft, "Template6", { "Auto", "Manual", "Semi", "Custom" })
	addCycle(mainLeft, "Template7", { "Camera", "Mouse", "Target", "Body" })
	addToggle(mainLeft, "Template8", nil, false)
	addSlider(mainLeft, "Template9", 0, 180, 30, 0)
	addToggle(mainLeft, "Template10", "K", false)
	addSlider(mainLeft, "Template11", 0, 500, 200, 0)
	addSlider(mainLeft, "Template12", 0, 10, 6, 0)
	addToggle(mainLeft, "Template13", nil, false)

	addSection(mainRight, "Legit Mode")
	addCycle(mainRight, "Template14", { "Legit", "Semi-Legit", "Blatant", "Custom" })
	addSlider(mainRight, "Template15", 0, 450, 220, 0)

	addSection(mainRight, "Defense")
	addToggle(mainRight, "Template16", nil, true)
	addToggle(mainRight, "Template17", "I", true)
	addSlider(mainRight, "Template18", 0, 180, 90, 0)
	addToggle(mainRight, "Template19", nil, true)
	addSlider(mainRight, "Template20", 0, 7, 6, 0)
	addToggle(mainRight, "Template21", nil, true)
	addSlider(mainRight, "Template22", 0, 28, 22, 0)
	addSlider(mainRight, "Template23", 0, 150, 100, 0)
	addToggle(mainRight, "Template24", "Y", false)
	addSlider(mainRight, "Template25", 0, 150, 60, 0)
	addToggle(mainRight, "Template26", "L", true)

	-- Visuals Tab (populated with Template controls in matching sections).
local visualsLeft = createColumn(ZenithHub.pages.Visuals, UDim2.fromOffset(0, 0), 2, 2)
local visualsRight = createColumn(ZenithHub.pages.Visuals, UDim2.new(0.5, 3, 0, 0), 0, 4.5)

	addSection(visualsLeft, "Player Visuals")
	addToggle(visualsLeft, "Template27", "O", true)
	addToggle(visualsLeft, "Template28", "U", false)
	addSlider(visualsLeft, "Template29", 0, 100, 75, 0)
	addCycle(visualsLeft, "Template30", { "Box", "Corner", "Outline", "Glow" })
	addToggle(visualsLeft, "Template31", "N", true)
	addSlider(visualsLeft, "Template32", 8, 24, 14, 0)

	addSection(visualsLeft, "Field Visuals")
	addToggle(visualsLeft, "Template33", "M", true)
	addSlider(visualsLeft, "Template34 (%)", 0, 100, 50, 0)
	addCycle(visualsLeft, "Template35", { "Normal", "Wireframe", "Flat", "Smooth" })

	addSection(visualsRight, "Ball & Trajectory")
	addToggle(visualsRight, "Template36", "H", false)
	addToggle(visualsRight, "Template37", "P", false)
	addSlider(visualsRight, "Template38", 0, 100, 60, 0)
	addSlider(visualsRight, "Template39", 1, 30, 12, 0)
	addCycle(visualsRight, "Template40", { "Line", "Beam", "Dots", "Arc" })

	addSection(visualsRight, "Effects")
	addToggle(visualsRight, "Template41", nil, true)
	addSlider(visualsRight, "Template42 (%)", 0, 100, 40, 0)
	addToggle(visualsRight, "Template43", nil, false)
	addSlider(visualsRight, "Template44", 0, 10, 4, 1)

	-- Config Tab (Settings persistence + Interface + Show Keybinds Overlay).
local configLeft = createColumn(ZenithHub.pages.Config, UDim2.fromOffset(0, 0), 2, 2)
local configRight = createColumn(ZenithHub.pages.Config, UDim2.new(0.5, 3, 0, 0), 0, 4.5)

	local statusLabel = create("TextLabel", {
		Size = UDim2.new(1, -8, 0, 16),
		Position = UDim2.new(0, 4, 1, -18),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = DIM_TEXT_COLOR,
		TextSize = 14,
		Font = TEXT_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	}, ZenithHub.pages.Config)

	local function setStatus(message)
		statusLabel.Text = message
		statusLabel.TextTransparency = 0

		task.delay(2.5, function()
			if statusLabel.Text == message and statusLabel.Parent then
				tween(statusLabel, MEDIUM_TWEEN, { TextTransparency = 1 })
			end
		end)
	end

	local function writeConfigFile(silent)
		if typeof(writefile) ~= "function" then
			if not silent then
				setStatus("Saving is not supported here.")
			end
			return false
		end

		local ok, err = pcall(function()
			ensureFolders()
			writefile(CONFIG_FILE, httpService:JSONEncode(ZenithHub.values))
		end)

		if ok then
			ZenithHub.dirty = false
			if not silent then
				setStatus("Settings saved.")
			end
		elseif not silent then
			setStatus("Save failed: " .. tostring(err))
		end

		return ok
	end

	local function loadSettings()
		if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" or not isfile(CONFIG_FILE) then
			return setStatus("No saved settings found.")
		end

		local ok, data = pcall(function()
			return httpService:JSONDecode(readfile(CONFIG_FILE))
		end)

		if not ok or typeof(data) ~= "table" then
			return setStatus("Settings file is corrupted.")
		end

		for name, value in data do
			local setter = ZenithHub.setters[name]
			if setter then
				pcall(setter, value, true)
			end
		end

		ZenithHub.dirty = false
		setStatus("Settings loaded.")
	end

	local function resetSettings()
		for name, value in ZenithHub.defaults do
			local setter = ZenithHub.setters[name]
			if setter then
				pcall(setter, value, true)
			end
		end

		ZenithHub.dirty = true
		setStatus("Settings reset.")
	end

	addSection(configLeft, "Settings")
	addButton(configLeft, "Save Settings", function()
		writeConfigFile(false)
	end)
	addButton(configLeft, "Load Settings", loadSettings)
	addButton(configLeft, "Reset Settings", resetSettings)
	addButton(configLeft, "Copy Settings", function()
		if typeof(setclipboard) ~= "function" then
			return setStatus("Clipboard is not supported here.")
		end
		setclipboard(httpService:JSONEncode(ZenithHub.values))
		setStatus("Settings copied.")
	end)
	addToggle(configLeft, "Auto Save", nil, false)

	addSection(configRight, "Interface")
	addCycle(configRight, "Menu Keybind", { "RightShift", "Insert", "RightControl", "Delete", "End" }, function(newKeyName)
		ZenithHub.menuKey = resolveKeyCode(newKeyName) or Enum.KeyCode.RightShift
	end)

	addToggle(configRight, "Show Keybinds Overlay", nil, true, function(visible)
		if ZenithHub.keybindsFrame then
			ZenithHub.keybindsFrame.Visible = visible
		end
	end)

	addToggle(configRight, "Keybind Hints", nil, true, function()
		for _, item in ZenithHub.keyLabels do
			item.refresh()
		end
	end)

	addToggle(configRight, "Notifications", nil, true)

	addButton(configRight, "Reset Window", function()
		windowWidth, windowHeight = WINDOW_WIDTH, WINDOW_HEIGHT
		window.Visible = true
		tween(window, MEDIUM_TWEEN, {
			Size = UDim2.fromOffset(windowWidth, windowHeight),
			Position = UDim2.fromScale(0.5, 0.5),
		})
		updateResponsiveScale(false)
		setStatus("Window reset.")
	end)

	addButton(configRight, "Unload GUI", function()
		if ZenithHub.values["Auto Save"] and ZenithHub.dirty then
			writeConfigFile(true)
		end

		tween(keybindsScale, FAST_TWEEN, { Scale = 0 })
		tween(windowScale, FAST_TWEEN, { Scale = 0 }).Completed:Connect(function()
			if screenGui.Parent then
				screenGui:Destroy()
			end
		end)
	end)

	-- Event-based dirty-checked Auto Save loop (writes only when values actually changed).
	task.spawn(function()
		while screenGui.Parent do
			task.wait(5)
			if not screenGui.Parent then
				break
			end
			if ZenithHub.values["Auto Save"] and ZenithHub.dirty then
				writeConfigFile(true)
			end
		end
	end)

	-- Live Search filter: filters rows across tabs and hides empty section boxes cleanly.
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local query = string.lower(searchBox.Text)

		for _, element in ZenithHub.searchables do
			local labelText = string.lower(element:GetAttribute("OptionName") or element.Name)
			local matches = (query == "" or string.find(labelText, query, 1, true) ~= nil)
			element.Visible = matches and not element:GetAttribute("GroupHidden")
		end

		for _, section in ZenithHub.sections do
			if query == "" then
				section.wrapper.Visible = true
			else
				local anyVisible = false
				for _, child in section.box:GetChildren() do
					if child:IsA("GuiObject") and child.Visible then
						anyVisible = true
						break
					end
				end
				section.wrapper.Visible = anyVisible
			end
		end
	end)

	-- Global keyboard listener for Menu Keybind, keybind assignment, and feature hotkeys.
	connectInput(userInputService.InputBegan, function(input, gameProcessed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end

		if ZenithHub.listening then
			return ZenithHub.listening(input.KeyCode)
		end

		if gameProcessed then
			return
		end

		if input.KeyCode == ZenithHub.menuKey then
			window.Visible = not window.Visible
			return
		end

		for featureName, keyCode in ZenithHub.keybinds do
			if keyCode == input.KeyCode and ZenithHub.setters[featureName] then
				ZenithHub.setters[featureName](not ZenithHub.values[featureName])
				ZenithHub.notify(featureName, ZenithHub.values[featureName])
			end
		end
	end)

	-- Sync initial UI state.
	keybindsHeader.Visible = true
	keybindsFrame.Visible = ZenithHub.values["Show Keybinds Overlay"] ~= false
	switchTab("Main")
end

---Handle initialization errors with traceback.
local function onInitializeError(err)
	warn("[ZenithHub] Failed to initialize GUI:")
	warn(err)
	warn(debug.traceback())
end

xpcall(initializeScript, onInitializeError)
