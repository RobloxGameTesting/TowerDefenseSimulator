local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Vignette = require(ReplicatedStorage.Client.Interfaces.Game.Components.Vignette)
local VignetteStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.VignetteStore)

local createElement = React.createElement

local function render()
	local v = ReactCharm.useSignalState(VignetteStore.getState)

	local transparency, v2 = ReactFlow.useTween({ start = 1, target = 1, info = TweenInfo.new(0) })

	local color, v3 = ReactFlow.useTween({
		start = Color3.new(0, 0, 0),
		target = Color3.new(0, 0, 0),
		info = TweenInfo.new(0)
	})

	React.useEffect(function()
		local v4 = v
		v2({
			target = v4.transparency,
			info = v4.tweenInfo or TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		})

		v3({
			target = v4.color,
			info = v4.tweenInfo or TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		})
	end, { v })

	return createElement(Vignette, { transparency = transparency, color = color })
end

return function(p)
	p.setDisplayOrder(3)
	p.setIgnoreGuiInset(true)

	return createElement(render)
end