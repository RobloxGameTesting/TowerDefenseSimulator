local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)

function Animator:Initialize()
	self.Executables = {
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Rattle:Play()
			self.Model.Tnt:Destroy()
		end,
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