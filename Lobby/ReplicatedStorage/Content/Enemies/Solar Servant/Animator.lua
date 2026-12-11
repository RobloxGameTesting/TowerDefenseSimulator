local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)

function Animator:Initialize()
	self.Executables = {
		Stab = function()
			Animation.new({
				Track = self.Model.Animations.Attack,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.5)
			self.Model.Head.Slash:Play()
		end,
		Explode = function(radius, position)
			EffectsController.Explosion({
				["Position"] = position,
				Radius = radius,
				Color = BrickColor.new("Bright orange"),
				Sound = 5447233442,
				Material = Enum.Material.Neon,
				Particles = true,
				Visible = true
			})
		end
	}
end

return Animator