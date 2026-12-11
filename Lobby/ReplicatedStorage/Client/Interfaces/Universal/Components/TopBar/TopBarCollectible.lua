local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Shared.UI.Comma)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function TopBarCollectible(props)
	local visible = props.Visible ~= false

	local amount = props.amount
	local image = props.icon

	if not amount then
		return
	end

	local v = {
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Text = "",
		TextColor3 = Color3.fromRGB(0, 0, 0),
		TextSize = 14,
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.2,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Size = UDim2.fromScale(0, 0.9),
		Visible = visible,
		LayoutOrder = props.LayoutOrder
	}
	local v2 = {
		uiSizeConstraint = createElement("UISizeConstraint", { MinSize = Vector2.new(0, 36) }),
		uiCorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		uiPadding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 16)
		}),
		uiListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 4),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		text = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Text = Comma(amount),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 17,
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			LayoutOrder = 1,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(0, 1)
		}),
		icon = 0
	}

	image = typeof(image) == "number" and `rbxassetid://{image}` or image
	v2.icon = createElement("ImageLabel", {
		Name = "Icon",
		Image = image,
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromScale(0.9, 0.9),
		SizeConstraint = Enum.SizeConstraint.RelativeYY
	})
	return createElement("TextLabel", v, v2)
end

return React.memo(TopBarCollectible)