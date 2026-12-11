local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
require(ReplicatedStorage.Client.Modules.Laser)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local random = Random.new()

	self.Executables = {
		SpawnTroops = function(_, _)
			Animation.new({
				Track = self.Model.Animations.Call,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Death:Play()
		end,
		Crystal = function(position)
			local clone = ReplicatedStorage.Assets.Effects.Mob.GoldSpike:Clone()

			clone:PivotTo(CFrame.new(position) * CFrame.Angles(0, random:NextNumber(0, 6.283185307179586), 0))

			clone.Ice.Transparency = 1
			clone.Ice2.Transparency = 1

			local size = clone.Ice.Size
			clone.Ice.Size = Vector3.new(0, 0, 0)

			local size2 = clone.Ice2.Size
			clone.Ice2.Size = Vector3.new(0, 0, 0)

			clone.Parent = workspace.Trash

			TweenService:Create(
				clone.Ice,
				TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 0, Size = size }
			):Play()
			TweenService:Create(
				clone.Ice2,
				TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 0, Size = size2 }
			):Play()

			clone.Ice.Exp:Play()

			TimescaleUtilities.Delay(2, function()
				TweenService:Create(
					clone.Ice,
					TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
					{ Transparency = 1 }
				):Play()

				TweenService:Create(
					clone.Ice2,
					TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
					{ Transparency = 1 }
				):Play()
			end)

			TimescaleUtilities.Delay(3, function()
				clone:Destroy()
			end)
		end,
		Slam = function()
			Animation.new({
				Track = self.Model.Animations.Smash,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Death:Play()
			TimescaleUtilities.Delay(1, function()
				self.Model.Head.SwordLunge:Play()
			end)
		end,
		Fist = function(position, duration)
			local clone = ReplicatedStorage.Assets.Effects.Mob.Fist:Clone()
			clone.CFrame = CFrame.new(position + Vector3.new(0, 30, 0)) * CFrame.Angles(0, random:NextNumber(0, 6.283185307179586), 0)
			clone.Transparency = 1
			clone.Parent = workspace.Trash

			TweenService:Create(
				clone,
				TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 0 }
			):Play()

			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Position = position }
			):Play()

			TimescaleUtilities.Delay(duration, function()
				EffectsController.Explosion({
					["Position"] = position,
					Radius = 5,
					Color = BrickColor.new("Bright yellow"),
					Sound = 12222084,
					Material = Enum.Material.Granite,
					Particles = false,
					Visible = true
				})
			end)

			TimescaleUtilities.Delay(duration + 1, function()
				TweenService:Create(
					clone,
					TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
					{ Transparency = 1 }
				):Play()
			end)

			TimescaleUtilities.Delay(duration + 2, function()
				clone:Destroy()
			end)
		end
	}
end

return Animator