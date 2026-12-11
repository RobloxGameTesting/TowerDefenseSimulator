local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlackOut = require(ReplicatedStorage.Client.Interfaces.Stores.Game.BlackOut)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement

local function render()
	local v = ReactCharm.useSignalState(BlackOut.getState)

	local backgroundTransparency, v2 = ReactFlow.useTween({
		info = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		start = 1,
		target = 1
	})

	React.useEffect(function()
		v2({
			target = v.enabled and 0 or 1
		})
	end, { v })

	return createElement("Frame", {
		BackgroundTransparency = backgroundTransparency,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5)
	})
end

return function(p)
	p.setDisplayOrder(999999998)

	return createElement(render)
end