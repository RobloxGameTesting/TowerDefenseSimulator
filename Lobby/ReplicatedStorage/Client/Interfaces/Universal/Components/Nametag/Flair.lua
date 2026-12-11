local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function NametagFlair(props)
	local icon = props.icon or ""
	local name = props.name or ""
	local style = props.style

	local v = {
		Name = "Flair",
		AnchorPoint = Vector2.new(0.5, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, -0.25),
		Size = UDim2.fromScale(0, 0.35),
		Visible = props.visible == true and name ~= "",
		[React.Change.AbsoluteSize] = function(p)
			if props.onAbsoluteSizeChanged then
				props.onAbsoluteSizeChanged(p.AbsoluteSize)
			end
		end
	}
	local v2 = {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0.01, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		Icon = createElement("ImageLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Image = icon,
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(1, 1),
			Visible = icon ~= ""
		}, {
			UIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
		}),
		Label = 0
	}

	local v3 = {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		RichText = true,
		Size = UDim2.fromScale(0, 1),
		Text = string.format("[ %s ]", name),
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top
	}
	local color

	if style and style.color then
		color = style.color
	else
		color = ColorSequence.new(Color3.new(1, 1, 1))
	end

	local children = {
		UIGradient = createElement("UIGradient", {
			Color = color,
			Enabled = style ~= nil,
			Rotation = not (style and style.colorRotation) and 90 or style.colorRotation
		}),
		UIStroke = 0
	}

	local v4 = {
		Color = Color3.new(1, 1, 1),
		Enabled = style ~= nil,
		Thickness = not (style and style.strokeWidth) and 2 or style.strokeWidth
	}
	local color2

	if style and style.strokeColor then
		color2 = style.strokeColor
	else
		color2 = ColorSequence.new(Color3.new(0, 0, 0))
	end

	local v5 = {
		Color = color2,
		Rotation = not (style and style.strokeColorRotation) and 90 or style.strokeColorRotation,
		Transparency = 0
	}
	local transparency

	if style and style.strokeColorTransparency then
		transparency = style.strokeColorTransparency
	else
		transparency = NumberSequence.new(0.5)
	end

	v5.Transparency = transparency
	children.UIStroke = createElement("UIStroke", v4, {
		UIGradient = createElement("UIGradient", v5)
	})
	v2.Label = createElement("TextLabel", v3, children)
	return createElement("Frame", v, v2)
end

return NametagFlair