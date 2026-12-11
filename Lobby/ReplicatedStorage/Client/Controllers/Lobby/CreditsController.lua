local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UsernameFromId = require(ReplicatedStorage.Shared.Modules.UsernameFromId)

workspace:WaitForChild("Lobby"):WaitForChild("Credits")

local v = {
	BodyTypeScale = 0.3,
	DepthScale = 1,
	HeadScale = 1,
	HeightScale = 0.95,
	ProportionScale = 1,
	WidthScale = 1
}

function setupCharacter(parent)
	local neck = parent:FindFirstChild("Neck", true)
	local waist = parent:FindFirstChild("Waist", true)

	if not (neck and waist) then
		return
	end

	local config = Instance.new("Folder")
	config.Name = "Config"
	config.Parent = parent

	local neck2 = Instance.new("ObjectValue")
	neck2.Name = "Neck"
	neck2.Value = neck
	neck2.Parent = config

	local waist2 = Instance.new("ObjectValue")
	waist2.Name = "Waist"
	waist2.Value = waist
	waist2.Parent = config

	CollectionService:AddTag(parent, "STATUE")
end

function loadCharacter(instance, p)
	local pivot = instance:GetPivot()

	task.spawn(function()
		local humanoidDescriptionFromUserId = Players:GetHumanoidDescriptionFromUserId(p)

		for k, v2 in pairs(v) do
			humanoidDescriptionFromUserId[k] = v2
		end

		local character = Players:CreateHumanoidModelFromDescription(
			humanoidDescriptionFromUserId,
			Enum.HumanoidRigType.R15
		)

		local animate = character:FindFirstChild("Animate")
		local animation = character:FindFirstChild("idle", true):GetChildren()[1]

		if animation then
			animation.Name = "Animation"
			animation.Parent = character
		end

		if animate then
			animate:Destroy()
		end

		setupCharacter(character)

		character.PrimaryPart.Anchored = true
		character.Name = "Character"

		character.Humanoid.BreakJointsOnDeath = false
		character.Humanoid.RequiresNeck = false
		character.Humanoid.EvaluateStateMachine = false

		for _, part in pairs(character:GetDescendants()) do
			if not part:IsA("BasePart") then
				continue
			end

			part.CollisionGroup = "Players"
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
		end

		character:PivotTo(pivot)
		character.Parent = instance.Parent
		instance:Destroy()
	end)
end

CollectionService:GetInstanceAddedSignal("DevStatue"):Connect(function(instance)
	local character = instance:WaitForChild("Character")
	local stand = instance:WaitForChild("Stand")

	local name = tonumber(instance.Name)
	local usernameFromId = UsernameFromId(name, false)

	local username = stand:WaitForChild("Title"):WaitForChild("SurfaceGui"):WaitForChild("Username")

	loadCharacter(character, name)
	username.Text = "@" .. usernameFromId
end)

task.spawn(function()
	for _, v2 in pairs(CollectionService:GetTagged("DevStatue")) do
		local character = v2:WaitForChild("Character")
		local stand = v2:WaitForChild("Stand")

		local name = tonumber(v2.Name)
		local usernameFromId = UsernameFromId(name, false)

		local username = stand:WaitForChild("Title"):WaitForChild("SurfaceGui"):WaitForChild("Username")

		loadCharacter(character, name)
		username.Text = "@" .. usernameFromId
	end
end)

return true