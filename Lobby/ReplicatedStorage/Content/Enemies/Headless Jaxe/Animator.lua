local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Throw = function()
			self.Model:WaitForChild("Handle")
			self.Model:WaitForChild("Head").Laugh:Play()
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Died:Play()
			self.Model.Head.Flame.Fire.Enabled = false
		end
	}
end

return Animator