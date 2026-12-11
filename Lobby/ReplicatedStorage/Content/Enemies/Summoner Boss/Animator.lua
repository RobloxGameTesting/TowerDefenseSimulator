local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Attack = function(_, _)
			self.Model.Head.Summon:Play()
			Animation.new({
				Track = self.Model.Animations.SpawnTroop,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.25)
			self.Model.Staff.Crystal.Lightning.Enabled = true
			self:Delay(0.6)
			self.Model.Staff.Crystal.Lightning.Enabled = false
		end
	}
end

return Animator