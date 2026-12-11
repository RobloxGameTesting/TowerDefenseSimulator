local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Fall = function(_)
			Animation.new({
				Track = self.Model.Animations.Fall,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Fall:Play()
		end,
		Rise = function(_)
			Animation.new({
				Track = self.Model.Animations.Rise,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.HumanoidRootPart.Node.Dirt.Enabled = true
			self:Delay(0.65)
			self.Model.HumanoidRootPart.Node.Dirt.Enabled = false
		end
	}
end

return Animator