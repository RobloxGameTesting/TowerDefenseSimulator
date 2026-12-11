local ReplicatedStorage = game:GetService("ReplicatedStorage")

local module = require("./News/EventButton")
local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)

local createElement = React.createElement

local function formatTime(p: number)
	local v = math.floor(p / 86400)
	local v2 = math.floor(p % 86400 / 3600)
	local v3 = math.floor(p % 3600 / 60)
	local v4 = p % 60

	if not (v <= 0) then
		return string.format("%02d:%02d:%02d:%02d", v, v2, v3, v4)
	end

	if v2 <= 0 then
		if v3 <= 0 then
			return string.format("00:%02d", v4)
		end

		return string.format("%02d:%02d", v3, v4)
	end

	return string.format("%02d:%02d:%02d", v2, v3, v4)
end

local function LiveEventDisplay(props)
	local merged = Sift.Dictionary.merge(
		{
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8)
		},
		props.native or {}
	)

	local children = {
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.2, 0) }),
		UIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 18, 36)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(26, 18, 36))
			}),
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.221584, 0.475),
				NumberSequenceKeypoint.new(0.687715, 0.9625),
				NumberSequenceKeypoint.new(1, 0.6875)
			})
		}),
		Thumbnail = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = `rbxassetid://{props.eventImageId}`,
			Position = UDim2.fromScale(0.5, 0.25),
			Size = UDim2.fromScale(0.7, 0.7)
		}, {
			UIAspectRatio = createElement("UIAspectRatioConstraint", {
				AspectRatio = 1.77,
				AspectType = Enum.AspectType.ScaleWithParentSize,
				DominantAxis = Enum.DominantAxis.Height
			}),
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
			UIStroke = createElement("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 6,
				Transparency = 0.7
			}),
			DisplayName = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.fromScale(1, 0.2),
				Text = props.eventTitle,
				TextColor3 = Color3.fromRGB(255, 70, 70),
				TextScaled = true
			}, { createElement("UIStroke", { Thickness = 6 }) })
		}),
		Countdown = 0,
		Button = 0,
		UIAspectRatio = 0
	}

	local v = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = 10,
		FontFace = Font.new(
			"rbxasset://fonts/families/GothamSSm.json",
			Enum.FontWeight.ExtraBold,
			Enum.FontStyle.Normal
		),
		Position = UDim2.fromScale(0.5, 0.6),
		Size = UDim2.fromScale(1, 0.2),
		Text = 0,
		TextColor3 = 0,
		TextScaled = true,
		Visible = 0
	}
	local text

	if typeof(props.eventTimeLeft) == "number" then
		text = formatTime(props.eventTimeLeft)
	else
		text = props.eventTimeLeft:map(function(p)
			return formatTime(p)
		end)
	end

	v.Text = text

	v.TextColor3 = Color3.new(1, 1, 1)

	v.Visible = props.bottomTextVisible
	children.Countdown = createElement("TextLabel", v, {
		UIStroke = createElement("UIStroke", { Thickness = 6 })
	})

	children.Button = createElement(
		module,
		{
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.825),
			Size = UDim2.fromScale(0.4, 0.2),
			eventId = props.eventId
		},
		{
			UIScale = createElement("UIScale", {
				Scale = props.bottomTextVisible and 1 or 1.25
			})
		}
	)

	children.UIAspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1.5 })
	return createElement("Frame", merged, children)
end

return React.memo(LiveEventDisplay)