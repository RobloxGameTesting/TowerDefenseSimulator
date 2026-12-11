local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local memo = React.memo

local useSpring = ReactFlow.useSpring
local useTween = ReactFlow.useTween
local useEffect = React.useEffect

local function bar(props)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(1, 1),
		ZIndex = props.zIndex or 2
	}, {
		uICorner = createElement("UICorner"),
		uIGradient = createElement("UIGradient", {
			Rotation = props.reversed and 180 or 0,
			Offset = props.mappedValue,
			Color = props.color or ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(156, 42, 255)),
				ColorSequenceKeypoint.new(0.32, Color3.fromRGB(217, 0, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1))
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.501, 1),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	})
end

local function EnemyHealthBar(props)
	local v = props.health / props.maxHealth
	local v2

	if props.reversed then
		v2 = 0.5 - v
	else
		v2 = v + -0.5
	end

	local v3, v4 = useTween({
		target = v2,
		start = v2,
		info = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	})

	useEffect(function()
		v4({ target = v2 })
	end, { v2 })

	local mapped = v3:map(function(p)
		return Vector2.new(p, 0)
	end)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
		BackgroundTransparency = 1
	}, {
		delayBar = createElement(bar, {
			mappedValue = mapped,
			reversed = props.reversed,
			color = props.delayBarColor1,
			zIndex = 1
		}),
		bar = createElement(bar, {
			mappedValue = Vector2.new(v2, 0),
			reversed = props.reversed,
			color = props.color,
			zIndex = 2
		})
	})
end

return memo(EnemyHealthBar)