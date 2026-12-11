local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		SpawnTroops = function(_, _)
			Animation.new({
				Track = self.Model.Animations.Spawn,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Hand.Trail.Enabled = true
			self:Delay(2)
			self.Model.Hand.Trail.Enabled = false
		end,
		Angry = function()
			self.Model.Head.Angry:Play()
		end,
		Stomp = function(duration, p)
			local clone = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition)
			clone.Orientation = Vector3.new(90, -90, 0)
			self.Model.Head.Scream:Play()

			Animation.new({
				Track = self.Model.Animations.Stomp,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.8)
			self.Model.Head.Stomp:Play()
			clone.Parent = workspace.CurrentCamera
			local vector3 = Vector3.new(p * duration, p * duration, 0.1)
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3 }
			):Play()
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ Transparency = 1 }
			):Play()

			TimescaleUtilities.Delay(duration, function()
				clone:Destroy()
			end)
		end,
		Lightning = function(data)
			Laser:Bolt({
				["Start"] = data.Start,
				Pos = data.Position,
				Color = BrickColor.new("Royal purple"),
				Transparency = 0.1,
				Size = 0.3,
				Fade = 2,
				Type = "Fade"
			})

			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://821439273"
			sound.Parent = data.Head
			sound.Volume = 1
			sound:Play()

			TimescaleUtilities.Delay(5, function()
				sound:Destroy()
			end)
		end,
		Scream = function(_)
			Animation.new({
				Track = self.Model.Animations.Scream,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Yell:Play()
		end,
		Spin = function() end
	}
end

return Animator