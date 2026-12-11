local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local BaseComponents = script.Parent.Parent.BaseComponents

local Hooks = Interfaces.Hooks

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local Comma = require(Shared.UI.Comma)

local useReactBindings = require(Hooks.useReactBindings)

local Container = require(BaseComponents.Container)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef

local useSpring = ReactFlow.useSpring
local useTween = ReactFlow.useTween

local memo = React.memo(function(p)
	local v, v2 = useSpring({ start = 0, speed = 18, damper = 0.7 })

	useReactBindings(function(_)
		v2({ force = 15 })
	end, { p.Level })

	return createElement(TextLabel, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = v:map(function(p2)
			return UDim2.new(0.5 + p2 / 6, 0, 0, 6)
		end),
		AnchorPoint = Vector2.new(0.5, 0),
		Text = p.Level:map(function(p2)
			return `Level: {p2}`
		end),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = v:map(function(p2)
			return Color3.new(1, 1, 1):Lerp(Color3.new(0, 1, 0), p2)
		end),
		FontWeight = "SemiBold",
		StrokeThickness = 3,
		Transparency = p.Transparency
	})
end, function(_, _): boolean
	return true
end)

local memo2 = React.memo(function(p)
	local v, v2 = useSpring({ start = 0, speed = 15, damper = 0.7 })

	useReactBindings(function()
		v2({ force = 20 })
	end, { p.Cost })

	return createElement(TextLabel, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = v:map(function(p2)
			return UDim2.new(0.5 + p2 / 10, 0, 0, 28)
		end),
		AnchorPoint = Vector2.new(0.5, 0),
		Text = p.Cost:map(function(p2)
			return `Cost: ${Comma(p2)}`
		end),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = v:map(function(p2)
			return Color3.new(1, 1, 1):Lerp(Color3.new(0, 1, 0), p2)
		end),
		FontWeight = "SemiBold",
		StrokeThickness = 3,
		Transparency = p.Transparency
	})
end, function(_, _): boolean
	return true
end)

local memo3 = React.memo(function(props)
	local v, v2 = useTween({
		start = 0,
		info = TweenInfo.new(0.3, Enum.EasingStyle.Cubic)
	})

	local v3, v4 = useSpring({ start = 0, speed = 15, damper = 0.7 })

	useReactBindings(function(target)
		v2({ target = target })
		v4({ force = 15 })
	end, { props.Total })

	return createElement(Container, {}, {
		totalTitle = createElement(TextLabel, {
			Size = UDim2.new(1, -16, 0, 16),
			Position = UDim2.new(0.5, 0, 0, 6),
			AnchorPoint = Vector2.new(0.5, 0),
			Text = props.Title,
			TextXAlignment = Enum.TextXAlignment.Right,
			FontWeight = "SemiBold",
			StrokeThickness = 3,
			Transparency = props.Transparency
		}),
		totalValueText = createElement(TextLabel, {
			Size = UDim2.new(1, -16, 0, 16),
			Position = v3:map(function(p)
				return UDim2.new(0.5 - p / 30, 0, 0, 28)
			end),
			AnchorPoint = Vector2.new(0.5, 0),
			Text = v:map(function(p)
				return (props.Prefix or "") .. Comma((math.floor(p)))
			end),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = v3:map(function(p)
				return props.Color:Lerp(Color3.new(1, 1, 1), p * 1.7)
			end),
			FontWeight = "SemiBold",
			StrokeThickness = 3,
			Transparency = props.Transparency
		})
	})
end, function(_, _): boolean
	return true
end)

local memo4 = React.memo(function(p)
	local v, v2 = useTween({
		start = 0,
		info = TweenInfo.new(0.3, Enum.EasingStyle.Cubic)
	})

	local v3, v4 = useSpring({ start = 0, speed = 15, damper = 0.7 })

	useReactBindings(function(target)
		v2({ target = target })
		v4({ force = 15 })
	end, { p.Cash })

	return createElement(Container, {}, {
		cashTitle = createElement(TextLabel, {
			Size = UDim2.new(1, -16, 0, 16),
			Position = UDim2.new(0.5, 0, 0, 50),
			AnchorPoint = Vector2.new(0.5, 0),
			Text = "Total Cash:",
			TextXAlignment = Enum.TextXAlignment.Left,
			FontWeight = "SemiBold",
			StrokeThickness = 3,
			Transparency = p.Transparency
		}),
		cashValueText = createElement(TextLabel, {
			Size = UDim2.new(1, -16, 0, 16),
			Position = v3:map(function(p2)
				return UDim2.new(0.5 - p2 / 30, 0, 0, 50)
			end),
			AnchorPoint = Vector2.new(0.5, 0),
			Text = v:map(function(p2)
				return `${Comma((math.floor(p2)))}`
			end),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = v3:map(function(p2)
				return Color3.fromRGB(105, 230, 95):Lerp(Color3.new(1, 1, 1), p2 * 1.7)
			end),
			FontWeight = "SemiBold",
			StrokeThickness = 3,
			Transparency = p.Transparency
		})
	})
end, function(_, _): boolean
	return true
end)

return function(props)
	return createElement(Container, {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		CornerRadius = props.CornerRadius,
		StrokeColor = Color3.fromRGB(165, 165, 165),
		StrokeThickness = 1,
		Transparency = props.Transparency
	}, {
		levelText = createElement(memo, {
			Transparency = props.Transparency,
			Level = props.Stats:map(function(p)
				return p.Level
			end)
		}),
		costText = createElement(memo2, {
			Transparency = props.Transparency,
			Cost = props.Stats:map(function(p)
				return p.TotalCost
			end)
		}),
		damageText = not props.CashOnly and createElement(memo3, {
			Title = "Total Damage:",
			Color = Color3.fromRGB(248, 89, 89),
			Transparency = props.Transparency,
			Total = props.Stats:map(function(p)
				return p.TotalDamage
			end)
		}),
		cashOnlyText = props.CashOnly and createElement(memo3, {
			Title = "Total Cash:",
			Prefix = "$",
			Color = Color3.fromRGB(105, 230, 95),
			Transparency = props.Transparency,
			Total = props.Stats:map(function(p)
				return p.TotalCash or 0
			end)
		}),
		cashText = props.ShowTotalCash and createElement(memo4, {
			Transparency = props.Transparency,
			Cash = props.Stats:map(function(p)
				return p.TotalCash or 0
			end)
		})
	})
end