local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Attack = function()
			Animation.new({
				Track = self.Model.Animations.SpawnTroop,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.25)
			self.Model.Head.Summon:Play()
			self.Model.Staff.Attachment.Particles.Enabled = true
			self:Delay(0.67)
			self.Model.Staff.Attachment.Particles.Enabled = false
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Dead:Play()
		end
	}
end

return Animator