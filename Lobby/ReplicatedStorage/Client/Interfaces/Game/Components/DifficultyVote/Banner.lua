local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(props)
	local v = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.new(0.5, 0, 0, 8),
		Visible = props.Revamped or props.NewMode or props.SubTitle or false,
		LayoutOrder = 5
	}

	local v2 = {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Text = 0,
		TextColor3 = 0,
		TextSize = 16,
		AnchorPoint = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 1,
		BorderColor3 = 0,
		BorderSizePixel = 0,
		Position = 0,
		Size = 0
	}
	local text

	if props.SubTitle then
		text = props.SubTitle
	else
		text = props.Revamped and "[REVAMPED]" or "[NEW]"
	end

	v2.Text = text

	v2.TextColor3 = Color3.fromRGB(255, 170, 0)

	v2.AnchorPoint = Vector2.new(0.5, 0.5)
	v2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	v2.BorderColor3 = Color3.fromRGB(0, 0, 0)

	v2.Position = UDim2.fromScale(0.5, 0.5)
	v2.Size = UDim2.new(1, 0, 0, 16)
	return createElement("Frame", v, {
		textLabel = createElement("TextLabel", v2, {
			uIStroke6 = createElement("UIStroke", { Thickness = 3 })
		}),
		uIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	})
end