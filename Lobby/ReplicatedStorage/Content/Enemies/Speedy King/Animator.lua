local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Lightning = function(p, parent, p2)
			Laser:Bolt({
				["Start"] = p.Start + parent.HumanoidRootPart.Position,
				Pos = parent.HumanoidRootPart.Position,
				Color = BrickColor.new("Medium blue"),
				Transparency = 0.1,
				Size = 0.3,
				Fade = 2,
				Type = "Fade"
			})

			local clone = ReplicatedStorage.Assets.Effects.Client.ChargedBuff:Clone()
			clone.Parent = parent
			clone.Enabled = true

			TimescaleUtilities.Delay(p2, function()
				clone:Destroy()
			end)
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Dead:Play()
		end
	}
end

return Animator