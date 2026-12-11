local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._deathAnimation = Animation.new({
		Track = animations:WaitForChild("Death"),
		Target = animationController
	})

	self.Maid:Mark(self._deathAnimation)

	self.Executables = {
		Death = function()
			self._deathAnimation:Play()
			local sound = self.Model.PrimaryPart:FindFirstChild("Sound")

			if sound then
				sound.PlaybackSpeed = GameState.TimeScale
				sound:Play()
			end

			EmitterManager.Emit("EnergyExplosion", CFrame.new(self.Model.PrimaryPart.Position), 1.5)
		end
	}
end

return Animator