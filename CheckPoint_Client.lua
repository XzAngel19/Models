--[[
    CheckPoint — Client-Sided Safety Net (LocalScript)
    ===================================================
    Places an invisible net below your last safe foothold. If you fall past it,
    you're teleported back to the saved checkpoint foothold instead of dying.

    INSTALL: Put this as a LocalScript in StarterPlayerScripts (or StarterGui).
    Works for the local player only — other players are unaffected.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local localPlayer = Players.LocalPlayer

-- ============================ CONFIG ============================
local NET_SIZE = Vector3.new(96, 2, 96)
local NET_DROP = 14
local ARM_DROP = 5
local SAVE_INTERVAL = 0.1
local KILL_TAG = "KillBrick"

-- ============================ STATE ============================
local net = Instance.new("Part")
net.Name = "CheckPointReturnNet"
net.Size = NET_SIZE
net.Anchored = true
net.Transparency = 1
net.CanCollide = false
net.CanQuery = false
net.CanTouch = true
net.CastShadow = false
net.Parent = Workspace

local savedCharacter
local savedFloor
local savedOffset
local savedHeight
local activeSections
local needsRespawnRestore = false
local checkpointStart
local checkpointNumber
local nextSample = 0

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

-- ============================ HELPERS ============================
local function disarm()
    net.CanCollide = false
end

-- Teleport the local character back to the saved foothold.
local function restoreToFloor(character, rootPart)
    if not savedFloor or not savedFloor:IsDescendantOf(activeSections) then
        return false
    end
    if CollectionService:HasTag(savedFloor, KILL_TAG) then
        return false
    end
    local targetRoot = savedFloor.CFrame * savedOffset
    character:PivotTo(targetRoot * rootPart.CFrame:ToObjectSpace(character:GetPivot()))
    rootPart.AssemblyLinearVelocity = Vector3.zero
    rootPart.AssemblyAngularVelocity = Vector3.zero
    return true
end

-- Try to respawn at the latest unlocked stage start, else saved foothold.
local function respawnRestore(character, rootPart)
    local targetRoot
    if checkpointStart and checkpointStart:IsDescendantOf(activeSections) then
        targetRoot = CFrame.new(checkpointStart.Position + Vector3.new(0, 6, 0))
    elseif savedFloor and savedFloor:IsDescendantOf(activeSections)
        and not CollectionService:HasTag(savedFloor, KILL_TAG) then
        targetRoot = savedFloor.CFrame * savedOffset
    end
    if targetRoot then
        character:PivotTo(targetRoot * rootPart.CFrame:ToObjectSpace(character:GetPivot()))
        rootPart.AssemblyLinearVelocity = Vector3.zero
        rootPart.AssemblyAngularVelocity = Vector3.zero
        return true
    end
    return false
end

-- ============================ NET TOUCH (land on net -> restore) ============================
net.Touched:Connect(function(hit)
    local character = localPlayer.Character
    if not net.CanCollide or not character or character ~= savedCharacter then
        return
    end
    if not hit:IsDescendantOf(character) then
        return
    end

    local tower = Workspace:FindFirstChild("tower")
    local sections = tower and tower:FindFirstChild("sections")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local rootPart = humanoid and humanoid.RootPart
    if not rootPart or humanoid.Health <= 0 or not sections then
        disarm()
        return
    end
    if not savedFloor or not savedFloor:IsDescendantOf(sections)
        or CollectionService:HasTag(savedFloor, KILL_TAG) then
        disarm()
        return
    end

    disarm()
    restoreToFloor(character, rootPart)
end)

-- ============================ HEARTBEAT (save floor + arm net on fall) ============================
RunService.Heartbeat:Connect(function()
    local character = localPlayer.Character
    if character ~= savedCharacter then
        needsRespawnRestore = needsRespawnRestore or savedCharacter ~= nil
        savedCharacter = character
        nextSample = 0
        disarm()
    end

    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local rootPart = humanoid and humanoid.RootPart
    local tower = Workspace:FindFirstChild("tower")
    local sections = tower and tower:FindFirstChild("sections")

    if sections ~= activeSections then
        activeSections = sections
        savedFloor = nil
        checkpointStart = nil
        checkpointNumber = nil
        needsRespawnRestore = false
        disarm()
    end

    if not rootPart or humanoid.Health <= 0 or not sections then
        disarm()
        return
    end

    if checkpointStart and not checkpointStart:IsDescendantOf(sections) then
        checkpointStart = nil
        checkpointNumber = nil
    end

    -- Respawn at latest unlocked stage start, or saved foothold.
    if needsRespawnRestore then
        needsRespawnRestore = false
        if respawnRestore(character, rootPart) then
            return
        end
    end

    -- Invalidate saved floor if it left the sections or became a kill brick.
    if savedFloor
        and (not savedFloor:IsDescendantOf(sections) or CollectionService:HasTag(savedFloor, KILL_TAG)) then
        savedFloor = nil
        disarm()
    end

    -- If already on the net, stay armed or disarm if drifted off.
    if net.CanCollide then
        local delta = rootPart.Position - net.Position
        if math.abs(delta.X) > NET_SIZE.X / 2
            or math.abs(delta.Z) > NET_SIZE.Z / 2
            or delta.Y < -NET_SIZE.Y then
            disarm()
        else
            return
        end
    end

    -- Sample the floor beneath the character periodically.
    local now = os.clock()
    if humanoid.FloorMaterial ~= Enum.Material.Air and now >= nextSample then
        nextSample = now + SAVE_INTERVAL
        raycastParams.FilterDescendantsInstances = {character, net}
        local rayLength = math.max(6, humanoid.HipHeight + rootPart.Size.Y / 2 + 2)
        local result = Workspace:Raycast(rootPart.Position, Vector3.new(0, -rayLength, 0), raycastParams)
        local floor = result and result.Instance
        if floor and floor:IsA("BasePart") and floor:IsDescendantOf(sections)
            and not CollectionService:HasTag(floor, KILL_TAG)
            and (not savedFloor or rootPart.Position.Y >= savedHeight - 0.5) then

            savedFloor = floor
            savedOffset = floor.CFrame:ToObjectSpace(rootPart.CFrame)
            savedHeight = rootPart.Position.Y

            -- Tower checkpoint markers: even-numbered stages above stage 2.
            local section = floor
            while section.Parent ~= sections do
                section = section.Parent
            end
            local stageIndex = section:FindFirstChild("i")
            local stageStart = section:FindFirstChild("start")
            if stageIndex
                and (stageIndex:IsA("IntValue") or stageIndex:IsA("NumberValue"))
                and stageIndex.Value > 2 and stageIndex.Value % 2 == 0
                and stageStart and stageStart:IsA("BasePart")
                and section.Name ~= "finish"
                and (not checkpointNumber or stageIndex.Value >= checkpointNumber) then

                checkpointNumber = stageIndex.Value
                checkpointStart = stageStart
            end
        end
    end

    -- Arm the net when falling below the saved foothold.
    if savedFloor
        and humanoid:GetState() == Enum.HumanoidStateType.Freefall
        and rootPart.AssemblyLinearVelocity.Y < 0 then

        local position = (savedFloor.CFrame * savedOffset).Position
        local netTop = math.max(position.Y - NET_DROP, Workspace.FallenPartsDestroyHeight + 5)
        if rootPart.Position.Y <= position.Y - ARM_DROP
            and rootPart.Position.Y > netTop then

            net.CFrame = CFrame.new(position.X, netTop - NET_SIZE.Y / 2, position.Z)
            net.CanCollide = true
        end
    end
end)

print("[CheckPoint_Client] Loaded. Client-sided safety net armed for " .. localPlayer.Name)