local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ElevatorSizeButton = require(script.Parent.ElevatorSizeButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)

local createElement = React.createElement
local useMemo = React.useMemo

local function CreateElevator(props)
	local v = useMemo(function()
		return Sift.Array.map(props.sizes, function(size, layoutOrder)
			return createElement(ElevatorSizeButton, {
				key = `size-{size}`,
				size = size,
				isSelected = size == props.size,
				onClick = function()
					props.onSetSize(size)
				end,
				native = { LayoutOrder = layoutOrder }
			})
		end)
	end, { props.sizes, props.size })

	return React.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.6,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.563, 0.4)
	}, {
		uIGradient = React.createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.1, 0.25),
				NumberSequenceKeypoint.new(0.3, 0),
				NumberSequenceKeypoint.new(0.7, 0),
				NumberSequenceKeypoint.new(0.9, 0.25),
				NumberSequenceKeypoint.new(1, 1)
			})
		}),
		uIStroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(197, 197, 197),
			Thickness = 2
		}, {
			uIGradient1 = React.createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0),
					NumberSequenceKeypoint.new(0.8, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}),
		create = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(43, 235, 0),
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0.5, 0.85),
			Size = UDim2.fromScale(0.333, 0.15)
		}, {
			button = React.createElement("TextButton", {
				[React.Event.MouseButton1Click] = props.onCreate,
				FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
				Text = "",
				TextColor3 = Color3.fromRGB(0, 0, 0),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 4
			}),
			uIStroke1 = React.createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2
			}),
			uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			textLabel = React.createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = "CREATE",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 24,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1.5, 0.5)
			}, {
				uIStroke2 = React.createElement("UIStroke", { Thickness = 2 })
			}),
			dropShadow = React.createElement("ImageLabel", {
				Image = "rbxassetid://18610113607",
				ImageColor3 = Color3.fromRGB(170, 255, 127),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 8, 54, 54),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 16, 1, 16),
				ZIndex = -1
			}),
			innerGlow = React.createElement("ImageLabel", {
				Image = "rbxassetid://85104292402513",
				ImageTransparency = 0.5,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2
			}, {
				uIGradient2 = React.createElement("UIGradient", {
					Rotation = -90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1)
					})
				}),
				uICorner1 = React.createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
			})
		}),
		exitButton = createElement("TextButton", {
			Text = "",
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = 6,
			Size = UDim2.fromScale(0.15, 0.15),
			Position = UDim2.fromScale(0.895, 0.104),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			Selectable = true,
			[React.Event.Activated] = props.onLeave
		}, {
			content = createElement(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 60, 60),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1)
				},
				{
					corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
					stroke = createElement("UIStroke", {
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Color3.fromRGB(168, 58, 58),
						Thickness = 2
					}),
					icon3 = createElement("ImageLabel", {
						Image = "http://www.roblox.com/asset/?id=9674219565",
						ImageColor3 = Color3.fromRGB(235, 235, 235),
						ScaleType = Enum.ScaleType.Fit,
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.545, 0.545),
						SizeConstraint = Enum.SizeConstraint.RelativeYY
					}, {
						aspectRatio = createElement("UIAspectRatioConstraint")
					})
				}
			)
		}),
		frame = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(26, 26, 26),
			BackgroundTransparency = 0.5,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.0417),
			Size = UDim2.fromScale(0.417, 0.125)
		}, {
			textLabel1 = React.createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = "Party Size",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 24,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1.5, 0.6)
			}, {
				uIStroke3 = React.createElement("UIStroke", { Thickness = 2 })
			}),
			uICorner2 = React.createElement("UICorner"),
			uIStroke4 = React.createElement("UIStroke", {
				Color = Color3.fromRGB(153, 153, 153),
				Thickness = 2
			})
		}),
		content = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.475),
			Size = UDim2.fromScale(1, 0.5)
		}, {
			uIListLayout = React.createElement("UIListLayout", {
				Padding = UDim.new(0, 32),
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			buttons = createElement(React.Fragment, {}, v)
		}),
		uIAspectRatioConstraint1 = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 2.2
		}),
		sizeConstraint = React.createElement("UISizeConstraint", { MaxSize = Vector2.new(550, 550) })
	})
end

return CreateElevator