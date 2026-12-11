local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Animator = {}
Animator.__index = Animator

function Animator.Initialize(p)
	Animation.new({ Track = p.Model.Animations.Walk, Target = p.Model.AnimationController }):Play()

	local size = p.Model.Head.Size
	p.Model.Head.Size = Vector3.new()
	spr.target(p.Model.Head, 0.3, 2, { Size = size })

	EmitterManager.manualEmit(p.Model.CatSpawnVFX)
end

return Animator