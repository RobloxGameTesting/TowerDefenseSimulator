local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Icons2 = require(ReplicatedStorage.Client.Interfaces.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local v = { "Range", "Damage", "Cooldown", "Limit" }
local v2 = { "CurrentDamage", "MaxDamage", "BaseDamage" }

local v3 = {
	HiddenDetection = { Name = "Hidden", Icon = "Hidden", Text = "Hidden Detection" },
	FlyingDetection = { Name = "Flying", Icon = "Flying", Text = "Flying Detection" },
	LeadDetection = { Name = "Lead", Icon = "Lead", Text = "Lead Detection" },
	FreezeImmune = { Name = "Freeze Immune", Icon = "FreezeImmune", Text = "Freeze Immunity" },
	StunImmune = { Name = "Stun Immune", Icon = "StunImmune", Text = "Stun Immunity" }
}

local function formatPercent(p: number) -- 1 equivalent call inferred from this helper
	local v4 = math.round(p * 10) / 10

	if v4 == math.floor(v4) then
		return (tostring(v4))
	end

	return string.format("%.1f", v4)
end

local function formatSignedPercent(coordinationDamageBonus: number) -- 1 equivalent call inferred from this helper
	local v4 = coordinationDamageBonus > 0 and "+" or ""
	local v5 = formatPercent(coordinationDamageBonus) -- inferred equivalent call
	return `{v4}{v5}%`
end

local function getCoordinationDamageBonusText(p) -- 1 equivalent call inferred from this helper
	local attributes = p and p.Attributes
	local coordinationDamageBonus = attributes and attributes.CoordinationDamageBonus

	if type(coordinationDamageBonus) ~= "number" or math.abs(coordinationDamageBonus) < 0.05 then
		return nil
	end

	return formatSignedPercent(coordinationDamageBonus) -- inferred equivalent call
end

local function toAssetId(icon) -- 1 equivalent call inferred from this helper
	if typeof(icon) == "number" then
		return `rbxassetid://{icon}`
	end

	return if typeof(icon) == "string" then icon else nil
end

local function statFrame(props)
	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			LayoutOrder = props.layoutOrder,
			Size = UDim2.new(1, 0, 0, 60),
			ZIndex = 30
		},
		{
			imageLabel = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Image = toAssetId(props.icon) or Icons.Locked, -- inferred equivalent call
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(55, 55),
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 56
			}),
			title = createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.SemiBold,
					Enum.FontStyle.Normal
				),
				Size = UDim2.new(1, -(props.valueWidth or 0), 1, 0),
				Text = props.title,
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 24,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 999
			}, {
				uIPadding = createElement("UIPadding", { PaddingLeft = UDim.new(0, 55) })
			}),
			value = createElement("TextLabel", {
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.SemiBold,
					Enum.FontStyle.Normal
				),
				Size = UDim2.fromScale(1, 1),
				Text = props.value or "",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 24,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 999
			}, {
				uIPadding = createElement("UIPadding", { PaddingRight = UDim.new(0, 2) })
			})
		}
	)
end

local function createStatRows(towerStats, statusEffects, damageStats)
	local children = {}
	local count = 0

	if towerStats then
		for _, title in v do
			local v4 = towerStats[title]

			if v4 == nil then
				continue
			end

			count += 1
			children[title] = createElement(statFrame, {
				icon = Icons[title] or Icons.Locked,
				layoutOrder = count,
				title = title,
				value = tostring(v4)
			})
		end

		for _, v4 in v2 do
			for _, v5 in damageStats or {} do
				if v5.Name == v4 then
					count += 1
					children[v4] = createElement(statFrame, {
						icon = v5.Icon,
						layoutOrder = count,
						title = v5.Tooltip,
						value = tostring(v5.Value),
						valueWidth = 95
					})
					break
				end
			end
		end

		local coordinationDamageBonusText = getCoordinationDamageBonusText(towerStats) -- inferred equivalent call

		if coordinationDamageBonusText then
			count += 1
			children.CoordinationDamageBonus = createElement(statFrame, {
				icon = Icons2.Coordination,
				layoutOrder = count,
				title = "Coord. Damage",
				value = coordinationDamageBonusText
			})
		end
	end

	local nameSet = {}
	local function pushBadge(k: string)
		local v4 = v3[k]

		if not v4 or nameSet[v4.Name] then
			return
		end

		nameSet[v4.Name] = true
		count += 1
		children[v4.Name] = createElement(statFrame, {
			icon = Icons2[v4.Icon],
			layoutOrder = count,
			title = v4.Text,
			value = ""
		})
	end

	if towerStats and towerStats.Detections then
		for k, detection in towerStats.Detections do
			if detection then
				pushBadge(k)
			end
		end
	end

	if statusEffects then
		for k, item in statusEffects do
			if item then
				pushBadge(k)
			end
		end
	end

	return children
end

local function TowerInformationStatsPanel(props)
	local statRows = createStatRows(props.towerStats, props.statusEffects, props.damageStats)

	return createElement("Frame", {
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.2,
		Position = UDim2.fromScale(0.035472, 0.24239),
		Size = UDim2.fromOffset(341, 414),
		ZIndex = 12
	}, {
		uIStroke = createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 2,
			Transparency = 0.5
		}, {
			uIGradient = createElement("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
			})
		}),
		scrollingFrame = createElement("ScrollingFrame", {
			Active = true,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BottomImage = "",
			CanvasSize = UDim2.new(),
			MidImage = "rbxassetid://95591733073455",
			ScrollBarImageTransparency = 0.2,
			ScrollBarThickness = 4,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			TopImage = "",
			VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
			ZIndex = 25
		}, {
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		}, statRows),
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 15),
			PaddingLeft = UDim.new(0, 15),
			PaddingRight = UDim.new(0, 15),
			PaddingTop = UDim.new(0, 15)
		}),
		uICorner = createElement("UICorner")
	})
end

return React.memo(TowerInformationStatsPanel)