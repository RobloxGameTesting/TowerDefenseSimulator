game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

function Animator:Initialize()
	self.Executables = {
		Lightning = function(p, parent, p2)
			if self.Model.Head.Strike.IsPlaying == false then
				self.Model.Head.Strike:Play()
			end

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
				clone.Enabled = false
			end)
		end
	}
end

return Animator