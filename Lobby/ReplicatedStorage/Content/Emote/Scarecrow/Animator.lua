local ReplicatedStorage = game:GetService("ReplicatedStorage")
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local Animator = {}
Animator.__index = Animator

function Animator.Initialize(player)
	if player.Preview then
		return
	end

	local scarecrowHatAccessory = player.Character.Instance:WaitForChild("ScarecrowHatAccessory")
	scarecrowHatAccessory:ScaleTo(0.01)
	spr.target(scarecrowHatAccessory, 0.75, 1, { Scale = 1 })

	player:PlayTrack("rbxassetid://111071957612624")
end

return Animator