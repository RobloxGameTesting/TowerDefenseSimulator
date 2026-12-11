local ReplicatedStorage = game:GetService("ReplicatedStorage")

local v = {
	normal = "rbxassetid://17409380232",
	paused = "rbxassetid://17409412937",
	fast = "rbxassetid://17409380135",
	locked = "rbxassetid://17409380232"
}

local v2 = {
	unpaused = { button = Color3.fromRGB(69, 235, 94), stroke = Color3.fromRGB(99, 255, 198) },
	paused = { button = Color3.fromRGB(255, 200, 0), stroke = Color3.fromRGB(255, 215, 71) }
}

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useCallback = React.useCallback

local function grayscale(color: Color3) -- 1 equivalent call inferred from this helper
	local r = color.R
	local g = color.G
	local b = color.B
	local v3 = r * 0.299 + g * 0.587 + b * 0.114
	return Color3.new(v3, v3, v3)
end

local function darken(color: Color3, p: number)
	return color:Lerp(Color3.new(0, 0, 0), p)
end

return function(props)
	local v3 = useCallback(function(color: Color3)
		if props.state ~= "locked" then
			return color
		end

		return darken(grayscale(color), 0.5) -- inferred equivalent call
	end, { props.state })

	local v4 = v2[props.state == "paused" and "paused" or "unpaused"]

	return createElement("ImageButton", {
		Size = props.Size or UDim2.fromOffset(52, 52),
		Position = props.Position,
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = v3(v4.button),
		BackgroundTransparency = 0.25,
		[React.Event.MouseButton1Click] = props.onClick
	}, {
		Children = React.createElement(React.Fragment, {}, props.children or {}),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		Stroke = createElement("UIStroke", { Color = v3(v4.stroke), Thickness = 3 }, {
			Gradient = createElement("UIGradient", {
				Rotation = 45,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.2, 0.75),
					NumberSequenceKeypoint.new(0.5, 1),
					NumberSequenceKeypoint.new(0.8, 0.75),
					NumberSequenceKeypoint.new(1, 0)
				})
			})
		}),
		Icon = createElement("ImageLabel", {
			Size = UDim2.fromOffset(32, 32),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = v[props.state],
			ImageColor3 = v3(Color3.fromRGB(255, 255, 255))
		}),
		Lock = props.state == "locked" and createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.fromOffset(24, 24),
			Image = "rbxassetid://1197061307"
		}),
		Speed = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.fromOffset(18, 18),
			FontFace = Font.fromName("GothamSSm", Enum.FontWeight.Bold),
			Text = `x{props.speed}`,
			TextColor3 = v3(Color3.fromRGB(255, 255, 255)),
			TextSize = 18
		}, {
			Stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 3,
				Transparency = 0.5
			})
		})
	})
end