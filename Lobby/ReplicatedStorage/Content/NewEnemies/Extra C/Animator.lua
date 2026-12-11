local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Name = "Extra C"

	local v = Animation.new({
		Track = self.Model.Animations.Spawn,
		Target = self.Model.AnimationController.Animator,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	if self.Replicator:Get("OwnerName") then
		self.Model.ExtraC.Jump:Play()
		v:Play(0)
	end
end

return Animator