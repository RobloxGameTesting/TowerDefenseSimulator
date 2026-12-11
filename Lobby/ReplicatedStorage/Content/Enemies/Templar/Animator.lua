local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		humanoidRootPart.CFrame = CFrame.new(
			humanoidRootPart.CFrame.Position,
			(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
		)
	end

	Animation.new({ Track = self.Model.Animations.Shoot, Target = self.Model.AnimationController })

	local v = Animation.new({
		Track = self.Model.Animations.Shoot,
		Target = self.Model.AnimationController
	})

	self.Executables = {
		Barrage = function(p, p2)
			if p then
				v:Play()
				self.Face(p2)
				self.Model.Weapon.Barrel.Fire:Play()
				self.Model.Weapon.Handle.Barrel.MaxVelocity = 0.15
			else
				v:Stop()
				self.Model.Weapon.Barrel.Fire:Stop()
				self.Model.Weapon.Handle.Barrel.MaxVelocity = 0
				self.Model.Weapon.Barrel.Ended:Play()
			end
		end,
		Bullet = function(_, _, pos)
			self.Model.Weapon.Barrel.Start.Flash:Emit(1)

			Laser:Cast({
				["Start"] = self.Model.Weapon.Barrel.Start.WorldPosition,
				Pos = pos,
				Color = BrickColor.new("Cork"),
				Transparency = 0.1,
				Size = 0.04,
				Fade = 90,
				Type = "Bullet",
				Bullet = "Normal"
			})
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
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Death:Play()
		end
	}
end

return Animator