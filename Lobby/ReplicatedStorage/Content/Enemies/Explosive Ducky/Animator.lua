local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
require(ReplicatedStorage.Shared.Modules.Projectile)

function Animator:Initialize()
	self.Executables = {
		Explode = function(radius)
			EffectsController.Explosion({
				["Position"] = self.Model.HumanoidRootPart.Position,
				Radius = radius,
				Color = BrickColor.new(Color3.new(1, 1, 0.113725)),
				Sound = 1043479862,
				Material = Enum.Material.Granite,
				Particles = false,
				Visible = true
			})
		end
	}
end

return Animator