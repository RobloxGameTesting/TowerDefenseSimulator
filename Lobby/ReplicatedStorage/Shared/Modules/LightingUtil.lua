local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local VignetteStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.VignetteStore)

local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local function animateVignette(data) -- 1 equivalent call inferred from this helper
	VignetteStore.setAnimationData({
		transparency = data.transparency,
		tweenInfo = data.tweenInfo,
		color = data.color
	})
end

local LightingUtil = {}

function LightingUtil.getColorCorrection()
	local colorCorrection = {}
	local create = Create("ColorCorrectionEffect")
	create.Name = "CustomColorCorrection"
	create.Parent = Lighting

	function colorCorrection.animate(_, data)
		TweenService:Create(create, data.tweenInfo, {
			Brightness = data.brightness,
			Contrast = data.contrast,
			Saturation = data.saturation,
			TintColor = data.tintColor
		}):Play()
	end

	function colorCorrection.update(_, data)
		for k, v in {
			Brightness = data.brightness,
			Contrast = data.contrast,
			Saturation = data.saturation,
			TintColor = data.tintColor
		} do
			create[k] = v
		end
	end

	function colorCorrection.destroy(_)
		create:Destroy()
	end

	return colorCorrection
end

LightingUtil.animateVignette = animateVignette

function LightingUtil.clearVignette(p)
	animateVignette({ -- inferred equivalent call
		transparency = 1,
		color = Color3.new(0, 0, 0),
		tweenInfo = p or TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	})
end

return LightingUtil