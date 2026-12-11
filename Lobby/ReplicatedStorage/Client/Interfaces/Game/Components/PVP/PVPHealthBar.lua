local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
require(ReplicatedStorage.Client.Interfaces.Hooks.useGameRule)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useMemo = React.useMemo
local memo = React.memo

local Tween = ReactFlow.Tween
local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useTween = ReactFlow.useTween

local color = Color3.fromRGB(255, 71, 71)
local color2 = Color3.fromRGB(0, 170, 255)

local function modify(p: number, reverse: number) -- 2 equivalent calls inferred from this helper
	if reverse then
		return p
	end

	return 1 - p
end

local v = memo(function(props)
	local reverse = props.reverse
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
			Rotation = reverse and 0 or 180,
			Offset = React.joinBindings({ props.offset, props.value }):map(function(list)
				return Vector2.new(modify(list[2], reverse) - 0.5 + modify(list[1], reverse), 0) -- inferred equivalent call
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
	local reverse = props.reverse

	return createElement(ImageLabel, {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = `rbxassetid://{reverse and 138385766671386 or 115301677974683}`,
		ImageColor3 = props.color or Color3.fromRGB(255, 21, 21),
		SliceCenter = Rect.new(8, 8, reverse and 56 or 64, 56),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.fromScale(1, 1),
		ZIndex = props.zIndex or 2
	}, {
		gradient = createElement("UIGradient", {
			Rotation = reverse and 0 or 180,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.501, 1),
				NumberSequenceKeypoint.new(1, 1)
			}),
			Offset = props.value:map(function(p)
				return Vector2.new((reverse and p or 1 - p) - 0.5, 0)
			end),
			Enabled = props.value:map(function(p): boolean
				return p ~= 1
			end)
		})
	})
end)

local v3 = memo(function(props)
	local modifier = props.modifier
	local amount = props.amount

	local header = Enum2.Modifier.ToString(modifier) or "Aggro"
	local icon = Icons[header]

	local name = useMemo(function()
		return HttpService:GenerateGUID(false)
	end, {})

	return createElement(ImageLabel, {
		Size = UDim2.fromScale(1, 1),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		Image = icon
	}, {
		tooltip = createElement(Tooltip, {
			Name = name,
			Header = header,
			Subject = `{header} Modifier`
		}),
		corner = createElement("UICorner"),
		count = amount and createElement("TextLabel", {
			Size = UDim2.fromScale(1, 0.5),
			Position = UDim2.fromScale(0.5, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Text = `x{amount}`,
			Font = Enum.Font.GothamBlack,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true
		}, {
			TextSize = createElement("UITextSizeConstraint", { MaxTextSize = 30, MinTextSize = 1 }),
			Stroke = createElement("UIStroke", {
				Thickness = 2,
				LineJoinMode = Enum.LineJoinMode.Round,
				Transparency = 0.5,
				Color = Color3.new(0, 0, 0)
			})
		})
	})
end)

return (memo(function(props)
	local v4, v5 = useBinding(props.leftHealth)
	local v6, v7 = useBinding(props.rightHealth)

	local v8, v9 = useBinding(props.leftHealth)
	local v10, v11 = useBinding(props.rightHealth)

	local v12, v13 = useBinding(0)
	local v14, v15 = useBinding(0)

	local v16, v17 = useTween({ start = 0, target = 0, info = TweenInfo.new(0.2) })

	local v18, v19 = useTween({ start = 0, target = 0, info = TweenInfo.new(0.2) })

	local leftInvincible = props.leftInvincible
	local rightInvincible = props.rightInvincible

	local v20, v21 = useTween({
		start = props.leftHealth,
		target = props.leftHealth,
		info = TweenInfo.new(0.2)
	})

	local v22, v23 = useTween({
		start = props.rightHealth,
		target = props.rightHealth,
		info = TweenInfo.new(0.2)
	})

	local v24, v25 = useGroupAnimation({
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

	local v26, v27 = useGroupAnimation({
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
		local target = props.leftHealth - props.leftMaxHealth

		if target < v12:getValue() and target > 0 and props.shieldDamageSound then
			props.shieldDamageSound()
		end

		v13(target)
		v17({ target = target })
	end, { props.leftHealth, props.leftMaxHealth })

	useEffect(function()
		local target = props.rightHealth - props.rightMaxHealth

		if target < v14:getValue() and target > 0 and props.shieldDamageSound then
			props.shieldDamageSound()
		end

		v15(target)
		v19({ target = target })
	end, { props.leftHealth, props.leftMaxHealth })

	useEffect(function()
		if props.leftHealth < v4:getValue() then
			local v28 = v4:getValue() - props.leftHealth
			local v29 = props.leftHealth - props.leftMaxHealth > 0

			if props.leftHealth <= 0 and props.fatalHealthSound then
				props.fatalHealthSound()
			end

			if not v29 then
				if v28 / props.leftMaxHealth >= 0.25 then
					if props.mediumHealthSound then
						props.mediumHealthSound()
					end
				elseif props.lowHealthSound then
					props.lowHealthSound()
				end
			end
		elseif props.leftHealth > v4:getValue() and props.healHealthSound then
			props.healHealthSound()
		end

		v9(v4:getValue())
		v5(props.leftHealth)
		v21({ target = props.leftHealth })

		v25("offset")
	end, { props.leftHealth })

	useEffect(function()
		if props.rightHealth < v6:getValue() then
			local v28 = v6:getValue() - props.rightHealth
			local v29 = props.rightHealth - props.rightMaxHealth > 0

			if props.rightHealth <= 0 and props.fatalHealthSound then
				props.fatalHealthSound()
			end

			if not v29 then
				if v28 / props.rightMaxHealth >= 0.25 then
					if props.mediumHealthSound then
						props.mediumHealthSound()
					end
				elseif props.lowHealthSound then
					props.lowHealthSound()
				end
			end
		elseif props.rightHealth > v6:getValue() and props.healHealthSound then
			props.healHealthSound()
		end

		v11(v4:getValue())
		v7(props.rightHealth)
		v23({ target = props.rightHealth })

		v27("offset")
	end, { props.rightHealth })

	return createElement("Frame", {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		Position = props.position or UDim2.fromScale(0.5, 0.5),
		Size = props.size or UDim2.fromOffset(480, 32),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.2
	}, {
		leftHealth = createElement(
			"Frame",
			{
				Size = UDim2.fromScale(0.5, 1),
				AnchorPoint = Vector2.new(0, 0),
				Position = UDim2.fromScale(0, 0),
				BackgroundTransparency = 1
			},
			{
				shield = createElement(v2, {
					value = v16:map(function(p)
						return p / props.leftMaxHealth
					end),
					color = Color3.fromRGB(66, 255, 239),
					zIndex = 10
				}),
				health = createElement(v2, {
					value = v20:map(function(p)
						return p / props.leftMaxHealth
					end),
					color = color
				}),
				lag1 = createElement(v, {
					value = v20:map(function(p)
						return p / props.leftMaxHealth
					end),
					transparency = v24.transparency,
					color = Color3.fromRGB(251, 207, 119),
					offset = React.joinBindings({ v8, v20, v24.offset }):map(function(list)
						return (list[1] - list[2]) / props.leftMaxHealth / 2 * list[3]
					end),
					zIndex = 1
				}),
				lag2 = createElement(v, {
					color = Color3.fromRGB(255, 255, 255),
					value = v20:map(function(p)
						return p / props.leftMaxHealth
					end),
					transparency = v24.transparency,
					offset = React.joinBindings({ v8, v20, v24.offset }):map(function(list)
						return (list[1] - list[2]) / props.leftMaxHealth * list[3]
					end),
					zIndex = 0
				})
			}
		),
		rightHealth = createElement(
			"Frame",
			{
				Size = UDim2.fromScale(0.5, 1),
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				BackgroundTransparency = 1
			},
			{
				health = createElement(v2, {
					reverse = true,
					value = v22:map(function(p)
						return p / props.rightMaxHealth
					end),
					color = color2
				}),
				shield = createElement(v2, {
					value = v18:map(function(p)
						return p / props.rightMaxHealth
					end),
					color = Color3.fromRGB(66, 255, 239),
					zIndex = 10
				}),
				lag1 = createElement(v, {
					reverse = true,
					value = v22:map(function(p)
						return p / props.rightMaxHealth
					end),
					transparency = v26.transparency,
					color = Color3.fromRGB(251, 207, 119),
					offset = React.joinBindings({ v10, v22, v26.offset }):map(function(list)
						return (list[1] - list[2]) / props.rightMaxHealth / 2 * list[3]
					end),
					zIndex = 1
				}),
				lag2 = createElement(v, {
					color = Color3.fromRGB(255, 255, 255),
					value = v22:map(function(p)
						return p / props.rightMaxHealth
					end),
					transparency = v26.transparency,
					offset = React.joinBindings({ v10, v22, v26.offset }):map(function(list)
						return (list[1] - list[2]) / props.rightMaxHealth * list[3]
					end),
					zIndex = 0
				})
			}
		),
		leftProgress = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.95, 0.6),
			Text = v20:map(function(p)
				if leftInvincible then
					return "∞"
				end

				return `{math.floor(p)} / {props.leftMaxHealth}`
			end),
			TextScaled = true,
			ZIndex = 3,
			StrokeThickness = 2,
			StrokeTransparency = 0.5,
			FontWeight = "Bold",
			TextXAlignment = Enum.TextXAlignment.Left
		}),
		rightProgress = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.95, 0.6),
			Text = v22:map(function(p)
				if rightInvincible then
					return "∞"
				end

				return `{math.floor(p)} / {props.rightMaxHealth}`
			end),
			TextScaled = true,
			ZIndex = 3,
			StrokeThickness = 2,
			StrokeTransparency = 0.5,
			FontWeight = "Bold",
			TextXAlignment = Enum.TextXAlignment.Right
		}),
		icon = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(24, 24),
			ZIndex = 2,
			Image = "rbxassetid://7245682360",
			ImageColor3 = Color3.new(),
			ImageTransparency = 0.5,
			ScaleType = Enum.ScaleType.Fit
		}),
		title = createElement(TextLabel, {
			Position = UDim2.new(0.5, 0, 0, -8),
			Size = UDim2.fromScale(0.9, 0.6),
			AnchorPoint = Vector2.new(0.5, 1),
			FontWeight = "SemiBold",
			Text = "Base Health",
			TextScaled = true,
			ZIndex = 3,
			StrokeThickness = 2,
			StrokeTransparency = 0.25
		}),
		modifiers = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0, 0),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 1, 5),
				Size = UDim2.new(1, 0, 0, 30)
			},
			{
				modifierList = createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 8)
				}),
				content = createElement(
					React.Fragment,
					{},
					tbl.reduce(props.modifiers or {}, function(p, p2, layoutOrder)
						p[tostring(layoutOrder)] = createElement(v3, {
							LayoutOrder = layoutOrder,
							modifier = p2.modifier,
							amount = p2.amount
						})

						return p
					end, {})
				)
			}
		),
		corner = createElement("UICorner"),
		stroke = createElement("UIStroke", { Color = Color3.fromRGB(39, 39, 39), Thickness = 2 })
	})
end))