-- Keep one set of local fog watchers across runs.
if not shared then
	return warn("No shared, no script.")
end

-- Restore the tower's default view when the fog mutator applies its settings.
local MUTATOR_FOG_END = 50
local MUTATOR_FOG_COLOR = Color3.new(0.75, 0.75, 0.75)
local DEFAULT_FOG_END = 1200
local DEFAULT_FOG_COLOR = Color3.new(0.5, 0.5, 0.5)

-- Services.
local lightingService = game:GetService("Lighting")
local runService = game:GetService("RunService")

---Clear fog settings that match the mutator in the exported tower.
local function clearMutatorFog()
	if lightingService.FogEnd == MUTATOR_FOG_END then
		lightingService.FogEnd = DEFAULT_FOG_END
	end
	if lightingService.FogColor == MUTATOR_FOG_COLOR then
		lightingService.FogColor = DEFAULT_FOG_COLOR
	end
end

---Watch lighting changes on this client.
local function initializeScript()
	assert(runService:IsClient(), "Run this on the client.")
	local previous = shared.NoFogMutator
	if previous then
		for _, connection in ipairs(previous) do
			connection:Disconnect()
		end
	end

	shared.NoFogMutator = {
		lightingService:GetPropertyChangedSignal("FogEnd"):Connect(clearMutatorFog),
		lightingService:GetPropertyChangedSignal("FogColor"):Connect(clearMutatorFog),
	}
	clearMutatorFog()
end

initializeScript()
