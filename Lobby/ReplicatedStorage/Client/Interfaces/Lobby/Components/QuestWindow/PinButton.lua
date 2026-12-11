local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local StudioElements = require(script.Parent.StudioElements)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local Event = React.Event
local useRef = React.useRef
local scaledStroke = StudioElements.scaledStroke

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(7, 7, 7)),
	ColorSequenceKeypoint.new(0.35, Color3.fromRGB(33, 33, 33)),
	ColorSequenceKeypoint.new(0.6, Color3.fromRGB(33, 33, 33)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 7, 7))
})

return function(props)
	local scale, v = useSpring(1, 0.6, 30, true)
	local v2 = useRef(false)
	local disabled = props.Disabled == true
	local zIndex = props.ZIndex or 5
	local size = props.Size or UDim2.fromOffset(32, 32)

	local v3 = {
		["AnchorPoint"] = props.AnchorPoint or Vector2.new(1, 0),
		AutoButtonColor = false,
		Active = not disabled,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = props.Position,
		Size = UDim2.new(size.X.Scale, size.X.Offset + 24, size.Y.Scale, size.Y.Offset + 24),
		Selectable = not disabled,
		Text = "",
		ZIndex = zIndex
	}

	local activated = Event.Activated
	local v4

	if not disabled then
		v4 = props.OnActivated
	end

	v3[activated] = v4
	v3[Event.MouseButton1Down] = not disabled and function()
		v(0.85)
	end or nil
	v3[Event.MouseButton1Up] = not disabled and function()
		v(v2.current and 1.15 or 1)
	end or nil
	v3[Event.MouseEnter] = not disabled and function()
		v2.current = true
		v(1.15)
	end or nil
	v3[Event.MouseLeave] = not disabled and function()
		v2.current = false
		v(1)
	end or nil

	local v5 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -24, 1, -24),
		ZIndex = zIndex + 1
	}
	local v6 = {
		Scale = createElement("UIScale", { Scale = scale }),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0.2, 0) }),
		Gradient = createElement("UIGradient", { Color = colorSequence, Rotation = 90 }),
		BlackStroke = scaledStroke({ Color = Color3.fromRGB(0, 0, 0), Thickness = 0.03 }),
		GrayStroke = scaledStroke({
			Color = Color3.fromRGB(191, 191, 191),
			Thickness = 0.01,
			Transparency = 0
		}),
		Icon = 0
	}

	local v7 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "rbxassetid://88075573899396",
		ImageColor3 = 0,
		ImageTransparency = 0,
		Position = 0,
		ScaleType = 0,
		Size = 0,
		ZIndex = 0
	}
	local imageColor

	if props.IsPinned then
		imageColor = Color3.fromRGB(255, 166, 0)
	else
		imageColor = Color3.fromRGB(255, 255, 255)
	end

	v7.ImageColor3 = imageColor

	v7.ImageTransparency = disabled and 0.5 or 0
	v7.Position = UDim2.fromScale(0.5, 0.5)
	v7.ScaleType = Enum.ScaleType.Fit
	v7.Size = UDim2.fromScale(0.686, 0.686)
	v7.ZIndex = zIndex + 2
	v6.Icon = createElement("ImageLabel", v7)
	return createElement("TextButton", v3, { Visual = createElement("Frame", v5, v6) })
end