game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

function Animator:Initialize()
	self.idleAnim = Animation.new({
		Track = self.Model.Animations.Idle,
		Target = self.Model.AnimationController
	})

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		humanoidRootPart.CFrame = CFrame.new(
			humanoidRootPart.CFrame.Position,
			(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
		)
	end

	function self.Spike(p, p2, p3)
		local clone = ReplicatedStorage.Assets.Effects.Mob.VoidSpike:Clone()

		clone.CFrame = CFrame.new(p + Vector3.new(0, p3, 0))
		local cframe = clone.CFrame

		clone.Size = Vector3.new(0, 0, 0)

		local vector3 = Vector3.new(p2, p2 / 4, p2)

		clone.Parent = workspace.Trash
		TweenService:Create(clone, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
			Size = vector3
		}):Play()
		TweenService:Create(clone, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
			CFrame = cframe
		}):Play()
		clone.Exp:Play()

		TimescaleUtilities.Delay(0.2, function()
			TweenService:Create(
				clone,
				TweenInfo.new(0.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 1 }
			):Play()
			self:Delay(0.4)
			clone:Destroy()
		end)
	end

	self.Executables = {
		Face = function(p)
			self.Face(p)
		end,
		Equip = function(p)
			if p then
				self.idleAnim:Play()
				Animation.new({
					Track = self.Model.Animations.Equip,
					Target = self.Model.AnimationController
				}):Play()
				self:Delay(0.75)

				for _, part in pairs(self.Model.Weapon:GetChildren()) do
					if part:IsA("BasePart") then
						part.Transparency = 0
					end
				end

				for _, part in pairs(self.Model.BackWeapon:GetChildren()) do
					if part:IsA("BasePart") then
						part.Transparency = 1
					end
				end
			else
				self.idleAnim:Stop()
				Animation.new({
					Track = self.Model.Animations.Unequip,
					Target = self.Model.AnimationController
				}):Play()
				self:Delay(1.35)

				for _, part in pairs(self.Model.Weapon:GetChildren()) do
					if part:IsA("BasePart") then
						part.Transparency = 1
					end
				end

				for _, part in pairs(self.Model.BackWeapon:GetChildren()) do
					if part:IsA("BasePart") then
						part.Transparency = 0
					end
				end
			end
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Dead:Play()
		end,
		Slash = function(p, items, p2)
			Animation.new({
				Track = self.Model.Animations.Swing,
				Target = self.Model.AnimationController
			}):Play()

			self:Delay(0.5)

			for _, item in pairs(items) do
				if item ~= nil then
					self.Spike(item, p, 0.5)
				end

				self:Delay(p2)
			end
		end,
		Shield = function(p, text)
			local size = self.Model.HumanoidRootPart.Size
			local clone = game.ReplicatedStorage.Assets.Effects.Misc.Shield:Clone()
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
		end
	}
end

return Animator