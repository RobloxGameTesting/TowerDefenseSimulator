local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations.Attack,
		Target = self.Model.AnimationController.Animator,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	self.Executables = {
		Swing = function(position)
			local position2 = self.Model.HumanoidRootPart.Position

			local cframe = CFrame.new(position2, (Vector3.new(position.X, position2.Y, position.Z)))
			self.Model.HumanoidRootPart.CFrame = cframe
			self.Rotation = CFrame.new() * cframe.Rotation

			v:Play(0)

			self:Wait(0.6)

			local impact = self.Model.HumanoidRootPart:FindFirstChild("Impact")

			if impact then
				impact.PlaybackSpeed = GameState.TimeScale
				impact:Play()
			end

			EffectsController.GroundSmash(CFrame.new(position), 20)
		end
	}
end

return Animator