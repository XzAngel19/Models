--[[
    Low Gravity — Client-Sided (LocalScript)
    ========================================
    Lowers gravity for the local player so they jump higher and fall slower.
    Does not replicate to the server or other players.

    INSTALL: Put this as a LocalScript in StarterPlayerScripts (or StarterGui).
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer

-- ============================ CONFIG ============================
local LOW_GRAVITY = 50 -- default Workspace.Gravity is 196.2

-- ============================ APPLY GRAVITY ============================
local function applyGravity(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        -- Boost jump power so low gravity feels right
        humanoid.JumpPower = 100
    end
end

-- Lower world gravity locally (affects local physics simulation)
Workspace.Gravity = LOW_GRAVITY

-- Apply on current character and future respawns
if localPlayer.Character then
    applyGravity(localPlayer.Character)
end

localPlayer.CharacterAdded:Connect(function(character)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if humanoid then
        humanoid.JumpPower = 100
    end
end)

print("[Low Gravity] Loaded. Local gravity set to " .. LOW_GRAVITY)