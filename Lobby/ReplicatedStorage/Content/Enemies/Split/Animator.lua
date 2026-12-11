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
				Color = BrickColor.new("Parsley green"),
				Sound = 1043479862,
				Material = Enum.Material.Granite,
				Particles = false,
				Visible = true
			})
		end
	}
end

return Animator