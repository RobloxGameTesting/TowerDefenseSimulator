local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations:WaitForChild("Death"),
		Target = self.AnimationAnimator,
		Preload = true,
		Entity = self
	})

	ContentProvider:PreloadAsync({ self.Model.Animations.Run })
	self:Wait(0.25)
	self:SetWalkAnimation("Run")

	self.Executables = {
		Normal = function()
			self.Model.Lunar_Shield.Transparency = 1
			EasySound.Play({
				id = 120564090574313,
				parent = self.Model.PrimaryPart,
				destroyOnEnd = true,
				audioGroup = "Enemies"
			})

			self:SetWalkAnimation("Walk")
		end,
		Death = function()
			if self.WalkTrack then
				self.WalkTrack:Stop(0)
			end

			v:Play()
			EmitterManager.manualEmit(self.Model.PrimaryPart.ShieldDeath)
			EasySound.Play({
				id = 82904986778868,
				parent = self.Model.PrimaryPart,
				destroyOnEnd = true,
				audioGroup = "Enemies"
			})
		end
	}
end

return Animator