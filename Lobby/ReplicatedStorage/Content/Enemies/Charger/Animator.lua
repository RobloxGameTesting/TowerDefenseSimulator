local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Scream = function(p)
			self.Model.Head.Scream:Play()
			self.Model.HumanoidRootPart.Node.Dirt.Enabled = true
			self:Delay(p)
			self.Model.HumanoidRootPart.Node.Dirt.Enabled = false
		end
	}
end

return Animator