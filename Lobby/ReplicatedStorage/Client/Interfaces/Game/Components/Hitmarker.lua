local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

local v = { 10, -10 }

return function(_)
	local scale, v2 = ReactFlow.useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		start = 0,
		target = 1.8
	})

	v2({})

	local imageTransparency, v3 = ReactFlow.useTween({
		info = TweenInfo.new(0.3),
		start = 0,
		target = 1
	})

	useEffect(function()
		task.delay(0.05, function()
			v3({})
		end)
	end, {})

	local rotation = useBinding(v[math.random(1, #v)])

	return createElement("ImageLabel", {
		Image = "rbxassetid://127658574791295",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(30, 30),
		ImageTransparency = imageTransparency,
		Rotation = rotation
	}, {
		uIScale = createElement("UIScale", { Scale = scale })
	})
end