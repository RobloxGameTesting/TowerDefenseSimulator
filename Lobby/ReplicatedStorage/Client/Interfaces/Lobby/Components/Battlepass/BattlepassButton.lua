local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local Event = React.Event
local Spring = ReactFlow.Spring

local useBinding = React.useBinding
local useState = React.useState
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local createElement = React.createElement
return (React.memo(function(props)
	local text = props.text or ""
	local background = props.background or 109738632953931
	local transparency = props.transparency or useBinding(0)

	local icon = props.icon
	local clicked = props.clicked

	local state, setState = useState(false)
	local v, v2 = useGroupAnimation({
		pressing = useAnimation({
			scale = Spring({ target = 0.95, speed = 30, damper = 0.6 })
		}),
		hovering = useAnimation({
			scale = Spring({ target = 1.05, speed = 30, damper = 0.6 })
		}),
		idle = useAnimation({
			scale = Spring({ target = 1, speed = 30, damper = 0.6 })
		})
	}, { scale = 1 })

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.fromScale(0.905, 0.364),
		Size = props.Size or UDim2.fromScale(0.159, 0.0821),
		ZIndex = props.ZIndex or 2,
		LayoutOrder = props.LayoutOrder or 1,
		BackgroundTransparency = 1
	}, {
		button = createElement("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = v.scale:map(function(p)
				return UDim2.fromScale(p, p)
			end),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.999,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			ScaleType = Enum.ScaleType.Fit,
			[Event.MouseButton1Down] = function()
				if state then
					v2("pressing")
				end
			end,
			[Event.MouseButton1Up] = function()
				if state then
					v2("hovering")
				else
					v2("idle")
				end

				if state and clicked then
					clicked()
				end
			end,
			[Event.MouseEnter] = function()
				setState(true)
				v2("hovering")
			end,
			[Event.MouseLeave] = function()
				setState(false)
				v2("idle")
			end
		}, {
			scale = createElement("UIScale", { Scale = v.scale }),
			bG = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0.999,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Image = `rbxassetid://{background}`,
				ImageTransparency = transparency,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1.21, 1.68),
				ZIndex = 1
			}),
			content = createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 2
			}, {
				listLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0.01, 0)
				}),
				text = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.999,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.ExtraBold,
						Enum.FontStyle.Normal
					),
					Position = UDim2.fromScale(0.5, 0.506),
					Size = UDim2.fromScale(icon and 0 or 0.9, 0.474),
					AutomaticSize = Enum.AutomaticSize.X,
					Text = text,
					TextTransparency = transparency,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,
					LayoutOrder = 2
				}),
				icon = icon and createElement(ImageLabel, {
					Image = `rbxassetid://{icon}`,
					ImageTransparency = transparency,
					Size = UDim2.fromScale(0.8, 0.8),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(1, 0.5),
					LayoutOrder = 1,
					BackgroundTransparency = 1
				}, {
					aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
				}) or nil
			})
		})
	})
end))