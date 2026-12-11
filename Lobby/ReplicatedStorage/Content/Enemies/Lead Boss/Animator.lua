local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Breaking = function(p)
			self.Model.Breaking.Breaking[p].Transparency = 0
			self.Model.Breaking.Armor[p].Transparency = 1

			print(p)

			self.Model.Head.Break:Play()
		end,
		Free = function(p)
			self.Model.Breaking.Breaking[p].Transparency = 1

			self.Model.Head.Break:Play()
		end
	}
end

return Animator