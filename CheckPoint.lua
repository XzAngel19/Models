-- Run as a Script in ServerScriptService during a Studio play test.
local SAMPLE_INTERVAL = 0.1
local RESPAWN_CLEARANCE = Vector3.new(0, 6, 0)
local KILL_TAG = "KillBrick"

-- Services.
local playersService = game:GetService("Players")
local runService = game:GetService("RunService")
local workspaceService = game:GetService("Workspace")
local collectionService = game:GetService("CollectionService")

-- Runtime progress is valid only while the original stage remains in the current tower.
local progress = {}

---Return the active tower's section container.
local function getSections()
	local tower = workspaceService:FindFirstChild("tower")
	return tower and tower:FindFirstChild("sections")
end

---Resolve a stage entrance from the geometry beneath the character.
local function getStageStart(floor, sections)
	if not floor:IsDescendantOf(sections) or collectionService:HasTag(floor, KILL_TAG) then
		return
	end

	local stage = floor
	while stage.Parent ~= sections do
		stage = stage.Parent
	end
	if stage.Name == "lobby" then
		return
	end

	local start = stage:FindFirstChild("start")
	return start and start:IsA("BasePart") and start or nil
end

---Restore only a respawn that follows the last character's death.
local function onCharacterAdded(player, state, character)
	local returnAfterDeath = state.returnAfterDeath
	state.returnAfterDeath = false
	state.character = character
	state.humanoid = nil
	state.rayParams.FilterDescendantsInstances = {character}
	if state.deathConnection then
		state.deathConnection:Disconnect()
		state.deathConnection = nil
	end

	local humanoid = character:WaitForChild("Humanoid", 10)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if player.Character ~= character or state.character ~= character
		or not humanoid or not root or humanoid.Health <= 0 then
		return
	end

	state.humanoid = humanoid
	state.deathConnection = humanoid.Died:Connect(function()
		state.returnAfterDeath = state.character == character
	end)

	local sections = getSections()
	local start = state.start
	if returnAfterDeath and sections and start and start:IsDescendantOf(sections) then
		local targetRoot = start.CFrame + RESPAWN_CLEARANCE
		character:PivotTo(targetRoot * root.CFrame:ToObjectSpace(character:GetPivot()))
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
end

---Keep each player's stage independent across character lifetimes.
local function trackPlayer(player)
	if progress[player] then
		return
	end
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.RespectCanCollide = true
	local state = {rayParams = rayParams}
	progress[player] = state

	state.characterConnection = player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, state, character)
	end)
	if player.Character then
		task.spawn(onCharacterAdded, player, state, player.Character)
	end
end

---Update progress from safe stage geometry without moving living characters.
local function sampleStages()
	local sections = getSections()
	for player, state in pairs(progress) do
		if state.start and (not sections or not state.start:IsDescendantOf(sections)) then
			state.start = nil
		end

		local humanoid = state.humanoid
		local root = humanoid and humanoid.RootPart
		if not sections or player.Character ~= state.character or not root
			or humanoid.Health <= 0 or humanoid.FloorMaterial == Enum.Material.Air then
			continue
		end

		local legRoom = humanoid.RigType == Enum.HumanoidRigType.R6 and 2 or 0
		local floorDistance = root.Size.Y / 2 + humanoid.HipHeight + legRoom + 0.65
		local hit = workspaceService:Raycast(root.Position, Vector3.new(0, -floorDistance, 0), state.rayParams)
		if hit then
			state.start = getStageStart(hit.Instance, sections) or state.start
		end
	end
end

---Run checkpoint tracking only in a server-side Studio play test.
local function initializeScript()
	assert(runService:IsStudio() and runService:IsServer(), "Use a Script in ServerScriptService during a Studio play test.")
	playersService.PlayerAdded:Connect(trackPlayer)
	playersService.PlayerRemoving:Connect(function(player)
		local state = progress[player]
		if state then
			state.characterConnection:Disconnect()
			if state.deathConnection then
				state.deathConnection:Disconnect()
			end
			progress[player] = nil
		end
	end)
	for _, player in ipairs(playersService:GetPlayers()) do
		trackPlayer(player)
	end

	local elapsed = 0
	runService.Heartbeat:Connect(function(deltaTime)
		elapsed += deltaTime
		if elapsed >= SAMPLE_INTERVAL then
			elapsed %= SAMPLE_INTERVAL
			sampleStages()
		end
	end)
end

initializeScript()
