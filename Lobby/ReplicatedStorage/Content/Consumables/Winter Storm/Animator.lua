local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local blizzard = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Client"):WaitForChild("Blizzard")

local function lightingEffect()
	local create = Create("Atmosphere", {
		Name = "IceAtmosphere",
		Color = Color3.fromRGB(255, 255, 255),
		Decay = Color3.fromRGB(255, 255, 255),
		Density = 0.765,
		Glare = 0.3,
		Haze = 10
	})

	local create2 = Create("ColorCorrectionEffect", {
		Name = "IceColorCorrection",
		TintColor = Color3.fromRGB(229, 249, 255)
	})

	create2:AddTag("DONT_TOUCH")
	create2.Parent = Lighting

	create:AddTag("DONT_TOUCH")
	create.Parent = Lighting

	return function()
		TweenService:Create(create, TweenInfo.new(5), {
			Color = Color3.new(1, 1, 1),
			Density = 0,
			Haze = 0
		}):Play()

		TweenService:Create(create2, TweenInfo.new(5), { TintColor = Color3.new(1, 1, 1) }):Play()

		TimescaleUtilities.Delay(5, function()
			create:Destroy()
		end)
	end
end

local function winterStormEffect()
	local clone = blizzard:Clone()

	local tweenInfo = TweenInfo.new(5)
	local tweenInfo2 = TweenInfo.new(2)

	for _, effect in clone:GetChildren() do
		if effect:IsA("Beam") then
			local brightness = effect.Brightness
			effect.Brightness = 0

			TweenService:Create(effect, tweenInfo, { Brightness = brightness }):Play()
		elseif effect:IsA("ParticleEmitter") then
			local rate = effect.Rate
			effect.Rate = 0

			TweenService:Create(effect, tweenInfo, { Rate = rate }):Play()
		end
	end

	clone.Parent = workspace.Terrain

	return function()
		for _, effect in clone:GetChildren() do
			if effect:IsA("Beam") then
				TweenService:Create(effect, tweenInfo2, { Brightness = 0 }):Play()
			elseif effect:IsA("ParticleEmitter") then
				TweenService:Create(effect, tweenInfo2, { Rate = 0 }):Play()
			end
		end

		TimescaleUtilities.Delay(tweenInfo2.Time, function()
			clone:Destroy()
		end)
	end
end

return {
	OnUse = function(p)
		return TypedPromise.new(function(callback)
			print("create")

			local context = p.Context

			local v = winterStormEffect()
			local v2 = lightingEffect()

			local effectDuration = context.effectDuration
			local v3 = workspace:GetServerTimeNow() - context.started

			TimescaleUtilities.Delay(math.max(0, effectDuration - v3), function()
				print("clean up")

				v()
				v2()

				callback()
			end)
		end)
	end
}