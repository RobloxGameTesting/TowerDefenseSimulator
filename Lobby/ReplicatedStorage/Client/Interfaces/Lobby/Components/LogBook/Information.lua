local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Modules = ReplicatedStorage.Client.Modules
local Hooks = Interfaces.Hooks

local Comma = require(Modules.Comma)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Icons = require(Interfaces.LegacyInterface.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local UltimateList = require(ReplicatedStorage.Packages.UltimateList)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useActiveSeasons = require(ReplicatedStorage.Client.Interfaces.Hooks.useActiveSeasons)

local Achievement = require(Interfaces.Lobby.Components.Achievements.Achievement)
local Button = require(Interfaces.Components.Button)
local EnemyGameModeDisplay = require(Interfaces.Lobby.Utility.EnemyGameModeDisplay)
local EnemyGameModeLookup = require(Interfaces.Lobby.Utility.EnemyGameModeLookup)
local FilterButton = require(Interfaces.Universal.Components.Inventory.FilterButton)
local FilterList = require(Interfaces.Universal.Components.Inventory.FilterList)
local InfoFrame = require(script.Parent.InfoFrame)
local BattlepassPreview = require(Interfaces.Lobby.Components.Battlepass.BattlepassPreview)
local SearchBar = require(Interfaces.Universal.Components.Inventory.SearchBar)
local Tooltip = require(Interfaces.Components.Tooltip)

local useContentEnemy = require(Hooks.useContentEnemy)
local useEnemyGameModes = require(Hooks.useEnemyGameModes)
local useMediaQuery = require(Hooks.useMediaQuery)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local useMemo = React.useMemo
local memo = React.memo
local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding
local useState = React.useState
local useSpring = ReactFlow.useSpring

local DataSources = UltimateList.DataSources
local Dimensions = UltimateList.Dimensions
local Renderers = UltimateList.Renderers
local ScrollingFrame = UltimateList.Components.ScrollingFrame

local v = {
	{ filterName = "Unlocked", active = false },
	{ filterName = "Locked", active = false }
}

local v2 = { Unlocked = true, Locked = true }

local v3 = {
	{ filterName = "Unlocked", active = false },
	{ filterName = "Locked", active = false },
	{ divider = true },
	{
		filterName = Enum2.Difficulty.ToString(Enum2.Difficulty.VeryEasy),
		active = false
	},
	{
		filterName = Enum2.Difficulty.ToString(Enum2.Difficulty.Easy),
		active = false
	},
	{
		filterName = Enum2.Difficulty.ToString(Enum2.Difficulty.Normal),
		active = false
	},
	{
		filterName = Enum2.Difficulty.ToString(Enum2.Difficulty.Hard),
		active = false
	},
	{
		filterName = Enum2.Difficulty.ToString(Enum2.Difficulty.Insane),
		active = false
	}
}

local function cloneFilterList(items)
	local filterList = {}

	for k, item in items do
		filterList[k] = {
			filterName = item.filterName,
			active = item.active == true,
			divider = item.divider == true
		}
	end

	return filterList
end

local function getActiveFilters(state)
	local filterNameSet = {}

	for _, item in state do
		if item.active and item.filterName then
			filterNameSet[item.filterName] = true
		end
	end

	return filterNameSet
end

local function updateFilterList(items, p: string, active: boolean)
	local result = {}

	for k, item in items do
		if item.filterName == p then
			result[k] = { filterName = item.filterName, active = active, divider = item.divider }
		else
			result[k] = item
		end
	end

	return result
end

local function reconcileFilterList(items, items2)
	local filterNameSet = {}

	for _, item in items2 do
		if item.filterName and item.active then
			filterNameSet[item.filterName] = true
		end
	end

	local result = {}

	for k, item in items do
		result[k] = {
			filterName = item.filterName,
			active = item.filterName and filterNameSet[item.filterName] == true,
			divider = item.divider
		}
	end

	return result
end

local function getEnemyFilterList(enemies)
	local filterList = cloneFilterList(v)
	local evergreenModeNames = EnemyGameModeLookup.getEvergreenModeNames()
	local set = {}

	for _, item in enemies do
		if item.locked == true then
			continue
		end

		for _, v4 in item.gameModes or {} do
			if EnemyGameModeLookup.isEventMode(v4) then
				set[v4] = true
			end
		end
	end

	tbl.sort(evergreenModeNames, EnemyGameModeDisplay.sortModeNames)

	if #evergreenModeNames > 0 then
		tbl.insert(filterList, { divider = true })
	end

	for _, evergreenModeName in evergreenModeNames do
		tbl.insert(filterList, { filterName = evergreenModeName, active = false })
	end

	local keys = tbl.keys(set)
	tbl.sort(keys, EnemyGameModeDisplay.sortModeNames)

	if #keys > 0 then
		tbl.insert(filterList, { divider = true })
	end

	for _, key in keys do
		tbl.insert(filterList, { filterName = key, active = false })
	end

	return filterList
end

local function getDiscoveredProgress(list)
	local count = 0

	for _, item in list do
		if item.locked ~= true then
			count += 1
		end
	end

	return {
		discovered = count,
		total = #list
	}
end

local function matchesSearch(value: string?, state: string): boolean -- 3 equivalent calls inferred from this helper
	if state == "" then
		return true
	end

	if value then
		return string.find(string.lower(value), string.lower(state), 1, true) ~= nil
	end

	return false
end

local function mapDifficultyName(map) -- 1 equivalent call inferred from this helper
	if map.difficulty then
		return Enum2.Difficulty.ToString(map.difficulty)
	end

	return nil
end

local function matchesStatusFilters(p, flag: boolean)
	if p.Unlocked ~= true and p.Locked ~= true then
		return true
	end

	local v4 = p.Unlocked == true and not flag

	if not v4 then
		return p.Locked == true and flag
	end

	return v4
end

local function matchesValueFilters(activeFilters, items): boolean
	local v4 = false

	for k in activeFilters do
		if not v2[k] then
			v4 = true
			break
		end
	end

	if not v4 then
		return true
	end

	for _, item in items do
		if item and activeFilters[item] then
			return true
		end
	end

	return false
end

local v4 = memo(function(props)
	local v4 = useMemo(function()
		return Random.new():NextNumber(-20, 20)
	end, {})

	local state, setState = React.useState(Color3.fromRGB(58, 58, 58))

	local image = props.icon
	local selected = props.selected == true
	local locked = props.locked == true

	local scale, v5 = useSpring({ damper = 0.7, speed = 18, start = 0, target = 0 })

	local _, v6 = ReactFlow.useSpring({ damper = 0.7, speed = 12, start = v4, target = v4 })

	useEffect(function()
		local thread = task.delay(props.index, function()
			v5({ start = 0, target = 1 })
			v6({ start = v4, target = 0 })
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	local v7 = {
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		LayoutOrder = props.layoutOrder,
		Position = props.position or UDim2.fromScale(0.5, 0.5),
		Size = props.size or UDim2.fromScale(1, 1)
	}

	local v8 = {
		Size = UDim2.fromScale(1.5, 1.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		ClipsDescendants = true
	}

	local v9 = {
		uIScale = createElement("UIScale", { Scale = scale }),
		main = 0
	}

	local v10 = {
		Size = UDim2.fromScale(0.65, 0.65),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = scale:map(function(p)
			return UDim2.fromScale(0.5, 1 - p + 0.5)
		end),
		color = 0,
		locked = 0,
		lockedColor = 0,
		clicked = 0
	}

	state = selected and Color3.fromRGB(219, 200, 113) or state
	v10.color = state
	v10.locked = locked
	v10.lockedColor = Color3.new(0.15, 0.15, 0.15)
	v10.clicked = props.clicked
	local children = {
		fakeButton = createElement("TextLabel", {
			BackgroundTransparency = 1,
			Text = "",
			Size = UDim2.fromScale(1, 1),
			[React.Event.MouseEnter] = function()
				setState(Color3.fromRGB(152, 152, 152))
			end,
			[React.Event.MouseLeave] = function()
				setState(Color3.fromRGB(58, 58, 58))
			end
		}),
		iconImage = 0
	}

	local v11 = {
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Size = UDim2.fromScale(0.9, 0.9),
		Image = 0,
		ImageColor3 = 0,
		ScaleType = 0
	}
	image = typeof(image) == "number" and `rbxassetid://{image}` or image
	v11.Image = image
	v11.ImageColor3 = locked and Color3.new(0.3, 0.3, 0.3) or Color3.new(1, 1, 1)
	v11.ScaleType = Enum.ScaleType.Crop
	children.iconImage = createElement("ImageLabel", v11, {
		corner = props.corner and createElement("UICorner", {
			CornerRadius = UDim.new(0, props.corner)
		})
	})
	v9.main = createElement(BattlepassPreview, v10, children)
	return createElement("Frame", v7, {
		animationFrame = createElement("Frame", v8, v9),
		tooltip = props.tooltipName and props.tooltipKey and createElement(Tooltip, {
			Name = `LogBookItem:{props.tooltipKey}`,
			Header = props.tooltipName
		}) or nil
	})
end)

local v5 = memo(function(props)
	local state, setState = useState(Vector2.zero)
	local v5 = math.max(props.cellCount, 1)
	local v6 = math.max(1, (math.floor((math.max(state.X - 8, 0) - 20 - (v5 - 1) * 10) / v5)))

	local v7 = v6 + 10

	local v8 = useMemo(function()
		local result = {}

		for k, item in props.items do
			local v8 = math.ceil(k / v5)
			local v9 = result[v8]

			if not v9 then
				v9 = { key = `row:{v8}`, cells = {} }

				result[v8] = v9
			end

			tbl.insert(v9.cells, {
				key = `{k}:{item.name}`,
				index = k,
				item = item,
				column = (k - 1) % v5 + 1
			})
		end

		return result
	end, { props.items, v5 })

	local dataSource = useMemo(function()
		return DataSources.array(v8)
	end, { v8 })

	local count = #v8
	local count2 = #props.items
	local dimensions = useMemo(function()
		return Dimensions.getter(function(_, p)
			local v9 = p - 1
			local v10 = p == count and 8 or 0

			return {
				position = UDim2.fromOffset(0, 8 + v9 * v7),
				size = UDim2.new(1, 0, 0, v6 + v10)
			}
		end)
	end, { v6, v7, count })

	local renderer = useMemo(function()
		return Renderers.byState(function(p)
			local children = {}

			for _, cell in p.cells do
				children[cell.key] = createElement("Frame", {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset((cell.column - 1) * v7 + 10, 0),
					Size = UDim2.fromOffset(v6, v6)
				}, {
					item = props.renderItem(cell.item, cell.index, count2, v6)
				})
			end

			return createElement(React.Fragment, nil, children)
		end)
	end, { props.renderItem, count2, v6, v7 })

	return createElement(ScrollingFrame, {
		dataSource = dataSource,
		dimensions = dimensions,
		direction = "y",
		getKey = React.useCallback(function(p)
			return p.key
		end, {}),
		renderer = renderer,
		onAbsoluteWindowSizeChanged = function(vector2: Vector2)
			setState(vector2)
		end,
		native = {
			Active = true,
			BackgroundColor3 = Color3.fromRGB(12, 12, 12),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			BottomImage = "",
			ScrollBarThickness = 8,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			TopImage = ""
		}
	})
end)

local function Information(props)
	local v6 = not useMediaQuery("large")
	local v7 = useMediaQuery("xlarge")

	local v8, v9 = useSpring({ start = 0, target = 0, damper = 0.8, speed = 16 })

	local v10 = useTransparencyModifier(v8)
	local viewportSize, v11 = useBinding(Vector2.new())
	local v12, v13 = useBinding(0)
	local v14, v15 = useBinding(0)
	local state, setState = useState("")
	local state2, setState2 = useState(false)
	local state3, setState3 = useState(cloneFilterList(v))
	local state4, setState4 = useState(cloneFilterList(v3))

	local onMapSelected = props.onMapSelected
	local onEnemySelected = props.onEnemySelected
	local onLockedEnemySelected = props.onLockedEnemySelected

	local visible = props.page == "Selection"

	local selectedMap = props.selectedMap
	local selectedEnemy = props.selectedEnemy

	local flair = props.flair
	local enemies = props.enemies
	local maps = props.maps
	local page = props.page
	local tab = props.tab

	local achievements = props.achievements
	local sortedAchievements = props.sortedAchievements

	local v16 = useContentEnemy(props.selectedEnemy)
	local v17 = useEnemyGameModes(props.selectedEnemy)
	local v18 = useActiveSeasons()

	local cellCount = props.tab == "Maps" and (v6 and 2 or v7 and 4 or 3) or v6 and 3 or 4
	local list = if tab == "Maps" then state4 else state3
	local v19 = tab == "Enemies" or tab == "Maps"
	local v20 = useMemo(function()
		return getEnemyFilterList(enemies)
	end, { enemies })
	local v21 = useMemo(function()
		return getDiscoveredProgress(enemies)
	end, { enemies })
	local v22 = useMemo(function()
		return getDiscoveredProgress(maps)
	end, { maps })

	if tab ~= "Maps" then
		v22 = v21
	end

	useEffect(function()
		if not v19 then
			setState2(false)
		end
	end, { v19 })

	useEffect(function()
		setState3(function(p)
			return reconcileFilterList(v20, p)
		end)
	end, { v20 })

	local v23, v24 = useSpring({ damper = 0.5, speed = 14, start = 0, target = 0 })

	local v25 = useMemo(function()
		return tbl.reduce(sortedAchievements, function(p, p2)
			local achievement = achievements[p2.name]
			local value = p2.value

			local v25 = value.season and not tbl.find(v18, value.season)

			if value.hidden or v25 then
				if not achievement or achievement ~= true and not achievement.completed then
					return p
				end
			end

			local flair2 = p2.value.flair or p2.name

			tbl.insert(p, {
				name = p2.name,
				title = value.title,
				description = value.description,
				completed = achievement == true,
				claimable = achievement ~= true and achievement and achievement.completed,
				progress = achievement ~= true and achievement and achievement.amount,
				maxProgress = value.objective.amount,
				rewards = value.rewards,
				equipped = flair == flair2
			})

			return p
		end, {})
	end, { flair, achievements, sortedAchievements, v18 })

	local items = useMemo(function()
		local activeFilters = getActiveFilters(state3)
		local v26 = next(activeFilters) ~= nil
		local v27 = {}

		for _, enemy in enemies do
			local locked = enemy.locked == true
			local gameModes = enemy.gameModes or {}

			if state ~= "" and not matchesSearch(enemy.displayName or enemy.name, state) then -- inferred equivalent call
				continue
			end

			if v26 then
				local v28

				if activeFilters.Unlocked == true or activeFilters.Locked == true then
					v28 = activeFilters.Unlocked == true and not locked

					if not v28 then
						if activeFilters.Locked == true then
							v28 = locked
						else
							v28 = false
						end
					end
				else
					v28 = true
				end

				if not (v28 and matchesValueFilters(activeFilters, gameModes)) then
					continue
				end
			end

			tbl.insert(v27, enemy)
		end

		return v27
	end, { enemies, state, state3 })

	local v26 = useMemo(function()
		local activeFilters = getActiveFilters(state4)
		local v26 = next(activeFilters) ~= nil
		local v27 = {}

		for _, map in maps do
			local locked = map.locked == true
			local v28 = mapDifficultyName(map) -- inferred equivalent call

			if state ~= "" and not matchesSearch(map.name, state) and not matchesSearch(v28, state) then -- inferred equivalent call
				continue
			end

			if v26 then
				local v29

				if activeFilters.Unlocked == true or activeFilters.Locked == true then
					v29 = activeFilters.Unlocked == true and not locked

					if not v29 then
						if activeFilters.Locked == true then
							v29 = locked
						else
							v29 = false
						end
					end
				else
					v29 = true
				end

				if not (v29 and matchesValueFilters(activeFilters, { v28 })) then
					continue
				end
			end

			tbl.insert(v27, map)
		end

		return v27
	end, { maps, state, state4 })

	local v27 = useMemo(function()
		return tbl.reduce(v25, function(p, props2, layoutOrder)
			p[`achievement:{layoutOrder}`] = createElement(Achievement, {
				size = UDim2.fromScale(1, 1),
				name = props2.name,
				title = props2.title,
				description = props2.description,
				progress = props2.progress,
				maxProgress = props2.maxProgress,
				rewards = props2.rewards,
				completed = props2.completed,
				claimable = props2.claimable,
				equipped = props2.equipped,
				onEquip = function()
					if props.onFlairEquip then
						props.onFlairEquip(props2.name or props2.title or "")
					end
				end,
				onClaim = function()
					if props.onAchievementClaim then
						props.onAchievementClaim(props2.name or props2.title or "")
					end
				end,
				layoutOrder = layoutOrder
			})

			return p
		end, {})
	end, { v25 })

	local text = useMemo(function()
		v24({ start = 1, target = 0 })
		v9({ start = 1, target = 0 })
		return v17
	end, { v17 })

	local v28 = useMemo(function()
		if not v16 then
			return {}
		end

		local children = {}

		children.stats = createElement(InfoFrame, {
			layoutOrder = 0,
			viewportSize = viewportSize,
			title = "Enemy Stats: ",
			info = {
				["Health: "] = Comma(v16.Health or v16.MaxHealth or "N/A"),
				["Speed: "] = v16.Speed
			}
		})

		children.description = createElement(InfoFrame, {
			layoutOrder = 1,
			viewportSize = viewportSize,
			title = "Description: ",
			info = {
				[""] = (not v16.Description or v16.Description == "") and "No logbook description available." or v16.Description
			}
		})

		return children
	end, { tab, v16, props.selectedEnemy })

	local v29 = {
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(tab == "Achievements" and 1 or 0.593, 0.906)
	}
	local children = {
		uIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 2
		}),
		uICorner = createElement("UICorner"),
		uIAspectRatioConstraint = 0,
		background = 0,
		selectionScroll = 0,
		enemyInformation = 0
	}
	local uIAspectRatioConstraint

	if tab ~= "Achievements" then
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 0.982 })
	end

	children.uIAspectRatioConstraint = uIAspectRatioConstraint

	children.background = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(12, 12, 12),
		BackgroundTransparency = 0.35,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.977, 0.977),
		ZIndex = 0
	}, { uICorner1 = createElement("UICorner") })

	local v30 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(12, 12, 12),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -16, 1, -16),
		Visible = visible
	}
	local achievements2

	if tab == "Achievements" then
		achievements2 = createElement("ScrollingFrame", {
			BottomImage = "",
			ScrollBarThickness = 8,
			TopImage = "",
			Active = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(12, 12, 12),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = v14:map(function(p)
				return UDim2.fromOffset(0, p)
			end)
		}, {
			list = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				Padding = UDim.new(0, 10),
				[React.Change.AbsoluteContentSize] = function(p)
					v15(p.AbsoluteContentSize.Y + 20)
				end
			}),
			padding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 15),
				PaddingLeft = UDim.new(0, 15),
				PaddingRight = UDim.new(0, 15)
			}),
			items = createElement(React.Fragment, nil, v27)
		})
	end

	local selection

	if v19 then
		local v31 = { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }

		local v32 = {
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Position = UDim2.fromOffset(0, 58),
			Size = UDim2.new(1, 0, 1, -58)
		}

		if tab == "Maps" then
			items = v26
		end

		selection = createElement("Frame", v31, {
			listViewport = createElement("Frame", v32, {
				list = createElement(v5, {
					cellCount = cellCount,
					items = items,
					renderItem = function(props2, layoutOrder, p, p2)
						local selected

						if tab == "Maps" then
							selected = selectedMap and selectedMap.name == props2.name
						else
							selected = selectedEnemy and selectedEnemy.name == props2.name
						end

						local tooltipName

						if tab == "Maps" then
							tooltipName = props2.name
						else
							tooltipName = props2.displayName or props2.name
						end

						return createElement(v4, {
							corner = tab == "Maps" and 6 or nil,
							page = page,
							index = layoutOrder / math.max(p, 1) * 0.15,
							layoutOrder = layoutOrder,
							locked = props2.locked,
							icon = props2.icon,
							selected = selected,
							position = UDim2.fromOffset(p2 / 2, p2 / 2),
							size = UDim2.fromOffset(p2, p2),
							tooltipKey = `{tab}:{props2.name}`,
							tooltipName = tooltipName,
							clicked = function()
								if tab == "Maps" then
									onMapSelected(props2)
								elseif not props2.locked then
									onEnemySelected(props2)
								elseif onLockedEnemySelected then
									onLockedEnemySelected()
								end
							end
						})
					end
				})
			}),
			controls = createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 18, 0, 14),
					Size = UDim2.new(1, -36, 0, 26),
					ZIndex = 6
				},
				{
					searchBar = createElement(SearchBar, {
						onSearch = function(p)
							setState(p)
						end,
						placeholderText = "[ Search ]",
						position = UDim2.new(0.25, -17, 0.5, 0),
						size = UDim2.new(0.5, -34, 1, 0)
					}),
					filter = createElement(FilterButton, {
						onClick = function()
							setState2(not state2)
						end,
						position = UDim2.new(0.5, -13, 0.5, 0),
						size = UDim2.fromOffset(26, 26)
					}),
					count = createElement("TextLabel", {
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundTransparency = 1,
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						Position = UDim2.new(1, -8, 0.5, 0),
						Size = UDim2.new(0.5, -8, 1, 0),
						Text = `{v22.discovered} / {v22.total} found`,
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextScaled = true,
						TextXAlignment = Enum.TextXAlignment.Right,
						ZIndex = 7
					}, {
						textSizeConstraint = createElement("UITextSizeConstraint", {
							MaxTextSize = 20
						})
					})
				}
			)
		})
	end

	local filterList

	if v19 then
		filterList = createElement(FilterList, {
			enabled = state2 and visible,
			list = list,
			position = UDim2.new(0.5, 0, 0, 48),
			anchorPoint = Vector2.new(1, 0),
			zIndex = 7,
			width = 220,
			maxHeight = 280,
			scale = 1,
			scrollBarThickness = 8,
			clickedOutside = function()
				setState2(false)
			end,
			filterItemChanged = function(p, active)
				if tab == "Maps" then
					setState4(function(p2)
						return updateFilterList(p2, p, active)
					end)
				else
					setState3(function(p2)
						return updateFilterList(p2, p, active)
					end)
				end
			end
		})
	end

	children.selectionScroll = createElement("Frame", v30, {
		achievements = achievements2,
		selection = selection,
		filterList = filterList
	})

	children.enemyInformation = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.977, 0.977),
		Visible = not visible,
		[React.Change.AbsoluteSize] = function(p)
			v11(p.AbsoluteSize)
		end
	}, {
		back = createElement(Button, {
			Icon = Icons.Previous,
			IconScale = 0.8,
			TextScaled = true,
			TextSize = UDim2.new(0, 80, 0.5, 0),
			Text = "Back",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.273, 0.082),
			Position = UDim2.fromScale(0.846, 0.059),
			Color = Color3.fromRGB(150, 150, 150),
			Clicked = props.onBack
		}, {
			uIScale = createElement("UIScale", { Scale = 1 })
		}),
		list = createElement("ScrollingFrame", {
			BottomImage = "",
			ScrollBarThickness = 8,
			TopImage = "",
			Active = true,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(12, 12, 12),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.118),
			Size = UDim2.fromScale(1, 0.882),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = v12:map(function(p)
				return UDim2.new(0, 0, 0, p)
			end)
		}, {
			items = createElement(React.Fragment, nil, v28),
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 5),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				[React.Change.AbsoluteContentSize] = function(p)
					v13(p.AbsoluteContentSize.Y + 32)
				end
			}),
			uIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 16),
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 24),
				PaddingTop = UDim.new(0, 16)
			})
		}),
		imageLabel = createElement("ImageLabel", {
			Image = props.selectedEnemy and props.selectedEnemy.icon or "rbxassetid://15913919212",
			ScaleType = Enum.ScaleType.Fit,
			BackgroundColor3 = Color3.fromRGB(10, 13, 24),
			BackgroundTransparency = v10(0.5),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = v8:map(function(p)
				return UDim2.fromScale(0.065 - p * 0.1, 0.06)
			end),
			Rotation = v23:map(function(p)
				return -p * 78
			end),
			Size = UDim2.fromScale(0.0959, 0.0941),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageTransparency = v10(0)
		}, {
			uIScale = createElement("UIScale", {
				Scale = v8:map(function(p)
					return 1 - p * 0.5
				end)
			}),
			uICorner2 = createElement("UICorner"),
			uIStroke1 = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Transparency = v10(0)
			})
		}),
		enemyName = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Text = props.selectedEnemy and props.selectedEnemy.displayName or "None",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(0.463, 0.0485),
			Position = v8:map(function(p)
				return UDim2.fromScale(0.126, 0.012 - p * 0.05)
			end),
			TextTransparency = v10(0)
		}, {
			uIStroke2 = createElement("UIStroke", {
				Color = Color3.fromRGB(11, 15, 22),
				Thickness = 3,
				Transparency = v10(0.6)
			})
		}),
		appearList = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			RichText = true,
			Text = text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = false,
			TextSize = viewportSize:map(function(vector2: Vector2)
				return vector2.Y / 30
			end),
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = v8:map(function(p)
				return UDim2.fromScale(0.126, 0.0672 + p * 0.05)
			end),
			Size = UDim2.fromScale(0.5, 0.0382),
			TextTransparency = v10(0)
		}, {
			uIStroke3 = createElement("UIStroke", { Thickness = 2, Transparency = v10(0.63) })
		})
	})
	return createElement("Frame", v29, children)
end

return memo(Information)