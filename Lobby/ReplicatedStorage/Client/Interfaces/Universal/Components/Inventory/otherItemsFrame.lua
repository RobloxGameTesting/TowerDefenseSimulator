local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(script.Parent.Button)
local React = require(ReplicatedStorage.Shared.UI.React)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement
return (React.memo(function(props)
	local v = not useMediaQuery("medium")

	return createElement("Frame", {
		Visible = props.Visible,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5)
	}, {
		holder = createElement("Frame", {
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 0.4,
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(0.57, 0.907106)
		}, {
			uIGradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.15, 0.25),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.852474, 0.256831),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			children = createElement(React.Fragment, nil, props.children),
			disclaimer = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.SemiBold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.5, 0.0220481),
				Size = UDim2.fromScale(0.81, 0.0527991),
				Text = "Open and receive one of the following",
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true,
				TextYAlignment = Enum.TextYAlignment.Top
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 2 }),
				frame = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BackgroundTransparency = 0.5,
					BorderColor3 = Color3.new(),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 1.1),
					Size = UDim2.fromScale(1, 0.08)
				})
			}),
			uIStroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Thickness = 4
			}, {
				uIGradient = createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.15, 0.25),
						NumberSequenceKeypoint.new(0.5, 0),
						NumberSequenceKeypoint.new(0.75, 0.25),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			}),
			buttons = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundTransparency = 1,
				Position = v and UDim2.fromScale(0.5, 1) or UDim2.fromScale(0.5, 1.1),
				Size = v and UDim2.fromOffset(50, 70) or UDim2.fromScale(0.5, 0.08),
				ZIndex = 999
			}, {
				uIListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0.05, 0),
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center
				}),
				returnButton = createElement(Button, {
					textSize = 30,
					padding = { left = UDim.new(0, 60), right = UDim.new(0, 60) },
					text = "Return",
					color = Color3.fromRGB(169, 169, 169),
					onClick = function()
						props.onReturn()
					end
				})
			})
		})
	})
end))