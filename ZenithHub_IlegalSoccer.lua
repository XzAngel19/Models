-- ============================================================================
-- Zenith Hub | Ilegal Soccer
-- Loader: loadstring(game:HttpGet("https://raw.githubusercontent.com/XzAngel19/Models/arena/d269544a-models/ZenithHub_IlegalSoccer.lua"))()
-- ============================================================================

local Players        = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui        = game:GetService("CoreGui")
local LocalPlayer    = Players.LocalPlayer
local PlayerGui      = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")

local BRANCH = "arena/d269544a-models"
local RAW_BASE = "https://raw.githubusercontent.com/XzAngel19/Models/" .. BRANCH .. "/assets/"
local LOGO_URL = RAW_BASE .. "zenith_logo.png"
local WATERMARK_URL = RAW_BASE .. "zenith_watermark.png"

-- ---------------------------------------------------------------------------
-- GUI Root
-- ---------------------------------------------------------------------------
local Gui = Instance.new("ScreenGui")
Gui.Name = "ZenithHub_IlegalSoccer"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
Gui.DisplayOrder = 999

local protectGui = gethui or syn and syn.protect_gui or function(g) end
local parent = CoreGui
if not gethui and syn and syn.protect_gui then
    protectGui(Gui)
    parent = CoreGui
elseif gethui then
    parent = gethui()
end
pcall(function() Gui.Parent = parent end)
if not Gui.Parent then Gui.Parent = PlayerGui end

-- UIScale to make native-size design fit viewport (native 818x1010 main window)
local RootScale = Instance.new("UIScale", Gui)
local function updateScale()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    -- Aim: total content (keybinds 333 + gap 22 + window 818 = 1173 wide, 1010 tall)
    local s = math.min(vp.X / 1240, vp.Y / 1060, 1)
    RootScale.Scale = math.max(0.45, s)
end
updateScale()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    local cam = workspace.CurrentCamera
    if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale); updateScale() end
end)
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- Draggable holder (centers both windows; drag moves both together)
local Holder = Instance.new("Frame", Gui)
Holder.Name = "Holder"
Holder.BackgroundTransparency = 1
Holder.Size = UDim2.fromOffset(0, 0)
Holder.AnchorPoint = Vector2.new(0.5, 0.5)
Holder.Position = UDim2.new(0.5, 0, 0.5, -15)

-- ===========================================================================
-- COLORS  (sampled from reference screenshot)
-- ===========================================================================
local C = {
    windowBg        = Color3.fromRGB(25,25,27),
    windowStroke    = Color3.fromRGB(72,72,74),
    innerBg         = Color3.fromRGB(28,28,29),
    innerStroke     = Color3.fromRGB(63,63,64),
    titleBarText    = Color3.fromRGB(250,250,252),
    searchBg        = Color3.fromRGB(28,28,29),
    searchStroke    = Color3.fromRGB(49,49,49),
    searchPh        = Color3.fromRGB(168,168,170),
    tabActiveFillT  = Color3.fromRGB(59,61,63),  -- top
    tabActiveFillB  = Color3.fromRGB(48,50,52),  -- bottom
    tabActiveStroke = Color3.fromRGB(68,68,70),
    tabActiveText   = Color3.fromRGB(255,255,255),
    tabInactiveFill = Color3.fromRGB(31,31,32),
    tabInactiveText = Color3.fromRGB(205,205,208),
    tabDivider      = Color3.fromRGB(60,60,60),
    sectionStroke   = Color3.fromRGB(62,62,64),
    sectionTitle    = Color3.fromRGB(205,205,208),
    ctrlLabel       = Color3.fromRGB(255,255,255),  -- bright white (incl. (%))
    valueText       = Color3.fromRGB(190,190,193),
    keybindText     = Color3.fromRGB(210,210,212),
    cbOffFill       = Color3.fromRGB(35,35,36),
    cbOffStroke     = Color3.fromRGB(62,62,64),
    cbOnFillT       = Color3.fromRGB(210,210,212),
    cbOnFillB       = Color3.fromRGB(148,148,150),
    cbOnStroke      = Color3.fromRGB(100,100,102),
    sliderTrack     = Color3.fromRGB(16,16,17),
    sliderTrackStr  = Color3.fromRGB(42,42,43),
    sliderFillT     = Color3.fromRGB(202,202,204),
    sliderFillB     = Color3.fromRGB(168,168,170),
    ddFill          = Color3.fromRGB(27,27,29),
    ddStroke        = Color3.fromRGB(58,58,60),
    ddValue         = Color3.fromRGB(245,245,247),
    scrollTrack     = Color3.fromRGB(30,30,31),
    scrollThumb     = Color3.fromRGB(68,68,70),
    kbBg            = Color3.fromRGB(26,26,28),
    kbStroke        = Color3.fromRGB(78,78,80),
    kbTopBar        = Color3.fromRGB(215,215,218),
    kbHeader        = Color3.fromRGB(205,205,208),
    kbOnDot         = Color3.fromRGB(255,255,255),
    kbOffDot        = Color3.fromRGB(52,52,54),
    kbOnText        = Color3.fromRGB(255,255,255),
    kbOffText       = Color3.fromRGB(185,185,188),
    kbOnKey         = Color3.fromRGB(255,255,255),
    kbOffKey        = Color3.fromRGB(175,175,178),
}

-- ===========================================================================
-- FONTS / SIZES (cap-heights calibrated to reference; SourceSans/Gotham style)
-- ===========================================================================
local F = {
    title   = {font=Enum.Font.GothamBlack, size=22},
    search  = {font=Enum.Font.Gotham,      size=18},
    tab     = {font=Enum.Font.GothamBold,  size=20},
    sect    = {font=Enum.Font.GothamMedium,size=19},
    ctrl    = {font=Enum.Font.Gotham,      size=19},
    val     = {font=Enum.Font.GothamMedium,size=18},
    keyBtn  = {font=Enum.Font.Gotham,      size=18},
    kbHdr   = {font=Enum.Font.GothamBold,  size=21},
    kbRow   = {font=Enum.Font.Gotham,      size=20},
    kbKey   = {font=Enum.Font.GothamMedium,size=20},
}

-- ===========================================================================
-- HELPERS
-- ===========================================================================
local function new(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k == "Gradient" then
            local g = Instance.new("UIGradient", inst)
            for gk, gv in pairs(v) do g[gk] = gv end
        elseif k == "Corner" then
            Instance.new("UICorner", inst).CornerRadius = v
        elseif k == "Stroke" then
            local s = Instance.new("UIStroke", inst)
            for sk, sv in pairs(v) do s[sk] = sv end
        elseif k == "Padding" then
            Instance.new("UIPadding", inst).PaddingTop = v[1]
            inst:FindFirstChildOfClass("UIPadding").PaddingBottom = v[2]
            inst:FindFirstChildOfClass("UIPadding").PaddingLeft = v[3]
            inst:FindFirstChildOfClass("UIPadding").PaddingRight = v[4]
        else
            inst[k] = v
        end
    end
    if parent then inst.Parent = parent end
    return inst
end

local function makeText(text, fontProps, color, pos, size, parent, align)
    return new("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color,
        TextXAlignment = align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Font = fontProps.font,
        TextSize = fontProps.size,
        Position = pos,
        Size = size,
        TextWrapped = false,
    }, parent)
end

-- Gradient helper (top -> bottom)
local function vGrad(top, bottom, rotation)
    return {
        Color = ColorSequence.new({ColorSequenceKeypoint.new(0, top), ColorSequenceKeypoint.new(1, bottom)}),
        Rotation = rotation or 90,
    }
end

-- ===========================================================================
-- KEYBINDS OVERLAY (solid, opaque, beside Main Window)
-- ===========================================================================
-- Keybinds: 333x442 in reference, gap 22px to left of Main Window
-- Main window is at offset X = gap/2 (relative to holder anchor), so Keybinds is at X = -(gap/2 + 333)
local KB_W, KB_H = 333, 442
local WIN_W, WIN_H = 818, 1010
local GAP = 22

-- Anchor: holder center is at the center of main window. Keybinds sits to its left.
-- Main window position (relative to holder, anchor at 0.5,0.5 of holder; holder itself is 0x0):
--   Let's place MainWindow so its left edge is at holder X + 0... Actually easier:
--   Make holder a frame of size (WIN_W + GAP + KB_W, WIN_H) positioned at 0.5,0.5 anchor.
Holder.Size = UDim2.fromOffset(WIN_W + GAP + KB_W, WIN_H)
Holder.AnchorPoint = Vector2.new(0.5, 0.5)
Holder.Position = UDim2.new(0.5, 0, 0.5, -15)

local KeybindsFrame = new("Frame", {
    Name = "Keybinds",
    Parent = Holder,
    BackgroundColor3 = C.kbBg,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Size = UDim2.fromOffset(KB_W, KB_H),
    Position = UDim2.fromOffset(0, (WIN_H - KB_H) * 0.54), -- slight downward offset per ref
    Corner = UDim.new(0, 8),
    Stroke = {Color = C.kbStroke, Thickness = 1.2, Transparency = 0},
}, Holder)

-- 5px silver top highlight bar (clipped to parent radius)
new("Frame", {
    BackgroundColor3 = C.kbTopBar,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 5),
    Position = UDim2.fromOffset(0, 0),
}, KeybindsFrame)

-- Header "Keybinds"
makeText("Keybinds", F.kbHdr, C.kbHeader, UDim2.fromOffset(18, 19), UDim2.fromOffset(KB_W-36, 28), KeybindsFrame, Enum.TextXAlignment.Left)

-- Horizontal divider below header
new("Frame", {
    BackgroundColor3 = Color3.fromRGB(65,65,67),
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Size = UDim2.new(1, -20, 0, 1),
    Position = UDim2.fromOffset(10, 54),
}, KeybindsFrame)

local kbRows = {
    {n=1,  label="Template1",  key="J", on=true,  dim=false},
    {n=2,  label="Template2",  key="K", on=false, dim=false},   -- dim dot but bright text (per ref row 2 dot=101 but text=255)
    {n=3,  label="Template3",  key="O", on=true,  dim=false},
    {n=4,  label="Template4",  key="U", on=true,  dim=false},
    {n=5,  label="Template5",  key="I", on=true,  dim=false},
    {n=6,  label="Template6",  key="Y", on=false, dim=false},
    {n=7,  label="Template7",  key="L", on=true,  dim=false},
    {n=8,  label="Template8",  key="N", on=true,  dim=false},
    {n=9,  label="Template9",  key="M", on=true,  dim=false},
    {n=10, label="Template10", key="H", on=false, dim=true},
    {n=11, label="Template11", key="P", on=false, dim=true},
}

local KB_ROW_H = 34   -- row pitch in ref is ~34px
local KB_ROWS_TOP = 68
for i, row in ipairs(kbRows) do
    local y = KB_ROWS_TOP + (i-1) * KB_ROW_H
    local r = new("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -20, 0, KB_ROW_H),
        Position = UDim2.fromOffset(10, y),
    }, KeybindsFrame)

    -- Status dot (8px)
    local dotColor = row.on and C.kbOnDot or C.kbOffDot
    local dot = new("Frame", {
        BackgroundColor3 = dotColor,
        Size = UDim2.fromOffset(8, 8),
        Position = UDim2.fromOffset(8, (KB_ROW_H-8)/2),
        BorderSizePixel = 0,
        Corner = UDim.new(0.5, 0),
    }, r)

    -- Label
    local lblColor = row.dim and C.kbOffText or C.kbOnText
    makeText(row.label, F.kbRow, lblColor,
        UDim2.fromOffset(26, 0),
        UDim2.new(1, -80, 1, 0),
        r, Enum.TextXAlignment.Left)

    -- Key [X]
    local keyColor = row.dim and C.kbOffKey or C.kbOnKey
    makeText("[" .. row.key .. "]", F.kbKey, keyColor,
        UDim2.new(1, -54, 0, 0),
        UDim2.fromOffset(54, KB_ROW_H),
        r, Enum.TextXAlignment.Right)
end

-- ===========================================================================
-- MAIN WINDOW
-- ===========================================================================
local Win = new("Frame", {
    Name = "MainWindow",
    Parent = Holder,
    BackgroundColor3 = C.windowBg,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(WIN_W, WIN_H),
    Position = UDim2.fromOffset(KB_W + GAP, 0),
    Corner = UDim.new(0, 8),
    Stroke = {Color = C.windowStroke, Thickness = 1.2, Transparency = 0},
}, Holder)

-- Title bar area (47px tall)
local TITLE_H = 47
local TitleBar = new("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, TITLE_H),
    Position = UDim2.fromOffset(0, 0),
}, Win)

-- Star-orbit emblem in title bar (27x23 in ref -> scaled up)
new("ImageLabel", {
    BackgroundTransparency = 1,
    Image = LOGO_URL,
    Size = UDim2.fromOffset(28, 24),
    Position = UDim2.fromOffset(14, (TITLE_H-24)/2),
}, TitleBar)

-- Title text
makeText("Zenith Hub | Ilegal Soccer", F.title, C.titleBarText,
    UDim2.fromOffset(50, 0),
    UDim2.fromOffset(500, TITLE_H),
    TitleBar, Enum.TextXAlignment.Left)

-- Search box (230x38 at top-right)
local SEARCH_W, SEARCH_H = 230, 38
local SearchBox = new("Frame", {
    BackgroundColor3 = C.searchBg,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(SEARCH_W, SEARCH_H),
    Position = UDim2.new(1, -SEARCH_W - 16, 0, (TITLE_H - SEARCH_H)/2),
    Corner = UDim.new(0, 9),
    Stroke = {Color = C.searchStroke, Thickness = 1, Transparency = 0},
}, TitleBar)

local SearchInput = new("TextBox", {
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "Search",
    PlaceholderColor3 = C.searchPh,
    TextColor3 = Color3.fromRGB(230,230,232),
    Font = F.search.font,
    TextSize = F.search.size,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Center,
    ClearTextOnFocus = false,
    Size = UDim2.new(1, -24, 1, 0),
    Position = UDim2.fromOffset(14, 0),
}, SearchBox)
-- Drag handle (title bar)
local DragToggle = false
local DragStart, StartPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        DragToggle = true
        DragStart = input.Position
        StartPos = Holder.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then DragToggle = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if DragToggle and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - DragStart
        local s = RootScale.Scale
        Holder.Position = UDim2.new(
            StartPos.X.Scale, StartPos.X.Offset + delta.X / s,
            StartPos.Y.Scale, StartPos.Y.Offset + delta.Y / s
        )
    end
end)

-- RightShift to hide/show UI
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Gui.Enabled = not Gui.Enabled
    end
end)

-- Inner frame
local INNER_X0, INNER_Y0 = 14, 50   -- 14px inset; starts right below titlebar
local INNER_W, INNER_H = WIN_W - 28, WIN_H - 64  -- 790 x 946
local Inner = new("Frame", {
    Name = "Inner",
    Parent = Win,
    BackgroundColor3 = C.innerBg,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(INNER_W, INNER_H),
    Position = UDim2.fromOffset(INNER_X0, INNER_Y0),
    Corner = UDim.new(0, 6),
    Stroke = {Color = C.innerStroke, Thickness = 1, Transparency = 0},
}, Win)

-- Tabs
local TABS_Y = 5
local TABS_H = 56
local TAB_W = (INNER_W - 10) / 3
local tabs = {"Main", "Visuals", "Config"}
for i, name in ipairs(tabs) do
    local active = (i == 1)
    local tab = new("TextButton", {
        BackgroundColor3 = active and C.tabActiveFillT or C.tabInactiveFill,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(TAB_W, TABS_H - 5),
        Position = UDim2.fromOffset(5 + (i-1)*TAB_W, TABS_Y),
        Text = name,
        TextColor3 = active and C.tabActiveText or C.tabInactiveText,
        Font = F.tab.font,
        TextSize = F.tab.size,
        TextYAlignment = Enum.TextYAlignment.Center,
        AutoButtonColor = false,
        Corner = UDim.new(0, active and 4 or 0),
    }, Inner)
    if active then
        -- vertical gradient top -> bottom
        local g = Instance.new("UIGradient", tab)
        g.Rotation = 90
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.tabActiveFillT),
            ColorSequenceKeypoint.new(1, C.tabActiveFillB),
        })
        -- top/side stroke
        local s = Instance.new("UIStroke", tab); s.Color = C.tabActiveStroke; s.Thickness = 1
    end
end

-- Tab divider at y=60
new("Frame", {
    BackgroundColor3 = C.tabDivider,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    Size = UDim2.new(1, -10, 0, 1),
    Position = UDim2.fromOffset(5, TABS_Y + TABS_H),
}, Inner)

-- Body scroll area
local BODY_TOP = TABS_Y + TABS_H + 2
local BODY_H = INNER_H - BODY_TOP
local Body = new("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -10, 0, BODY_H),
    Position = UDim2.fromOffset(5, BODY_TOP),
    ClipsDescendants = true,
}, Inner)

-- Watermark (subtle gray, centered across body — uses both star + wordmark PNG)
-- Native watermark asset aspect ~291:234; size to span across both columns
local WM_W, WM_H = 680, 546
local Wm = new("ImageLabel", {
    BackgroundTransparency = 1,
    Image = WATERMARK_URL,
    Size = UDim2.fromOffset(WM_W, WM_H),
    Position = UDim2.new(0.5, -WM_W/2, 0, 75),
    ImageTransparency = 0.86,
    AnchorPoint = Vector2.new(0, 0),
    ZIndex = 1,
}, Body)

-- Columns (offsets inside Body; Body starts 5px inside Inner)
-- Reference measurements (relative to Inner which is 14px inside Win):
--   Left section: inner-x=7..399 (w=392)
--   Right section: inner-x=409..769 (w=360); 10px gap; right pad ~18
-- Body is at inner-x=5, so:
local LEFT_X = 2     -- 7-5
local LEFT_W = 392
local RIGHT_X = 404  -- 409-5
local RIGHT_W = 360

-- ===========================================================================
-- CONTROL BUILDERS
-- ===========================================================================
local function makeCheckbox(parent, x, y, label, checked, keyBind)
    local CB_H = 26
    local CB_SZ = 22
    local row = new("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -20, 0, CB_H),
        Position = UDim2.fromOffset(14, y),
    }, parent)
    row.ZIndex = 2

    local box = new("TextButton", {
        Size = UDim2.fromOffset(CB_SZ, CB_SZ),
        Position = UDim2.fromOffset(0, (CB_H - CB_SZ)/2),
        BackgroundColor3 = checked and C.cbOnFillT or C.cbOffFill,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Corner = UDim.new(0, 4),
        Stroke = {Color = checked and C.cbOnStroke or C.cbOffStroke, Thickness = 1, Transparency = 0},
    }, row)
    if checked then
        local g = Instance.new("UIGradient", box); g.Rotation = 90
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.cbOnFillT), ColorSequenceKeypoint.new(1, C.cbOnFillB)
        })
        -- tiny white check
        new("TextLabel", {
            Name="Check", BackgroundTransparency=1, Text="✓", TextColor3=Color3.fromRGB(35,35,36),
            Font=Enum.Font.GothamBlack, TextSize=14, TextYAlignment=Enum.TextYAlignment.Center,
            TextXAlignment=Enum.TextXAlignment.Center, Size=UDim2.fromScale(1,1),
        }, box)
    end

    makeText(label, F.ctrl, C.ctrlLabel,
        UDim2.fromOffset(CB_SZ + 10, 0),
        UDim2.new(1, -(keyBind and 60 or 20), 1, 0),
        row, Enum.TextXAlignment.Left).ZIndex = 2

    if keyBind then
        new("TextLabel", {
            BackgroundTransparency=1, Text="["..keyBind.."]",
            TextColor3=C.keybindText, Font=F.keyBtn.font, TextSize=F.keyBtn.size,
            TextXAlignment=Enum.TextXAlignment.Right, TextYAlignment=Enum.TextYAlignment.Center,
            Size=UDim2.fromOffset(50, CB_H), Position=UDim2.new(1, -50, 0, 0),
            ZIndex=2,
        }, row)
    end

    local state = checked
    box.MouseButton1Click:Connect(function()
        state = not state
        box.BackgroundColor3 = state and C.cbOnFillT or C.cbOffFill
        local stroke = box:FindFirstChildOfClass("UIStroke")
        stroke.Color = state and C.cbOnStroke or C.cbOffStroke
        if state then
            local g = box:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient", box)
            g.Rotation = 90
            g.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, C.cbOnFillT), ColorSequenceKeypoint.new(1, C.cbOnFillB)
            })
            if not box:FindFirstChild("Check") then
                local c = new("TextLabel", {Name="Check", BackgroundTransparency=1, Text="✓",
                    TextColor3=Color3.fromRGB(35,35,36), Font=Enum.Font.GothamBlack, TextSize=14,
                    TextYAlignment=Enum.TextYAlignment.Center, TextXAlignment=Enum.TextXAlignment.Center,
                    Size=UDim2.fromScale(1,1)}, box)
            end
        else
            local g = box:FindFirstChildOfClass("UIGradient"); if g then g:Destroy() end
            local ch = box:FindFirstChild("Check"); if ch then ch:Destroy() end
        end
    end)

    return CB_H + 4  -- consumed height
end

local function makeSlider(parent, x, y, label, val, vmin, vmax)
    local ROW_H = 56
    local BAR_H = 20
    local BAR_TOP = 28
    local row = new("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -20, 0, ROW_H),
        Position = UDim2.fromOffset(14, y),
        ZIndex = 2,
    }, parent)

    makeText(label, F.ctrl, C.ctrlLabel,
        UDim2.fromOffset(0, 0),
        UDim2.new(0.6, 0, 0, 22),
        row, Enum.TextXAlignment.Left).ZIndex = 2

    local valLbl = new("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(val),
        TextColor3 = C.valueText,
        Font = F.val.font,
        TextSize = F.val.size,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(0.4, 0, 0, 22),
        Position = UDim2.fromOffset(0, 0),
        ZIndex = 2,
    }, row)

    local track = new("Frame", {
        BackgroundColor3 = C.sliderTrack,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, BAR_H),
        Position = UDim2.fromOffset(0, BAR_TOP),
        Corner = UDim.new(0, 6),
        Stroke = {Color = C.sliderTrackStr, Thickness = 1, Transparency = 0},
        ZIndex = 2,
    }, row)

    local fillPct = math.clamp((val - vmin)/(vmax - vmin), 0, 1)
    local fill = new("Frame", {
        BackgroundColor3 = C.sliderFillT,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Size = UDim2.new(fillPct, 0, 1, 0),
        Position = UDim2.fromOffset(0, 0),
        Corner = UDim.new(0, 6),
        ZIndex = 3,
    }, track)
    local g = Instance.new("UIGradient", fill); g.Rotation = 90
    g.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,C.sliderFillT),ColorSequenceKeypoint.new(1,C.sliderFillB)})

    local function setFromPos(x)
        local rel = math.clamp(x / track.AbsoluteSize.X, 0, 1)
        local v = math.floor(vmin + rel*(vmax - vmin) + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        valLbl.Text = tostring(v)
        return v
    end

    local dragging = false
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; setFromPos(input.Position.X - track.AbsolutePosition.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromPos(input.Position.X - track.AbsolutePosition.X)
        end
    end)

    return ROW_H + 6
end

local function makeDropdown(parent, x, y, label, options, selectedIdx)
    local ROW_H = 66
    local BOX_H = 34
    local BOX_TOP = 28
    local row = new("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -20, 0, ROW_H),
        Position = UDim2.fromOffset(14, y),
        ZIndex = 2,
    }, parent)

    makeText(label, F.ctrl, C.ctrlLabel,
        UDim2.fromOffset(0, 0),
        UDim2.new(1, 0, 0, 22),
        row, Enum.TextXAlignment.Left).ZIndex = 2

    local box = new("TextButton", {
        BackgroundColor3 = C.ddFill,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, BOX_H),
        Position = UDim2.fromOffset(0, BOX_TOP),
        Text = "",
        AutoButtonColor = false,
        Corner = UDim.new(0, 5),
        Stroke = {Color = C.ddStroke, Thickness = 1, Transparency = 0},
        ZIndex = 2,
    }, row)

    local valLbl = new("TextLabel", {
        BackgroundTransparency = 1,
        Text = options[selectedIdx],
        TextColor3 = C.ddValue,
        Font = F.ctrl.font,
        TextSize = F.ctrl.size,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, -30, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        ZIndex = 3,
    }, box)

    local caret = new("TextLabel", {
        BackgroundTransparency = 1,
        Text = "▾",
        TextColor3 = C.ddValue,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.fromOffset(20, BOX_H),
        Position = UDim2.new(1, -22, 0, 0),
        ZIndex = 3,
    }, box)

    local open = false
    local menu
    local ignoreNextClick = false
    local function closeMenu()
        if menu then menu:Destroy(); menu = nil end
        open = false
    end
    local idx = selectedIdx
    box.MouseButton1Click:Connect(function()
        if open then closeMenu(); return end
        open = true
        ignoreNextClick = true
        task.defer(function() ignoreNextClick = false end)
        menu = new("Frame", {
            BackgroundColor3 = C.ddFill, BorderSizePixel=0,
            Size = UDim2.new(1, 0, 0, BOX_H*#options + 6),
            Position = UDim2.new(0, 0, 1, 3),
            ZIndex = 10,
            Corner = UDim.new(0, 5),
            Stroke = {Color = C.ddStroke, Thickness=1, Transparency=0},
        }, box)
        local list = Instance.new("UIListLayout", menu); list.Padding = UDim.new(0,0)
        for i, opt in ipairs(options) do
            local b = new("TextButton", {
                BackgroundTransparency = (i==idx) and 0 or 1,
                BackgroundColor3 = C.tabActiveFillT,
                Text = opt, TextColor3 = C.ddValue,
                Font = F.ctrl.font, TextSize = F.ctrl.size,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutoButtonColor = false,
                Size = UDim2.new(1, 0, 0, BOX_H),
                Corner = UDim.new(0,3),
                ZIndex = 11,
            }, menu)
            local pad = Instance.new("UIPadding", b); pad.PaddingLeft = UDim.new(0,12)
            b.MouseButton1Click:Connect(function()
                idx = i; valLbl.Text = opt; closeMenu()
            end)
        end
    end)
    local outsideCon
    outsideCon = UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if not open then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        if ignoreNextClick then return end
        local p = UserInputService:GetMouseLocation()
        local function inside(gui)
            local a = gui.AbsolutePosition; local sz = gui.AbsoluteSize
            return p.X >= a.X and p.X <= a.X+sz.X and p.Y >= a.Y and p.Y <= a.Y+sz.Y
        end
        if menu and (inside(box) or inside(menu)) then return end
        closeMenu()
    end)

    return ROW_H + 6
end

-- ===========================================================================
-- SECTION BOX helper
-- ===========================================================================
local function makeSection(parent, x, y, w, h, title)
    local sec = new("Frame", {
        BackgroundColor3 = Color3.fromRGB(24,24,26),
        BackgroundTransparency = 0.10, -- slight transparency so watermark shows through subtly
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(w, h),
        Position = UDim2.fromOffset(x, y),
        Corner = UDim.new(0, 6),
        Stroke = {Color = C.sectionStroke, Thickness = 1, Transparency = 0},
        ZIndex = 2,
    }, parent)

    -- Section title floating over top border
    local ttl = new("TextLabel", {
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = C.sectionTitle,
        Font = F.sect.font,
        TextSize = F.sect.size,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.fromOffset(140, 22),
        Position = UDim2.fromOffset(14, -11),
        ZIndex = 3,
    }, sec)
    -- Mask behind label (to break the border line behind the text)
    local mask = new("Frame", {
        BackgroundColor3 = C.innerBg,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(140+8, 14),
        Position = UDim2.fromOffset(10, -7),
        ZIndex = 2,
    }, sec)
    ttl.ZIndex = 3

    return sec
end

-- ===========================================================================
-- LEFT COLUMN  -- Shooting
-- ===========================================================================
-- Shooting section spans full height of body from top
local LEFT_SEC_X, LEFT_SEC_Y = LEFT_X, 0

local Shooting = makeSection(Body, LEFT_SEC_X, LEFT_SEC_Y, LEFT_W, BODY_H - 10, "Shooting")
local sy = 22
sy = sy + makeCheckbox(Shooting, 14, sy, "Template1", true, "J")
sy = sy + makeCheckbox(Shooting, 14, sy, "Template2", true, nil)
sy = sy + makeSlider(Shooting,   14, sy, "Template3 (%)", 85, 0, 100)
sy = sy + makeSlider(Shooting,   14, sy, "Template4 (%)", 15, 0, 100)
sy = sy + makeSlider(Shooting,   14, sy, "Template5 (%)", 15, 0, 100)
sy = sy + makeDropdown(Shooting, 14, sy, "Template6", {"Auto","Semi","Burst","Manual"}, 1)
sy = sy + makeDropdown(Shooting, 14, sy, "Template7", {"Camera","Movement","Hybrid","Mouse"}, 1)
sy = sy + makeCheckbox(Shooting, 14, sy, "Template8", false, nil)
sy = sy + makeSlider(Shooting,   14, sy, "Template9", 30, 0, 160)
sy = sy + makeCheckbox(Shooting, 14, sy, "Template10", false, "K")
sy = sy + makeSlider(Shooting,   14, sy, "Template11", 200, 0, 500)
sy = sy + makeSlider(Shooting,   14, sy, "Template12", 6, 0, 10)
sy = sy + makeCheckbox(Shooting, 14, sy, "Template13", false, nil)

-- ===========================================================================
-- RIGHT COLUMN  -- Legit Mode + Defense
-- ===========================================================================
-- Legit Mode section (top-right): height ~150
local LEGIT_H = 150
local Legit = makeSection(Body, RIGHT_X, LEFT_SEC_Y, RIGHT_W, LEGIT_H, "Legit Mode")
local ly = 22
ly = ly + makeDropdown(Legit, 14, ly, "Template14", {"Legit","Rage","Silent","Smart"}, 1)
ly = ly + makeSlider(Legit,   14, ly, "Template15", 220, 0, 450)

-- Defense section: below Legit, remaining height
local DEF_Y = LEGIT_H + 22
local DEF_H = BODY_H - 10 - DEF_Y
local Defense = makeSection(Body, RIGHT_X, DEF_Y, RIGHT_W, DEF_H, "Defense")
local dy = 22
dy = dy + makeCheckbox(Defense, 14, dy, "Template16", true, nil)
dy = dy + makeCheckbox(Defense, 14, dy, "Template17", true, "I")
dy = dy + makeSlider(Defense,   14, dy, "Template18", 90, 0, 180)
dy = dy + makeCheckbox(Defense, 14, dy, "Template19", true, nil)
dy = dy + makeSlider(Defense,   14, dy, "Template20", 6, 0, 7)
dy = dy + makeCheckbox(Defense, 14, dy, "Template21", true, nil)
dy = dy + makeSlider(Defense,   14, dy, "Template22", 22, 0, 28)
dy = dy + makeSlider(Defense,   14, dy, "Template23", 100, 0, 150)
dy = dy + makeCheckbox(Defense, 14, dy, "Template24", false, "Y")
dy = dy + makeSlider(Defense,   14, dy, "Template25", 60, 0, 150)
dy = dy + makeCheckbox(Defense, 14, dy, "Template26", true, "T")

-- Thin vertical scrollbar indicator on far right (decorative, matches reference)
new("Frame", {
    BackgroundColor3 = C.scrollTrack,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(3, BODY_H - 12),
    Position = UDim2.new(1, -8, 0, 6),
    Corner = UDim.new(0, 2),
    ZIndex = 4,
}, Body)
new("Frame", {
    BackgroundColor3 = C.scrollThumb,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(3, 80),
    Position = UDim2.new(1, -8, 0, 6),
    Corner = UDim.new(0, 2),
    ZIndex = 5,
}, Body)

-- ===========================================================================
-- Unload / destroy helper
-- ===========================================================================
_G.ZenithHubUnload = function() Gui:Destroy() end

Gui.Active = true

return Gui
