local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement
return (React.memo(function(props)
	local textSize = useFontScale({ scale = 1 })

	return createElement("ImageLabel", {
		AnchorPoint = props.anchorPoint or Vector2.new(1, 0),
		Position = props.position or UDim2.fromScale(1.05, -0.08),
		Size = UDim2.new(UDim.new(), props.size and props.size.Y or UDim.new(0.172, 0)),
		AutomaticSize = props.automaticSize or Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Image = "rbxassetid://84996667316716",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(110, 137, 249, 138),
		ZIndex = props.zIndex
	}, {
		text = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.13806, 0.0715817),
			Size = UDim2.fromScale(0, 0.894772),
			AutomaticSize = Enum.AutomaticSize.X,
			Text = props.text,
			TextSize = textSize,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = false,
			TextStrokeColor3 = Color3.new(1, 1, 1)
		}, {
			padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 15)
			}),
			gradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 136, 0)),
					ColorSequenceKeypoint.new(0.488774, Color3.fromRGB(255, 234, 0)),
					ColorSequenceKeypoint.new(0.739206, Color3.fromRGB(255, 252, 220)),
					ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1))
				}),
				Rotation = -90
			}),
			stroke = createElement("UIStroke", { Thickness = 3 })
		})
	})
end))