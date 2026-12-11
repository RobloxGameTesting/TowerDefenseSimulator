local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local Animator = {}
Animator.__index = Animator

local _ = { intro = "rbxassetid://86747234020945", loop = "rbxassetid://125994754675261" }

function Animator.Initialize(player)
	player:OnTrackPlayed("rbxassetid://86747234020945", function(object)
		task.wait(1.2)
		object:Stop()
		player:PlayTrack("rbxassetid://125994754675261")
	end)

	local humanoidRootPart = player.Character.Instance:WaitForChild("HumanoidRootPart")
	local coinRide = player.Character.Instance:WaitForChild("Coin Ride")
	local platform = coinRide:WaitForChild("platform")

	if platform then
		if not player.Preview then
			platform.Anchored = true
			local position = player.Character.Instance:GetPivot().Position

			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Exclude
			raycastParams.FilterDescendantsInstances = { player.Character.Instance, coinRide }

			local raycastResult = workspace:Raycast(position, Vector3.new(0, -100, 0), raycastParams)

			if raycastResult then
				local v = raycastResult.Position.Y + coinRide:GetExtentsSize().Y / 2
				local position2 = player.Character.Instance:GetPivot().Position
				coinRide:PivotTo(CFrame.new(position2.X, v, position2.Z))
			else
				coinRide:PivotTo(player.Character.Instance:GetPivot())
			end

			player.Maid:Mark(EasySound.Play({
				id = 77113012406021,
				parent = platform,
				looped = true,
				volume = 0.25,
				audioGroup = "Emotes",
				timeScaled = false
			}))
		end

		local motor6D = Instance.new("Motor6D")
		player.Maid:Mark(motor6D)
		motor6D.Parent = humanoidRootPart
		motor6D.Part0 = humanoidRootPart
		motor6D.Part1 = platform

		local cframe = CFrame.new(-0.0733947754, -0.432473421, -5.97906494, -1, 0, 0, 0, 1, 0, 0, 0, -1)
		motor6D.C0 = cframe.Rotation + cframe.Position * player.Character.Instance:GetScale()
	end
end

return Animator