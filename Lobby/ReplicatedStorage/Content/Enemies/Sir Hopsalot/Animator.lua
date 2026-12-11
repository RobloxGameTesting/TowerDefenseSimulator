local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Fireball = function(p, position, radius)
			Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			}):Play()

			local club = self.Model.Club
			club.Transparency = 0
			self:Delay(0.45)
			p.Start = club.CFrame
			local calcDuration = Projectile:CalcDuration(p)
			Projectile:Throw(p)
			club.Transparency = 1
			self.Model.Club.Throw:Play()

			TimescaleUtilities.Delay(calcDuration, function()
				EffectsController.Explosion({
					["Position"] = position,
					Radius = radius,
					Color = BrickColor.new("White"),
					Sound = 425160136,
					Material = Enum.Material.Neon,
					Particles = false,
					Visible = false
				})

				club.Transparency = 0
			end)
		end,
		Shield = function(p, text)
			local size = self.Model.HumanoidRootPart.Size
			local clone = game.ReplicatedStorage.Effects.Shield:Clone()
			clone:SetPrimaryPartCFrame(self.Model.HumanoidRootPart.CFrame)
			clone.Effect.Size = Vector3.new(size.X * 2.5, size.Y * 1.5, size.X * 2.5)

			clone.Effect.Damage1.Display.Text = text
			clone.Effect.Damage2.Display.Text = text
			clone.Effect.Damage3.Display.Text = text
			clone.Effect.Damage4.Display.Text = text

			clone.Parent = self.Model
			clone.PrimaryPart.Weld.Part1 = self.Model.HumanoidRootPart

			TimescaleUtilities.Delay(p, function()
				clone:Destroy()
			end)

			Animation.new({
				Track = self.Model.Animations.Shield,
				Target = self.Model.AnimationController
			})

			local v = Animation.new({
				Track = self.Model.Animations.Shield,
				Target = self.Model.AnimationController
			})

			v:Play()
			self:Delay(p)
			v:Stop()
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
		end
	}
end

return Animator