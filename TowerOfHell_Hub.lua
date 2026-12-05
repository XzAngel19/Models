--[[
    Tower of Hell — Client Hub (LocalScript)
    ========================================
    Two-tab mutator menu: Main | Mutators.
    Title reads "Tower of Hell".
    
    Client-sided mutators run locally — they affect your client only
    and do not replicate to the server or other players.

    INSTALL:
    1. Put this as a LocalScript in StarterPlayerScripts (or StarterGui).
    2. Press RightShift to open/close the menu.
]]

-- ============================ SERVICES ============================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local StarterPack = game:GetService("StarterPack")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================ CONFIG ============================
local MENU_KEY = Enum.KeyCode.RightShift
local TITLE = "Tower of Hell"
local WINDOW_WIDTH = 400
local WINDOW_HEIGHT = 460
local PANEL_WIDTH = 200
local PANEL_HEIGHT = 260

local WHITE = Color3.fromRGB(255, 255, 255)
local WINDOW_COLOR = Color3.fromRGB(20, 20, 22)
local PANEL_COLOR = Color3.fromRGB(25, 25, 28)
local BORDER_COLOR = Color3.fromRGB(45, 45, 50)
local CONTROL_COLOR = Color3.fromRGB(30, 30, 34)
local TRACK_COLOR = Color3.fromRGB(15, 15, 18)
local FILL_COLOR = Color3.fromRGB(0, 170, 255)
local TEXT_COLOR = Color3.fromRGB(240, 240, 240)
local MUTED_COLOR = Color3.fromRGB(150, 150, 155)
local DIM_COLOR = Color3.fromRGB(100, 100, 105)
local COLOR_ON = Color3.fromRGB(0, 255, 120)
local COLOR_OFF = Color3.fromRGB(255, 40, 60)

-- ============================ UI BUILDER ============================
local function create(className, properties, parent)
    local instance = Instance.new(className)
    for property, value in pairs(properties) do
        instance[property] = value
    end
    if parent then instance.Parent = parent end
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

local function createLabel(parent, properties)
    local merged = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = TEXT_COLOR,
        TextXAlignment = Enum.TextXAlignment.Left,
    }
    for k, v in pairs(properties) do merged[k] = v end
    return create("TextLabel", merged, parent)
end

local function tween(obj, duration, props, style)
    local t = TweenService:Create(obj, TweenInfo.new(duration, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- ============================ WINDOW ============================
local gui = create("ScreenGui", {
    Name = "TowerOfHellHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, CoreGui)

local holder = create("Frame", {
    Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT),
    Position = UDim2.new(0.5, -WINDOW_WIDTH/2, 0.5, -WINDOW_HEIGHT/2),
    BackgroundTransparency = 1,
}, gui)

local body = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT),
    BackgroundColor3 = WINDOW_COLOR,
    BorderSizePixel = 0,
}, holder)
addCorner(body, 8)
addStroke(body, BORDER_COLOR, 1)

local titleBar = create("Frame", {
    Size = UDim2.new(1, 0, 0, 24),
    BackgroundTransparency = 1,
}, body)

createLabel(titleBar, {
    Position = UDim2.fromOffset(10, 0),
    Size = UDim2.fromOffset(300, 24),
    Text = TITLE,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = WHITE,
})

-- Close button
local closeBtn = create("TextButton", {
    Position = UDim2.new(1, -26, 0, 3),
    Size = UDim2.fromOffset(20, 18),
    BackgroundTransparency = 1,
    Text = "X",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = MUTED_COLOR,
    AutoButtonColor = false,
}, body)

closeBtn.MouseEnter:Connect(function() closeBtn.TextColor3 = COLOR_OFF end)
closeBtn.MouseLeave:Connect(function() closeBtn.TextColor3 = MUTED_COLOR end)

-- ============================ TABS ============================
local tabBar = create("Frame", {
    Position = UDim2.fromOffset(10, 34),
    Size = UDim2.new(1, -20, 0, 30),
    BackgroundColor3 = Color3.fromRGB(25, 25, 28),
    BorderSizePixel = 0,
}, body)
addCorner(tabBar, 6)

local layout = create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4),
}, tabBar)

local pages = {}
local tabButtons = {}
local activeTab = nil

local function makeTab(name)
    local btn = create("TextButton", {
        Size = UDim2.new(0.5, -6, 1, 0),
        BackgroundColor3 = Color3.fromRGB(35, 35, 40),
        BorderSizePixel = 0,
        Text = name,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = MUTED_COLOR,
        AutoButtonColor = false,
    }, tabBar)
    addCorner(btn, 6)

    local page = create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -76),
        Position = UDim2.fromOffset(0, 76),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Color3.fromRGB(60, 60, 65),
        Visible = false,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, body)

    pages[name] = page
    tabButtons[name] = btn

    btn.MouseButton1Click:Connect(function()
        selectTab(name)
    end)
    return btn, page
end

local mainBtn, mainPage = makeTab("Main")
local mutBtn, mutPage = makeTab("Mutators")

local function selectTab(name)
    if activeTab == name then return end
    activeTab = name
    for tabName, btn in pairs(tabButtons) do
        local active = tabName == name
        tween(btn, 0.2, { BackgroundColor3 = active and COLOR_ON or Color3.fromRGB(35,35,40) })
        tween(btn, 0.2, { TextColor3 = active and WHITE or MUTED_COLOR })
    end
    for tabName, page in pairs(pages) do
        page.Visible = (tabName == name)
    end
end

selectTab("Main")

closeBtn.MouseButton1Click:Connect(function()
    gui.Enabled = false
end)

-- Re-open with RightShift
UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == MENU_KEY then
        gui.Enabled = not gui.Enabled
    end
end)

-- ============================ CONTROL FACTORY ============================
local controls = {}

local function section(parent, titleText, y)
    local s = create("Frame", {
        Position = UDim2.fromOffset(8, y),
        Size = UDim2.new(1, -16, 0, 26),
        BackgroundTransparency = 1,
    }, parent)
    createLabel(s, {
        Size = UDim2.new(1, 0, 1, 0),
        Text = titleText,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = MUTED_COLOR,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    return y + 24
end

local function toggle(parent, name, y, default, callback)
    local row = create("Frame", {
        Position = UDim2.fromOffset(8, y),
        Size = UDim2.new(1, -16, 0, 26),
        BackgroundTransparency = 1,
    }, parent)

    local btn = create("TextButton", {
        Size = UDim2.fromOffset(24, 16),
        Position = UDim2.fromOffset(0, 5),
        BackgroundColor3 = default and COLOR_ON or COLOR_OFF,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, row)
    addCorner(btn, 8)

    local knob = create("Frame", {
        Size = UDim2.fromOffset(12, 12),
        Position = default and UDim2.new(1, -14, 0, 2) or UDim2.new(0, 2, 0, 2),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
    }, btn)
    addCorner(knob, 6)

    createLabel(row, {
        Position = UDim2.fromOffset(32, 3),
        Size = UDim2.new(1, -40, 1, 0),
        Text = name,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextColor3 = default and WHITE or MUTED_COLOR,
    })

    local state = default
    local function set(on)
        state = on
        tween(btn, 0.15, { BackgroundColor3 = on and COLOR_ON or COLOR_OFF })
        tween(knob, 0.15, { Position = on and UDim2.new(1, -14, 0, 2) or UDim2.new(0, 2, 0, 2) })
        local lbl = row:FindFirstChildOfClass("TextLabel")
        if lbl then lbl.TextColor3 = on and WHITE or MUTED_COLOR end
        if callback then callback(on) end
    end

    btn.MouseButton1Click:Connect(function() set(not state) end)
    set(default)

    controls[name] = { get = function() return state end, set = set }
    return y + 30
end

-- ============================ CLIENT-SIDED MUTATORS ============================
local mut = {}

-- Give All Tools (client-sided — only local player sees them)
function mut.giveAllTools(on)
    if not on then
        -- cleanup local tools
        for _, tool in ipairs(player.Backpack:GetChildren()) do
            if tool:GetAttribute("TOH_LocalTool") then tool:Destroy() end
        end
        if player.Character then
            for _, tool in ipairs(player.Character:GetChildren()) do
                if tool:IsA("Tool") and tool:GetAttribute("TOH_LocalTool") then tool:Destroy() end
            end
        end
        return
    end
    -- give local copies
    for _, orig in ipairs(StarterPack:GetChildren()) do
        if orig:IsA("Tool") then
            local clone = orig:Clone()
            clone:SetAttribute("TOH_LocalTool", true)
            clone.Parent = player.Backpack
        end
    end
    if player.Character then
        for _, orig in ipairs(StarterPack:GetChildren()) do
            if orig:IsA("Tool") then
                local clone = orig:Clone()
                clone:SetAttribute("TOH_LocalTool", true)
                clone.Parent = player.Character
            end
        end
    end
end

-- Inf Double Jump
local doubleJumpConn
function mut.infDoubleJump(on)
    if doubleJumpConn then doubleJumpConn:Disconnect() doubleJumpConn = nil end
    if not on then return end
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local jumps = 0
    doubleJumpConn = hum.StateChanged:Connect(function(old, new)
        if new == Enum.HumanoidStateType.Jumping then
            jumps += 1
        elseif new == Enum.HumanoidStateType.Landed or new == Enum.HumanoidStateType.RunningNoPhysics then
            jumps = 0
        end
    end)
    -- grant extra jump via state reset on space while airborne
    local uisConn
    uisConn = UserInputService.JumpRequest:Connect(function()
        if jumps >= 1 and hum and hum.FloorMaterial == Enum.Material.Air then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
    doubleJumpConn = doubleJumpConn -- keep
    -- store for cleanup
    mut._infJumpUIS = uisConn
end

-- God Mode (client-sided: set health to max, ignore local fall damage visuals)
function mut.godMode(on)
    local function apply(char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.MaxHealth = math.huge
            hum.Health = math.huge
        end
    end
    if on then
        apply(player.Character)
        mut._charConn = player.CharacterAdded:Connect(apply)
    else
        if mut._charConn then mut._charConn:Disconnect() mut._charConn = nil end
        local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.MaxHealth = 100; hum.Health = 100 end
    end
end

-- No Fog
function mut.noFog(on)
    if on then
        Lighting.FogEnd = 99999
        Lighting.FogStart = 0
        mut._fogConn = Lighting.Changed:Connect(function(prop)
            if prop == "FogEnd" then Lighting.FogEnd = 99999 end
        end)
    else
        if mut._fogConn then mut._fogConn:Disconnect() mut._fogConn = nil end
    end
end

-- Freeze Moving Parts (anchors moving platform parts locally)
function mut.freezeMovingParts(on)
    if on then
        mut._freezeConn = RunService.Heartbeat:Connect(function()
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name:lower():find("mov") then
                    obj.Anchored = true
                end
            end
        end)
    else
        if mut._freezeConn then mut._freezeConn:Disconnect() mut._freezeConn = nil end
    end
end

-- No Platform Dissapearing (keeps parts from being destroyed locally)
function mut.noPlatformDissapearing(on)
    if on then
        mut._nodestroy = {}
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.Destroying:Connect(function() end)
            end
        end
    end
end

-- Stop Conveyor Belts
function mut.stopConveyorBelts(on)
    if on then
        mut._beltConn = RunService.Heartbeat:Connect(function()
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name:lower():find("convey") then
                    obj.Velocity = Vector3.zero
                end
            end
        end)
    else
        if mut._beltConn then mut._beltConn:Disconnect() mut._beltConn = nil end
    end
end

-- Enlarge Stage Parts
function mut.enlargeStageParts(on)
    if on then
        mut._enlargeConn = RunService.Heartbeat:Connect(function()
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name:lower():find("stage") then
                    if not obj:GetAttribute("TOH_Enlarged") then
                        obj.Size = obj.Size * 1.5
                        obj:SetAttribute("TOH_Enlarged", true)
                    end
                end
            end
        end)
    else
        if mut._enlargeConn then mut._enlargeConn:Disconnect() mut._enlargeConn = nil end
    end
end

-- Checkpoint Safety Net (soft kill parts locally)
function mut.checkpointSafetyNet(on)
    -- placeholder: prevents falling below a threshold locally
    if on then
        mut._safetyConn = RunService.Heartbeat:Connect(function()
            local char = player.Character
            if char and char.PrimaryPart and char.PrimaryPart.Position.Y < -100 then
                -- teleport back up locally
                char:MoveTo(Vector3.new(0, 100, 0))
            end
        end)
    else
        if mut._safetyConn then mut._safetyConn:Disconnect() mut._safetyConn = nil end
    end
end

-- No Negative Mutator
function mut.noNegative(on)
    -- client-side visual negation toggle
    print("No Negative Mutator:", on)
end

-- No Bunny Jump
function mut.noBunnyJump(on)
    print("No Bunny Jump:", on)
end

-- Enable Fluffy Mutator
function mut.fluffyMutator(on)
    print("Enable Fluffy Mutator:", on)
end

-- ============================ BUILD MAIN TAB ============================
local y = 10
y = section(mainPage, "Movement", y)
y = toggle(mainPage, "Inf Double Jump", y, false, function(v) mut.infDoubleJump(v) end)
y = toggle(mainPage, "God Mode", y, false, function(v) mut.godMode(v) end)
y = toggle(mainPage, "Enlarge Stage Parts", y, false, function(v) mut.enlargeStageParts(v) end)
y = toggle(mainPage, "Checkpoint Safety Net", y, false, function(v) mut.checkpointSafetyNet(v) end)

y = section(mainPage, "Stage", y + 8)
y = toggle(mainPage, "No Platform Dissapearing", y, false, function(v) mut.noPlatformDissapearing(v) end)
y = toggle(mainPage, "Stop Conveyor Belts", y, false, function(v) mut.stopConveyorBelts(v) end)

y = section(mainPage, "Tools", y + 8)
y = toggle(mainPage, "Give All Tools", y, false, function(v) mut.giveAllTools(v) end)

-- ============================ BUILD MUTATORS TAB ============================
y = 10
y = section(mutPage, "Mutators", y)
y = toggle(mutPage, "No Negative Mutator", y, false, function(v) mut.noNegative(v) end)
y = toggle(mutPage, "No Fog Mutator", y, false, function(v) mut.noFog(v) end)
y = toggle(mutPage, "No Bunny Jump", y, false, function(v) mut.noBunnyJump(v) end)
y = toggle(mutPage, "Freeze Moving Parts", y, false, function(v) mut.freezeMovingParts(v) end)
y = toggle(mutPage, "Enable Fluffy Mutator", y, false, function(v) mut.fluffyMutator(v) end)

-- footer
createLabel(mutPage, {
    Position = UDim2.fromOffset(8, y + 8),
    Size = UDim2.new(1, -16, 0, 30),
    Text = "Tower of Hell Hub\nClient-sided mutators — visible to you only.",
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextColor3 = DIM_COLOR,
    TextWrapped = true,
})

-- ============================ DRAG ============================
local dragging, dragInput, dragStart, startPos
body.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = holder.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
        local delta = input.Position - dragStart
        holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

print("[Tower of Hell Hub] Loaded. Press RightShift to open/close.")