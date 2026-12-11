local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement

local function InventoryButton(props)
	local scale = useScale(1, nil, true)

	local color = props.color
	local color2 = Color3.fromRGB(
		math.clamp(color.R * 255 + 20, 0, 255),
		math.clamp(color.G * 255 + 20, 0, 255),
		(math.clamp(color.B * 255 + 20, 0, 255))
	)

	return createElement("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = color,
		ImageColor3 = color2,
		Position = UDim2.fromScale(0.25, 0.94),
		ScaleType = Enum.ScaleType.Tile,
		Selectable = true,
		Active = true,
		Size = UDim2.fromScale(0, 1),
		TileSize = UDim2.fromOffset(45, 45)
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.0615385, 0) }),
		UIScale = createElement("UIScale", { Scale = scale }),
		uIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
			}),
			Rotation = 90
		}),
		uIStroke = createElement("UIStroke", { Color = color, Thickness = 2 }),
		textLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0, 0.5),
			Text = props.text,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 25
		}, {
			uIStroke = createElement("UIStroke", {
				LineJoinMode = Enum.LineJoinMode.Bevel,
				Thickness = 2,
				Transparency = 0.5
			})
		}),
		uIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0.05, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		imageLabel = props.image and createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = props.image,
			LayoutOrder = -1,
			Size = UDim2.fromScale(0.8, 0.8)
		}, {
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
		}),
		uIPadding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 25),
			PaddingRight = UDim.new(0, 25)
		})
	})
end

return React.memo(InventoryButton)