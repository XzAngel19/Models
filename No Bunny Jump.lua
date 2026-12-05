-- Run as a Script in ServerScriptService during a Studio play test.
local replicatedStorage = game:GetService("ReplicatedStorage")
local runService = game:GetService("RunService")

---Keep automatic hopping off without changing manual jump input.
local function initializeScript()
	assert(runService:IsStudio() and runService:IsServer(), "Use a Script in ServerScriptService during a Studio play test.")
	local activeValues
	local childConnection
	local valueConnection

	---Suppress the native hopping flag when it becomes active.
	local function watchFlag(flag)
		if flag.Name ~= "bunnyJumping" or not flag:IsA("BoolValue") then
			return
		end
		if valueConnection then
			valueConnection:Disconnect()
		end

		local function stopAutoJump()
			if flag.Value then
				flag.Value = false
			end
		end

		valueConnection = flag:GetPropertyChangedSignal("Value"):Connect(stopAutoJump)
		stopAutoJump()
	end

	---Handle the game values container when the tower initializes.
	local function watchValues(values)
		if values.Name ~= "GameValues" or activeValues == values then
			return
		end
		if childConnection then
			childConnection:Disconnect()
		end
		if valueConnection then
			valueConnection:Disconnect()
			valueConnection = nil
		end
		activeValues = values
		childConnection = values.ChildAdded:Connect(watchFlag)
		local flag = values:FindFirstChild("bunnyJumping")
		if flag then
			watchFlag(flag)
		end
	end

	replicatedStorage.ChildAdded:Connect(watchValues)
	local currentValues = replicatedStorage:FindFirstChild("GameValues")
	if currentValues then
		watchValues(currentValues)
	end
end

initializeScript()
