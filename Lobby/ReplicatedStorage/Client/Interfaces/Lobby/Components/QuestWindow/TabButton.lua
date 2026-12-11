local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local StudioElements = require(script.Parent.StudioElements)

local createElement = React.createElement
local Event = React.Event
local scaledStroke = StudioElements.scaledStroke

return function(props)
	local selected = props.Selected == true

	local onActivatedsByActivated = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutoButtonColor = false,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 1,
		LayoutOrder = props.LayoutOrder or 0,
		Size = UDim2.new(0.6944, 0, 0.3396, 0),
		Text = "",
		TextColor3 = Color3.fromRGB(27, 42, 53),
		TextSize = 8,
		[Event.Activated] = props.OnActivated
	}

	local v = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(38, 38, 38),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1)
	}
	local children = {
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0.0938, 0) }),
		Highlight = 0,
		Icon = 0,
		Title = 0
	}

	local v2 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://94123922287925",
		ImageColor3 = 0,
		ImageTransparency = 0,
		Position = 0,
		Rotation = 10,
		Size = 0,
		ZIndex = 0
	}
	local imageColor

	if selected then
		imageColor = Color3.fromRGB(0, 170, 255)
	else
		imageColor = Color3.fromRGB(148, 148, 148)
	end

	v2.ImageColor3 = imageColor

	v2.ImageTransparency = selected and 0 or 0.45
	v2.Position = UDim2.fromScale(0.5, 0.5)

	v2.Size = UDim2.fromScale(1, 1)
	children.Highlight = createElement("ImageLabel", v2)

	children.Icon = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = props.Icon,
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1
	})

	children.Title = createElement("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Position = UDim2.new(0.4968, 0, 0.9145, 0),
		Size = UDim2.new(3.9803, 0, 0.2, 0),
		Text = props.Label,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 20,
		ZIndex = 2
	}, {
		Stroke = scaledStroke({
			Color = Color3.fromRGB(0, 0, 0),
			Thickness = 0.03,
			Transparency = 0.5
		})
	})
	return createElement("TextButton", onActivatedsByActivated, {
		Content = createElement("Frame", v, children)
	})
end