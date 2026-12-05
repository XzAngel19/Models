-- Keep a single watcher for the local color effect.
if not shared then
	return warn("No shared, no script.")
end

-- Services.
local lightingService = game:GetService("Lighting")
local runService = game:GetService("RunService")

---Suppress the Negative post-processing effect on this client.
local function initializeScript()
	assert(runService:IsClient(), "Run this on the client.")
	local previous = shared.NoNegativeMutator
	if previous then
		previous.childAdded:Disconnect()
		if previous.effectChanged then
			previous.effectChanged:Disconnect()
		end
	end

	local state = {}
	shared.NoNegativeMutator = state

	---Handle effects replaced while the client is running.
	local function watchEffect(effect)
		if effect.Name ~= "Negative" or not effect:IsA("ColorCorrectionEffect") then
			return
		end
		if state.effectChanged then
			state.effectChanged:Disconnect()
		end

		local function clearEffect()
			if effect.Enabled then
				effect.Enabled = false
			end
		end

		state.effectChanged = effect:GetPropertyChangedSignal("Enabled"):Connect(clearEffect)
		clearEffect()
	end

	state.childAdded = lightingService.ChildAdded:Connect(watchEffect)
	local effect = lightingService:FindFirstChild("Negative")
	if effect then
		watchEffect(effect)
	end
end

initializeScript()
