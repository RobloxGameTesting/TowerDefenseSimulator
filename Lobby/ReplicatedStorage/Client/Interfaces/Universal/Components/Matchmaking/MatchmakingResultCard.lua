local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ItemController)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local useEffect = React.useEffect
local useTween = ReactFlow.useTween

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(191, 191, 191)),
	ColorSequenceKeypoint.new(0.3560732, Color3.fromRGB(190, 190, 190)),
	ColorSequenceKeypoint.new(0.3793677, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
})

local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.5, 0.4),
	NumberSequenceKeypoint.new(1, 1)
})

local function safeText(text: string?) -- 1 equivalent call inferred from this helper
	return text or ""
end

local function formatImageId(icon) -- 2 equivalent calls inferred from this helper
	if type(icon) == "number" then
		return `rbxassetid://{icon}`
	end

	return if type(icon) == "string" then icon else ""
end

local function getTowerIcon(value, value2)
	if type(value) ~= "string" or value == "" then
		return ""
	end

	ItemController:init()

	local success, result = pcall(function()
		return ItemController:skin(value, value2 or "Default")
	end)

	if not (success and result and result.info) then
		return ""
	end

	return formatImageId(result.info.Icon) -- inferred equivalent call
end

local function getTowerName(data)
	if type(data) ~= "table" then
		return nil
	end

	if type(data.name) == "string" then
		return data.name
	end

	if type(data.Name) == "string" then
		return data.Name
	end

	if type(data.tower) == "string" then
		return data.tower
	end

	if type(data.Tower) == "string" then
		return data.Tower
	end

	if type(data.troop) == "string" then
		return data.troop
	end

	return if type(data.Troop) == "string" then data.Troop else nil
end

local function getTowerSkin(value) -- 1 equivalent call inferred from this helper
	if type(value) ~= "table" then
		return nil
	end

	if type(value.skin) == "string" then
		return value.skin
	end

	return if type(value.Skin) == "string" then value.Skin else nil
end

local function getTowerDisplay(tower, i: number)
	if type(tower) == "string" then
		return { key = `{i}:{tower}`, icon = getTowerIcon(tower), name = tower }
	end

	if type(tower) ~= "table" then
		return { key = tostring(i), icon = "" }
	end

	local towerName = getTowerName(tower)
	local icon = formatImageId(tower.icon) -- inferred equivalent call

	if icon == "" then
		icon = getTowerIcon(towerName, getTowerSkin(tower)) -- inferred equivalent call
	end

	return {
		key = tower.key or towerName and `{i}:{towerName}` or tostring(i),
		icon = icon,
		name = towerName
	}
end

local function getTowerEntries(towers)
	local towerEntries = {}

	if type(towers) ~= "table" then
		return towerEntries
	end

	for k, item in towers do
		table.insert(towerEntries, { key = k, tower = item })
	end

	table.sort(towerEntries, function(a, b): boolean
		if type(a.key) == "number" and type(b.key) == "number" then
			return a.key < b.key
		end

		return tostring(a.key) < tostring(b.key)
	end)

	return towerEntries
end

local function createTextGradient() -- 2 equivalent calls inferred from this helper
	return createElement("UIGradient", {
		Name = "UIGradient",
		Color = colorSequence,
		Rotation = -90
	})
end

local function StatCell(props)
	local v

	if props.icon == nil then
		v = false
	else
		v = props.icon ~= ""
	end

	local v2 = {
		TextLabel = createElement("TextLabel", {
			Name = "TextLabel",
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromScale(1, 1),
			Text = safeText(props.text), -- inferred equivalent call
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 26,
			TextTransparency = props.fade,
			TextWrapped = true,
			TextXAlignment = props.textXAlignment or Enum.TextXAlignment.Right
		}, {
			UIGradient = createTextGradient(), -- inferred equivalent call
			UIStroke = createElement("UIStroke", {
				Name = "UIStroke",
				Color = Color3.fromRGB(22, 22, 22),
				Thickness = 2.5,
				Transparency = props.fade
			})
		}),
		UICorner = createElement("UICorner", { Name = "UICorner", CornerRadius = UDim.new(0, 8) }),
		UIPadding = createElement("UIPadding", { Name = "UIPadding" })
	}

	if v then
		v2.ImageLabel = createElement("ImageLabel", {
			Name = "ImageLabel",
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Image = props.icon,
			ImageTransparency = props.fade,
			Position = UDim2.fromScale(0, 0.5),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(26, 26)
		})
	end

	return createElement("Frame", {
		Name = props.name,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.9,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(0.333, -4, 0, 32)
	}, v2)
end

local function TowerIcon(props)
	return createElement("Frame", {
		Name = props.name,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = props.fade,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.fromOffset(64, 64)
	}, {
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			Name = "UIAspectRatioConstraint",
			AspectRatio = 1
		}),
		UICorner = createElement("UICorner", { Name = "UICorner", CornerRadius = UDim.new(0, 8) }),
		ImageLabel = createElement("ImageLabel", {
			Name = "ImageLabel",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Image = props.icon or "",
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Stretch,
			Size = UDim2.fromScale(1.25, 1.25)
		})
	})
end

local function MatchmakingResultCard(props)
	local index = props.index or props.layoutOrder or 1
	local v = (index - 1) * 0.01
	local v2 = props.playerPreview ~= nil

	local v3, v4 = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
		start = 0,
		target = 0
	})

	useEffect(function()
		local thread = task.delay(v, function()
			v4({ target = 1 })
		end)

		return function()
			pcall(task.cancel, thread)
		end
	end, { v })

	local mapped = v3:map(function(p)
		return 1 - p
	end)

	local mapped2 = v3:map(function(p)
		return 1 - p * 0.8
	end)

	local mapped3 = v3:map(function(p)
		return 1 - p * 0.1
	end)

	local mapped4 = v3:map(function(p)
		return UDim2.fromScale(0.5, p * 0.5)
	end)

	local children = {}

	for i, v5 in ipairs(getTowerEntries(props.towers)) do
		local towerDisplay = getTowerDisplay(v5.tower, i)

		children[`{i}:{towerDisplay.key}`] = createElement(TowerIcon, {
			name = tostring(i),
			icon = towerDisplay.icon,
			layoutOrder = i,
			fade = mapped3
		})
	end

	return createElement("Frame", {
		Name = "MatchResult",
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder or index,
		Position = props.position or UDim2.fromScale(0.5, 0.5),
		Size = props.size or UDim2.fromScale(1, 1)
	}, {
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			Name = "UIAspectRatioConstraint",
			AspectRatio = 1.5
		}),
		Card = createElement("ImageLabel", {
			Name = "MatchResult",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = mapped2,
			Image = props.backgroundImage or "",
			ImageColor3 = Color3.fromRGB(80, 80, 80),
			Position = mapped4,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1)
		}, {
			UICorner = createElement("UICorner", {
				Name = "UICorner",
				CornerRadius = UDim.new(0, 8)
			}),
			DropShadow = createElement("ImageLabel", {
				Name = "DropShadow",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Image = "rbxassetid://9239716855",
				ImageTransparency = mapped2,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.new(1, 14, 1, 14),
				SliceCenter = Rect.new(14, 14, 64, 24),
				ZIndex = -1
			}),
			Title = createElement("TextLabel", {
				Name = "Title",
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.new(0.5, 0, 0, 8),
				Size = UDim2.new(1, -16, 0, 26),
				Text = props.title or "",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 26,
				TextTransparency = mapped,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 2
			}, {
				UIGradient = createTextGradient(), -- inferred equivalent call
				Frame = createElement("Frame", {
					Name = "Frame",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = mapped,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 1, 1),
					Size = UDim2.new(0.7, 0, 0, 1)
				}, {
					UIGradient = createElement("UIGradient", {
						Name = "UIGradient",
						Transparency = numberSequence
					})
				})
			}),
			Player = createElement("ImageLabel", {
				Name = "Player",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Image = props.playerImage or "",
				ImageTransparency = v2 and 1 or mapped,
				Position = UDim2.new(0, 8, 0, 42),
				ScaleType = Enum.ScaleType.Crop,
				Size = UDim2.new(0.4, 0, 1, -90)
			}, {
				UICorner = createElement("UICorner", {
					Name = "UICorner",
					CornerRadius = UDim.new(0, 8)
				}),
				Preview = props.playerPreview
			}),
			Stats = createElement("Frame", {
				Name = "Stats",
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 1, -8),
				Size = UDim2.new(1, -16, 0, 32)
			}, {
				UIListLayout = createElement("UIListLayout", {
					Name = "UIListLayout",
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 6),
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Top
				}),
				Level = createElement(StatCell, {
					name = "Level",
					text = props.levelText,
					textXAlignment = Enum.TextXAlignment.Center,
					layoutOrder = 0,
					fade = mapped
				}),
				Triumphs = createElement(StatCell, {
					name = "Triumphs",
					text = props.triumphsText,
					icon = props.triumphIcon or "rbxassetid://5547588029",
					layoutOrder = 1,
					fade = mapped
				}),
				Loss = createElement(StatCell, {
					name = "Loss",
					text = props.lossesText,
					icon = props.lossIcon or "rbxassetid://5547582812",
					layoutOrder = 2,
					fade = mapped
				})
			}),
			Towers = createElement("Frame", {
				Name = "Towers",
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -8, 0, 42),
				Size = UDim2.new(0.55, 0, 1, -90)
			}, {
				UIGridLayout = createElement("UIGridLayout", {
					Name = "UIGridLayout",
					CellPadding = UDim2.new(0, 4, 0, 5),
					CellSize = UDim2.new(0.333, -6, 0.5, -4),
					FillDirection = Enum.FillDirection.Horizontal,
					FillDirectionMaxCells = 3,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Top
				}),
				TowerIcons = createElement(React.Fragment, {}, children)
			})
		})
	})
end

return MatchmakingResultCard