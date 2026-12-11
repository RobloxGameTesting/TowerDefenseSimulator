local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local createElement = React.createElement
local memo = React.memo

local v = {
	Cooldown = "rbxassetid://5652595271",
	Discount = "rbxassetid://5652597075",
	[Enum2.StatusEffect.Fatigue] = "rbxassetid://5652596037",
	Damage = "rbxassetid://5652595012",
	[Enum2.StatusEffect.Hidden] = "rbxassetid://5652660508",
	Range = "rbxassetid://5652596533",
	[Enum2.StatusEffect.Scared] = "rbxassetid://10396577103",
	[Enum2.StatusEffect.DisableDiscount] = "rbxassetid://128447486371630",
	[Enum2.StatusEffect.HiddenExposed] = "rbxassetid://102870200825278",
	[Enum2.StatusEffect.FireworkBuff] = "rbxassetid://114727715199473",
	[Enum2.StatusEffect.Coordination] = "rbxassetid://114589404718941",
	[Enum2.StatusEffect.SharedOptics] = "rbxassetid://138731994983910"
}

local set = { [Enum2.StatusEffect.FireworkBuff] = true, [Enum2.StatusEffect.SharedOptics] = true }

local colorsByCoordination = { [Enum2.StatusEffect.Coordination] = Color3.fromRGB(0, 240, 255) }

local v2 = { [Enum2.StatusEffect.Coordination] = 0.45 }

local function formatBuffValue(name, value: number?) -- 1 equivalent call inferred from this helper
	if set[name] or not value then
		return ""
	end

	if name == Enum2.StatusEffect.Coordination then
		return `+{value}%`
	end

	return `{value}%`
end

local v3 = memo(function(p)
	local buff = p.buff or {}

	return createElement("Frame", { Size = UDim2.new(0.25, 0, 1, 0), BackgroundTransparency = 1 }, {
		icon = createElement("ImageLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Image = buff.name and v[buff.name] or "rbxassetid://0",
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 0,
			ImageTransparency = 0,
			BackgroundTransparency = 1
		}),
		text = createElement("TextLabel", {
			Size = UDim2.new(2, 0, 0.5, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Text = formatBuffValue(buff.name, buff.value), -- inferred equivalent call
			Font = Enum.Font.GothamBold,
			TextScaled = true,
			ZIndex = 1,
			BackgroundTransparency = 1,
			TextTransparency = 0,
			TextStrokeTransparency = v2[buff.name] or 0.8,
			TextColor3 = colorsByCoordination[buff.name] or Color3.fromRGB(255, 255, 255),
			TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
		}),
		aspectRatio = createElement("UIAspectRatioConstraint")
	})
end)

local v4 = memo(function(props)
	local element = createElement("Frame", {
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53)
	}, {
		layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.Name,
			Wraps = true,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0.15, 0)
		}),
		children = createElement(React.Fragment, {}, props.children)
	})

	if props.story then
		return createElement("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, {
			content = element
		})
	end

	return createElement("BillboardGui", {
		Active = true,
		MaxDistance = 25,
		Size = UDim2.fromScale(2, 2),
		Adornee = props.adornee,
		ResetOnSpawn = false,
		AlwaysOnTop = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	}, { content = element })
end)

return (memo(function(props)
	local reduced = tbl.reduce(props.buffs, function(p, buff, layoutOrder)
		p[layoutOrder] = createElement(v3, { LayoutOrder = layoutOrder, buff = buff })

		return p
	end, {})

	return createElement(v4, { story = props.story, adornee = props.adornee }, {
		buffs = createElement(React.Fragment, {}, reduced)
	})
end))