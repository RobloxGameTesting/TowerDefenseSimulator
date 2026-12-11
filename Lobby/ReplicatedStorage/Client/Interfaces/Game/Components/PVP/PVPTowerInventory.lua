local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules
local Interfaces = ReplicatedStorage.Client.Interfaces

local Content = require(Modules.Content)
local Enum2 = require(Modules.Enum)
local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local React = require(ReplicatedStorage.Shared.UI.React)
local fzy = require(Modules.fzy)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local Towers = Icons.Towers
local TowerAvailability = require(Modules.TowerAvailability)
local PVPTowerInventoryFilter = require(script.Parent.PVPTowerInventoryFilter)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local PVPTowerInventoryHotbar = require(Interfaces.Game.Components.PVP.PVPTowerInventoryHotbar)
local ImageLabel = require(Interfaces.Components.ImageLabel)
local PVPTeamDevision = require(script.Parent.PVPTeamDevision)
local PVPTeamPlayers = require(Interfaces.Game.Components.PVP.PVPTeamPlayers)
local PVPTowerInventoryTroop = require(script.Parent.PVPTowerInventoryTroop)

local Fragment = React.Fragment
local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useState = React.useState
local useMemo = React.useMemo
local useRef = React.useRef
local memo = React.memo

local v = {
	Starter = Color3.fromRGB(255, 255, 255),
	Intermediate = Color3.fromRGB(255, 255, 255),
	Advanced = Color3.fromRGB(255, 255, 255),
	Hardcore = Color3.fromRGB(153, 77, 228),
	Evolved = Color3.fromRGB(0, 208, 212),
	Exclusive = Color3.fromRGB(225, 20, 20)
}

local categories = {
	{ icon = 11702759774, text = "Offense" },
	{ icon = 11702759774, text = "Defense" },
	{ icon = 11702759774, text = "Support" }
}

local LocalPlayer = Players.LocalPlayer
local content = Content("Tower")
local content2 = Content("Consumables")
local reduced = tbl.reduce(content:GetChildren(), function(p, p2, _)
	local Stats = require(p2.Stats)
	local name = p2.Name

	local category = Stats.Properties.Category and Enum2.TowerCategory.ToString(Stats.Properties.Category) or "None"

	tbl.insert(p, { Name = name, Role = Stats.Properties.Role, Category = category, Stats = Stats })

	return p
end, {})
local reduced2 = tbl.reduce(content2:GetChildren(), function(DatasByName, p, _)
	local Data = require(p.Data)

	if Data.Disabled then
		return DatasByName
	end

	DatasByName[Data.Name] = Data
	return DatasByName
end, {})

local v2 = memo(function(props)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Size = props.Size or UDim2.new(1, 0, 0, 40)
	}, {
		divider = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(113, 113, 113),
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 0, 1, -6),
			Size = UDim2.new(1, -40, 0, 2)
		}),
		title = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.new(1, -20, 1, -10),
			Text = props.text,
			TextColor3 = props.color or Color3.new(1, 1, 1),
			TextSize = 25,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			uIStroke = createElement("UIStroke", {
				LineJoinMode = Enum.LineJoinMode.Miter,
				Thickness = 2,
				Transparency = 0.5
			})
		})
	})
end)

local v3 = memo(function(props)
	local title = props.title
	local selected = props.selected

	local reduced3 = tbl.reduce(props.troops, function(p, props2, _)
		p[props2.name] = createElement(PVPTowerInventoryTroop, {
			Visible = props2.Visible,
			LayoutOrder = props2.LayoutOrder,
			Size = props2.Size,
			banning = props2.banning,
			locallyBanning = props2.locallyBanning,
			banned = props2.banned,
			locked = props2.locked,
			equipped = props2.equipped,
			selected = props2.name == selected,
			name = props2.name,
			icon = props2.icon,
			clicked = props2.clicked,
			tooltip = props2.tooltip
		})

		return p
	end, {})

	if title == "None" or title == "Starter" then
		title = nil
	end

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = props.Size or UDim2.new(1, -12, 0, 0),
		LayoutOrder = props.LayoutOrder,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		BorderSizePixel = 0
	}, {
		title = title and createElement(v2, { text = title:upper(), color = props.color }),
		holder = createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -15, 0, 0),
			Position = UDim2.new(0.5, 0, 0, title and 40 or 0),
			AnchorPoint = Vector2.new(0.5, 0)
		}, {
			gridLayout = createElement("UIGridLayout", {
				CellPadding = UDim2.fromOffset(8, 8),
				CellSize = UDim2.fromOffset(118, 118),
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			troops = createElement(React.Fragment, {}, reduced3)
		})
	})
end)

local v4 = memo(function(props)
	local selected = props.selected

	return createElement("TextButton", {
		BackgroundColor3 = selected and Color3.new(1, 1, 1) or Color3.fromRGB(21, 21, 21),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Size = UDim2.fromScale(1, 1),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		Text = "",
		TextColor3 = Color3.fromRGB(0, 0, 0),
		TextSize = 14,
		ZIndex = 2,
		LayoutOrder = props.LayoutOrder,
		[React.Event.MouseButton1Click] = props.onClick
	}, {
		corner = createElement("UICorner"),
		stroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(7, 7, 7),
			Thickness = 2
		}),
		padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 4)
		}),
		text = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.SemiBold,
				Enum.FontStyle.Normal
			),
			LayoutOrder = 2,
			Position = UDim2.fromScale(0.5, 0.85),
			Size = UDim2.fromScale(2, 0.25),
			Text = props.text,
			TextColor3 = selected and Color3.new(0, 0, 0) or Color3.new(1, 1, 1),
			TextScaled = true,
			TextWrapped = true
		}),
		icon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = typeof(props.icon) == "number" and `rbxassetid://{props.icon}` or props.icon,
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(1, 0.8)
		}, {
			ratio = createElement("UIAspectRatioConstraint")
		})
	})
end)

return memo(function(props)
	local v5 = useFFlag(TowerAvailability.FLAG_KEY, {})
	local banningTowers = props.banningTowers == true

	local state, setState = useState("Towers")
	local v6 = banningTowers and "Towers" or state
	local _ = useGameStateValue("GameMode") == "PVP"
	local v7 = useGameStateValue("Ranked")

	local v8 = useFFlag("towers.hidden", {})
	local v9 = v8 and typeof(v8) ~= "table" and { v8 } or v8

	local state2, setState2 = useState()
	local state3, setState3 = useState()
	local state4, setState4 = useState()

	local v10 = useRef()
	local v11 = useRef()
	local hotbarClicked = props.hotbarClicked
	v10.current = props.consumableClicked
	v11.current = props.towerClicked

	local redPlayers = props.redPlayers or {}
	local bluePlayers = props.bluePlayers or {}

	local equippedTowers = props.equippedTowers or {}
	local towerInventory = props.towerInventory or {}
	local equippedConsumables = props.equippedConsumables or {}
	local selected = props.selected or ""

	local bannedTowers = props.bannedTowers or {}
	local bansPerPlayer = props.bansPerPlayer or {}

	local state5, setState5 = useState(true)

	useEffect(function()
		local userId = LocalPlayer.UserId
		local v12 = bansPerPlayer[tostring(userId)]

		if v12 == nil then
			setState5(false)
		else
			setState5(v12 > 0)
		end
	end, { bansPerPlayer })

	local v12 = useMemo(function()
		local v12 = tbl.filterList(reduced, function(p)
			return TowerAvailability.isWhitelisted(p.Name, v5)
		end)

		if state3 and state3 ~= "" then
			local mapped = tbl.map(v12, function(p)
				return p.Name
			end)

			local filtered = fzy.filter(state3, mapped, false, true)

			tbl.sort(filtered, function(list, list2): boolean
				return list[3] > list2[3]
			end)

			v12 = tbl.reduce(filtered, function(p, list)
				tbl.insert(p, v12[list[1]])
				return p
			end, {})
		end

		if state2 and state2 ~= "" then
			local v13 = Enum2.TowerRole[state2]
			v12 = tbl.filter(v12, function(p): boolean
				return p.Role == v13
			end)
		end

		return tbl.reduce(v12, function(p, p2, _)
			if tbl.find(v9, p2.Name) then
				return p
			end

			if not p[p2.Category] then
				p[p2.Category] = {}
			end

			tbl.insert(p[p2.Category], p2)
			return p
		end, {})
	end, { state2, state3, v5, v9 })

	local v13 = useMemo(function()
		local v13 = reduced2

		if state4 and state4 ~= "" then
			v13 = tbl.clone(reduced)

			local mapped = tbl.map(v13, function(p)
				return p.Name
			end)

			local filtered = fzy.filter(state4, mapped, false, true)

			tbl.sort(filtered, function(list, list2): boolean
				return list[3] > list2[3]
			end)

			v13 = tbl.reduce(filtered, function(p, list)
				tbl.insert(p, v13[list[1]])
				return p
			end, {})
		end

		return tbl.reduce(v13, function(p, p2, _)
			local str = Enum2.ConsumableRarity.ToString(p2.Rarity)

			if not p[str] then
				p[str] = {}
			end

			tbl.insert(p[str], p2)
			return p
		end, {})
	end, { state4 })

	local v14 = useMemo(function()
		local children = {}

		for k, v14 in v12 do
			local troops = {}
			local v15 = k == "Exclusive"

			if v15 then
				continue
			end

			for k2, v16 in v14 do
				local v17 = towerInventory[v16.Name]

				local v18 = tbl.find(equippedTowers, v16.Name) ~= nil
				local v19 = not v17

				if not (not v19 or not v15 or banningTowers) then
					continue
				end

				local banned = tbl.find(bannedTowers, v16.Name) ~= nil

				local skin = v17 and v17.Skin or "Default"
				local icon = Towers[v16.Name][skin]
				local v20 = v16
				troops[v16.Name] = {
					Size = UDim2.fromOffset(118, 118),
					LayoutOrder = k2,
					name = v16.Name,
					icon = icon,
					selected = false,
					equipped = not banned and not banningTowers and v18,
					locked = not banned and not banningTowers and v19,
					banned = banned,
					banning = banningTowers,
					locallyBanning = state5,
					clicked = function()
						if v11.current and (v17 or banningTowers) then
							v11.current(v20.Name)
						end
					end
				}
			end

			if next(troops) then
				children[k] = createElement(v3, {
					title = `{k} TOWERS`,
					color = v[k],
					troops = troops,
					selected = selected,
					LayoutOrder = k == "None" and 0 or Enum2.TowerCategory[k] or 0
				})
			end
		end

		return children
	end, { towerInventory, equippedTowers, v12, selected, bannedTowers, banningTowers, state5 })

	local v15 = useMemo(function()
		local children = {}

		for k, v15 in v13 do
			local v16 = k == "Exclusive"
			local troops = {}

			for k2, v17 in v15 do
				local equipped = tbl.find(equippedConsumables, v17.Name) ~= nil

				if v16 or not v17.PVP then
					continue
				end

				local v18 = v17
				troops[v17.Name] = {
					Size = UDim2.fromOffset(118, 118),
					LayoutOrder = k2,
					name = v17.Name,
					icon = v17.Icon,
					selected = false,
					equipped = equipped,
					locked = false,
					tooltip = {
						header = v17.Name,
						subject = "Consumable Stats",
						content = {
							{
								Text = `Description: {v17.Description}`
							}
						}
					},
					banned = false,
					banning = false,
					locallyBanning = false,
					clicked = function()
						if v10.current then
							v10.current(v18.Name)
						end
					end
				}
			end

			if not next(troops) then
				continue
			end

			local title = k == "Common" and "None" or k

			children[title] = createElement(v3, {
				title = title,
				troops = troops,
				selected = selected,
				color = v[title],
				LayoutOrder = title == "None" and 0 or Enum2.ConsumableRarity[title] or 0,
				consumable = true
			})
		end

		return children
	end, { v13, equippedConsumables })

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 1),
		Position = props.Position or UDim2.new(0.5, 0, 1, 5),
		Size = props.Size or UDim2.fromScale(0.7, 1),
		BackgroundColor3 = Color3.fromRGB(12, 12, 12),
		BackgroundTransparency = 0.35,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 2
	}, {
		corner = createElement("UICorner"),
		sizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(1200, 1e999) }),
		close = not v7 and props.leaveClicked and createElement(IconButton, {
			Position = UDim2.new(1, -30, 0, -20),
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(44, 44),
			Color = Color3.fromRGB(255, 60, 60),
			Clicked = props.leaveClicked,
			LayoutOrder = 10
		}),
		inventory = createElement("ScrollingFrame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 0.85),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			TopImage = "",
			BottomImage = "",
			Visible = v6 == "Towers"
		}, {
			list = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			padding = createElement("UIPadding", { PaddingBottom = UDim.new(0, 10) }),
			filter = createElement(PVPTowerInventoryFilter, {
				Size = UDim2.new(1, -35, 0, 48),
				category = state2,
				categories = categories,
				categoryChanged = useCallback(function(p)
					setState2(p)
				end, {}),
				onSearch = useCallback(function(p)
					setState3(p)
				end, {})
			}),
			categories = createElement(Fragment, {}, v14)
		}),
		consumables = createElement("ScrollingFrame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 0.85),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			TopImage = "",
			BottomImage = "",
			Visible = v6 == "Consumables"
		}, {
			list = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			padding = createElement("UIPadding", { PaddingBottom = UDim.new(0, 10) }),
			filter = createElement(PVPTowerInventoryFilter, {
				Size = UDim2.new(1, -35, 0, 48),
				category = "",
				categories = {},
				onSearch = useCallback(function(p)
					setState4(p)
				end, {})
			}),
			consumables = createElement(Fragment, {}, v15)
		}),
		players = createElement(
			PVPTeamDevision,
			{
				Size = UDim2.new(1, 0, 0.12, 0),
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				backgroundCornerRadius = 4
			},
			{
				leftTeamPlayers = #redPlayers > 0 and createElement(PVPTeamPlayers, {
					Size = UDim2.fromScale(0.36, 1),
					Position = UDim2.fromScale(0.01, 0.47),
					AnchorPoint = Vector2.new(0, 0.5),
					player1 = redPlayers[1],
					player2 = redPlayers[2],
					team = "Red",
					bansPerPlayer = bansPerPlayer
				}),
				rightTeamPlayers = #bluePlayers > 0 and createElement(PVPTeamPlayers, {
					Size = UDim2.fromScale(0.36, 1),
					Position = UDim2.fromScale(0.99, 0.47),
					AnchorPoint = Vector2.new(1, 0.5),
					player1 = bluePlayers[1],
					player2 = bluePlayers[2],
					team = "Blue",
					bansPerPlayer = bansPerPlayer
				}),
				hotbar = createElement(PVPTowerInventoryHotbar, {
					Size = UDim2.fromScale(0.335, 0.844),
					showConsumables = v6 == "Consumables",
					towerInventory = props.towerInventory,
					clicked = useCallback(function(p)
						if hotbarClicked then
							hotbarClicked(v6, p)
						end
					end, { v6, hotbarClicked }),
					items = tbl.reduce({ 1, 2, 3, 4 }, function(p, p2)
						if v6 ~= "Towers" then
							tbl.insert(p, equippedConsumables[p2] or "")

							return p
						end

						local equippedTower = equippedTowers[p2]
						tbl.insert(p, not TowerAvailability.isWhitelisted(equippedTower, v5) and "" or equippedTower)
						return p
					end, {})
				})
			}
		),
		tabs = createElement("Frame", {
			Size = UDim2.new(0.08, 0, 1, 0),
			Position = UDim2.new(0, -10, 0, 0),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Visible = not banningTowers
		}, {
			list = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 10)
			}),
			towers = createElement(v4, {
				LayoutOrder = 1,
				selected = v6 == "Towers",
				text = "Towers",
				icon = "rbxassetid://6053788302",
				onClick = useCallback(function()
					setState("Towers")
				end, {})
			}),
			consumables = createElement(v4, {
				LayoutOrder = 2,
				selected = v6 == "Consumables",
				text = "Items",
				icon = "rbxassetid://17409006603",
				onClick = useCallback(function()
					setState("Consumables")
				end, {})
			})
		}),
		shadow = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.85),
			Size = UDim2.new(1, -2, 0.08, 0),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			ZIndex = -1
		}, {
			uIGradient = createElement("UIGradient", {
				Rotation = -90,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
			})
		}),
		dropShadow = createElement(ImageLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Image = "rbxassetid://9239716855",
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 14, 1, 14),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = -1
		})
	}, props.children)
end)