local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Lighting = {}

function Lighting.init(_)
	Lighting.Lighting = {
		oldClockTime = game.Lighting.ClockTime,
		oldAtmosphere = {
			Density = game.Lighting.Atmosphere.Density,
			Color = game.Lighting.Atmosphere.Color
		}
	}
end

function Lighting.run(_)
	TweenService:Create(
		game.Lighting.Atmosphere,
		TweenInfo.new(10, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
		{ Density = 0.55, Color = Color3.fromRGB(209, 24, 255) }
	):Play()
end

function Lighting.cleanup(_)
	TweenService:Create(game.Lighting.Atmosphere, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
		Density = Lighting.Lighting.oldAtmosphere.Density,
		Color = Lighting.Lighting.oldAtmosphere.Color
	}):Play()
end

return Lighting