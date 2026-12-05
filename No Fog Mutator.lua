--[[
    No Fog Mutator — Client-Sided (LocalScript)
    ===========================================
    Removes fog for the local player by pushing FogEnd far out.
    Does not replicate to the server or other players.

    INSTALL: Put this as a LocalScript in StarterPlayerScripts (or StarterGui).
]]

local Lighting = game:GetService("Lighting")

-- ============================ CONFIG ============================
local FOG_END = 99999

-- ============================ APPLY ============================
Lighting.FogEnd = FOG_END
Lighting.FogStart = 0

-- Keep fog removed even if something tries to reset it
local connection = Lighting.Changed:Connect(function(property)
    if property == "FogEnd" then
        Lighting.FogEnd = FOG_END
    end
end)

print("[No Fog Mutator] Loaded. Fog removed locally.")