game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

function Animator:Initialize()
	local v = true
	self.Executables = {
		Slash = function()
			local v2

			if v then
				Animation.new({
					Track = self.Model.Animations.RClaw,
					Target = self.Model.AnimationController
				}):Play()
				v2 = 1
			else
				Animation.new({
					Track = self.Model.Animations.LClaw,
					Target = self.Model.AnimationController
				}):Play()
				v2 = -1
			end

			self:Delay(0.1)
			self.Model.Head.Slash:Play()

			local clone = ReplicatedStorage.Effects.SlashTrail:Clone()
			clone.CFrame = self.Model.HumanoidRootPart.CFrame * CFrame.new(0, 0, -4) * CFrame.Angles(0, math.rad(v2 * -90), (math.rad(v2 * 35)))
			clone.Parent = self.Model

			local cframe = clone.CFrame * CFrame.Angles(0, math.rad(v2 * 180), 0)
			TweenService:Create(
				clone,
				TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = cframe }
			):Play()

			TimescaleUtilities.Delay(0.525, function()
				clone:Destroy()
			end)

			v = not v
		end,
		Rage = function()
			Animation.new({
				Track = self.Model.Animations.Eat,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Beehive.Transparency = 0
			self.Model.Beehive.Monch.Enabled = true
			self.Model.Head.Eat:Play()
			self:Delay(2.25)
			self.Model.Beehive.Transparency = 1
			self.Model.Beehive.Monch.Enabled = false
		end
	}
end

return Animator