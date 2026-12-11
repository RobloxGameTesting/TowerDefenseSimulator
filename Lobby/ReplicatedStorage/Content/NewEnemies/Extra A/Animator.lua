local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Animator = {}

Animator.__index = Animator

function Animator.Initialize(p)
	local v = Animation.new({
		Track = p.Model.Animations.Spawn,
		Target = p.Model.AnimationController.Animator,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	if p.Replicator:Get("OwnerName") then
		p.Model.ExtraA.Jump:Play()
		v:Play(0)
	end
end

return Animator