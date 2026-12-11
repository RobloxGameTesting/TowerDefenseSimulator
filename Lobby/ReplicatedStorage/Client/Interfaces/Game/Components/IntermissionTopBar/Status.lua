local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useState = React.useState

return function(props)
	local primaryColor = props.PrimaryColor or Color3.fromRGB(255, 255, 255)
	local subColor = props.SubColor or Color3.fromRGB(235, 235, 235)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = primaryColor,
		BackgroundTransparency = 1,
		Position = props.Position or UDim2.fromScale(0.5, 0),
		Size = props.Size or UDim2.fromOffset(0, 50)
	}, {
		label = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = props.StatusText,
			TextColor3 = primaryColor,
			TextSize = props.TextSize or 50,
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = primaryColor,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0, 1)
		}, {
			stroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 }),
			gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, primaryColor),
					ColorSequenceKeypoint.new(0.6, primaryColor),
					ColorSequenceKeypoint.new(0.601, subColor),
					ColorSequenceKeypoint.new(1, subColor)
				}),
				Rotation = 90
			}),
			padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 40),
				PaddingRight = UDim.new(0, 40)
			})
		}),
		banner = not props.HideBanner and createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = primaryColor,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(1, 0.5),
			ZIndex = 0
		}, {
			bannerGradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.05, 0.5),
					NumberSequenceKeypoint.new(0.2, 0.2),
					NumberSequenceKeypoint.new(0.8, 0.2),
					NumberSequenceKeypoint.new(0.95, 0.5),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		})
	})
end