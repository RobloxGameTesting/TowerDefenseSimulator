local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local TowerAbilityIcons = require(ReplicatedStorage.Shared.Modules.TowerAbilityIcons)

local createElement = React.createElement

local function toAssetId(value) -- 5 equivalent calls inferred from this helper
	if typeof(value) == "number" then
		return `rbxassetid://{value}`
	end

	return if typeof(value) == "string" then value else nil
end

local function LongStatComponent(props)
	local children = {}

	if props.description and props.description ~= "" then
		children.description = createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			LayoutOrder = 1,
			RichText = true,
			Size = UDim2.fromScale(1, 0),
			Text = props.description,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 23,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 999
		})
	end

	for k, v in props.content or {} do
		children[`content{k}`] = createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			LayoutOrder = k + 1,
			RichText = true,
			Size = UDim2.fromScale(1, 0),
			Text = v.Text or "",
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 23,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 999
		})
	end

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.fromScale(1, 0),
		ZIndex = 30
	}, {
		descriptions = createElement(
			"Frame",
			{
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(65, 30),
				Size = UDim2.new(1, -70, 0, 0)
			},
			{
				uIListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 5),
					SortOrder = Enum.SortOrder.LayoutOrder
				})
			},
			children
		),
		title = createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromOffset(60, 0),
			RichText = true,
			Text = props.title,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 24,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 999
		}),
		imageLabel = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = toAssetId(props.icon) or "rbxassetid://5577896808", -- inferred equivalent call
			Size = UDim2.fromOffset(55, 55),
			ZIndex = 56
		})
	})
end

local function SectionSplitter(p)
	return createElement(
		"Frame",
		{ BackgroundTransparency = 1, LayoutOrder = p.layoutOrder, Size = UDim2.new(1, 0, 0, 30) },
		{
			line = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(193, 193, 193),
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				LayoutOrder = 1,
				Size = UDim2.fromOffset(100, 3),
				ZIndex = 999
			}, {
				uIFlexItem = createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill })
			}),
			title = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.new(0, 10, 0.5, 0),
				Text = p.title,
				TextColor3 = Color3.fromRGB(255, 174, 34),
				TextSize = 24,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 999
			}, {
				uIPadding = createElement("UIPadding", {
					PaddingBottom = UDim.new(0, 3),
					PaddingRight = UDim.new(0, 15)
				})
			}),
			uIListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			uIPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 20),
				PaddingRight = UDim.new(0, 20)
			})
		}
	)
end

local function getAbilityIcon(data, ability)
	local towerStats = data.towerStats

	for _, v in towerStats and towerStats.Abilities or {} do
		if not (v.Name == ability.Header or v.DisplayName == ability.Header) then
			continue
		end

		local icon = TowerAbilityIcons.getIcon(data.towerAsset, data.towerSkin, v)

		if icon ~= nil then
			return toAssetId(icon) -- inferred equivalent call
		end
	end

	return toAssetId(ability.Icon) -- inferred equivalent call
end

local function getOptionIcon(upgradeOptions, icon)
	local assetId = toAssetId(icon) -- inferred equivalent call

	if assetId and string.find(assetId, "rbxasset", 1, true) == 1 then
		return assetId
	end

	for _, v in upgradeOptions or {} do
		for _, v2 in v.Values or {} do
			if v2.Name == icon or v2.Value == icon then
				return toAssetId(v2.Icon) -- inferred equivalent call
			end
		end
	end

	return nil
end

local function substituteTowerStats(text: string, towerStats) -- 1 equivalent call inferred from this helper
	return string.gsub(text, "%${(.-)}", function(value)
		local v = towerStats and towerStats.Attributes

		for _, v2 in string.split(value, ".") do
			if type(v) ~= "table" or v[v2] == nil then
				return ""
			end

			v = v[v2]
		end

		if v == nil then
			return ""
		end

		return (tostring(v))
	end)
end

local function getText(value) -- 4 equivalent calls inferred from this helper
	if typeof(value) == "string" then
		return (string.lower(value))
	end

	return ""
end

local function isSummonedUnitAbility(data): boolean
	local text = getText(data.Subject) -- inferred equivalent call

	if text == "active ability" then
		return false
	elseif text == "unit" then
		return true
	end

	local text2 = getText(data.Header) -- inferred equivalent call
	local text3 = getText(data.Description) -- inferred equivalent call

	if
		string.find(text2, "unit", 1, true) ~= nil
		or string.find(text3, "summon", 1, true) ~= nil
		or string.find(text3, "spawn", 1, true) ~= nil
	then
		return true
	end

	for _, v in data.Content or {} do
		if string.find(getText(v.Text), "spawn time", 1, true) ~= nil then -- inferred equivalent call
			return true
		end
	end

	return false
end

local function addAbilityRows(children, props, list, p: number, p2: string, p3: string, title: string)
	if #list == 0 then
		return p
	end

	local layoutOrder = p + 1
	children[p2] = createElement(SectionSplitter, { layoutOrder = layoutOrder, title = title })

	for _, item in list do
		local ability = item.ability

		layoutOrder += 1
		children[`{p3}{item.index}`] = createElement(LongStatComponent, {
			content = ability.Content,
			description = ability.Description,
			icon = getAbilityIcon(props, ability),
			layoutOrder = layoutOrder,
			title = ability.Header or "Ability"
		})
	end

	return layoutOrder
end

local function createRows(props)
	local children = {}
	local v = 0
	local plotData = props.plotData or {}
	local towerAbility = plotData["Tower Ability"]
	local towerOptions = plotData["Tower Options"]

	if towerAbility and #towerAbility > 0 then
		local v2 = {}
		local v3 = {}

		for k, ability in towerAbility do
			local v4 = { ability = ability, index = k }

			if isSummonedUnitAbility(ability) then
				table.insert(v2, v4)
			else
				table.insert(v3, v4)
			end
		end

		v = addAbilityRows(
			children,
			props,
			v2,
			addAbilityRows(children, props, v3, v, "abilitiesSection", "ability", "• Abilities"),
			"summonedUnitsSection",
			"summonedUnit",
			"• Summoned Units"
		)
	end

	if not (towerOptions and #towerOptions > 0) then
		return children
	end

	local layoutOrder = v + 1
	children.towerOptionsSection = createElement(SectionSplitter, {
		layoutOrder = layoutOrder,
		title = "• Support Tower Options"
	})

	for k, towerOption in towerOptions do
		local content = {}

		for k2, v2 in towerOption.Content or {} do
			content[k2] = {
				Text = substituteTowerStats(v2.Text or "", props.towerStats) -- inferred equivalent call
			}
		end

		layoutOrder += 1
		local formatted = `towerOption{k}`
		local v2 = {
			content = content,
			icon = getOptionIcon(props.upgradeOptions, towerOption.Icon),
			layoutOrder = layoutOrder,
			title = 0
		}
		local title

		if towerOption.Color then
			title = `<font color="{towerOption.Color}">{towerOption.Header}</font>`
		else
			title = towerOption.Header
		end

		v2.title = title
		children[formatted] = createElement(LongStatComponent, v2)
	end

	return children
end

local function OtherOptionsTowerInformation(p)
	local rows = createRows(p)
	local v = next(rows) ~= nil

	return createElement("Frame", {
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.2,
		Position = UDim2.fromScale(0.451907, 0.0642241),
		Size = UDim2.fromOffset(481, 517),
		ZIndex = 12
	}, {
		uICorner = createElement("UICorner"),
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
		emptyState = not v and createElement(
			"Frame",
			{ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 25 },
			{
				thinking = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://85032210421620",
					ImageTransparency = 0.9,
					Position = UDim2.fromScale(0.5, 0.43),
					ScaleType = Enum.ScaleType.Fit,
					Size = UDim2.fromScale(0.6, 0.6),
					ZIndex = 26
				}),
				message = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamMedium,
					Position = UDim2.fromScale(0.5, 0.77),
					Size = UDim2.fromScale(0.9, 0.07),
					Text = "No Other Stats to show!",
					TextColor3 = Color3.new(1, 1, 1),
					TextScaled = true,
					TextWrapped = true,
					ZIndex = 26
				})
			}
		),
		scrollingFrame = v and createElement("ScrollingFrame", {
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
				Padding = UDim.new(0, 20),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		}, rows),
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 15),
			PaddingLeft = UDim.new(0, 15),
			PaddingRight = UDim.new(0, 15),
			PaddingTop = UDim.new(0, 15)
		})
	})
end

return React.memo(OtherOptionsTowerInformation)