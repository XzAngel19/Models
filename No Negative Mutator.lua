--[[
    No Negative Mutator — Client-Sided (LocalScript)
    =================================================
    Prevents negative mutator/effect parts from affecting the local player.
    Does not replicate to the server or other players.

    INSTALL: Put this as a LocalScript in StarterPlayerScripts (or StarterGui).
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local localPlayer = Players.LocalPlayer

-- ============================ CONFIG ============================
local NEGATIVE_TAG = "NegativeMutator" -- parts tagged with this are treated as negative

-- ============================ PROTECTION ============================
local function protectCharacter(character)
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end

    local connection
    connection = Workspace.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("BasePart") then
            -- If a negative part touches the local player, cancel its effect locally
            descendant.Touched:Connect(function(hit)
                if hit:IsDescendantOf(character) then
                    -- Example: negate velocity/force from negative parts locally
                    if CollectionService:HasTag(descendant, NEGATIVE_TAG) then
                        rootPart.AssemblyLinearVelocity = Vector3.zero
                        rootPart.AssemblyAngularVelocity = Vector3.zero
                    end
                end
            end)
        end
    end)

    -- Also scan existing negative parts
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and CollectionService:HasTag(obj, NEGATIVE_TAG) then
            obj.Touched:Connect(function(hit)
                if hit:IsDescendantOf(character) then
                    rootPart.AssemblyLinearVelocity = Vector3.zero
                    rootPart.AssemblyAngularVelocity = Vector3.zero
                end
            end)
        end
    end
end

-- Apply on current character and future respawns
if localPlayer.Character then
    protectCharacter(localPlayer.Character)
end

localPlayer.CharacterAdded:Connect(function(character)
    protectCharacter(character)
end)

print("[No Negative Mutator] Loaded. Negative mutators blocked locally.")