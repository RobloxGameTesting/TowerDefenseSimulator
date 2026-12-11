local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Animator = {}

Animator.__index = Animator

function Animator.Initialize(p)
	local spawn = p.Model.Animations:FindFirstChild("Spawn")

	if spawn then
		local v = Animation.new({
			Track = spawn,
			Target = p.Model.AnimationController.Animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		})

		if p.Replicator:Get("OwnerName") then
			p.Model.PrimaryPart.Jump:Play()
			v:Play(0)
		end
	end
end

return Animator