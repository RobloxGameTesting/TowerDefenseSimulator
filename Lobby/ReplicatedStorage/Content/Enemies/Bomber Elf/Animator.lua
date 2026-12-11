local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
require(ReplicatedStorage.Shared.Modules.Projectile)

function Animator:Initialize()
	self.Model.Bomb.Fuse:Play()

	self.Executables = {
		Explode = function(radius)
			EffectsController.Explosion({
				["Position"] = self.Model.HumanoidRootPart.Position,
				Radius = radius,
				Color = BrickColor.new("Br. yellowish orange"),
				Sound = 4725504496,
				Material = Enum.Material.Neon,
				Particles = false,
				Visible = true
			})
		end
	}
end

return Animator