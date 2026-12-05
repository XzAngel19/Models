--[[
    High Speed — Client-Sided (LocalScript)
    =======================================
    Increases the local player's WalkSpeed so they move faster.
    Does not replicate to the server or other players.

    INSTALL: Put this as a LocalScript in StarterPlayerScripts (or StarterGui).
]]

local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer

-- ============================ CONFIG ============================
local HIGH_WALKSPEED = 100 -- studs per second (default is 16)

-- ============================ APPLY SPEED ============================
local function applySpeed(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = HIGH_WALKSPEED
    end
end

-- Apply on current character and future respawns
if localPlayer.Character then
    applySpeed(localPlayer.Character)
end

localPlayer.CharacterAdded:Connect(function(character)
    -- Small wait so the Humanoid exists
    local humanoid = character:WaitForChild("Humanoid", 5)
    if humanoid then
        humanoid.WalkSpeed = HIGH_WALKSPEED
    end
end)

print("[High Speed] Loaded. Local player WalkSpeed set to " .. HIGH_WALKSPEED)