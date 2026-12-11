local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)

function Animator:Initialize()
	self.Executables = {
		Explode = function(radius)
			EasySound.Play({
				id = 1043479862,
				volume = 1,
				parent = self.Model.HumanoidRootPart,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			EffectsController.Explosion({
				Position = self.Model.HumanoidRootPart.Position,
				Radius = radius,
				Color = BrickColor.new("Parsley green"),
				Material = Enum.Material.Granite,
				Particles = false,
				Visible = true
			})
		end
	}
end

return Animator