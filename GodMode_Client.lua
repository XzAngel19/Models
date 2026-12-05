--[[
    God Mode — Client-Sided (LocalScript)
    ======================================
    Gives the local player a ForceField and inflated health so they don't take
    damage. Runs entirely on the client — only the local player is protected.

    INSTALL: Put this as a LocalScript in StarterPlayerScripts (or StarterGui).
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer

-- ============================ CONFIG ============================
local FORCE_FIELD_NAME = "GodModeForceField"

-- ============================ PROTECTION ============================
local function protectCharacter(character)
    -- Don't double-apply.
    if character:FindFirstChild(FORCE_FIELD_NAME) then
        return
    end

    -- ForceField prevents damage locally (visible to others too since it's a standard instance).
    local forceField = Instance.new("ForceField")
    forceField.Name = FORCE_FIELD_NAME
    forceField.Visible = false
    forceField.Parent = character

    -- Inflate health so the local Humanoid effectively can't die from normal damage.
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.MaxHealth = math.huge
        humanoid.Health = math.huge
    end
end

-- Unprotect when the character dies / is removed.
local function unprotectCharacter(character)
    local ff = character:FindFirstChild(FORCE_FIELD_NAME)
    if ff then
        ff:Destroy()
    end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.MaxHealth = 100
        humanoid.Health = 100
    end
end

-- ============================ LOCAL PLAYER SETUP ============================
local function protectPlayer(player)
    if player ~= localPlayer then
        return
    end

    player.CharacterAdded:Connect(function(character)
        protectCharacter(character)
    end)

    player.CharacterRemoving:Connect(function(character)
        unprotectCharacter(character)
    end)

    if player.Character then
        protectCharacter(player.Character)
    end
end

-- Hook up the local player (handles joining mid-session).
protectPlayer(localPlayer)

Players.PlayerAdded:Connect(function(player)
    -- Only ever protect the local player; other players are not affected.
    if player == localPlayer then
        protectPlayer(player)
    end
end)

print("[GodMode_Client] Loaded. Local player " .. localPlayer.Name .. " is protected.")