local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local memo = React.memo

local Tween = ReactFlow.Tween
local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useTween = ReactFlow.useTween

local v = memo(function(props)
	return createElement("Frame", {
		BackgroundColor3 = props.color or Color3.fromRGB(243, 243, 243),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = props.zIndex or 0,
		BackgroundTransparency = props.transparency:map(function(p)
			return p
		end)
	}, {
		corner = createElement("UICorner"),
		gradient = createElement("UIGradient", {
			Offset = React.joinBindings({ props.offset, props.value }):map(function(list)
				return Vector2.new(list[2] - 0.5 + list[1], 0)
			end),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.501, 1),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	})
end)

local v2 = memo(function(props)
	return createElement(ImageLabel, {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Image = "rbxassetid://76856872302406",
		ImageColor3 = props.color or Color3.fromRGB(255, 21, 21),
		Size = UDim2.fromScale(1, 1),
		ZIndex = props.zIndex or 2
	}, {
		corner = createElement("UICorner"),
		gradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.501, 1),
				NumberSequenceKeypoint.new(1, 1)
			}),
			Offset = props.value:map(function(p)
				return Vector2.new(p - 0.5, 0)
			end),
			Enabled = props.value:map(function(p): boolean
				return p ~= 1
			end)
		})
	})
end)

return (memo(function(props)
	local v3, v4 = useBinding(props.health)
	local v5, v6 = useBinding(0)
	local v7, v8 = useBinding(props.health)

	local v9, v10 = useTween({
		start = props.health,
		target = props.health,
		info = TweenInfo.new(0.2)
	})

	local v11, v12 = useTween({
		start = props.shield or 0,
		target = props.shield or 0,
		info = TweenInfo.new(0.2)
	})

	local v13, v14 = useGroupAnimation({
		offset = useSequenceAnimation({
			{
				timestamp = 0,
				offset = Tween({ start = 0, target = 1, info = TweenInfo.new(0) }),
				transparency = Tween({ start = 0, target = 1, info = TweenInfo.new(0.3) })
			},
			{
				timestamp = 0.166,
				offset = Tween({ start = 1, target = 0, info = TweenInfo.new(0.166) })
			}
		})
	}, { offset = 1, transparency = 0 })

	useEffect(function()
		if props.health < v3:getValue() then
			local v15 = v3:getValue() - props.health
			local v16 = props.health - props.maxHealth > 0

			if props.health <= 0 and props.fatalHealthSound then
				props.fatalHealthSound()
			end

			if not v16 then
				if v15 / props.maxHealth >= 0.25 then
					if props.mediumHealthSound then
						props.mediumHealthSound()
					end
				elseif props.lowHealthSound then
					props.lowHealthSound()
				end
			end
		elseif props.health > v3:getValue() and props.healHealthSound then
			props.healHealthSound()
		end

		v8(v3:getValue())
		v4(props.health)
		local target

		if props.invincible then
			target = props.maxHealth
		else
			target = props.health
		end

		v10({ target = target })

		v14("offset")
	end, { props.health, props.invincible })

	useEffect(function()
		local target = props.health - props.maxHealth

		if target < v5:getValue() and target > 0 and props.shieldDamageSound then
			props.shieldDamageSound()
		end

		v6(target)
		v12({ target = target })
	end, { props.health, props.maxHealth })

	local v15 = {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		Position = props.position or UDim2.fromScale(0.5, 0.1),
		Size = props.size or UDim2.fromOffset(480, 32),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.2
	}

	local children = {
		health = createElement(v2, {
			value = v9:map(function(p)
				return p / props.maxHealth
			end),
			color = props.color
		}),
		shield = createElement(v2, {
			value = v11:map(function(p)
				return p / props.maxHealth
			end),
			color = props.shieldColor,
			zIndex = 3
		}),
		lag1 = createElement(v, {
			value = v9:map(function(p)
				return p / props.maxHealth
			end),
			transparency = v13.transparency,
			color = Color3.fromRGB(251, 207, 119),
			offset = React.joinBindings({ v7, v9, v13.offset }):map(function(list)
				return (list[1] - list[2]) / props.maxHealth / 2 * list[3]
			end),
			zIndex = 1
		}),
		lag2 = createElement(v, {
			color = Color3.fromRGB(255, 255, 255),
			value = v9:map(function(p)
				return p / props.maxHealth
			end),
			transparency = v13.transparency,
			offset = React.joinBindings({ v7, v9, v13.offset }):map(function(list)
				return (list[1] - list[2]) / props.maxHealth * list[3]
			end),
			zIndex = 0
		}),
		progress = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.9, 0.6),
			Text = v9:map(function(p)
				if props.invincible then
					return "∞"
				end

				if props.percentage then
					return `{math.round(p / props.maxHealth * 100)}%`
				end

				p = props.shield and p + props.shield or p
				return `{math.floor(p)} / {props.maxHealth}`
			end),
			TextScaled = true,
			ZIndex = 3,
			StrokeThickness = 2,
			StrokeTransparency = 0.5,
			FontWeight = "Bold"
		}),
		icon = 0,
		title = 0,
		corner = 0,
		stroke = 0
	}
	local icon

	if not props.disableIcon then
		icon = createElement(ImageLabel, {
			Image = `rbxassetid://{props.icon or 71379714293602}`,
			ImageColor3 = Color3.new(0, 0, 0),
			ImageTransparency = 0.6,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.625, 0.625),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			Position = UDim2.fromScale(0.033, 0.5),
			ZIndex = 4
		})
	end

	children.icon = icon

	children.title = createElement(TextLabel, {
		Position = UDim2.new(0.5, 0, 0, -8),
		Size = UDim2.fromScale(0.9, 0.6),
		AnchorPoint = Vector2.new(0.5, 1),
		FontWeight = "SemiBold",
		Text = props.title or "Base Health",
		TextScaled = true,
		ZIndex = 3,
		StrokeThickness = 2,
		StrokeTransparency = 0.25
	})

	children.corner = createElement("UICorner")
	children.stroke = createElement("UIStroke", {
		Color = Color3.fromRGB(39, 39, 39),
		Thickness = 2
	})
	return createElement("Frame", v15, children)
end))