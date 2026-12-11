local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Stab = function()
			Animation.new({
				Track = self.Model.Animations.Swing,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.35)
			self.Model.Sword.Trail.Enabled = true
			self.Model.Head.Slash:Play()
			self:Delay(0.3)
			self.Model.Sword.Trail.Enabled = false
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Rattle:Play()
		end
	}
end

return Animator