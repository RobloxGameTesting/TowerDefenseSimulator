local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Consumables = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Consumables)

local HotbarButton = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Hotbar.HotbarButton)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Towers = Icons.Towers

local useSpring = ReactFlow.useSpring
local useSpring2 = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local joinBindings = React.joinBindings
local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef
local memo = React.memo
local Event = React.Event

local v = memo(function(props)
	local name = props.name
	local skin = props.skin
	local clicked = props.clicked

	local showConsumables = props.showConsumables

	local towerInventory = props.towerInventory
	local layoutOrder = props.LayoutOrder
	local current = name and name ~= ""
	local v = useRef(current)
	local v2, v3, v4 = useSpring({ start = 0, target = 0, damper = 0.1, speed = 20 })

	local v5, v6 = useSpring({ start = 0, target = 0, damper = 0.6, speed = 10 })

	local v7, v8 = useSpring({ start = 0, target = 0, damper = 0.6, speed = 10 })

	local v9, v10 = useSpring2(0, 1, 40, true)
	local v11, v12 = useSpring2(0, 1, 40, true)

	useEffect(function()
		if v.current ~= current then
			if current then
				v4()
				v6({ force = 3 })

				v8({ force = 3 })
			else
				v3({ force = 200 })
			end
		end

		v.current = current
	end, { current })

	local rarity = props.Rarity or Enum2.SkinRarity.Common
	local v13, name2, defaults

	if current then
		if showConsumables then
			v13 = `rbxassetid://{Consumables(name).Icon}`
			name2 = name
		else
			local troops = Troops(name)
			local v14 = skin or towerInventory[name] and towerInventory[name].Skin or "Default"
			v13 = Towers[name] and Towers[name][v14]
			defaults = troops and troops.Stats.Default.Defaults

			local v15 = troops and troops.Properties.SkinData[v14]

			if v15 then
				rarity = tonumber(v15.Rarity)

				if v15.DisplayName then
					name2 = v15.DisplayName
				else
					name2 = name
				end
			else
				name2 = name
			end

			if name2 == name and troops and troops.Properties.DisplayName then
				name2 = troops.Properties.DisplayName
			end
		end
	else
		name2 = name
	end

	return createElement("Frame", {
		Size = joinBindings({ v7, v9, v11 }):map(function(list)
			local item = list[1]
			local item2 = list[2]
			local item3 = list[3]
			local v14 = (1 + item + item2 * 0.1) * (1 - item3 * 0.12)

			return UDim2.fromScale(v14, v14)
		end),
		SizeConstraint = Enum2.SizeConstraint.RelativeYY,
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		Active = not props.dontAnimate,
		[Event.MouseEnter] = function()
			if props.dontAnimate then
				return
			end

			v10(1)
		end,
		[Event.MouseLeave] = function()
			if props.dontAnimate then
				return
			end

			v10(0)
			v12(0)
		end
	}, {
		button = createElement(HotbarButton, {
			Size = UDim2.fromScale(1, 1),
			Position = joinBindings({ v2, v5 }):map(function(list)
				return UDim2.new(0.5, list[1], 0.5 - list[2], 0)
			end),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Name = name2,
			Icon = v13 or "",
			Price = props.showPrice ~= false and defaults and defaults.Price,
			Enabled = true,
			IsTower = props.isTower == true,
			Rarity = rarity,
			picked = props.picked,
			LevelLock = props.levelLock,
			Level = props.level,
			dontAnimate = true,
			dontSpotlight = props.dontSpotlight,
			OnActivate = function()
				if name and name ~= "" and clicked then
					clicked(name)
				end
			end,
			OnPressChanged = function(p)
				if props.dontAnimate or not current then
					return
				end

				v12(p and 1 or 0)
			end,
			isGolden = props.isGolden
		})
	})
end)

local function Hotbar(props)
	local items = props.items or {}

	local showConsumables = props.showConsumables

	local towerInventory = props.towerInventory or {}
	local clicked = props.clicked

	if props.Container == false then
		return createElement(v, props)
	end

	local reduced = tbl.reduce(items, function(p, name: string, layoutOrder)
		p[tostring(layoutOrder)] = createElement(v, {
			name = name,
			showConsumables = showConsumables,
			towerInventory = towerInventory,
			clicked = clicked,
			LayoutOrder = layoutOrder,
			isGolden = props.isGolden,
			dontAnimate = props.dontAnimate,
			dontSpotlight = props.dontSpotlight
		})

		return p
	end, {})

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Size = props.Size or UDim2.fromScale(0.335, 0.844),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.6,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 3.2 }),
		uICorner = createElement("UICorner"),
		uIStroke = createElement("UIStroke", { Color = Color3.fromRGB(255, 255, 255) }),
		textLabel = createElement("TextLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum2.FontWeight.Bold,
				Enum2.FontStyle.Normal
			),
			Position = UDim2.fromScale(0, 0.037),
			Size = UDim2.fromScale(1, 0.222),
			Text = "Your Loadout",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextWrapped = true
		}),
		frame = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.648),
			Size = UDim2.fromScale(0.95, 0.593)
		}, {
			items = createElement(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1)
				},
				{
					list = createElement("UIListLayout", {
						FillDirection = Enum2.FillDirection.Horizontal,
						HorizontalAlignment = Enum2.HorizontalAlignment.Center,
						Padding = UDim.new(0, 16),
						SortOrder = Enum2.SortOrder.LayoutOrder,
						VerticalAlignment = Enum2.VerticalAlignment.Center
					}),
					items = createElement(React.Fragment, {}, reduced)
				}
			)
		})
	})
end

return memo(Hotbar)