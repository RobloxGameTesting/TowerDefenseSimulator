local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)

local Animator = {}
Animator.__index = Animator

function Animator.Initialize(player)
	if player.Preview then
		if player.Character.Instance:FindFirstChild("Sunflower") then
			player.Character.Instance.Sunflower:Destroy()
		end
	else
		local instance = player.Character.Instance

		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.IgnoreWater = true

		local clone = instance:WaitForChild("Sunflower"):Clone()
		instance.Sunflower:Destroy()
		clone:AddTag("Sunflower_Emote")
		clone.Parent = workspace
		clone:ScaleTo(0.01)

		local tagged = CollectionService:GetTagged("Sunflower_Emote")

		for _, v in Players:GetPlayers() do
			if v.Character then
				table.insert(tagged, v.Character)
			end
		end

		raycastParams.FilterDescendantsInstances = tagged

		local v = player:PlayTrack("rbxassetid://83386084297306")
		local number = Random.new():NextNumber(0.9, 1.1)

		v:AdjustSpeed(number)
		EasySound.Play({
			id = 78932061040470,
			parent = instance:WaitForChild("HumanoidRootPart"),
			volume = 0.5,
			playbackSpeed = number,
			soundGroupName = "Emotes",
			timeScaled = false
		})

		local v2 = 2 * number

		local position = (instance.HumanoidRootPart.CFrame * CFrame.new(0, 0, -6)).Position
		local raycastResult = workspace:Raycast(position, -Vector3.new(0, 5, 0), raycastParams)

		if raycastResult then
			task.delay(0.5, function()
				local v3 = clone:GetExtentsSize().Y / 2
				local sunDirection = Lighting:GetSunDirection()
				local rotation = CFrame.lookAt(
					raycastResult.Position,
					raycastResult.Position + Vector3.new(sunDirection.X, 0, sunDirection.Z)
				).Rotation
				local v4 = CFrame.new(raycastResult.Position - Vector3.new(0, 1, 0) * v3) * rotation
				clone:PivotTo(v4)
				NewTween(clone, TweenInfo.new(v2), function(value)
					clone:ScaleTo((math.clamp(value, 0.01, 1)))
					v3 = clone:GetExtentsSize().Y / 2

					clone:PivotTo(v4:Lerp(
						CFrame.new(raycastResult.Position + Vector3.new(0, 1, 0) * v3) * rotation,
						value
					))
				end, function()
					task.delay(10, function()
						clone:Destroy()
					end)
				end)
			end)
		else
			clone:Destroy()
		end

		local waterCan = instance:WaitForChild("WaterCan")

		local handle = waterCan:WaitForChild("Handle")
		handle.LocalTransparencyModifier = 1

		v:GetMarkerReachedSignal("ShowCan"):Once(function()
			local handle = waterCan:WaitForChild("Handle")
			handle.LocalTransparencyModifier = 0

			task.delay(0.5, function()
				local attachment = waterCan.Handle.Attachment

				for _, emitter in attachment:GetChildren() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = true
					end
				end

				task.wait(1.8)

				for _, emitter in attachment:GetChildren() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end
			end)
		end)

		v:GetMarkerReachedSignal("HideCan"):Once(function()
			local handle = waterCan:WaitForChild("Handle")
			handle.LocalTransparencyModifier = 1
		end)
	end
end

return Animator