--[[
    Freeze Moving Parts — Client-Sided (LocalScript)
    =================================================
    Anchors moving platform parts locally so they stop moving for you.
    Does not replicate to the server or other players.

    INSTALL: Put this as a LocalScript in StarterPlayerScripts (or StarterGui).
]]

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local frozen = {}

-- ============================ TOGGLE ============================
local function setFreezing(enabled)
    if enabled then
        frozen.connection = RunService.Heartbeat:Connect(function()
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") and obj.Name:lower():find("mov") then
                    obj.Anchored = true
                end
            end
        end)
    else
        if frozen.connection then
            frozen.connection:Disconnect()
            frozen.connection = nil
        end
    end
end

-- Auto-start freezing moving parts
setFreezing(true)

print("[Freeze Moving Parts] Loaded. Moving parts frozen locally.")