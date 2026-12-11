local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local MatchmakingStyle = require(script.Parent.MatchmakingStyle)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement

local v = {
	Experience = "rbxassetid://6794340240",
	Coins = "rbxassetid://131637335676840",
	Gems = "rbxassetid://80540700708777"
}

local v2 = { "Experience", "Coins", "Gems" }

local function formatRange(range: NumberRange) -- 1 equivalent call inferred from this helper
	if range.Min == range.Max then
		return Comma(range.Min)
	end

	return `{Comma(range.Min)} - {Comma(range.Max)}`
end

local function formatMinutes(estimatedTime: number) -- 1 equivalent call inferred from this helper
	local v3 = math.floor(estimatedTime * 60 + 0.5)
	return string.format("%d:%02d", math.floor(v3 / 60), v3 % 60)
end

local function createDetailRow(props)
	local prominent = props.prominent == true
	local v3 = props.compact and 18 or 24
	local v4 = props.compact and 16 or prominent and 22 or 20
	local mapped = props.hoverAlpha:map(function(value)
		return 1 - math.clamp(value, 0, 1)
	end)

	local mapped2 = props.hoverAlpha:map(function(value)
		return 1 - math.clamp(value, 0, 1) * 0.68
	end)

	local v5 = {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.fromOffset(0, v3),
		ZIndex = 8
	}

	local v6 = {
		Layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, props.compact and 4 or 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		IconHolder = createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			Size = UDim2.fromOffset(v4, v4),
			ZIndex = 8
		}, {
			Shadow = createElement("ImageLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = props.icon,
				ImageColor3 = Color3.fromRGB(0, 0, 0),
				ImageTransparency = props.hoverAlpha:map(function(value)
					return 1 - math.clamp(value, 0, 1) * 0.55
				end),
				Position = UDim2.fromOffset(1, 1),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 8
			}),
			Icon = createElement("ImageLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = props.icon,
				ImageTransparency = mapped,
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 9
			})
		}),
		Value = 0
	}

	local v7 = {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = 0,
		LayoutOrder = 2,
		Size = 0,
		Text = 0,
		TextColor3 = 0,
		TextScaled = false,
		TextSize = 0,
		TextTransparency = 0,
		TextTruncate = 0,
		TextXAlignment = 0,
		ZIndex = 9
	}
	local v8

	if prominent then
		v8 = Enum.FontWeight.Heavy
	else
		v8 = Enum.FontWeight.Bold
	end

	v7.FontFace = Font.fromName("Montserrat", v8, Enum.FontStyle.Normal)

	v7.Size = UDim2.new(0, 0, 1, 0)
	v7.Text = props.text
	v7.TextColor3 = MatchmakingStyle.colors.text

	v7.TextSize = props.textSize
	v7.TextTransparency = mapped
	v7.TextTruncate = Enum.TextTruncate.AtEnd
	v7.TextXAlignment = Enum.TextXAlignment.Left
	v6.Value = createElement("TextLabel", v7, {
		Stroke = createElement("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			LineJoinMode = Enum.LineJoinMode.Round,
			Thickness = prominent and 2 or 1.5,
			Transparency = mapped2
		})
	})
	return createElement("Frame", v5, v6)
end

local function MatchmakingCardHoverDetails(props)
	local textSize = useFontScale(MatchmakingStyle.getFontSize("header3", props.compact))
	local textSize2 = useFontScale(MatchmakingStyle.getFontSize("body", props.compact))
	local v3 = {}

	for _, v4 in v2 do
		if props.details.rewards[v4] then
			table.insert(v3, v4)
		end
	end

	local layoutOrder = #v3 + 2
	local v4 = props.compact and 18 or 24
	local v5 = props.compact and 1 or 2
	local v6 = props.compact and 4 or 8
	local v7 = props.compact and 4 or 6
	local v8 = layoutOrder * v4 + math.max(layoutOrder - 1, 0) * v5 + v7 * 2
	local children = {
		Layout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, v5),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		Boss = createDetailRow({
			compact = props.compact,
			hoverAlpha = props.hoverAlpha,
			icon = "rbxassetid://5547582812",
			layoutOrder = 1,
			prominent = true,
			text = props.details.boss,
			textSize = textSize
		})
	}

	for k, v9 in v3 do
		local formatted = `Reward_{v9}`
		children[formatted] = createDetailRow({
			compact = props.compact,
			hoverAlpha = props.hoverAlpha,
			icon = v[v9],
			layoutOrder = k + 1,
			text = formatRange(props.details.rewards[v9]), -- inferred equivalent call
			textSize = textSize2
		})
	end

	children.Time = createDetailRow({
		compact = props.compact,
		hoverAlpha = props.hoverAlpha,
		icon = "rbxassetid://5577896365",
		layoutOrder = layoutOrder,
		text = formatMinutes(props.details.estimatedTime), -- inferred equivalent call
		textSize = textSize2
	})
	local cornerRadius

	if props.compact then
		cornerRadius = MatchmakingStyle.cornerRadius.tag
	else
		cornerRadius = MatchmakingStyle.cornerRadius.details
	end

	children.Corner = createElement("UICorner", { CornerRadius = cornerRadius })

	children.Padding = createElement("UIPadding", {
		PaddingBottom = UDim.new(0, v7),
		PaddingLeft = UDim.new(0, v6),
		PaddingRight = UDim.new(0, v6),
		PaddingTop = UDim.new(0, v7)
	})

	return createElement("Frame", {
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = props.hoverAlpha:map(function(value)
			return UDim2.new(0.5, 0, 0.5, (math.round((1 - math.clamp(value, 0, 1)) * 8)))
		end),
		Size = UDim2.fromOffset(0, v8),
		ZIndex = 8
	}, children)
end

return React.memo(MatchmakingCardHoverDetails)