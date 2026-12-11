local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator
local random = Random.new()

function Animator:Initialize()
	local animations = self.Model.Animations
	local animationController = self.Model.AnimationController

	local walk = animations.Walk
	local track = walk:GetChildren()[random:NextInteger(1, #walk:GetChildren())]
	local v = Animation.new({ Track = track, Target = animationController })

	local v2 = Animation.new({ Track = animations.Death, Target = animationController })

	v:Play()

	self.Executables = {
		Death = function(position: Vector3, p: number)
			EmitterManager.Emit("ConfusionDuckyExplosion", CFrame.new(position), p)
			v2:Play()
		end
	}
end

return Animator