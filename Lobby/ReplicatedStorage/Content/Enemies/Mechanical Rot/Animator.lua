local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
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

	local v = Animation.new({
		Track = self.Model.Animations.Shoot,
		Target = self.Model.AnimationController
	})

	self.Executables = {
		Barrage = function(p, p2)
			if p then
				v:Play()
				self.Face(p2)
				self.Model.Minigun.Fire:Play()
			else
				v:Stop()
				self.Model.Minigun.Fire:Stop()
			end
		end,
		Bullet = function(p)
			local part = Instance.new("Part")
			part.BrickColor = BrickColor.new("Bright yellow")
			part.FormFactor = "Custom"
			part.Material = "Neon"
			part.Transparency = 0.25
			part.Anchored = true
			part.CanCollide = false
			part.Parent = workspace.Trash

			local magnitude = (self.Model.Minigun.Start.WorldPosition - p).magnitude
			part.Size = Vector3.new(0.2, 0.2, magnitude)
			part.CFrame = CFrame.new(self.Model.Minigun.Start.WorldPosition, p) * CFrame.new(0, 0, -magnitude / 2)

			TimescaleUtilities.Delay(0.1, function()
				part:Destroy()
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