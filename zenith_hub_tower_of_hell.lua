-- [[ Zenith Hub | Tower of Hell ]]
-- Uses the game's own jump / mutator / killbrick systems, no custom physics.

print("[ZenithHub] loaded, starting")

-- Everything runs inside one protected call so a failure is visible in the console.
local function boot()
	local ok, err = pcall(function()
		-- Optional executor globals, always guarded.
		pcall(function()
			local loader = rawget(getfenv(0), "loadstring") or loadstring
			loader("getfenv().LPH_NO_VIRTUALIZE = function(...) return ... end")()
		end)

		local env = getfenv(0)
		env.PP_SCRAMBLE_NUM = env.PP_SCRAMBLE_NUM or function(...) return ... end
		env.PP_SCRAMBLE_STR = env.PP_SCRAMBLE_STR or function(...) return ... end
		env.PP_SCRAMBLE_RE_NUM = env.PP_SCRAMBLE_RE_NUM or function(...) return ... end

		if type(shared) ~= "table" then
			warn("[ZenithHub] this executor has no shared table")
		end

local ZenithHub = {
	connections = {},
	searchable = {},
	panelEntries = {},
	windowKeys = {},
	keyActions = {},
	controls = {},
	configUi = {},
	actions = {},
	stats = {},
	setters = {},
	killbrickTags = {},
	platforms = {},
	jumper = { connections = {}, used = 0, available = 0, count = 0, enabled = false },
}

-- Constants.
local TITLE = "Zenith Hub | Tower of Hell"
local MENU_KEY = Enum.KeyCode.RightShift
local WINDOW_WIDTH = 404
local WINDOW_HEIGHT = 507
local WINDOW_SCALE = 1
local PANEL_SCALE = 1
local MIN_WIDTH = 330
local MIN_HEIGHT = 240
local MAX_WIDTH = 760
local MAX_HEIGHT = 900
local FONT = Enum.Font.GothamMedium
local FONT_LIGHT = Enum.Font.Gotham
local WHITE = Color3.new(1, 1, 1)
local WINDOW_COLOR = Color3.fromRGB(25, 25, 27)
local PANEL_COLOR = Color3.fromRGB(27, 27, 27)
local BORDER_COLOR = Color3.fromRGB(40, 40, 42)
local CONTROL_COLOR = Color3.fromRGB(30, 30, 32)
local TRACK_COLOR = Color3.fromRGB(20, 20, 20)
local FILL_COLOR = Color3.fromRGB(190, 190, 190)
local TEXT_COLOR = Color3.fromRGB(252, 252, 252)
local MUTED_COLOR = Color3.fromRGB(150, 150, 150)
local DIM_COLOR = Color3.fromRGB(105, 105, 105)
local SOFT_COLOR = Color3.fromRGB(190, 190, 190)
local CONFIG_FOLDER = "ZenithHub/configs"
local TAB_NAMES = { "Main", "Mutators", "Stats", "Config" }

-- Services.
local userInputService = game:GetService("UserInputService")
local httpService = game:GetService("HttpService")
local tweenService = game:GetService("TweenService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local collectionService = game:GetService("CollectionService")
local runService = game:GetService("RunService")
local players = game:GetService("Players")
local localPlayer = players.LocalPlayer

---Find a child, waiting for replication when it is not there yet.
local function findChild(parent, name, timeout)
	if not parent then
		return nil
	end

	local child = parent:FindFirstChild(name)

	if child then
		return child
	end

	local ok, found = pcall(function()
		return parent:WaitForChild(name, timeout or 5)
	end)

	return ok and found or nil
end

-- Game source references (Tower of Hell - 1962086868).

---ReplicatedStorage.GameValues (globalJumps, killbricksDisabled, globalSpeed, ...).
local function getGameValues()
	ZenithHub.gameValues = ZenithHub.gameValues or findChild(replicatedStorage, "GameValues")
	return ZenithHub.gameValues
end

---Read one of the game's global values.
local function getValue(name)
	local folder = getGameValues()
	return folder and folder:FindFirstChild(name) or nil
end

---Write one of the game's global values.
local function setValue(name, value)
	local object = getValue(name)

	if not object then
		return false
	end

	local ok = pcall(function()
		object.Value = value
	end)

	return ok
end

---Require one of the game's mutator modules (ReplicatedStorage.Mutators).
local function getMutator(name)
	local folder = findChild(replicatedStorage, "Mutators")
	local module = folder and folder:FindFirstChild(name)

	if not module then
		return nil
	end

	local ok, result = pcall(require, module)
	return ok and type(result) == "table" and result or nil
end

---Call mutate / revert / isEnabled on one of the game's mutators.
local function runMutator(name, method)
	local mutator = getMutator(name)

	if not mutator or type(mutator[method]) ~= "function" then
		return false
	end

	local ok = pcall(mutator[method])
	return ok
end

---Read the state the game reports for a mutator.
local function mutatorEnabled(name)
	local mutator = getMutator(name)

	if not mutator or type(mutator.isEnabled) ~= "function" then
		return false
	end

	local ok, result = pcall(mutator.isEnabled)
	return ok and result == true
end

local function getCharacter()
	return localPlayer and localPlayer.Character
end

local function getHumanoid()
	local character = getCharacter()
	return character and character:FindFirstChildOfClass("Humanoid")
end

---The character's ExtraJumper folder is what the game's jump gear writes to.
local function getExtraJumper()
	local character = getCharacter()
	return character and character:FindFirstChild("ExtraJumper")
end

---Set the game's own multi jump counter (the orange gear does exactly this).
local function setMultiJumpCount(count)
	local extraJumper = getExtraJumper()
	local counter = extraJumper and extraJumper:FindFirstChild("multiJumpCount")

	if not counter then
		return false
	end

	local ok = pcall(function()
		counter.Value = count
	end)

	return ok
end

local function getSections()
	local tower = workspace:FindFirstChild("tower")
	return tower and tower:FindFirstChild("sections")
end

---Get section number `index` out of workspace.tower.sections.
local function getSection(index)
	local sections = getSections()

	if not sections then
		return nil
	end

	for _, section in ipairs(sections:GetChildren()) do
		local i = section:FindFirstChild("i")

		if i and i.Value == index then
			return section
		end
	end
end

---Move the character onto a section's start pad, the same way the game's checkpoint mutator does.
local function teleportToSection(index)
	local section = getSection(index)
	local character = getCharacter()
	local start = section and section:FindFirstChild("start")

	if not (section and character and character.PrimaryPart and start) then
		return false
	end

	local ok = pcall(function()
		character:PivotTo(CFrame.new(start.Position + Vector3.new(0, 6, 0)))
	end)

	return ok
end

local function getCurrentSection()
	local character = getCharacter()
	local value = character and character:FindFirstChild("currentSection")
	return value and value.Value or nil
end

---Highest section number currently in the tower.
local function getTopSection()
	local sections = getSections()

	if not sections then
		return nil
	end

	local top = nil

	for _, section in ipairs(sections:GetChildren()) do
		local i = section:FindFirstChild("i")

		if i and (not top or i.Value > top) then
			top = i.Value
		end
	end

	return top
end

-- Extra jumps, mirroring the game's ExtraJumper LocalScript.

local function stopJumper()
	local jumper = ZenithHub.jumper

	for _, connection in ipairs(jumper.connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end

	jumper.connections = {}
	jumper.enabled = false
	jumper.used = 0
	jumper.available = 0
end

---Same flow as the game: reset on Freefall, count jumps, replay Jumping while airborne.
local function startJumper(count)
	stopJumper()

	local humanoid = getHumanoid()
	local jumper = ZenithHub.jumper

	if not humanoid or count < 1 then
		return false
	end

	jumper.enabled = true
	jumper.count = count
	jumper.used = 0
	jumper.available = count

	table.insert(jumper.connections, humanoid.StateChanged:Connect(function(_, state)
		if state == Enum.HumanoidStateType.Freefall then
			jumper.available = jumper.count
		elseif state == Enum.HumanoidStateType.Landed then
			jumper.used = 0
			jumper.available = 0
		end
	end))

	table.insert(jumper.connections, userInputService.JumpRequest:Connect(function()
		local current = getHumanoid()

		if not jumper.enabled or not current or current.Health <= 0 then
			return
		end

		if math.min(jumper.available, jumper.count) > jumper.used then
			jumper.used = jumper.used + 1
			pcall(function()
				current:ChangeState(Enum.HumanoidStateType.Jumping)
			end)
		end
	end))

	return true
end

-- Features. Every toggle writes into the game, never into a fake property.

local FEATURES = {}
local FEATURE_ORDER = {}

local function defineFeature(definition)
	FEATURES[definition.name] = definition
	table.insert(FEATURE_ORDER, definition.name)
	return definition
end

defineFeature({
	name = "Double Jump",
	key = "J",
	value = (function()
		local value = getValue("globalJumps")
		return value ~= nil and value.Value > 0
	end)(),
	---The orange jump gear = ExtraJumper.multiJumpCount, the mutator = globalJumps.
	apply = function(enabled)
		setValue("globalJumps", enabled and 1 or 0)
		setMultiJumpCount(enabled and 1 or 0)

		if enabled then
			startJumper(1)
		else
			stopJumper()
		end
	end,
	isOn = function()
		local value = getValue("globalJumps")
		return value ~= nil and value.Value > 0
	end,
})

defineFeature({
	name = "God Mode",
	key = "K",
	value = false,
	apply = function(enabled)
		setValue("killbricksDisabled", enabled)
	end,
	isOn = function()
		local value = getValue("killbricksDisabled")
		return value ~= nil and value.Value == true
	end,
})

defineFeature({
	name = "Checkpoint Safety Net",
	key = "N",
	value = false,
	apply = function(enabled)
		local watched = ZenithHub.checkpointConnections or {}
		ZenithHub.checkpointConnections = watched

		if not enabled then
			for _, connection in ipairs(watched) do
				pcall(function()
					connection:Disconnect()
				end)
			end

			ZenithHub.checkpointConnections = {}
			ZenithHub.checkpointSection = nil
			return
		end

		ZenithHub.checkpointSection = getCurrentSection()

		local function watch()
			local character = getCharacter()
			local value = character and character:FindFirstChild("currentSection")

			if not value then
				return
			end

			ZenithHub.checkpointSection = value.Value

			table.insert(ZenithHub.checkpointConnections, value.Changed:Connect(function(newValue)
				ZenithHub.checkpointSection = newValue
			end))
		end

		watch()

		table.insert(ZenithHub.checkpointConnections, localPlayer.CharacterAdded:Connect(function()
			task.wait(1)

			if ZenithHub.checkpointSection then
				teleportToSection(ZenithHub.checkpointSection)
				watch()
			end
		end))
	end,
	isOn = function()
		return ZenithHub.checkpointConnections ~= nil and #ZenithHub.checkpointConnections > 0
	end,
})

defineFeature({
	name = "No Platform Disappearing",
	key = "M",
	value = false,
	apply = function(enabled)
		ZenithHub.platforms = ZenithHub.platforms or {}

		if not enabled then
			ZenithHub.platforms = {}
			return
		end

		for _, part in ipairs(collectionService:GetTagged("DisappearingPlatform")) do
			if part:IsA("BasePart") then
				ZenithHub.platforms[part] = true
			end
		end
	end,
	isOn = function()
		return next(ZenithHub.platforms) ~= nil
	end,
})

defineFeature({
	name = "Freeze Conveyors",
	key = "Y",
	value = false,
	apply = function(enabled)
		ZenithHub.conveyors = {}

		if not enabled then
			return
		end

		for _, part in ipairs(collectionService:GetTagged("Conveyor")) do
			if part:IsA("BasePart") then
				ZenithHub.conveyors[part] = true
			end
		end
	end,
	isOn = function()
		return next(ZenithHub.conveyors or {}) ~= nil
	end,
})

defineFeature({
	name = "No Killbrick Touch",
	key = "L",
	value = false,
	---Strips the game's own KillBrick tag locally so the touch listener never fires.
	apply = function(enabled)
		if not enabled then
			for part in pairs(ZenithHub.killbrickTags) do
				pcall(function()
					collectionService:AddTag(part, "KillBrick")
				end)
			end

			ZenithHub.killbrickTags = {}
			return
		end

		for _, part in ipairs(collectionService:GetTagged("KillBrick")) do
			if part:IsA("BasePart") then
				ZenithHub.killbrickTags[part] = true
				pcall(function()
					collectionService:RemoveTag(part, "KillBrick")
				end)
			end
		end
	end,
	isOn = function()
		return next(ZenithHub.killbrickTags) ~= nil
	end,
})

defineFeature({
	name = "No Negative Mutator",
	key = "H",
	value = true,
	applyOnStart = true,
	apply = function(enabled)
		if enabled then
			runMutator("negative", "revert")
		else
			runMutator("negative", "mutate")
		end
	end,
	isOn = function()
		return mutatorEnabled("negative")
	end,
})

defineFeature({
	name = "No Fog Mutator",
	key = "P",
	value = false,
	apply = function(enabled)
		if enabled then
			runMutator("fog", "revert")
		else
			runMutator("fog", "mutate")
		end
	end,
	isOn = function()
		return mutatorEnabled("fog")
	end,
})

defineFeature({
	name = "No Bunny Jump",
	key = "U",
	value = false,
	apply = function(enabled)
		if enabled then
			runMutator("bunny", "revert")
		else
			runMutator("bunny", "mutate")
		end
	end,
	isOn = function()
		return mutatorEnabled("bunny")
	end,
})

defineFeature({
	name = "No Speed Mutator",
	key = "B",
	value = false,
	apply = function(enabled)
		if enabled then
			runMutator("speed", "revert")
		else
			runMutator("speed", "mutate")
		end
	end,
	isOn = function()
		return mutatorEnabled("speed")
	end,
})

defineFeature({
	name = "No Gravity Mutator",
	key = "G",
	value = false,
	apply = function(enabled)
		if enabled then
			runMutator("gravity", "revert")
		else
			runMutator("gravity", "mutate")
		end
	end,
	isOn = function()
		return mutatorEnabled("gravity")
	end,
})

defineFeature({
	name = "Double Coins",
	key = "V",
	value = false,
	apply = function(enabled)
		if enabled then
			runMutator("double coins", "mutate")
		else
			runMutator("double coins", "revert")
		end
	end,
	isOn = function()
		return mutatorEnabled("double coins")
	end,
})

defineFeature({
	name = "Extra Time",
	key = "T",
	value = false,
	apply = function(enabled)
		if enabled then
			runMutator("time", "mutate")
		else
			runMutator("time", "revert")
		end
	end,
	isOn = function()
		return mutatorEnabled("time")
	end,
})

-- Keybind panel entries are generated from the features above.
local PANEL_ENTRIES = {}

for index, name in ipairs(FEATURE_ORDER) do
	local feature = FEATURES[name]
	PANEL_ENTRIES[index] = { name = name, key = feature.key, active = feature.value == true }
end

local PANEL_WIDTH = 184
local PANEL_HEIGHT = 48 + #PANEL_ENTRIES * 17

-- Tab layout.
local LAYOUT = {
	Main = {
		{
			title = "Main", column = "full", y = 9, height = 251, boxSize = 11,
			items = {
				{ kind = "toggle", name = "Double Jump", y = 22, key = "J" },
				{ kind = "toggle", name = "God Mode", y = 49, key = "K" },
				{ kind = "toggle", name = "Checkpoint Safety Net", y = 76, key = "N" },
				{ kind = "toggle", name = "No Platform Disappearing", y = 103, key = "M" },
				{ kind = "toggle", name = "Freeze Conveyors", y = 130, key = "Y" },
				{ kind = "toggle", name = "No Killbrick Touch", y = 157, key = "L" },
				{ kind = "button", text = "Give Jump Coil", action = "giveCoil", top = 178 },
				{ kind = "button", text = "Teleport To Top", action = "teleportTop", top = 205 },
			},
		},
	},
	Mutators = {
		{
			title = "Mutators", column = "full", y = 9, height = 251, boxSize = 11,
			items = {
				{ kind = "toggle", name = "No Negative Mutator", y = 22, key = "H" },
				{ kind = "toggle", name = "No Fog Mutator", y = 49, key = "P" },
				{ kind = "toggle", name = "No Bunny Jump", y = 76, key = "U" },
				{ kind = "toggle", name = "No Speed Mutator", y = 103, key = "B" },
				{ kind = "toggle", name = "No Gravity Mutator", y = 130, key = "G" },
				{ kind = "toggle", name = "Double Coins", y = 157, key = "V" },
				{ kind = "toggle", name = "Extra Time", y = 184, key = "T" },
				{ kind = "button", text = "Reset Mutators", action = "resetMutators", top = 208 },
			},
		},
	},
	Stats = {
		{
			title = "Character", column = "full", y = 9, height = 231, boxSize = 11,
			items = {
				{ kind = "slider", name = "Jump Power", y = 22, value = 50, max = 200 },
				{ kind = "slider", name = "Extra Jumps", y = 52, value = 1, max = 10 },
				{ kind = "slider", name = "Walk Speed", y = 82, value = 16, max = 120 },
				{ kind = "slider", name = "Gravity", y = 112, value = 196, max = 400 },
				{ kind = "button", text = "Reapply Stats", action = "reapplyStats", top = 145 },
				{ kind = "info", id = "section", top = 174, height = 14 },
				{ kind = "info", id = "jumps", top = 192, height = 14 },
				{ kind = "info", id = "state", top = 210, height = 14 },
			},
		},
	},
	Config = {
		{
			title = "Configuration", column = "left", y = 9, height = 398,
			items = {
				{ kind = "dropdown", name = "Config list", id = "list", y = 22, value = "...", options = {}, noSave = true },
				{ kind = "input", name = "Config name", id = "name", y = 69, placeholder = "Enter name..." },
				{ kind = "button", text = "Create config", action = "create", top = 104 },
				{ kind = "button", text = "Load config", action = "load", top = 131 },
				{ kind = "button", text = "Overwrite config", action = "overwrite", top = 158 },
				{ kind = "button", text = "Set place autoload", action = "autoloadPlace", top = 185 },
				{ kind = "button", text = "Set game autoload", action = "autoloadGame", top = 212 },
				{ kind = "button", text = "Set global autoload", action = "autoloadGlobal", top = 239 },
				{ kind = "button", text = "Delete config", action = "delete", top = 266 },
				{ kind = "button", text = "Refresh config list", action = "refresh", top = 293 },
				{ kind = "info", id = "place", top = 322, height = 29 },
				{ kind = "info", id = "game", top = 358, height = 15 },
				{ kind = "info", id = "global", top = 380, height = 15 },
			},
		},
		{
			title = "Interface", column = "right", y = 9, height = 35,
			items = {
				{ kind = "button", text = "Unload", action = "unload", top = 10 },
			},
		},
	},
}

---Create an instance and apply properties.
local function create(className, properties, parent)
	local instance = Instance.new(className)

	for property, value in pairs(properties) do
		instance[property] = value
	end

	instance.Parent = parent
	return instance
end

local function addCorner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function addStroke(parent, color, thickness)
	return create("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function addPadding(parent, amount)
	return create("UIPadding", {
		PaddingTop = UDim.new(0, amount),
		PaddingBottom = UDim.new(0, amount),
		PaddingLeft = UDim.new(0, amount),
		PaddingRight = UDim.new(0, amount),
	}, parent)
end

local function createLabel(parent, properties)
	local merged = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = FONT,
		TextSize = 13,
		TextColor3 = TEXT_COLOR,
		TextXAlignment = Enum.TextXAlignment.Left,
	}

	for property, value in pairs(properties) do
		merged[property] = value
	end

	return create("TextLabel", merged, parent)
end

local function isInside(guiObject, point)
	local position, size = guiObject.AbsolutePosition, guiObject.AbsoluteSize
	return point.X >= position.X and point.X <= position.X + size.X and point.Y >= position.Y and point.Y <= position.Y + size.Y
end

local function tween(object, duration, properties, style)
	local playing = tweenService:Create(object, TweenInfo.new(duration, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties)
	playing:Play()
	return playing
end

---Create a holder that scales a fixed-pixel design.
local function createHolder(gui, width, height)
	local holder = create("Frame", { Size = UDim2.fromOffset(width, height), BackgroundTransparency = 1 }, gui)

	local body = create("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(width, height),
		BackgroundColor3 = WINDOW_COLOR,
		BorderSizePixel = 0,
	}, holder)

	local uiScale = create("UIScale", {}, body)
	local object = { holder = holder, body = body, uiScale = uiScale, width = width, height = height, scale = 1, open = true }

	function object.setScale(scale)
		object.scale = scale
		uiScale.Scale = scale
		holder.Size = UDim2.fromOffset(object.width * scale, object.height * scale)
	end

	function object.setSize(newWidth, newHeight)
		object.width, object.height = newWidth, newHeight
		body.Size = UDim2.fromOffset(newWidth, newHeight)
		holder.Size = UDim2.fromOffset(newWidth * object.scale, newHeight * object.scale)
	end

	function object.setOpen(open)
		object.open = open

		if open then
			holder.Visible = true
			body.GroupTransparency = 1
			uiScale.Scale = object.scale * 0.94
			tween(body, 0.2, { GroupTransparency = 0 })
			tween(uiScale, 0.22, { Scale = object.scale }, Enum.EasingStyle.Back)
			return
		end

		tween(uiScale, 0.15, { Scale = object.scale * 0.94 })
		tween(body, 0.15, { GroupTransparency = 1 }).Completed:Connect(function()
			if not object.open then
				holder.Visible = false
			end
		end)
	end

	return object
end

---Create a checkbox row that drives a game feature.
local function createToggle(group, data, boxSize)
	local feature = FEATURES[data.name]
	local row = create("TextButton", {
		Position = UDim2.fromOffset(0, data.y - 9),
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, group)

	local center = UDim2.fromOffset(10.5, 8.5)
	local glows = {}

	for _, glow in ipairs({
		{ extra = 8, rest = 0.92, peak = 0.7, radius = 5 },
		{ extra = 4, rest = 0.8, peak = 0.45, radius = 4 },
	}) do
		glow.frame = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = center,
			Size = UDim2.fromOffset(boxSize + glow.extra, boxSize + glow.extra),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, row)

		addCorner(glow.frame, glow.radius)
		table.insert(glows, glow)
	end

	local box = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = center,
		Size = UDim2.fromOffset(boxSize, boxSize),
		BorderSizePixel = 0,
	}, row)

	addCorner(box, 3)
	local stroke = addStroke(box, BORDER_COLOR, 1)
	create("UIGradient", { Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromRGB(190, 190, 190)) }, box)

	createLabel(row, { Position = UDim2.fromOffset(21, 0), Size = UDim2.new(1, -60, 1, 0), Text = data.name })

	if data.key then
		createLabel(row, {
			Size = UDim2.new(1, -6, 1, 0),
			Text = "[ " .. data.key .. " ]",
			Font = FONT_LIGHT,
			TextSize = 12,
			TextColor3 = DIM_COLOR,
			TextXAlignment = Enum.TextXAlignment.Right,
		})
	end

	local toggle = { value = (feature and feature.value) == true }
	local hovered = false

	local function getStrokeColor()
		if toggle.value then
			return Color3.fromRGB(150, 150, 150)
		end

		return hovered and Color3.fromRGB(120, 120, 124) or BORDER_COLOR
	end

	local function render(animate)
		local boxColor = toggle.value and Color3.fromRGB(205, 205, 205) or Color3.fromRGB(24, 24, 24)

		if not animate then
			box.BackgroundColor3 = boxColor
			stroke.Color = getStrokeColor()

			for _, glow in ipairs(glows) do
				glow.frame.BackgroundTransparency = toggle.value and glow.rest or 1
			end

			return
		end

		tween(box, 0.15, { BackgroundColor3 = boxColor })
		tween(stroke, 0.15, { Color = getStrokeColor() })

		if not toggle.value then
			for _, glow in ipairs(glows) do
				tween(glow.frame, 0.2, { BackgroundTransparency = 1 })
			end

			return
		end

		tween(box, 0.1, { Size = UDim2.fromOffset(boxSize + 3, boxSize + 3) }).Completed:Connect(function()
			tween(box, 0.18, { Size = UDim2.fromOffset(boxSize, boxSize) }, Enum.EasingStyle.Back)
		end)

		for _, glow in ipairs(glows) do
			glow.frame.BackgroundTransparency = glow.peak
			tween(glow.frame, 0.5, { BackgroundTransparency = glow.rest })
		end
	end

	---Set the toggle and run the game feature behind it.
	---@param value any
	---@param silent boolean? only update the ui, used when resetting mutators
	function toggle.set(value, silent)
		toggle.value = value == true
		render(true)

		if silent then
			if data.key then
				ZenithHub.setPanelEntry(data.key, toggle.value)
			end

			return
		end

		if feature and type(feature.apply) == "function" then
			local ok, message = pcall(feature.apply, toggle.value)

			if not ok then
				warn("ZenithHub: " .. data.name .. " failed -> " .. tostring(message))
			end
		end

		if data.key then
			ZenithHub.setPanelEntry(data.key, toggle.value)
		end
	end

	row.MouseButton1Click:Connect(function()
		toggle.set(not toggle.value)
	end)

	row.MouseEnter:Connect(function()
		hovered = true
		tween(stroke, 0.1, { Color = getStrokeColor() })
	end)

	row.MouseLeave:Connect(function()
		hovered = false
		tween(stroke, 0.1, { Color = getStrokeColor() })
	end)

	if data.key then
		ZenithHub.windowKeys[data.key] = true
		ZenithHub.addKeyAction(data.key, function()
			toggle.set(not toggle.value)
		end)
	end

	render(false)
	ZenithHub.controls[data.name] = toggle
	table.insert(ZenithHub.searchable, { name = data.name, frame = row })
	return toggle
end

---Create a slider row.
local function createSlider(group, data)
	local holder = create("Frame", {
		Position = UDim2.fromOffset(0, data.y - 9),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
	}, group)

	createLabel(holder, { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -50, 0, 18), Text = data.name })

	local valueLabel = createLabel(holder, {
		Size = UDim2.new(1, -6, 0, 18),
		Font = FONT_LIGHT,
		TextSize = 12,
		TextColor3 = MUTED_COLOR,
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	local track = create("Frame", {
		Position = UDim2.fromOffset(6, 17),
		Size = UDim2.new(1, -12, 0, 12),
		BackgroundColor3 = TRACK_COLOR,
		BorderSizePixel = 0,
	}, holder)

	addCorner(track, 4)
	local trackStroke = addStroke(track, Color3.fromRGB(34, 34, 36), 1)
	addPadding(track, 1)

	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = FILL_COLOR,
		BorderSizePixel = 0,
	}, track)

	addCorner(fill, 3)
	create("UIGradient", { Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromRGB(160, 160, 160)) }, fill)

	local slider = { value = data.value }

	function slider.set(value, instant)
		value = math.clamp(math.floor((tonumber(value) or 0) + 0.5), 0, data.max)
		slider.value = value
		valueLabel.Text = tostring(value)

		local size = UDim2.fromScale(value / data.max, 1)

		if instant then
			fill.Size = size
		else
			tween(fill, 0.08, { Size = size })
		end

		local setter = ZenithHub.setters[data.name]

		if setter then
			pcall(setter, value)
		end
	end

	function slider.grab(active)
		tween(fill, 0.12, { BackgroundColor3 = active and Color3.fromRGB(235, 235, 235) or FILL_COLOR })
	end

	function slider.update(point)
		local alpha = math.clamp((point.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		slider.set(alpha * data.max)
	end

	holder.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		ZenithHub.activeSlider = slider
		slider.grab(true)
		slider.update(userInputService:GetMouseLocation())
	end)

	holder.MouseEnter:Connect(function()
		tween(trackStroke, 0.12, { Color = Color3.fromRGB(70, 70, 74) })
	end)

	holder.MouseLeave:Connect(function()
		tween(trackStroke, 0.12, { Color = Color3.fromRGB(34, 34, 36) })
	end)

	slider.set(data.value, true)
	ZenithHub.controls[data.name] = slider
	table.insert(ZenithHub.searchable, { name = data.name, frame = holder })
	return slider
end

---Create a dropdown row.
local function createDropdown(group, data)
	local holder = create("Frame", {
		Position = UDim2.fromOffset(0, data.y - 9),
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
	}, group)

	createLabel(holder, { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 0, 18), Text = data.name })

	local box = create("TextButton", {
		Position = UDim2.fromOffset(6, 17),
		Size = UDim2.new(1, -12, 0, 21),
		BackgroundColor3 = CONTROL_COLOR,
		BorderSizePixel = 0,
		Text = data.value,
		TextColor3 = TEXT_COLOR,
		Font = FONT,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
	}, holder)

	addCorner(box, 4)
	local boxStroke = addStroke(box, BORDER_COLOR, 1)
	create("UIPadding", { PaddingLeft = UDim.new(0, 6) }, box)

	local list = create("Frame", {
		Position = UDim2.fromOffset(6, 40),
		Size = UDim2.new(1, -12, 0, 0),
		BackgroundColor3 = CONTROL_COLOR,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Visible = false,
	}, holder)

	addCorner(list, 4)
	addStroke(list, Color3.fromRGB(56, 56, 58), 1)

	local dropdown = { value = data.value, box = box, list = list, buttons = {}, isOpen = false, height = 0 }
	local hovering = {}

	local function track(object)
		object.MouseEnter:Connect(function()
			hovering[object] = true
		end)

		object.MouseLeave:Connect(function()
			hovering[object] = nil
		end)
	end

	function dropdown.isHovered()
		return next(hovering) ~= nil
	end

	track(box)
	track(list)

	local function render()
		box.Text = dropdown.value

		for option, button in pairs(dropdown.buttons) do
			button.TextColor3 = option == dropdown.value and WHITE or SOFT_COLOR
		end
	end

	function dropdown.close()
		if not dropdown.isOpen then
			return
		end

		dropdown.isOpen = false

		for object in pairs(hovering) do
			if object ~= box then
				hovering[object] = nil
			end
		end

		if ZenithHub.openDropdown == dropdown then
			ZenithHub.openDropdown = nil
		end

		tween(list, 0.1, { Size = UDim2.new(1, -12, 0, 0) }).Completed:Connect(function()
			if not dropdown.isOpen then
				list.Visible = false
				holder.ZIndex = 1
			end
		end)
	end

	function dropdown.open()
		if ZenithHub.openDropdown then
			ZenithHub.openDropdown.close()
		end

		dropdown.isOpen = true
		ZenithHub.openDropdown = dropdown
		holder.ZIndex = 10
		list.Size = UDim2.new(1, -12, 0, 0)
		list.Visible = true
		tween(list, 0.14, { Size = UDim2.new(1, -12, 0, dropdown.height) })
	end

	function dropdown.set(value)
		dropdown.value = tostring(value)
		render()
	end

	function dropdown.setOptions(options)
		for _, button in pairs(dropdown.buttons) do
			hovering[button] = nil
			button:Destroy()
		end

		dropdown.buttons = {}
		dropdown.height = #options * 18 + 4

		if dropdown.isOpen then
			list.Size = UDim2.new(1, -12, 0, dropdown.height)
		end

		for index, option in ipairs(options) do
			local button = create("TextButton", {
				Position = UDim2.fromOffset(0, 2 + (index - 1) * 18),
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				Text = option,
				Font = FONT,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutoButtonColor = false,
			}, list)

			create("UIPadding", { PaddingLeft = UDim.new(0, 6) }, button)
			dropdown.buttons[option] = button
			track(button)

			button.MouseEnter:Connect(function()
				tween(button, 0.1, { TextColor3 = WHITE })
			end)

			button.MouseLeave:Connect(function()
				tween(button, 0.1, { TextColor3 = option == dropdown.value and WHITE or SOFT_COLOR })
			end)

			button.MouseButton1Click:Connect(function()
				dropdown.set(option)
				dropdown.close()
			end)
		end

		render()
	end

	box.MouseButton1Click:Connect(function()
		if dropdown.isOpen then
			dropdown.close()
		else
			dropdown.open()
		end
	end)

	box.MouseEnter:Connect(function()
		tween(box, 0.12, { BackgroundColor3 = Color3.fromRGB(38, 38, 41) })
		tween(boxStroke, 0.12, { Color = Color3.fromRGB(70, 70, 74) })
	end)

	box.MouseLeave:Connect(function()
		tween(box, 0.12, { BackgroundColor3 = CONTROL_COLOR })
		tween(boxStroke, 0.12, { Color = BORDER_COLOR })
	end)

	dropdown.setOptions(data.options)

	if not data.noSave then
		ZenithHub.controls[data.name] = dropdown
	end

	if data.id then
		ZenithHub.configUi[data.id] = dropdown
	end

	table.insert(ZenithHub.searchable, { name = data.name, frame = holder })
	return dropdown
end

---Create a text input row.
local function createInput(group, data)
	local holder = create("Frame", {
		Position = UDim2.fromOffset(0, data.y - 9),
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundTransparency = 1,
	}, group)

	createLabel(holder, { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 0, 18), Text = data.name })

	local box = create("TextBox", {
		Position = UDim2.fromOffset(6, 17),
		Size = UDim2.new(1, -12, 0, 21),
		BackgroundColor3 = CONTROL_COLOR,
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = data.placeholder,
		PlaceholderColor3 = Color3.fromRGB(120, 120, 120),
		TextColor3 = TEXT_COLOR,
		Font = FONT,
		TextSize = 12,
		ClearTextOnFocus = false,
	}, holder)

	addCorner(box, 4)
	local stroke = addStroke(box, BORDER_COLOR, 1)

	box.Focused:Connect(function()
		tween(stroke, 0.12, { Color = Color3.fromRGB(110, 110, 115) })
	end)

	box.FocusLost:Connect(function()
		tween(stroke, 0.12, { Color = BORDER_COLOR })
	end)

	ZenithHub.configUi[data.id] = box
	return box
end

---Create a button that runs a named action.
local function createButton(group, data)
	local button = create("TextButton", {
		Position = UDim2.fromOffset(5, data.top),
		Size = UDim2.new(1, -10, 0, 21),
		BackgroundColor3 = CONTROL_COLOR,
		BorderSizePixel = 0,
		Text = data.text,
		TextColor3 = TEXT_COLOR,
		Font = FONT,
		TextSize = 13,
		AutoButtonColor = false,
	}, group)

	addCorner(button, 4)
	local stroke = addStroke(button, BORDER_COLOR, 1)
	local hovered = false

	button.MouseEnter:Connect(function()
		hovered = true
		tween(button, 0.12, { BackgroundColor3 = Color3.fromRGB(40, 40, 43) })
		tween(stroke, 0.12, { Color = Color3.fromRGB(80, 80, 84) })
	end)

	button.MouseLeave:Connect(function()
		hovered = false
		tween(button, 0.12, { BackgroundColor3 = CONTROL_COLOR })
		tween(stroke, 0.12, { Color = BORDER_COLOR })
	end)

	button.MouseButton1Down:Connect(function()
		tween(button, 0.05, { BackgroundColor3 = Color3.fromRGB(20, 20, 22) })
	end)

	button.MouseButton1Up:Connect(function()
		tween(button, 0.1, { BackgroundColor3 = hovered and Color3.fromRGB(40, 40, 43) or CONTROL_COLOR })
	end)

	button.MouseButton1Click:Connect(function()
		local action = ZenithHub.actions[data.action]

		if action then
			action(button, data.text)
		end
	end)

	return button
end

---Create a centered info label.
local function createInfo(group, data)
	local label = createLabel(group, {
		Position = UDim2.fromOffset(5, data.top),
		Size = UDim2.new(1, -10, 0, data.height),
		Text = "",
		TextSize = 12,
		TextColor3 = Color3.fromRGB(170, 170, 170),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = true,
	})

	ZenithHub.configUi[data.id] = label
	return label
end

---Create a group box with its controls.
local function createGroup(page, data)
	local isRight = data.column == "right"
	local isFull = data.column == "full"

	local group = create("Frame", {
		Position = isRight and UDim2.new(0.5, 2, 0, data.y) or UDim2.new(0, 10, 0, data.y),
		Size = isRight and UDim2.new(0.5, -14, 0, data.height) or UDim2.new(0.5, -13, 0, data.height),
		BackgroundTransparency = 1,
	}, page)

	if isFull then
		group.Size = UDim2.new(1, -20, 0, data.height)
	end

	addCorner(group, 5)
	addStroke(group, BORDER_COLOR, 1)

	local title = createLabel(group, {
		Position = UDim2.fromOffset(5, -8),
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0,
		BackgroundColor3 = WINDOW_COLOR,
		Text = data.title,
		Font = FONT_LIGHT,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(190, 190, 190),
	})

	create("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }, title)

	for _, item in ipairs(data.items) do
		if item.kind == "toggle" then
			createToggle(group, item, data.boxSize or 11)
		elseif item.kind == "slider" then
			createSlider(group, item)
		elseif item.kind == "dropdown" then
			createDropdown(group, item)
		elseif item.kind == "input" then
			createInput(group, item)
		elseif item.kind == "button" then
			createButton(group, item)
		else
			createInfo(group, item)
		end
	end

	return data.y + data.height
end

---Create the main window.
local function createWindow(gui)
	local holder = createHolder(gui, WINDOW_WIDTH, WINDOW_HEIGHT)
	local window = holder.body

	addCorner(window, 6)
	addStroke(window, BORDER_COLOR, 1)

	local container = create("Frame", {
		Position = UDim2.fromOffset(4, 20),
		Size = UDim2.new(1, -8, 1, -25),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, window)

	addCorner(container, 4)
	addStroke(container, BORDER_COLOR, 1)

	createLabel(container, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "TOWER OF HELL",
		Font = FONT,
		TextSize = 34,
		TextColor3 = WHITE,
		TextTransparency = 0.93,
	})

	local titleBar = create("Frame", { Size = UDim2.new(1, 0, 0, 19), BackgroundTransparency = 1 }, window)

	createLabel(titleBar, {
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.fromOffset(240, 19),
		Text = TITLE,
		TextColor3 = WHITE,
	})

	local searchBox = create("TextBox", {
		Position = UDim2.new(1, -126, 0, 1),
		Size = UDim2.fromOffset(91, 18),
		BackgroundColor3 = Color3.fromRGB(22, 22, 25),
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = "Search",
		PlaceholderColor3 = Color3.fromRGB(120, 120, 120),
		TextColor3 = TEXT_COLOR,
		Font = FONT,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
	}, window)

	addCorner(searchBox, 4)
	local searchStroke = addStroke(searchBox, Color3.fromRGB(34, 34, 36), 1)
	create("UIPadding", { PaddingLeft = UDim.new(0, 8) }, searchBox)

	searchBox.Focused:Connect(function()
		tween(searchStroke, 0.12, { Color = Color3.fromRGB(110, 110, 115) })
	end)

	searchBox.FocusLost:Connect(function()
		tween(searchStroke, 0.12, { Color = Color3.fromRGB(34, 34, 36) })
	end)

	local closeButton = create("TextButton", {
		Position = UDim2.new(1, -27, 0, 1),
		Size = UDim2.fromOffset(20, 18),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
	}, window)

	local closeLines = {}

	for _, rotation in ipairs({ 45, -45 }) do
		table.insert(closeLines, create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(9, 1),
			Rotation = rotation,
			BackgroundColor3 = Color3.fromRGB(170, 170, 170),
			BorderSizePixel = 0,
		}, closeButton))
	end

	closeButton.MouseEnter:Connect(function()
		for _, line in ipairs(closeLines) do
			tween(line, 0.12, { BackgroundColor3 = Color3.fromRGB(255, 95, 95) })
		end
	end)

	closeButton.MouseLeave:Connect(function()
		for _, line in ipairs(closeLines) do
			tween(line, 0.12, { BackgroundColor3 = Color3.fromRGB(170, 170, 170) })
		end
	end)

	closeButton.MouseButton1Click:Connect(function()
		ZenithHub.setVisible(false)
	end)

	local tabBar = create("Frame", {
		Position = UDim2.fromOffset(9, 24),
		Size = UDim2.new(1, -18, 0, 22),
		BackgroundColor3 = Color3.fromRGB(21, 21, 23),
		BorderSizePixel = 0,
	}, window)

	addCorner(tabBar, 4)
	addStroke(tabBar, BORDER_COLOR, 1)
	addPadding(tabBar, 1)
	create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }, tabBar)

	local pages, buttons = {}, {}
	local currentTab

	local function selectTab(name)
		if ZenithHub.openDropdown then
			ZenithHub.openDropdown.close()
		end

		currentTab = name

		for tabName, page in pairs(pages) do
			local active = tabName == name

			if active and not page.Visible then
				page.Visible = true
				page.GroupTransparency = 1
				tween(page, 0.2, { GroupTransparency = 0 })
			elseif not active then
				page.Visible = false
			end

			tween(buttons[tabName], 0.15, {
				BackgroundTransparency = active and 0 or 1,
				TextColor3 = active and TEXT_COLOR or Color3.fromRGB(215, 215, 215),
			})
		end
	end

	for index, tabName in ipairs(TAB_NAMES) do
		local page = create("CanvasGroup", {
			Position = UDim2.fromOffset(0, 46),
			Size = UDim2.new(1, 0, 1, -51),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = false,
		}, window)

		local scroller = create("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.Y,
		}, page)

		local canvasHeight = 0

		for _, groupData in ipairs(LAYOUT[tabName]) do
			canvasHeight = math.max(canvasHeight, createGroup(scroller, groupData))
		end

		scroller.CanvasSize = UDim2.fromOffset(0, canvasHeight + 8)
		pages[tabName] = page

		local button = create("TextButton", {
			LayoutOrder = index,
			Size = UDim2.new(0.25, 0, 1, 0),
			BackgroundColor3 = Color3.fromRGB(54, 54, 56),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = tabName,
			TextColor3 = Color3.fromRGB(215, 215, 215),
			Font = FONT,
			TextSize = 13,
			AutoButtonColor = false,
		}, tabBar)

		addCorner(button, 3)
		buttons[tabName] = button

		button.MouseButton1Click:Connect(function()
			selectTab(tabName)
		end)

		button.MouseEnter:Connect(function()
			if currentTab ~= tabName then
				tween(button, 0.12, { BackgroundTransparency = 0.75, TextColor3 = WHITE })
			end
		end)

		button.MouseLeave:Connect(function()
			if currentTab ~= tabName then
				tween(button, 0.12, { BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(215, 215, 215) })
			end
		end)
	end

	selectTab("Main")

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local query = searchBox.Text:lower()

		for _, entry in ipairs(ZenithHub.searchable) do
			entry.frame.Visible = query == "" or entry.name:lower():find(query, 1, true) ~= nil
		end
	end)

	local function createHandle(mode, position, size)
		local handle = create("TextButton", {
			Position = position,
			Size = size,
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
		}, window)

		handle.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end

			ZenithHub.resizing = {
				target = holder,
				mode = mode,
				mouse = userInputService:GetMouseLocation(),
				position = holder.holder.Position,
				width = holder.width,
				height = holder.height,
			}
		end)

		return handle
	end

	for _, edge in ipairs({
		{ "e", UDim2.new(1, -4, 0, 22), UDim2.new(0, 4, 1, -44) },
		{ "w", UDim2.new(0, 0, 0, 22), UDim2.new(0, 4, 1, -44) },
		{ "s", UDim2.new(0, 22, 1, -4), UDim2.new(1, -44, 0, 4) },
	}) do
		local handle = createHandle(edge[1], edge[2], edge[3])

		handle.MouseEnter:Connect(function()
			tween(handle, 0.12, { BackgroundTransparency = 0.88 })
		end)

		handle.MouseLeave:Connect(function()
			tween(handle, 0.12, { BackgroundTransparency = 1 })
		end)
	end

	for _, corner in ipairs({
		{ "se", UDim2.new(1, -17, 1, -17), false },
		{ "sw", UDim2.new(0, 5, 1, -17), true },
	}) do
		local grip = createHandle(corner[1], corner[2], UDim2.fromOffset(12, 12))
		local lines = {}

		for step = 1, 3 do
			local distance = step * 4

			table.insert(lines, create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(corner[3] and distance / 2 or 12 - distance / 2, 12 - distance / 2),
				Size = UDim2.fromOffset(distance * 1.414, 1),
				Rotation = corner[3] and 45 or -45,
				BackgroundColor3 = Color3.fromRGB(110, 110, 114),
				BorderSizePixel = 0,
			}, grip))
		end

		grip.MouseEnter:Connect(function()
			for _, line in ipairs(lines) do
				tween(line, 0.12, { BackgroundColor3 = Color3.fromRGB(225, 225, 225) })
			end
		end)

		grip.MouseLeave:Connect(function()
			for _, line in ipairs(lines) do
				tween(line, 0.12, { BackgroundColor3 = Color3.fromRGB(110, 110, 114) })
			end
		end)
	end

	return holder, titleBar
end

---Create the keybind list panel.
local function createPanel(gui)
	local holder = createHolder(gui, PANEL_WIDTH, PANEL_HEIGHT)
	local panel = holder.body
	panel.BackgroundColor3 = PANEL_COLOR

	addCorner(panel, 4)
	addStroke(panel, Color3.fromRGB(56, 56, 56), 1)
	create("Frame", { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, panel)

	createLabel(panel, {
		Position = UDim2.fromOffset(10, 7),
		Size = UDim2.fromOffset(100, 16),
		Text = "Keybinds",
		Font = FONT_LIGHT,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(205, 205, 205),
	})

	for index, entry in ipairs(PANEL_ENTRIES) do
		local centerY = 31.5 + (index - 1) * 17

		local dot = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(11.5, centerY),
			Size = UDim2.fromOffset(5, 5),
			BorderSizePixel = 0,
		}, panel)

		addCorner(dot, 4)

		createLabel(panel, {
			Position = UDim2.fromOffset(23, centerY - 8),
			Size = UDim2.fromOffset(130, 16),
			Text = entry.name,
			TextSize = 11,
		})

		local key = createLabel(panel, {
			Position = UDim2.fromOffset(0, centerY - 8),
			Size = UDim2.new(1, -11, 0, 16),
			Text = "[" .. entry.key .. "]",
			Font = FONT_LIGHT,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Right,
		})

		local panelEntry = { active = entry.active }

		function panelEntry.set(active, animate)
			panelEntry.active = active

			local dotColor = active and WHITE or Color3.fromRGB(62, 62, 62)
			local nameColor = active and TEXT_COLOR or Color3.fromRGB(118, 118, 118)
			local keyColor = active and TEXT_COLOR or Color3.fromRGB(100, 100, 100)

			if not animate then
				dot.BackgroundColor3 = dotColor
				key.TextColor3 = keyColor
				return
			end

			tween(dot, 0.2, { BackgroundColor3 = dotColor })
			tween(key, 0.2, { TextColor3 = keyColor })

			if active then
				tween(dot, 0.1, { Size = UDim2.fromOffset(8, 8) }).Completed:Connect(function()
					tween(dot, 0.16, { Size = UDim2.fromOffset(5, 5) }, Enum.EasingStyle.Back)
				end)
			end
		end

		panelEntry.set(entry.active, false)
		ZenithHub.panelEntries[entry.key] = panelEntry

		if not ZenithHub.windowKeys[entry.key] then
			ZenithHub.addKeyAction(entry.key, function()
				panelEntry.set(not panelEntry.active, true)
			end)
		end
	end

	return holder
end

-- Config files.
local function attempt(callback, ...)
	local success, result = pcall(callback, ...)
	return success and result or nil
end

local function getConfigPath(name)
	return CONFIG_FOLDER .. "/" .. name .. ".json"
end

local function getAutoloadPath(kind)
	if kind == "place" then
		return "ZenithHub/autoload_place_" .. game.PlaceId .. ".txt"
	end

	if kind == "game" then
		return "ZenithHub/autoload_game_" .. game.GameId .. ".txt"
	end

	return "ZenithHub/autoload_global.txt"
end

local function readAutoload(kind)
	return attempt(function()
		local path = getAutoloadPath(kind)
		return isfile(path) and readfile(path) or nil
	end)
end

local function getConfigNames()
	local names = {}

	for _, path in ipairs(attempt(listfiles, CONFIG_FOLDER) or {}) do
		local name = path:match("([^/\\]+)%.json$")

		if name then
			table.insert(names, name)
		end
	end

	table.sort(names)
	return names
end

local function updateAutoloadLabels()
	local labels = ZenithHub.configUi
	labels.place.Text = "Place autoload (" .. game.PlaceId .. "): " .. (readAutoload("place") or "none")
	labels.game.Text = "Game autoload (" .. game.GameId .. "): " .. (readAutoload("game") or "none")
	labels.global.Text = "Global autoload: " .. (readAutoload("global") or "none")
end

local function refreshList(selected)
	local list = ZenithHub.configUi.list
	list.setOptions(getConfigNames())
	list.set(selected or (list.buttons[list.value] and list.value) or "...")
end

local function getSelected()
	local list = ZenithHub.configUi.list
	return list.buttons[list.value] and list.value or nil
end

local function saveConfig(name)
	local values = {}

	for controlName, control in pairs(ZenithHub.controls) do
		values[controlName] = control.value
	end

	return pcall(function()
		writefile(getConfigPath(name), httpService:JSONEncode(values))
	end)
end

local function loadConfig(name)
	return pcall(function()
		local values = httpService:JSONDecode(readfile(getConfigPath(name)))

		for controlName, value in pairs(values) do
			local control = ZenithHub.controls[controlName]

			-- Dropdowns only restore their selection, they never run game code.
			if control then
				pcall(control.set, value)
			end
		end
	end)
end

local function flash(button, message, original)
	button.Text = message

	task.delay(1, function()
		if button.Parent then
			button.Text = original
		end
	end)
end

local function getTypedName()
	local text = ZenithHub.configUi.name.Text:gsub("[^%w _%-]", "")
	return text:match("^%s*(.-)%s*$")
end

function ZenithHub.actions.create(button, original)
	local name = getTypedName()

	if name == "" then
		return flash(button, "Enter a name", original)
	end

	if attempt(isfile, getConfigPath(name)) then
		return flash(button, "Already exists", original)
	end

	local success = saveConfig(name)
	refreshList(success and name or nil)
	flash(button, success and "Created" or "Failed", original)
end

function ZenithHub.actions.load(button, original)
	local name = getSelected()

	if not name then
		return flash(button, "Select a config", original)
	end

	flash(button, (loadConfig(name)) and "Loaded" or "Failed", original)
end

function ZenithHub.actions.overwrite(button, original)
	local name = getSelected()

	if not name then
		return flash(button, "Select a config", original)
	end

	flash(button, (saveConfig(name)) and "Overwritten" or "Failed", original)
end

function ZenithHub.actions.delete(button, original)
	local name = getSelected()

	if not name then
		return flash(button, "Select a config", original)
	end

	local success = pcall(delfile, getConfigPath(name))
	refreshList()
	flash(button, success and "Deleted" or "Failed", original)
end

function ZenithHub.actions.refresh(button, original)
	refreshList()
	updateAutoloadLabels()
	flash(button, "Refreshed", original)
end

function ZenithHub.actions.unload()
	ZenithHub.detach()
end

local function createAutoloadAction(kind)
	return function(button, original)
		local name = getSelected()

		if not name then
			return flash(button, "Select a config", original)
		end

		local success = pcall(writefile, getAutoloadPath(kind), name)
		updateAutoloadLabels()
		flash(button, success and "Saved" or "Failed", original)
	end
end

ZenithHub.actions.autoloadPlace = createAutoloadAction("place")
ZenithHub.actions.autoloadGame = createAutoloadAction("game")
ZenithHub.actions.autoloadGlobal = createAutoloadAction("global")

-- Game actions.

---Re-fire the extra jump from the game's own jump state machine.
local function manualDoubleJump()
	local humanoid = getHumanoid()
	local jumper = ZenithHub.jumper

	if not humanoid then
		return
	end

	local state = humanoid:GetState()

	if state ~= Enum.HumanoidStateType.Freefall and state ~= Enum.HumanoidStateType.Jumping then
		return
	end

	if math.min(jumper.available, jumper.count) > jumper.used then
		jumper.used = jumper.used + 1
		pcall(function()
			humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end)
	end
end

---Hand the player a real jump coil from the game's own gear table.
function ZenithHub.actions.giveCoil(button, original)
	local gear = findChild(replicatedStorage, "Assets") and findChild(replicatedStorage.Assets, "Gear")
	local tool = gear and gear:FindFirstChild("jump")
	local backpack = localPlayer:FindFirstChildOfClass("Backpack")

	if not (tool and backpack) then
		setMultiJumpCount(1)
		startJumper(1)
		return flash(button, "Coil not found", original)
	end

	local clone = tool:Clone()

	if clone:FindFirstChild("multiJumpCount") then
		clone.multiJumpCount.Value = 1
	end

	clone.Parent = backpack
	flash(button, "Received", original)
end

function ZenithHub.actions.teleportTop(button, original)
	local top = getTopSection()

	if top and teleportToSection(top) then
		return flash(button, "Teleported", original)
	end

	flash(button, "No sections", original)
end

function ZenithHub.actions.applyJumpPower()
	local humanoid = getHumanoid()
	local control = ZenithHub.controls["Jump Power"]

	if humanoid and control then
		pcall(function()
			humanoid.UseJumpPower = true
			humanoid.JumpPower = control.value
		end)
	end
end

function ZenithHub.actions.applyExtraJumps()
	local control = ZenithHub.controls["Extra Jumps"]
	local count = control and control.value or 0

	setMultiJumpCount(count)

	if count > 0 then
		startJumper(count)
	else
		stopJumper()
	end
end

function ZenithHub.actions.applyWalkSpeed()
	local humanoid = getHumanoid()
	local control = ZenithHub.controls["Walk Speed"]

	if humanoid and control then
		pcall(function()
			humanoid.WalkSpeed = control.value
		end)
	end
end

function ZenithHub.actions.applyGravity()
	local control = ZenithHub.controls["Gravity"]

	if control then
		pcall(function()
			workspace.Gravity = control.value
		end)
	end
end

ZenithHub.actions.reapplyStats = function()
	ZenithHub.actions.applyJumpPower()
	ZenithHub.actions.applyExtraJumps()
	ZenithHub.actions.applyWalkSpeed()
	ZenithHub.actions.applyGravity()
end

---Clear every mutator this hub can touch and every local skip.
function ZenithHub.actions.resetMutators(button, original)
	for _, name in ipairs({ "negative", "fog", "bunny", "speed", "gravity", "double coins", "time" }) do
		runMutator(name, "revert")
	end

	setValue("globalJumps", 0)
	setValue("killbricksDisabled", false)
	stopJumper()
	ZenithHub.platforms = {}
	ZenithHub.conveyors = {}

	for part in pairs(ZenithHub.killbrickTags) do
		pcall(function()
			collectionService:AddTag(part, "KillBrick")
		end)
	end

	ZenithHub.killbrickTags = {}

	for _, feature in pairs(FEATURES) do
		local control = ZenithHub.controls[feature.name]

		if control and control.value then
			control.set(false, true)
		end
	end

	-- Keep the hub's default guard rails after a reset.
	for _, feature in pairs(FEATURES) do
		if feature.applyOnStart then
			pcall(feature.apply, true)
			local control = ZenithHub.controls[feature.name]

			if control then
				control.set(true, true)
			end
		end
	end

	flash(button, "Reset", original)
end

---Keep the character in sync with the sliders and the game's own values.
local function applyCharacterStats()
	local humanoid = getHumanoid()
	if not humanoid then
		return
	end

	ZenithHub.stats = ZenithHub.stats or {}
	local character = getCharacter()

	if ZenithHub.stats.character ~= character then
		ZenithHub.stats.character = character
	end

	local speedControl = ZenithHub.controls["Walk Speed"]
	local speed = speedControl and speedControl.value or 16
	local globalSpeed = getValue("globalSpeed")
	local gameSpeed = globalSpeed and tonumber(globalSpeed.Value) or nil

	-- 16 is the "follow the game" value: mirror GameValues.globalSpeed live.
	if speed <= 16 then
		if gameSpeed and humanoid.WalkSpeed ~= gameSpeed then
			pcall(function()
				humanoid.WalkSpeed = gameSpeed
			end)
		end
	elseif humanoid.WalkSpeed ~= speed then
		pcall(function()
			humanoid.WalkSpeed = speed
		end)
	end

	local jumpControl = ZenithHub.controls["Jump Power"]

	if jumpControl and jumpControl.value ~= 50 then
		if humanoid.JumpPower ~= jumpControl.value or humanoid.UseJumpPower ~= true then
			pcall(function()
				humanoid.UseJumpPower = true
				humanoid.JumpPower = jumpControl.value
			end)
		end
	end

	local gravityControl = ZenithHub.controls["Gravity"]

	if gravityControl and gravityControl.value ~= 196 then
		if math.abs(workspace.Gravity - gravityControl.value) > 0.5 then
			pcall(function()
				workspace.Gravity = gravityControl.value
			end)
		end
	end

	-- The game's double jump mutator, honoured while the toggle is on.
	local jumps = getValue("globalJumps")
	local jumpToggle = ZenithHub.controls["Double Jump"]

	if jumpToggle and jumpToggle.value and jumps and jumps.Value < 1 then
		setValue("globalJumps", 1)
	end

	local counter = getExtraJumper()
	local count = counter and counter:FindFirstChild("multiJumpCount")

	if count and ZenithHub.jumper.count > 0 and count.Value ~= ZenithHub.jumper.count then
		setMultiJumpCount(ZenithHub.jumper.count)
	end

	-- Never let a tagged or toggled platform vanish.
	local noPlatforms = ZenithHub.controls["No Platform Disappearing"]

	if noPlatforms and noPlatforms.value then
		for part in pairs(ZenithHub.platforms) do
			if not part.Parent then
				ZenithHub.platforms[part] = nil
			else
				if not part.CanCollide then
					part.CanCollide = true
				end

				if part.Transparency > 0.1 then
					part.Transparency = 0
				end
			end
		end
	end

	local freeze = ZenithHub.controls["Freeze Conveyors"]

	if freeze and freeze.value then
		for part in pairs(ZenithHub.conveyors) do
			if not part.Parent then
				ZenithHub.conveyors[part] = nil
			elseif part.AssemblyLinearVelocity.Magnitude > 0.1 then
				pcall(function()
					part.AssemblyLinearVelocity = Vector3.zero
				end)
			end
		end
	end

	-- Stats page readouts.
	local sectionLabel = ZenithHub.configUi.section
	local jumpsLabel = ZenithHub.configUi.jumps
	local stateLabel = ZenithHub.configUi.state

	if sectionLabel then
		sectionLabel.Text = "Section: " .. tostring(getCurrentSection() or "?") .. "  |  Top: " .. tostring(getTopSection() or "?")
	end

	if jumpsLabel then
		local counterValue = count and count.Value or 0
		jumpsLabel.Text = "Extra jumps: " .. tostring(counterValue) .. "  |  Left: " .. tostring(math.max(0, math.min(ZenithHub.jumper.available, ZenithHub.jumper.count) - ZenithHub.jumper.used))
	end

	if stateLabel then
		local active = {}

		for _, name in ipairs({ "negative", "fog", "bunny", "speed", "gravity" }) do
			if mutatorEnabled(name) then
				active[#active + 1] = name
			end
		end

		stateLabel.Text = "State: " .. tostring(humanoid:GetState()) .. "  |  Active: " .. (#active > 0 and table.concat(active, ", ") or "none")
	end
end

---Prepare the config folders, the list and the autoload configs.
function ZenithHub.setupConfigs()
	pcall(function()
		for _, folder in ipairs({ "ZenithHub", CONFIG_FOLDER }) do
			if not isfolder(folder) then
				makefolder(folder)
			end
		end
	end)

	refreshList()
	updateAutoloadLabels()

	for _, kind in ipairs({ "global", "game", "place" }) do
		local name = readAutoload(kind)

		if name then
			loadConfig(name)
		end
	end
end

function ZenithHub.connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(ZenithHub.connections, connection)
	return connection
end

function ZenithHub.addKeyAction(keyName, callback)
	local keyCode = Enum.KeyCode[keyName]

	if not keyCode then
		return
	end

	ZenithHub.keyActions[keyCode] = ZenithHub.keyActions[keyCode] or {}
	table.insert(ZenithHub.keyActions[keyCode], callback)
end

function ZenithHub.setPanelEntry(keyName, active)
	local entry = ZenithHub.panelEntries[keyName]

	if entry then
		entry.set(active, true)
	end
end

---Pick the safest container for the ScreenGui on any executor.
function ZenithHub.guiParent()
	local function firstOf(...)
		for index = 1, select("#", ...) do
			local ok, result = pcall(select(index, ...))

			if ok and typeof(result) == "Instance" then
				return result
			end
		end
	end

	local parent = firstOf(
		function() return gethui and gethui() end,
		function() return game:GetService("CoreGui") end,
		function() return localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui") end,
		function() return game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui") end,
		function() return game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui") end
	)

	return parent or workspace
end

function ZenithHub.detach()
	for _, connection in ipairs(ZenithHub.connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end

	stopJumper()

	if ZenithHub.gui then
		ZenithHub.gui:Destroy()
	end

	if type(shared) == "table" and shared.ZenithHub == ZenithHub then
		shared.ZenithHub = nil
	end
end

---Build the interface, hook the input and start the sync loop.
function ZenithHub.init()
	local store = type(shared) == "table" and shared or nil

	if store and store.ZenithHub then
		pcall(function()
			store.ZenithHub.detach()
		end)
	end

	if store then
		store.ZenithHub = ZenithHub
	end

	local gui = create("ScreenGui", {
		Name = "ZenithHub",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, ZenithHub.guiParent())

	ZenithHub.gui = gui
	print("[ZenithHub] gui created under " .. tostring(gui.Parent))

	local window, titleBar = createWindow(gui)
	local panel = createPanel(gui)
	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)

	local function getFitScale()
		local size = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or viewport
		return math.min((size.Y - 20) / window.height, (size.X - 20) / window.width)
	end

	window.setScale(math.min(WINDOW_SCALE, getFitScale()))
	panel.setScale(PANEL_SCALE)

	window.holder.Position = UDim2.fromOffset(
		math.floor((viewport.X - window.width * window.scale) / 2),
		math.floor((viewport.Y - window.height * window.scale) / 2)
	)

	panel.holder.Position = UDim2.fromOffset(20, math.floor((viewport.Y - PANEL_HEIGHT * panel.scale) / 2))

	if workspace.CurrentCamera then
		ZenithHub.connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
			window.setScale(math.min(window.scale, getFitScale()))
		end)
	end

	function ZenithHub.setVisible(open)
		window.setOpen(open)
		panel.setOpen(open)
	end

	local function beginDrag(target)
		return function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end

			ZenithHub.dragOrigin = {
				holder = target.holder,
				mouse = userInputService:GetMouseLocation(),
				position = target.holder.Position,
			}
		end
	end

	titleBar.InputBegan:Connect(beginDrag(window))
	panel.body.InputBegan:Connect(beginDrag(panel))

	-- Slider callbacks.
	ZenithHub.setters["Jump Power"] = ZenithHub.actions.applyJumpPower
	ZenithHub.setters["Extra Jumps"] = ZenithHub.actions.applyExtraJumps
	ZenithHub.setters["Walk Speed"] = ZenithHub.actions.applyWalkSpeed
	ZenithHub.setters["Gravity"] = ZenithHub.actions.applyGravity

	ZenithHub.connect(userInputService.InputBegan, function(input, processed)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local dropdown = ZenithHub.openDropdown

			if dropdown then
				local mouse = userInputService:GetMouseLocation()

				if not dropdown.isHovered() and not isInside(dropdown.list, mouse) and not isInside(dropdown.box, mouse) then
					dropdown.close()
				end
			end

			return
		end

		if input.UserInputType ~= Enum.UserInputType.Keyboard or processed then
			return
		end

		if input.KeyCode == MENU_KEY then
			ZenithHub.setVisible(not window.open)
			return
		end

		local actions = ZenithHub.keyActions[input.KeyCode]

		if not actions then
			return
		end

		for _, action in ipairs(actions) do
			action()
		end
	end)

	-- The game only replays Jumping while the humanoid is airborne (Freefall).
	ZenithHub.connect(userInputService.JumpRequest, function()
		if not getHumanoid() then
			return
		end

		local control = ZenithHub.controls["Extra Jumps"]

		if control and control.value > 1 and not ZenithHub.jumper.enabled then
			manualDoubleJump()
		end
	end)

	ZenithHub.connect(userInputService.InputChanged, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end

		local mouse = userInputService:GetMouseLocation()

		if ZenithHub.activeSlider then
			ZenithHub.activeSlider.update(mouse)
		end

		local resizing = ZenithHub.resizing

		if resizing then
			local target = resizing.target
			local delta = (mouse - resizing.mouse) / target.scale
			local mode = resizing.mode
			local width, height = resizing.width, resizing.height

			if mode:find("e") then
				width = resizing.width + delta.X
			elseif mode:find("w") then
				width = resizing.width - delta.X
			end

			if mode:find("s") then
				height = resizing.height + delta.Y
			end

			width = math.clamp(width, MIN_WIDTH, MAX_WIDTH)
			height = math.clamp(height, MIN_HEIGHT, MAX_HEIGHT)
			target.setSize(width, height)

			if mode:find("w") then
				target.holder.Position = UDim2.fromOffset(
					resizing.position.X.Offset + (resizing.width - width) * target.scale,
					resizing.position.Y.Offset
				)
			end
		end

		local origin = ZenithHub.dragOrigin

		if origin then
			local delta = mouse - origin.mouse
			origin.holder.Position = UDim2.fromOffset(origin.position.X.Offset + delta.X, origin.position.Y.Offset + delta.Y)
		end
	end)

	ZenithHub.connect(userInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if ZenithHub.activeSlider then
				ZenithHub.activeSlider.grab(false)
			end

			ZenithHub.activeSlider = nil
			ZenithHub.dragOrigin = nil
			ZenithHub.resizing = nil
		end
	end)

	-- Push the double jump / negative mutator states into the game on load.
	for _, name in ipairs(FEATURE_ORDER) do
		local feature = FEATURES[name]

		if feature.applyOnStart and feature.value then
			pcall(feature.apply, true)
		end
	end

	local accumulator = 0

	ZenithHub.connect(runService.Heartbeat, function(delta)
		accumulator = accumulator + delta

		if accumulator < 0.1 then
			return
		end

		accumulator = 0

		local ok, message = pcall(applyCharacterStats)

		if not ok then
			warn("ZenithHub sync: " .. tostring(message))
		end
	end)

	ZenithHub.setupConfigs()
	ZenithHub.setVisible(true)
end

local function onInitializeError(message)
	warn("[ZenithHub] failed to initialize: " .. tostring(message))
	warn(debug.traceback())
	pcall(function()
		ZenithHub.detach()
	end)
end

		print("[ZenithHub] UI building")

		local initialized, initError = xpcall(ZenithHub.init, onInitializeError)

		if initialized then
			print("[ZenithHub] ready - RightShift toggles the menu")
		else
			warn("[ZenithHub] init error: " .. tostring(initError))
		end
	end)

	if not ok then
		warn("[ZenithHub] crashed: " .. tostring(err))
		warn(debug.traceback())
	end
end

local booted, bootError = pcall(boot)

if not booted then
	warn("[ZenithHub] syntax/runtime failure: " .. tostring(bootError))
end
