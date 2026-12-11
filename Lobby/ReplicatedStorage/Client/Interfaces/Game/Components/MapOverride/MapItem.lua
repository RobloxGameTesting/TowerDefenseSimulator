local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

return function(props)
	local offset, v = useSpring(Vector2.yAxis, 1, 20, true)

	local position, v2 = useSpring(UDim2.fromScale(0.5, 1.5), 1, 20, true)
	local size, v3 = useSpring(UDim2.fromScale(1, 1), 1, 20, true)
	local cornerRadius, v4 = useSpring(UDim.new(0, 4), 1, 20, true)

	return createElement("ImageButton", {
		Image = "rbxassetid://11125481434",
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(85, 170, 255),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Size = UDim2.fromOffset(96, 96),
		LayoutOrder = props.LayoutOrder,
		[React.Event.MouseEnter] = function()
			v(-Vector2.yAxis)
			v2(UDim2.fromScale(0.5, 0.5))
			v3(UDim2.new(1, 10, 1, 10))
			v4(UDim.new(0, 13))
		end,
		[React.Event.MouseLeave] = function()
			v(Vector2.yAxis)
			v2(UDim2.fromScale(0.5, 1.5))
			v3(UDim2.fromScale(1, 1))
			v4(UDim.new(0, 4))
		end
	}, {
		icon = createElement("ImageButton", {
			Image = props.Icon,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(85, 170, 255),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = size
		}, {
			corner = createElement("UICorner", { CornerRadius = cornerRadius })
		}),
		stroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(255, 255, 255)
		}),
		bG = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.3,
				Size = UDim2.fromOffset(100, 100),
				ZIndex = 3
			},
			{
				createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
				createElement("UIGradient", {
					Offset = offset,
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(1, 0)
					})
				}),
				mapName = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = props.Title,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14,
					TextWrapped = true,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = position,
					Size = UDim2.new(1, -10, 1, -10)
				}, { mapStroke = createElement("UIStroke") })
			}
		),
		corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		inputSink = createElement("ImageButton", {
			ImageTransparency = 1,
			BackgroundColor3 = Color3.fromRGB(85, 170, 255),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 10000000,
			[React.Event.MouseButton1Click] = props.OnClick
		}),
		difficulty = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			Text = props.Difficulty,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = props.DifficultyColor,
			BorderSizePixel = 0,
			Position = UDim2.new(1, -4, 0, 4),
			Size = UDim2.fromOffset(0, 16),
			ZIndex = 2
		}, {
			difficultyPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 4)
			}),
			difficultyCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
		})
	})
end