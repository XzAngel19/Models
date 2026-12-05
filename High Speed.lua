-- Run as a LocalScript in StarterPlayerScripts during a Studio play test.
if not shared then
	return warn("No shared, no script.")
end

local BASE_SPEED = 16
local SPEED_MULTIPLIER = 1.25
local playersService = game:GetService("Players")
local runService = game:GetService("RunService")

---Keep the testing character at the speed of one native speed mutator.
local function initializeScript()
	assert(runService:IsStudio() and runService:IsClient(), "Use a LocalScript in StarterPlayerScripts during a Studio play test.")
	local player = assert(playersService.LocalPlayer)
	local previous = shared.StudioTowerSpeed
	if previous then
		previous.characterConnection:Disconnect()
		if previous.speedConnection then
			previous.speedConnection:Disconnect()
		end
	end

	local state = {}
	shared.StudioTowerSpeed = state
	local targetSpeed = BASE_SPEED * SPEED_MULTIPLIER

	---Apply the speed to the new humanoid after a respawn.
	local function onCharacterAdded(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if not humanoid or player.Character ~= character or shared.StudioTowerSpeed ~= state then
			return
		end
		if state.speedConnection then
			state.speedConnection:Disconnect()
		end

		local function applySpeed()
			if humanoid.WalkSpeed ~= targetSpeed then
				humanoid.WalkSpeed = targetSpeed
			end
		end

		state.speedConnection = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(applySpeed)
		applySpeed()
	end

	state.characterConnection = player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		task.spawn(onCharacterAdded, player.Character)
	end
end

initializeScript()
