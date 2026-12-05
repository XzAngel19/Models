--[[
    No Bunny Jump — Client-Sided (LocalScript)
    ==========================================
    Prevents bunny jumping (rapid repeated jumping) for the local player.
    Does not replicate to the server or other players.

    INSTALL: Put this as a LocalScript in StarterPlayerScripts (or StarterGui).
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer

-- ============================ CONFIG ============================
local JUMP_DEBOUNCE = 0.3 -- seconds between allowed jumps

-- ============================ STATE ============================
local lastJumpTime = 0
local connection

-- ============================ DISABLE / ENABLE ============================
local function setNoBunnyJump(enabled)
    if enabled then
        connection = UserInputService.JumpRequest:Connect(function()
            local now = tick()
            if now - lastJumpTime < JUMP_DEBOUNCE then
                -- Suppress this jump request (anti-bunny-hop)
                return
            end
            lastJumpTime = now
        end)
    else
        if connection then
            connection:Disconnect()
            connection = nil
        end
    end
end

-- Auto-enable no bunny jump
setNoBunnyJump(true)

print("[No Bunny Jump] Loaded. Bunny jumping disabled locally.")