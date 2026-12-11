local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactUtils = require(ReplicatedStorage.Shared.UI.ReactUtils)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement
local memo = React.memo

local v = memo(function(props)
	local v = useTransparencyModifier(props.transparency)

	return createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		AnchorPoint = props.anchorPoint,
		Position = props.position or UDim2.fromScale(0, 0.127482),
		Size = props.size or UDim2.fromScale(1, 0.137405)
	}, {
		uIListLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		title = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0, -0.277778),
			Size = UDim2.fromScale(4, 0.447002),
			Text = props.title,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			TextTransparency = v(0)
		}),
		value = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Position = UDim2.fromScale(0, -1.84955e-6),
			Size = UDim2.fromScale(4, 0.447002),
			Text = props.value,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextTransparency = v(0)
		})
	})
end)

return memo(function(props)
	local globalRank = props.maxGlobalRank and props.globalRank
	local udim = UDim2.fromScale(1, globalRank and 0.137 or 0.18)

	local v2 = useTransparencyModifier(props.transparency)

	local v3 = {
		BackgroundTransparency = v2(0.99),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Position = props.position,
		AnchorPoint = props.anchorPoint,
		Size = props.size or UDim2.fromScale(1, 1)
	}
	local children = {
		list = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0.0572519, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		corner = createElement("UICorner", {
			CornerRadius = UDim.new(props.physical or 0.11236, 0)
		}),
		stroke = createElement("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = v2(0.95) }),
		rankCounter = 0,
		wins = 0,
		losses = 0,
		mobKills = 0,
		mobSent = 0
	}
	local rankCounter

	if props.maxGlobalRank and props.globalRank then
		rankCounter = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Size = UDim2.fromScale(4, 0.07),
			TextTransparency = v2(0),
			Text = ReactUtils.mapMultiple({ props.globalRank, props.maxGlobalRank }, function(_, _)
				return `Rank {Comma(props.globalRank or 0)}/{props.maxGlobalRank or 200}`
			end),
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true
		}, {
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 24 })
		})
	end

	children.rankCounter = rankCounter

	children.wins = createElement(v, {
		title = "Wins",
		value = props.wins or 0,
		transparency = props.transparency,
		size = udim,
		layoutOrder = 1
	})

	children.losses = createElement(v, {
		title = "Losses",
		value = props.losses or 0,
		transparency = props.transparency,
		size = udim,
		layoutOrder = 2
	})

	children.mobKills = createElement(v, {
		title = "Enemies Killed",
		value = props.enemiesKilled or 0,
		transparency = props.transparency,
		size = udim,
		layoutOrder = 3
	})

	children.mobSent = createElement(v, {
		title = "Enemies Sent",
		value = props.enemiesSent or 0,
		transparency = props.transparency,
		size = udim,
		layoutOrder = 4
	})
	return createElement("Frame", v3, children)
end)