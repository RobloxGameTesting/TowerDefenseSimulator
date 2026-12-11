local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator
local ExplosiveDucky = ReplicatedStorage.Assets.Effects.Mob.ExplosiveDucky

function Animator:Initialize()
	local v = EasySound.Create({
		id = 88344811726025,
		destroyOnEnd = true,
		parent = self.Model.RootPart,
		soundGroupName = "Enemies"
	})

	local v2 = Animation.new({
		Track = self.Model.Animations.Death,
		Target = self.Model.AnimationController,
		Preload = true
	})

	self.Executables = {
		Death = function(p: number, position: Vector3)
			v2:Play()
			v:Play()

			self:Wait(p)

			local clone = ExplosiveDucky.Explosion:Clone()
			clone.Position = position
			clone.Parent = workspace.CurrentCamera
			EmitterManager.manualEmit(clone)
			Debris:AddItem(clone, 3)

			v.Parent = clone
		end
	}
end

return Animator