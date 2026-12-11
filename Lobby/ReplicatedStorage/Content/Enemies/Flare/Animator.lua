local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Explode = function(radius)
			EffectsController.Explosion({
				["Position"] = self.Model.HumanoidRootPart.Position,
				Radius = radius,
				Color = BrickColor.new("Bright orange"),
				Sound = 560084389,
				Material = Enum.Material.Neon,
				Particles = true,
				Visible = true
			})
		end
	}
end

return Animator