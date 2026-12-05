-- Run as a Script in ServerScriptService during a Studio play test.
local LOW_GRAVITY = 147.15

local runService = game:GetService("RunService")
local workspaceService = game:GetService("Workspace")

---Apply the gravity used by the tower's gravity mutator.
local function initializeScript()
	assert(runService:IsStudio() and runService:IsServer(), "Use a Script in ServerScriptService during a Studio play test.")
	workspaceService.Gravity = LOW_GRAVITY
end

initializeScript()
