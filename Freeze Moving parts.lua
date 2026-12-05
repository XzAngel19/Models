-- Run as a LocalScript in StarterPlayerScripts during a Studio play test.
if not shared then
	return warn("No shared, no script.")
end

local TOOL_NAME = "Hourglass"
local playersService = game:GetService("Players")
local runService = game:GetService("RunService")

---Give the test player a personal toggle for the tower's native freeze behavior.
local function initializeScript()
	assert(runService:IsStudio() and runService:IsClient(), "Use a LocalScript in StarterPlayerScripts during a Studio play test.")
	local player = assert(playersService.LocalPlayer)
	local playerScripts = player:WaitForChild("PlayerScripts", 10)
	local timeFreeze = playerScripts and playerScripts:WaitForChild("timefreeze", 10)
	assert(timeFreeze and timeFreeze:IsA("BoolValue"), "The tower's PlayerScripts.timefreeze BoolValue is missing.")

	local previous = shared.StudioTowerFreeze
	if previous then
		previous.valueConnection:Disconnect()
		previous.backpackConnection:Disconnect()
		if previous.tool then
			previous.tool:Destroy()
		end
	end

	local state = {frozen = previous and previous.frozen or false}
	shared.StudioTowerFreeze = state

	---Restore the user's selection after a game-driven reset of the flag.
	local function applySelection()
		if timeFreeze.Value ~= state.frozen then
			timeFreeze.Value = state.frozen
		end
		if state.tool then
			state.tool.ToolTip = state.frozen and "Click to resume motion" or "Click to freeze motion"
		end
	end

	---Recreate the local Hourglass when the backpack is replaced.
	local function addTool(backpack)
		if not backpack:IsA("Backpack") then
			return
		end
		if state.tool then
			state.tool:Destroy()
		end
		local tool = Instance.new("Tool")
		tool.Name = TOOL_NAME
		tool.RequiresHandle = false
		tool.CanBeDropped = false
		tool.Activated:Connect(function()
			state.frozen = not state.frozen
			applySelection()
		end)
		state.tool = tool
		tool.Parent = backpack
		applySelection()
	end

	state.valueConnection = timeFreeze:GetPropertyChangedSignal("Value"):Connect(applySelection)
	state.backpackConnection = player.ChildAdded:Connect(addTool)
	local backpack = player:FindFirstChildOfClass("Backpack")
	if backpack then
		addTool(backpack)
	else
		applySelection()
	end
end

initializeScript()
