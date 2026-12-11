local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		Explode = function(radius, worldPosition)
			EffectsController.Explosion({
				["Position"] = worldPosition,
				Radius = radius,
				Color = BrickColor.new("Medium blue"),
				Sound = "",
				Material = Enum.Material.Neon,
				Particles = false,
				Visible = true,
				Type = "Sphere"
			})

			local attachment = Instance.new("Attachment")
			attachment.Parent = workspace.Terrain
			attachment.WorldPosition = worldPosition

			local pointLight = Instance.new("PointLight")
			pointLight.Parent = attachment
			pointLight.Brightness = 8
			pointLight.Range = radius * 1.5
			pointLight.Color = Color3.fromRGB(147, 245, 255)

			TweenService:Create(
				pointLight,
				TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
				{ TweenService:Create(
						pointLight,
						TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
						{ Brightness = 0 }
					):Play() }
			):Play()

			TimescaleUtilities.Delay(2, function()
				attachment:Destroy()
			end)
		end
	}
end

return Animator