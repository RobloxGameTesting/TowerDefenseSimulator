local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(p)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(9, 9, 9),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.293, 0.842),
		Size = UDim2.fromScale(0.693, 0.128)
	}, {
		XPMultiplier = createElement("TextLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.033, 0.258),
			Size = UDim2.fromScale(0.377, 0.461),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
			Text = "XP Multiplier: 1X",
			TextColor3 = Color3.fromRGB(255, 193, 69),
			TextSize = 30,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			UIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(69, 41, 9),
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Thickness = 0.05
			})
		}),
		Stats = createElement(
			"Frame",
			{ BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) },
			{
				UIListLayout = createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0.03, 0),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				UIPadding = createElement("UIPadding", {
					PaddingBottom = UDim.new(0.003, 0),
					PaddingLeft = UDim.new(0.033, 0),
					PaddingRight = UDim.new(0.033, 0),
					PaddingTop = UDim.new(0.02, 0)
				})
			}
		),
		Play = createElement("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = p.enabled and Color3.fromRGB(80, 255, 86) or Color3.fromRGB(90, 90, 90),
			Position = UDim2.fromScale(0.815, 0.5),
			Size = UDim2.fromScale(0.312, 0.628),
			Active = p.enabled,
			AutoButtonColor = p.enabled,
			Selectable = p.enabled,
			[React.Event.Activated] = function()
				if p.enabled then
					p.onPlay()
				end
			end
		}, {
			TextLabel = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.619),
				FontFace = Font.fromName("Montserrat", Enum.FontWeight.Heavy),
				Text = p.enabled and "Play Level" or "Locked",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextWrapped = true
			}, {
				UIStroke = createElement("UIStroke", {
					Color = p.enabled and Color3.fromRGB(40, 68, 17) or Color3.fromRGB(50, 50, 50),
					Thickness = 2,
					LineJoinMode = Enum.LineJoinMode.Bevel
				})
			}),
			UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
				AspectRatio = 4.59
			}),
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.062, 0) }),
			UIGradient = createElement("UIGradient", {
				Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(130, 130, 130)),
				Rotation = 90
			}),
			UIStroke = createElement("UIStroke", {
				Color = p.enabled and Color3.fromRGB(62, 244, 69) or Color3.fromRGB(50, 50, 50),
				Thickness = 2
			})
		}),
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
		UIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 2,
			Transparency = 0.8
		})
	})
end