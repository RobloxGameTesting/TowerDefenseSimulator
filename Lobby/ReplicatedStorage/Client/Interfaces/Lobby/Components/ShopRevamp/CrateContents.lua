local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages
local Client = ReplicatedStorage.Client
local Modules = Shared.Modules
local Utils = Modules.Utils
local Interfaces = Client.Interfaces
local Inventory = Interfaces.Universal.Components.Inventory
local Hooks = Interfaces.Hooks
local SharedData = Shared.Data.SharedData

local Asset = require(Modules.Asset)
local ConsumableCrateWeights = require(SharedData.ConsumableCrateWeights)
local Content = require(Modules.Content)
local Enum2 = require(Modules.Enum)
local RarityColors = require(Modules.RarityColors)
local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)
local ShopNameUtils = require(Modules.ShopNameUtils)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local TowerCrateWeights = require(SharedData.TowerCrateWeights)
local Math = require(Utils.math)

local InventoryItem = require(Inventory.InventoryItem)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useLayoutEffect = React.useLayoutEffect
local useMemo = React.useMemo
local useRef = React.useRef
local useState = React.useState

local useCache = require(Hooks.useCache)
local useCrates = require(Hooks.useCrates)
local useMediaQuery = require(Hooks.useMediaQuery)
local usePlayerReplicator = require(Hooks.usePlayerReplicator)

local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useAnimation = ReactFlow.useAnimation
local Spring = ReactFlow.Spring

local vector2 = Vector2.new(600, 800)

local content = Content("Consumables")

local function getConsumableItems(p)
	local consumables = p.Consumables

	if not consumables then
		return {}
	end

	local result = {}
	local items = consumables.Items

	if items then
		for _, item in items do
			local asset = Asset("Consumables", item)
			local rarity = asset and asset.Rarity
			local v = rarity and consumables.Rarities[rarity]

			if asset and v and v > 0 then
				table.insert(result, { itemType = "consumable", name = item, rarity = rarity })
			end
		end
	else
		for _, child in content:GetChildren() do
			local asset = Asset("Consumables", child.Name)
			local rarity = asset and asset.Rarity
			local v = rarity and consumables.Rarities[rarity]

			if rarity and v and v > 0 then
				table.insert(result, { itemType = "consumable", name = child.Name, rarity = rarity })
			end
		end
	end

	return result
end

local function getSkinItems(p)
	local skinItems = {}

	for k, v in p.Contents or {} do
		for _, tower in v do
			local asset = Asset("Troops", tower)
			local v2 = asset and asset.Properties.SkinData[k]

			if v2 then
				table.insert(skinItems, {
					itemType = "skin",
					name = k,
					rarity = v2.Rarity,
					skin = k,
					tower = tower
				})
			end
		end
	end

	return skinItems
end

local function getItemWeight(data, items)
	for _, item in items do
		local value = item.value
		local v

		if data.itemType == "consumable" then
			v = value.name == data.name
		elseif value.skin == data.skin then
			v = value.tower == data.tower
		else
			v = false
		end

		if v then
			return item.weight
		end
	end

	return 0
end

local function getDisplayPercentages(p, entries)
	return Math.getDisplayPercentages(p, function(p2)
		return getItemWeight(p2, entries)
	end)
end

local function sortItems(list)
	table.sort(list, function(a, b): boolean
		local rarity = a.rarity or 0
		local rarity2 = b.rarity or 0

		if rarity ~= rarity2 then
			return rarity2 < rarity
		end

		if a.name == b.name then
			return (a.tower or "") < (b.tower or "")
		end

		return a.name < b.name
	end)
end

local function CrateContents(p)
	local v = useCrates()[p.crateName]
	local v2

	if v == nil then
		v2 = false
	else
		v2 = v.Consumables == nil
	end

	local v3 = useCache("Inventory.Troops", {}, v2)

	local v4 = useCache("Inventory.Skins", {}, v2)
	local v5 = usePlayerReplicator()
	local state, setState = useState(0)
	local ref = useRef(nil)
	local state2, setState2 = useState(1)
	local state3, setState3 = React.useState(nil)

	useEffect(function()
		if not v5 then
			setState(0)
			return
		end

		setState(v5:Get("Luck") or 0)

		local connection = v5:GetStateChangedSignal("Luck"):Connect(function(value)
			setState(value or 0)
		end)

		return function()
			connection:Disconnect()
		end
	end, { v5 })

	useLayoutEffect(function()
		local current = ref.current

		if not current then
			return
		end

		local function updatePanelScale() -- 1 equivalent call inferred from this helper
			local absoluteSize = current.AbsoluteSize
			local v6 = absoluteSize.X / vector2.X
			local v7 = absoluteSize.Y / vector2.Y

			setState2(Math.min(v6, v7))
		end

		updatePanelScale() -- inferred equivalent call
		local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(updatePanelScale)

		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, {})

	local v6 = useMemo(function()
		if not v then
			return {}
		end

		local selected

		if v.Consumables then
			selected = getConsumableItems(v)
		else
			selected = getSkinItems(v)
		end

		table.sort(selected, function(a, b): boolean
			local rarity = a.rarity or 0
			local rarity2 = b.rarity or 0

			if rarity ~= rarity2 then
				return rarity2 < rarity
			end

			if a.name == b.name then
				return (a.tower or "") < (b.tower or "")
			end

			return a.name < b.name
		end)

		return selected
	end, { v })

	local v7 = useMemo(function()
		if not v then
			return nil
		end

		local success, result

		if v.Consumables then
			success, result = pcall(ConsumableCrateWeights, p.crateName, state)
		else
			success, result = pcall(TowerCrateWeights, p.crateName, v3, v4, state)

			if not success then
				success, result = pcall(TowerCrateWeights, p.crateName, {}, {}, state)
			end
		end

		return if success then result else nil
	end, { v, state, p.crateName, v3, v4 })

	local v8 = useMemo(function()
		if v7 then
			return getDisplayPercentages(v6, v7.entries)
		end

		return nil
	end, { v6, v7 })

	local children = {}

	for k, v9 in v6 do
		local towerDisplayName = ShopNameUtils.getTowerDisplayName(v9.tower)
		local towerSkinDisplayName = ShopNameUtils.getTowerSkinDisplayName(v9.tower, v9.skin)
		local rarity = v9.rarity or Enum2.SkinRarity.Common
		local v10 = Enum2.SkinRarity.ToString(rarity) or "Common"
		local v11 = RarityColors[rarity] or Color3.new(1, 1, 1)

		local formatted = `{v9.itemType}:{v9.name}:{v9.tower or ""}`
		local v12 = {
			native = { Size = UDim2.fromScale(1, 1) },
			layOutOrder = k,
			type = v9.itemType == "consumable" and "consumable" or "tower",
			towerName = v9.tower,
			skin = v9.skin,
			previewName = v9.name,
			forcedText = v9.name,
			forcedRarity = v9.rarity,
			owned = true,
			equiped = false,
			selected = false,
			disableSpotlight = true,
			cantAnimate = true,
			noAspect = true,
			weightAmount = 0,
			onClick = 0,
			onEnter = 0,
			onLeave = 0
		}
		local weightAmount

		if v8 then
			weightAmount = v8[k]
		end

		v12.weightAmount = weightAmount
		function v12.onClick() end
		function v12.onEnter()
			setState3({
				Name = `CrateSkin:{v9.tower}:{v9.skin}`,
				Header = towerSkinDisplayName,
				Subject = towerDisplayName,
				Content = {
					{
						Text = `Rarity - <font color="#{v11:ToHex()}"><b>{v10}</b></font>`
					}
				}
			})
		end

		function v12.onLeave()
			setState3(nil)
		end

		children[formatted] = createElement(InventoryItem, v12)
	end

	local v9 = not useMediaQuery("large")

	local v10, v11 = useGroupAnimation({
		enabled = useSequenceAnimation({
			{
				timestamp = 0.025,
				panelPosition = Spring({
					target = UDim2.fromScale(0.025, 0.45),
					speed = 13,
					damper = 0.6
				}),
				panelScale = Spring({ target = 1, speed = 15, damper = 0.5 }),
				panelRotation = Spring({ target = 0, speed = 15, damper = 0.5 })
			}
		}),
		disabled = useAnimation({})
	}, { panelPosition = UDim2.fromScale(-0.25, 0.45), panelRotation = 0, panelScale = 0.5 })

	useEffect(function()
		v11("enabled")
	end, {})

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = v10.panelPosition,
		Size = v9 and UDim2.fromScale(0.4, 0.55) or UDim2.new(0.375, 100, 0.375, 100),
		ref = ref
	}, {
		Tooltip = state3 and createElement(Tooltip, {
			Name = state3.Name,
			Header = state3.Header,
			Subject = state3.Subject,
			Content = state3.Content,
			Bullets = false
		}),
		AspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = vector2.X / vector2.Y,
			AspectType = Enum.AspectType.FitWithinMaxSize
		}),
		UIScale = createElement("UIScale", { Scale = v10.panelScale }),
		Panel = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(vector2.X, vector2.Y)
			},
			{
				Scale = createElement("UIScale", { Scale = state2 }),
				Background = createElement(
					"Frame",
					{
						BackgroundColor3 = Color3.new(0, 0, 0),
						BackgroundTransparency = 0.2,
						BorderSizePixel = 0,
						Size = UDim2.fromScale(1, 1)
					},
					{
						Corner = createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) }),
						DropShadow = createElement("ImageLabel", {
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							Image = "rbxassetid://9239716855",
							ImageColor3 = Color3.new(0, 0, 0),
							Position = UDim2.fromScale(0.5, 0.5),
							ScaleType = Enum.ScaleType.Slice,
							Size = UDim2.fromScale(1.04, 1.03),
							SliceCenter = Rect.new(14, 14, 64, 24),
							ZIndex = -1
						})
					}
				),
				Content = createElement(
					"Frame",
					{
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.9, 0.94)
					},
					{
						Title = createElement("TextLabel", {
							BackgroundTransparency = 1,
							FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
							Position = UDim2.fromScale(0, 0),
							Size = UDim2.fromScale(1, 0.065),
							Text = "Crate Contents",
							TextColor3 = Color3.new(1, 1, 1),
							TextScaled = true,
							TextXAlignment = Enum.TextXAlignment.Center
						}, {
							Stroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
						}),
						Divider = createElement("Frame", {
							BackgroundColor3 = Color3.new(1, 1, 1),
							BackgroundTransparency = 0.5,
							BorderSizePixel = 0,
							Position = UDim2.fromScale(0, 0.085),
							Size = UDim2.fromScale(1, 0.003)
						}),
						ScrollingFrame = createElement("ScrollingFrame", {
							Active = true,
							AutomaticCanvasSize = Enum.AutomaticSize.Y,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							BottomImage = "",
							CanvasSize = UDim2.new(),
							MidImage = "rbxassetid://95591733073455",
							Position = UDim2.fromScale(0, 0.11),
							ScrollBarImageColor3 = Color3.fromRGB(172, 172, 172),
							ScrollBarThickness = 4,
							ScrollingDirection = Enum.ScrollingDirection.Y,
							Size = UDim2.fromScale(1, 0.89),
							TopImage = ""
						}, {
							ItemContainer = createElement(
								"Frame",
								{
									AutomaticSize = Enum.AutomaticSize.Y,
									BackgroundTransparency = 1,
									Size = UDim2.fromScale(1, 0)
								},
								{
									Grid = createElement("UIGridLayout", {
										CellPadding = UDim2.fromOffset(10, 10),
										CellSize = UDim2.fromOffset(155, 175),
										HorizontalAlignment = Enum.HorizontalAlignment.Center,
										SortOrder = Enum.SortOrder.LayoutOrder,
										VerticalAlignment = Enum.VerticalAlignment.Top
									}),
									Items = createElement(React.Fragment, nil, children),
									Padding = createElement("UIPadding", {
										PaddingBottom = UDim.new(0, 8),
										PaddingTop = UDim.new(0, 4)
									})
								}
							)
						})
					}
				)
			}
		)
	})
end

return memo(CrateContents)