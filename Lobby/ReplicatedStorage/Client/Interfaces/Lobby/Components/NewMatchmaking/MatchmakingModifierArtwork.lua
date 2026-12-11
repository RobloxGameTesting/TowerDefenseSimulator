local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local MatchmakingTrialData = require(script.Parent.MatchmakingTrialData)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local useCountdown = require(ReplicatedStorage.Client.Interfaces.Hooks.useCountdown)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement

local function ArtworkTimer(p)
	local textSize = useFontScale(MatchmakingStyle.getFontSize("body", p.compact))

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = Color3.fromRGB(238, 237, 224),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.98397, 0.10653),
		Size = UDim2.fromScale(0.13132, 0.2545),
		ZIndex = 6
	}, {
		Clock = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			Image = 82991540492128,
			Position = UDim2.fromScale(0, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(0.27884, 0.79135),
			ZIndex = 7,
			disableSpinner = true
		}),
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.tag }),
		Gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(225, 85, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(125, 35, 211))
			}),
			Rotation = 90
		}),
		Label = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			FontWeight = "Bold",
			Position = UDim2.fromScale(0.21647, 0.5),
			Size = UDim2.fromScale(0.68141, 0.79135),
			StrokeColor = Color3.fromRGB(0, 0, 0),
			StrokeThickness = MatchmakingStyle.strokeThickness.thin,
			StrokeTransparency = MatchmakingStyle.transparency.stroke,
			Text = p.text,
			TextColor3 = MatchmakingStyle.colors.text,
			TextScaled = false,
			TextSize = textSize,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7
		}),
		SizeConstraint = createElement("UISizeConstraint", {
			MaxSize = Vector2.new(170, 48),
			MinSize = Vector2.new(p.compact and 100 or 116, p.compact and 30 or 34)
		}),
		Stroke = createElement("UIStroke", {
			Color = MatchmakingStyle.colors.text,
			Thickness = MatchmakingStyle.strokeThickness.thin
		})
	})
end

local function MatchmakingModifierArtwork(props)
	local mapped = useCountdown(props.timerEndsAt):map(MatchmakingTrialData.formatSecondsLeft)
	local imageOffset = props.imageOffset or UDim2.fromScale(0, 0)
	local v = math.max(props.imageScale or 1, 0)

	local v2 = {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(5, 19, 31),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Position = UDim2.fromScale(0.5, 0),
		Size = props.size,
		ZIndex = 1
	}

	local v3 = {
		Corner = createElement("UICorner", { CornerRadius = MatchmakingStyle.cornerRadius.panel }),
		Visuals = 0,
		Timer = 0
	}

	local v4 = {
		BackgroundColor3 = MatchmakingStyle.colors.text,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1
	}

	local v5 = {
		BackgroundGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(5, 19, 31)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(44, 86, 88))
			}),
			Rotation = -5
		}),
		GridTexture = createElement(ImageLabel, {
			BackgroundTransparency = 1,
			Image = props.gridTexture,
			ImageTransparency = 0.7,
			ScaleType = Enum.ScaleType.Tile,
			Size = UDim2.fromScale(1.0053, 1),
			TileSize = UDim2.fromScale(0.054, 0.35),
			ZIndex = 2,
			disableSpinner = true
		}),
		MapMotion = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = props.artworkOffset:map(function(p)
				return UDim2.fromScale(0.5, 0.5) + imageOffset + UDim2.fromOffset(p.X, p.Y)
			end),
			Size = UDim2.fromScale(v * 1.04, v * 1.04),
			ZIndex = 3
		}, {
			Scale = createElement("UIScale", { Scale = props.artworkScale }),
			Map = createElement(ImageLabel, {
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0,
				Image = props.mapImage,
				Position = UDim2.fromScale(0.22582, -0.42858),
				Size = UDim2.fromScale(0.54227, 2.04359),
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = 3,
				disableSpinner = true
			}, {
				Gradient = createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.15, 0.5),
						NumberSequenceKeypoint.new(0.50053, 0),
						NumberSequenceKeypoint.new(0.85, 0.5),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			})
		}),
		Icon = 0
	}
	local icon

	if props.icon then
		icon = createElement(ImageLabel, {
			BackgroundTransparency = 1,
			Image = props.icon,
			Position = UDim2.fromScale(0.03814, -0.08),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(0.13475, 1.00173),
			ZIndex = 5,
			disableSpinner = true
		})
	end

	v5.Icon = icon
	v3.Visuals = createElement("Frame", v4, v5)
	local timer

	if props.timerEndsAt then
		timer = createElement(ArtworkTimer, { compact = props.compact, text = mapped })
	end

	v3.Timer = timer
	return createElement("Frame", v2, v3)
end

return MatchmakingModifierArtwork