--[[
    Give All Tools — Client-Sided Mutator (LocalScript)
    ----------------------------------------------------
    Gives every tool in StarterPack to the local player only.
    Tools and their parts are created locally, so they do NOT
    replicate to the server or to other players — only you see them.

    HOW TO SET UP:
    1. Place this as a LocalScript inside your "Main" ScreenGui
       (same parent as your Mutators/Main frames).
    2. Update the UI paths below (FRAME_PATH and TOGGLE_NAME)
       to match your actual ScreenGui hierarchy.
    3. Make sure the tools you want to give are inside StarterPack.
]]

local Players = game:GetService("Players")
local StarterPack = game:GetService("StarterPack")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ================= CONFIGURE THESE PATHS =================
-- Path from playerGui to the ScreenGui that holds your mutator frames
local SCREEN_GUI_NAME = "Main"                    -- your ScreenGui name
-- The toggle/button for "Give All Tools" (ImageButton or TextButton)
local TOGGLE_NAME = "GiveAllTools"
-- Visual states (set these to match your UI style)
local COLOR_ON = Color3.fromRGB(0, 255, 0)       -- green
local COLOR_OFF = Color3.fromRGB(255, 0, 0)      -- red
-- =========================================================

local screenGui = playerGui:WaitForChild(SCREEN_GUI_NAME)
local toggle = screenGui:WaitForChild(TOGGLE_NAME)

local isEnabled = false
local givenTools = {}      -- tools we created locally (so we can clean up)
local debounce = false

-- Helper: set the toggle's visual state (green = on, red = off)
local function setToggleVisual(on)
    if not toggle then return end
    -- Supports ImageButton/TextButton with a BackgroundColor3 or an ImageColor3
    local bg = toggle:FindFirstChildWhichIsA("GuiObject", true)
    if toggle:IsA("GuiObject") then
        toggle.BackgroundColor3 = on and COLOR_ON or COLOR_OFF
    end
    -- If your toggle uses a separate indicator frame, uncomment & adjust:
    -- local indicator = toggle:FindFirstChild("Indicator")
    -- if indicator then indicator.BackgroundColor3 = on and COLOR_ON or COLOR_OFF end
end

-- Create a local-only copy of a Tool so it doesn't replicate to others
local function createLocalTool(originalTool)
    local clone = originalTool:Clone()
    -- Ensure the tool and all its parts are local-only (do not replicate)
    clone.Archivable = true
    local function makeLocal(instance)
        instance:SetAttribute("_LocalTool", true)
        -- If it's a BasePart, keep it anchored/unanchored as-is but local
        if instance:IsA("BasePart") then
            instance.Anchored = instance.Anchored -- preserve original
        end
        for _, child in ipairs(instance:GetChildren()) do
            makeLocal(child)
        end
    end
    makeLocal(clone)
    return clone
end

local function giveAllTools()
    if isEnabled then return end
    if debounce then return end
    debounce = true

    isEnabled = true
    setToggleVisual(true)

    -- Clear any previously given local tools first
    for _, tool in ipairs(givenTools) do
        if tool then tool:Destroy() end
    end
    givenTools = {}

    local backpack = player:FindFirstChildOfClass("Backpack")
    local character = player.Character

    for _, original in ipairs(StarterPack:GetChildren()) do
        if original:IsA("Tool") then
            local localTool = createLocalTool(original)
            if backpack then
                localTool.Parent = backpack
            end
            table.insert(givenTools, localTool)
        end
    end

    -- Also give tools if character already exists (they'll appear in hands)
    if character then
        for _, original in ipairs(StarterPack:GetChildren()) do
            if original:IsA("Tool") then
                local localTool = createLocalTool(original)
                localTool.Parent = character
                table.insert(givenTools, localTool)
            end
        end
    end

    debounce = false
end

local function removeAllTools()
    if not isEnabled then return end
    if debounce then return end
    debounce = true

    isEnabled = false
    setToggleVisual(false)

    for _, tool in ipairs(givenTools) do
        if tool then tool:Destroy() end
    end
    givenTools = {}

    debounce = false
end

-- Hook up the toggle click
toggle.MouseButton1Click:Connect(function()
    if isEnabled then
        removeAllTools()
    else
        giveAllTools()
    end
end)

-- Re-give tools on respawn if the mutator is still enabled
player.CharacterAdded:Connect(function()
    if isEnabled then
        task.wait(0.4)
        -- Re-create tools into the new character (local-only)
        for _, original in ipairs(StarterPack:GetChildren()) do
            if original:IsA("Tool") then
                local localTool = createLocalTool(original)
                localTool.Parent = player.Character
                table.insert(givenTools, localTool)
            end
        end
    end
end)

-- Initialize visual state to match default (off)
setToggleVisual(false)

print("[GiveAllTools] Client-sided mutator loaded. Only you will see the tools.")