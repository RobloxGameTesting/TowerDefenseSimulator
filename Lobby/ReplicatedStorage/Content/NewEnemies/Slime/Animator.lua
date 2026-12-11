local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Animator = {}

Animator.__index = Animator

function Animator.Initialize(p)
	for _, emitter in p.Model.HumanoidRootPart.DeathParticle:GetChildren() do
		if emitter:IsA("ParticleEmitter") then
			emitter:Emit(7)
		end
	end

	local animations = p.Model.Animations
	local animator = p.Model.AnimationController.Animator

	Animation.new({
		Track = animations.Transform,
		Target = animator,
		IgnorePriority = true,
		IsPersistent = true
	}):Play(0)
end

return Animator