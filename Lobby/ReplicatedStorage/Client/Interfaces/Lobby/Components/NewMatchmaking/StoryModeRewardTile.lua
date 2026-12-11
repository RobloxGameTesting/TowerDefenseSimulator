local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ConsumablePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.ConsumablePreview)
local CratePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.CratePreview)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
require(script.Parent.MatchmakingModel)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local TextMarquee = require(ReplicatedStorage.Client.Interfaces.Universal.Components.TextMarquee)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement
local memo = React.memo

local rbxassetfontsfamiliesGothamSSmjson = Font.new(
	"rbxasset://fonts/families/GothamSSm.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

local v = {
	Coins = Icons.CoinsTiny,
	EXP = Icons.Experience,
	Experience = Icons.Experience,
	Revive = Icons.Revive,
	Spin = Icons.Spin,
	Timescale = Icons.Timescale,
	["Tower XP"] = Icons.Experience,
	XP = Icons.Experience
}

local v2 = {
	Common = Color3.fromRGB(225, 229, 234),
	Uncommon = Color3.fromRGB(85, 255, 127),
	Rare = Color3.fromRGB(0, 170, 255)
}

local function getImage(value) -- 1 equivalent call inferred from this helper
	if type(value) == "number" then
		return `rbxassetid://{value}`
	end

	return value or ""
end

local function StoryModeRewardTile(props)
	local entry = props.entry
	local compact = props.compact == true
	local textSize = useFontScale(MatchmakingStyle.getFontSize("body", compact))
	local textSize2 = useFontScale(MatchmakingStyle.getFontSize("bodySmall", compact))
	local textColor

	if entry.rarity then
		textColor = v2[entry.rarity] or Color3.new(1, 1, 1)
	else
		textColor = Color3.new(1, 1, 1)
	end

	local v3 = v[entry.name]
	local v4 = entry.rewardType == "Consumable" or entry.rewardType == "Crate"

	local v5 = {
		BackgroundColor3 = Color3.fromRGB(18, 18, 18),
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder or 1,
		Size = UDim2.fromScale(0.15, 1)
	}
	local children = {
		AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		RewardsDisplay = 0,
		Name = 0,
		Rarity = 0,
		Stroke = 0,
		Corner = 0
	}

	local v6 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		Image = v4 and "" or getImage(v3), -- inferred equivalent call
		Position = UDim2.fromScale(0.5, 0.52),
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(0.72, 0.72)
	}
	local consumable

	if entry.rewardType == "Consumable" then
		consumable = createElement(ConsumablePreview, {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
			name = entry.name
		})
	end

	local crate

	if entry.rewardType == "Crate" then
		crate = createElement(CratePreview, {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
			name = entry.name
		})
	end

	children.RewardsDisplay = createElement("ImageLabel", v6, {
		Consumable = consumable,
		Crate = crate
	})

	children.Name = createElement(TextMarquee, {
		AnchorPoint = Vector2.new(0.5, 1),
		alwaysMarquee = true,
		BackgroundTransparency = 1,
		FontFace = rbxassetfontsfamiliesGothamSSmjson,
		Position = UDim2.fromScale(0.5, 0.98),
		Size = UDim2.fromScale(0.94, 0.24),
		Text = entry.name,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = false,
		TextSize = textSize,
		ZIndex = 2
	}, { Stroke = createElement("UIStroke") })

	children.Rarity = entry.rarity and createElement(TextLabel, {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		FontWeight = "Bold",
		Position = UDim2.fromScale(0.5, 0.02),
		Size = UDim2.fromScale(0.94, 0.24),
		StrokeThickness = 1,
		Text = entry.rarity,
		TextColor3 = textColor,
		TextScaled = false,
		TextSize = textSize2,
		ZIndex = 2
	})

	children.Stroke = createElement("UIStroke", {
		Color = Color3.new(1, 1, 1),
		Thickness = 2,
		Transparency = 0.8
	})

	children.Corner = createElement("UICorner", { CornerRadius = UDim.new(0.0409836, 0) })
	return createElement("Frame", v5, children)
end

return memo(StoryModeRewardTile)