local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local BaseComponents = script.Parent.Parent.BaseComponents
local Components = Interfaces.Game.Components

local Hooks = Interfaces.Hooks

local Binding = require(Components.Binding)

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local Comma = require(Shared.UI.Comma)
local useReactBindings = require(Hooks.useReactBindings)

local Button = require(BaseComponents.Button)
local Container = require(BaseComponents.Container)

local createElement = React.createElement
local useEffect = React.useEffect
local useSpring = ReactFlow.useSpring

return React.memo(function(props)
	local v, v2 = useSpring({ start = 0, speed = 20, damper = 0.7 })

	useEffect(function()
		v2({ force = 5 })
	end, { props.IsLocked })

	useReactBindings(function()
		v2({ force = 5 })
	end, { props.SellValue })

	return createElement(Container, {
		Size = props.Size,
		Position = props.Position,
		CornerRadius = 4
	}, {
		uiListLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10),
			HorizontalFlex = Enum.UIFlexAlignment.Fill
		}),
		sellButton = createElement(Button, {
			Size = UDim2.fromOffset(218, 40),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			ZIndex = 2,
			Image = "rbxassetid://8429088937",
			ImageColor3 = not props.IsLocked and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(79, 79, 79),
			ImageScaleType = Enum.ScaleType.Slice,
			ImageSliceCenter = Rect.new(8, 8, 152, 32),
			TextSize = UDim2.fromScale(0.8, 0.55),
			TextPosition = v:map(function(p)
				return UDim2.fromScale(0.5, 0.5 - p)
			end),
			Text = props.SellValue:map(function(p: number)
				return `Sell:  ${Comma((math.floor(p)))}`
			end),
			TextFontWeight = "Bold",
			TextStrokeThickness = 2,
			Transparency = props.Transparency,
			Visible = props.Transparency:map(function(p): boolean
				return p < 0.99
			end),
			AutoButtonAnimate = true,
			HoverSound = "New Hover",
			HoverSizeScale = 1.1,
			DepressSizeScale = 0.9,
			SpotlightRefName = "sell",
			[React.Event.Activated] = function()
				if not props.IsLocked and props.OnSell then
					props.OnSell()
				end
			end
		}, {
			uiFlex = createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Grow })
		}),
		sellKeybindFrame = createElement(Binding, {
			Size = UDim2.fromOffset(30, 24),
			Visible = not props.IsLocked,
			Transparency = props.Transparency,
			DefaultText = "X",
			Binding = "Sell Tower",
			DisableOnGameState = true,
			Callback = function()
				if props.CanSell and props.OnSell then
					props.OnSell()
				end
			end
		}, {
			uiFlex = createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.None })
		})
	})
end, function(data, data2): boolean
	return data.Locked == data2.Locked and data.OnSell == data2.OnSell and data.CanSell == data2.CanSell
end)