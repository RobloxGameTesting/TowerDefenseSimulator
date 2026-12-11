local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local Views = ReplicatedStorage.Client.Interfaces.Universal.Views
local Components = ReplicatedStorage.Client.Interfaces.Lobby.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)
local Skills = require(ReplicatedStorage.Shared.Data.Skills)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local usePropertyValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePropertyValue)

local useMediaQuery = require(Hooks.useMediaQuery)

local HudButton = require(script.HudButton)
local HudCurrency = require(script.HudCurrency)
local Hotbar = require(Views.Hotbar)
local Level = require(Components.Level)
local PartyBar = require(script.PartyBar)
local HudPlayButton = require(script.HudPlayButton)

local Fragment = React.Fragment
local createElement = React.createElement
local useMemo = React.useMemo
local memo = React.memo

local v = {
	store = {
		name = "Store",
		view = "Shop",
		icon = Icons.Shop,
		iconPosition = UDim2.fromScale(0.36, 0.7),
		iconSize = UDim2.fromScale(0.5, 0.5),
		phoneIconPosition = UDim2.fromScale(0.5, 0.5),
		phoneIconSize = UDim2.fromScale(0.9, 0.9),
		color = Color3.fromRGB(255, 0, 0),
		strokeColor = Color3.fromRGB(255, 135, 135),
		layoutOrder = -3,
		large = true
	},
	party = {
		name = "Party",
		icon = Icons.Party,
		iconPosition = UDim2.fromScale(0.5, 0.45),
		iconSize = UDim2.fromScale(1, 1),
		color = Color3.fromRGB(0, 255, 0),
		strokeColor = Color3.fromRGB(85, 255, 127),
		layoutOrder = 2
	},
	items = {
		name = "Items",
		view = "Inventory",
		spotLight = "Inventory",
		icon = 89647050840867,
		iconPosition = UDim2.fromScale(0.35, 0.8),
		iconSize = UDim2.fromScale(0.7, 0.7),
		phoneIconPosition = UDim2.fromScale(0.5, 0.5),
		phoneIconSize = UDim2.fromScale(0.9, 0.9),
		color = Color3.fromRGB(0, 170, 255),
		strokeColor = Color3.fromRGB(146, 230, 255),
		layoutOrder = -2,
		large = true
	},
	quests = {
		name = "Quests",
		icon = Icons.Quests,
		iconPosition = UDim2.fromScale(0.5, 0.35),
		iconSize = UDim2.fromScale(0.85, 0.85),
		color = Color3.fromRGB(255, 170, 0),
		strokeColor = Color3.fromRGB(255, 191, 102),
		layoutOrder = 5
	},
	book = {
		name = "Index",
		view = "LogBook",
		icon = Icons.LogBook,
		iconPosition = UDim2.fromScale(0.5, 0.35),
		color = Color3.fromRGB(160, 71, 43),
		strokeColor = Color3.fromRGB(158, 104, 88),
		layoutOrder = 6
	},
	skills = {
		name = "Skills",
		view = "Skills",
		showIfAvailable = true,
		icon = Icons.Skills,
		iconPosition = UDim2.fromScale(0.5, 0.35),
		iconSize = UDim2.fromScale(0.85, 0.85),
		color = Color3.fromRGB(131, 43, 160),
		strokeColor = Color3.fromRGB(158, 88, 158),
		layoutOrder = 7,
		levelLock = Skills.level
	}
}

local v2 = {
	coins = {
		name = "Coins",
		layoutOrder = 1,
		icon = Icons.Coins,
		textColor = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(254, 243, 23)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(216, 101, 0))
		}),
		textStrokeColor = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 21, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(83, 69, 18))
		})
	},
	gems = {
		name = "Gems",
		layoutOrder = 2,
		icon = Icons.Gems,
		textColor = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 201, 246)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 100, 234))
		}),
		textStrokeColor = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(107, 36, 94)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(102, 38, 99))
		})
	},
	skillCredits = {
		name = "Skill Credits",
		layoutOrder = 3,
		view = "Skills",
		icon = Icons.SkillPoints,
		showIfAvailable = true,
		textColor = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(201, 246, 209)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 235, 107))
		}),
		textStrokeColor = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 107, 68)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(38, 102, 70))
		})
	}
}

local v3 = memo(function(props)
	local achievements = props.achievements or {}
	local clicked = props.clicked
	local visible = props.Visible
	local level = props.level
	local phone = props.phone

	local v3 = useMemo(function()
		local count = 0

		for _, achievement in achievements do
			if achievement ~= true and achievement.completed then
				count += 1
			end
		end

		return count
	end, { achievements })

	local reduced = tbl.reduce(v, function(p, props2, p2)
		local v4 = {
			Visible = visible,
			LayoutOrder = props2.layoutOrder,
			large = props2.large,
			name = props2.spotLight,
			icon = props2.icon,
			iconSize = props2.iconSize,
			iconPosition = props2.iconPosition,
			levelLock = props2.levelLock,
			level = level,
			displayName = props2.name,
			text = props2.name and props2.name:upper(),
			color = props2.color,
			strokeColor = props2.strokeColor,
			gradient = props2.gradient,
			gradientRotation = props2.gradientRotation,
			notifications = 0,
			clicked = 0
		}
		local notifications

		if p2 == "book" and v3 > 0 then
			notifications = v3
		end

		v4.notifications = notifications

		function v4.clicked()
			if clicked then
				clicked(props2.view or props2.name)
			end
		end

		p[p2] = createElement(HudButton, v4)

		return p
	end, {})

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromScale(phone and 0.09 or 0.12, 0),
		LayoutOrder = 1
	}, {
		padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, phone and 9 or 16)
		}),
		minSize = createElement("UISizeConstraint", {
			MinSize = Vector2.new(phone and 80 or 150, 0),
			MaxSize = Vector2.new(200, 1e999)
		}),
		listLayout = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, phone and 4 or 8),
			Wraps = true
		}),
		components = createElement(Fragment, {}, reduced)
	})
end)

local v4 = memo(function(props)
	local visible = props.Visible
	local phone = props.phone == true
	local v4 = phone and 1.2 or 1
	local reduced = tbl.reduce(
		{ coins = props.coins, gems = props.gems, skillCredits = props.skillCredits },
		function(p, currency, p2)
			local v5 = v2[p2]

			if v5.showIfAvailable and (not currency or currency <= 0) then
				return p
			end

			p[p2] = createElement(HudCurrency, {
				Size = UDim2.fromScale(0, v4 * 0.435),
				Visible = visible,
				LayoutOrder = v5.layoutOrder,
				name = v5.name,
				icon = v5.icon,
				view = v5.view,
				currency = currency,
				textColor = v5.textColor,
				textStrokeColor = v5.textStrokeColor,
				phone = phone
			})

			return p
		end,
		{}
	)

	return createElement("Frame", {
		BackgroundTransparency = 1,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Size = UDim2.fromScale(phone and 0.1 or 0.15066, 0.21222000000000002),
		LayoutOrder = 2
	}, {
		uIListLayout = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		minSize = createElement("UISizeConstraint", {
			MinSize = Vector2.new(phone and 50 or 100, 0),
			MaxSize = Vector2.new(240, 1e999)
		}),
		components = createElement(Fragment, {}, reduced)
	})
end)

local function Hud(props)
	local visible = props.Visible ~= false
	local phone = not useMediaQuery("large")

	local onlyShowCurrencies = props.onlyShowCurrencies == true

	local v5 = usePropertyValue(TextChatService.ChatWindowConfiguration, "AbsoluteSize")

	local v6 = (phone or onlyShowCurrencies) and 0 or v5.Y + 96

	local v7 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1
	}

	local v8 = {
		Size = UDim2.new(1, 0, 1, -v6),
		Position = UDim2.fromOffset(0, v6),
		BackgroundTransparency = 1
	}

	local v9 = { SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = 0, Padding = 0 }
	local verticalAlignment

	if phone or onlyShowCurrencies or not (v5.Y > 0) then
		verticalAlignment = Enum.VerticalAlignment.Center
	else
		verticalAlignment = Enum.VerticalAlignment.Top
	end

	v9.VerticalAlignment = verticalAlignment

	v9.Padding = UDim.new(0, 15)
	local children = {
		uIListLayout = createElement("UIListLayout", v9),
		buttons = 0,
		currencies = 0
	}
	local buttons

	if not onlyShowCurrencies then
		buttons = createElement(v3, {
			Visible = visible,
			clicked = props.buttonClicked,
			achievements = props.achievements,
			level = props.level,
			phone = phone
		})
	end

	children.buttons = buttons

	children.currencies = createElement(v4, {
		Visible = visible,
		phone = phone,
		skillCredits = props.skillCredits,
		coins = props.coins,
		gems = props.gems
	})
	return createElement("Frame", v7, {
		leftElements = createElement("Frame", v8, children),
		centerElements = createElement("Frame", {
			Size = UDim2.new(1, 0, 1, -8),
			BackgroundTransparency = 1,
			Visible = onlyShowCurrencies ~= true
		}, {
			uIListLayout = createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				HorizontalAlignment = Enum.HorizontalAlignment.Center
			}),
			level = createElement(Level, {
				visible = visible,
				layoutOrder = 3,
				exp = props.exp,
				maxExp = props.maxExp,
				level = props.level
			}),
			hotbar = createElement(Hotbar, { Visible = visible, LayoutOrder = 2 })
		}),
		matchmaking = createElement("Frame", {
			Size = UDim2.fromOffset(200, 10),
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -140 * (phone and 0.65 or 1)),
			BackgroundTransparency = 1,
			Visible = props.showPlayButton ~= false and onlyShowCurrencies ~= true
		}, {
			aspectRatio = createElement("UIAspectRatioConstraint", {
				AspectRatio = 4,
				AspectType = Enum.AspectType.ScaleWithParentSize
			}),
			playButton = createElement(HudPlayButton, {
				Visible = visible,
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				disableAspectRatio = true,
				phone = phone,
				LayoutOrder = 1
			}),
			partyMembers = createElement(PartyBar, {
				Visible = visible,
				LayoutOrder = 2,
				phone = phone,
				leader = props.partyLeader,
				members = props.partyMembers,
				clicked = props.partyClicked
			})
		})
	})
end

return memo(Hud)