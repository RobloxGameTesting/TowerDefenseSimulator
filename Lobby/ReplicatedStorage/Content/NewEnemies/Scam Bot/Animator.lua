local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator.Initialize(p)
	Animation.new({ Track = p.Model.Animations.Walk, Target = p.Model.AnimationController }):Play()
end

return Animator