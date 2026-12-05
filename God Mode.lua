-- Run as a Script in ServerScriptService during a Studio play test.
local FORCE_FIELD_NAME = "GodModeForceField"
local KILL_BRICK_FLAG = "KillbrickFlag"

-- Services.
local playersService = game:GetService("Players")
local runService = game:GetService("RunService")
local workspaceService = game:GetService("Workspace")

---Protect normal damage on the current character and future spawns.
local function protectCharacter(character)
	if character:FindFirstChild(FORCE_FIELD_NAME) then
		return
	end

	local forceField = Instance.new("ForceField")
	forceField.Name = FORCE_FIELD_NAME
	forceField.Visible = false
	forceField.Parent = character
end

---Apply the damage protection for each Studio test player.
local function protectPlayer(player)
	player.CharacterAdded:Connect(protectCharacter)
	if player.Character then
		protectCharacter(player.Character)
	end
end

---Use the tower's supported kill-brick switch as well as its damage shield.
local function initializeScript()
	assert(runService:IsStudio() and runService:IsServer(), "Use a Script in ServerScriptService during a Studio play test.")

	-- The exported kill-brick handler checks this flag before setting Health to zero.
	if not workspaceService:FindFirstChild(KILL_BRICK_FLAG) then
		local flag = Instance.new("Folder")
		flag.Name = KILL_BRICK_FLAG
		flag.Parent = workspaceService
	end

	playersService.PlayerAdded:Connect(protectPlayer)
	for _, player in ipairs(playersService:GetPlayers()) do
		protectPlayer(player)
	end
end

initializeScript()
