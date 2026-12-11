local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmotePreview = require(script.Parent.EmotePreview)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local createElement = React.createElement
local memo = React.memo

local function getImage(value)
	if typeof(value) == "number" then
		return `rbxassetid://{value}`
	end

	if typeof(value) ~= "string" then
		return nil
	end

	if
		string.find(value, "rbxasset", 1, true)
		or string.find(value, "rbxthumb", 1, true)
		or string.find(value, "http", 1, true)
	then
		return value
	end

	return `rbxassetid://{value}`
end

local function EmoteWheelSlotEmpty(p)
	return createElement("ImageLabel", {
		Image = "http://www.roblox.com/asset/?id=5015480909",
		ImageTransparency = p.transparency:map(function(p2)
			return 1 - p2
		end),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.2, 0.2),
		ZIndex = 4
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
	})
end

local function EmoteWheelSlot(props)
	local animation = props.animation

	local mapped = props.transparency:map(function(p)
		local v = 1 - p

		if props.disabled then
			return (math.max(v, 0.45))
		end

		return v
	end)

	local v = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1)
	}
	local v2 = {
		viewport = animation and createElement(EmotePreview, {
			name = props.name,
			active = props.active,
			transparency = props.transparency
		}),
		textLabel = 0,
		icon = 0,
		subIcon = 0
	}

	local v3 = {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Text = props.name,
		TextTransparency = mapped,
		TextColor3 = 0,
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true,
		AnchorPoint = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 1,
		BorderColor3 = 0,
		BorderSizePixel = 0,
		Position = 0,
		Size = 0,
		ZIndex = 3
	}
	local textColor

	if props.disabled then
		textColor = Color3.fromRGB(175, 183, 190)
	else
		textColor = Color3.fromRGB(255, 255, 255)
	end

	v3.TextColor3 = textColor

	v3.AnchorPoint = Vector2.new(0.5, 0.5)
	v3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	v3.BorderColor3 = Color3.fromRGB(0, 0, 0)

	v3.Position = UDim2.fromScale(0.5, 0.7)
	v3.Size = UDim2.fromScale(1.25, 0.125)
	v2.textLabel = createElement("TextLabel", v3, {
		uIStroke = createElement("UIStroke", {
			Thickness = 4,
			Transparency = props.transparency:map(function(p)
				return 1 - 0.75 * p
			end)
		})
	})

	v2.icon = props.icon and createElement("ImageLabel", {
		Image = getImage(props.icon),
		ImageTransparency = mapped,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(48, 48, 48),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Position = UDim2.fromScale(0.5, 0.4),
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(0.6, 0.6),
		ZIndex = 2
	}, {
		uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint")
	})

	v2.subIcon = props.subIcon and createElement("ImageLabel", {
		Image = getImage(props.subIcon),
		ImageTransparency = mapped,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.85, 0.15),
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(0.35, 0.35),
		ZIndex = 4
	}, {
		uIAspectRatioConstraint2 = createElement("UIAspectRatioConstraint")
	})
	return createElement("Frame", v, v2)
end

return { EmoteWheelSlotEmpty = memo(EmoteWheelSlotEmpty), EmoteWheelSlot = memo(EmoteWheelSlot) }