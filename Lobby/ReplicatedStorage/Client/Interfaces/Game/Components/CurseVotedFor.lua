local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
local memo = React.memo

local v = {
	{
		color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 42, 106)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 80, 147))
		})
	},
	{
		color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(163, 214, 68)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(118, 255, 129))
		})
	},
	{
		color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(102, 199, 255))
		})
	}
}

local function getColor(value)
	if typeof(value) == "Color3" then
		return value
	end

	if typeof(value) ~= "table" then
		return nil
	end

	local v2 = value[1] or value.R or value.r
	local v3 = value[2] or value.G or value.g
	local v4 = value[3] or value.B or value.b

	if typeof(v2) ~= "number" or typeof(v3) ~= "number" or typeof(v4) ~= "number" then
		return nil
	end

	if v2 > 1 or v3 > 1 or v4 > 1 then
		return Color3.fromRGB(v2, v3, v4)
	end

	return Color3.new(v2, v3, v4)
end

local function getColorSequence(index: number, colors)
	local color = (v[index] or v[1]).color

	if typeof(colors) ~= "table" then
		return color
	end

	local color2 = getColor(colors[1] or colors.Start or colors.start or colors.Primary or colors.primary)
	local color3 = getColor(colors[2] or colors.End or colors.endColor or colors.Secondary or colors.secondary or color2)

	if color2 and color3 then
		return ColorSequence.new({ ColorSequenceKeypoint.new(0, color2), ColorSequenceKeypoint.new(1, color3) })
	end

	return color
end

local function CurseVotedFor(props)
	local v2 = {
		color = getColorSequence(props.index, props.colors)
	}
	local text

	if typeof(props.description) == "string" and props.description ~= "" then
		text = props.description
	else
		text = props.shrine and "Shrine Activated" or "Curse Active"
	end

	local modifier = props.modifier or ""

	local v3, v4 = ReactFlow.useTween({ start = 1, target = 1, info = TweenInfo.new(0.64) })

	local v5, v6 = ReactFlow.useSpring({ start = -1, target = 0, damper = 0.6, speed = 10 })

	local scale, v7 = ReactFlow.useSpring({ start = 0, target = 1, damper = 0.6, speed = 10 })

	local v8 = useTransparencyModifier(v3)

	local mapped = v5:map(function(p)
		return UDim2.fromScale(0.5, 0.5 + p)
	end)

	React.useEffect(function()
		v7({
			target = props.enabled and 1 or 0.1,
			speed = props.enabled and 10 or 15,
			damper = props.enabled and 0.6 or 0.8
		})

		v6({
			target = props.enabled and 0 or -1,
			speed = props.enabled and 10 or 15,
			damper = props.enabled and 0.6 or 0.8
		})

		v4({
			target = props.enabled and 0 or 1
		})
	end, { props.enabled })

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(2, 2, 2),
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 0.247279),
		BackgroundTransparency = v8(0)
	}, {
		uIGradient = createElement("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.2),
				NumberSequenceKeypoint.new(0.2, 0.3),
				NumberSequenceKeypoint.new(1, 1)
			})
		}),
		fade = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1)
			},
			{
				uIGradient = createElement("UIGradient", {
					Offset = Vector2.new(-1, 0),
					Rotation = 9,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.000877963, 1),
						NumberSequenceKeypoint.new(0.223881, 0),
						NumberSequenceKeypoint.new(0.501317, 0),
						NumberSequenceKeypoint.new(0.747147, 0),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			}
		),
		holder = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(3, 1)
			},
			{
				imageLabel = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://5538771868",
					ImageColor3 = v2.color.Keypoints[1].Value,
					ImageTransparency = 0.28,
					Position = mapped,
					ScaleType = Enum.ScaleType.Slice,
					Size = UDim2.fromScale(0.216155, 0.509612),
					SliceCenter = Rect.new(64, 64, 64, 64)
				}, {
					uIGradient = createElement("UIGradient", {
						Rotation = 90,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(1, 1)
						})
					})
				}),
				top = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Medium,
						Enum.FontStyle.Italic
					),
					Position = UDim2.fromScale(0.5, 0.0626741),
					Size = UDim2.fromScale(0.44, 0.212681),
					Text = text,
					TextColor3 = Color3.new(1, 1, 1),
					TextScaled = true,
					TextTransparency = v8(0),
					TextWrapped = true
				}, {
					uIGradient = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(148, 148, 148))
						}),
						Rotation = 90
					})
				}),
				curse = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					FontFace = Font.new("rbxassetid://11702779409", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
					Position = mapped,
					Size = UDim2.fromScale(0.562726, 0.423307),
					Text = modifier:upper(),
					TextColor3 = Color3.new(1, 1, 1),
					TextScaled = true,
					TextTransparency = v8(0)
				}, {
					uIScale = createElement("UIScale", { Scale = scale }),
					uIGradient = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, v2.color.Keypoints[1].Value:Lerp(Color3.new(0, 0, 0), 0.35)),
							ColorSequenceKeypoint.new(1, v2.color.Keypoints[2].Value:Lerp(Color3.new(0, 0, 0), 0.35))
						}),
						Rotation = 90
					}),
					uIStroke = createElement(
						"UIStroke",
						{
							Color = Color3.new(1, 1, 1),
							LineJoinMode = Enum.LineJoinMode.Miter,
							Thickness = 5,
							Transparency = v8(0)
						},
						{
							uIGradient = createElement("UIGradient", {
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(
										0,
										v2.color.Keypoints[1].Value:Lerp(Color3.new(1, 1, 1), 0.9)
									),
									ColorSequenceKeypoint.new(
										1,
										v2.color.Keypoints[2].Value:Lerp(Color3.new(0, 0, 0), 0.2)
									)
								}),
								Rotation = 90
							})
						}
					),
					curseDS = createElement("TextLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						FontFace = Font.new("rbxassetid://11702779409", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
						Position = UDim2.fromScale(0.5, 0.538835),
						Size = UDim2.fromScale(1, 1),
						Text = modifier:upper(),
						TextColor3 = Color3.new(),
						TextScaled = true,
						ZIndex = -3,
						TextTransparency = v8(0)
					}, {
						uIStroke = createElement(
							"UIStroke",
							{
								Color = Color3.new(1, 1, 1),
								LineJoinMode = Enum.LineJoinMode.Miter,
								Thickness = 5,
								Transparency = v8(0)
							},
							{
								uIGradient = createElement("UIGradient", {
									Color = ColorSequence.new({
										ColorSequenceKeypoint.new(
											0,
											v2.color.Keypoints[1].Value:Lerp(Color3.new(1, 1, 1), 0.9)
										),
										ColorSequenceKeypoint.new(
											1,
											v2.color.Keypoints[2].Value:Lerp(Color3.new(0, 0, 0), 0.2)
										)
									}),
									Rotation = 90
								})
							}
						)
					})
				}),
				uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
					AspectRatio = 9.10727
				})
			}
		)
	})
end

return memo(CurseVotedFor)