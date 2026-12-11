local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Client = ReplicatedStorage.Client
local Interfaces = Client.Interfaces
local Inventory = Interfaces.Universal.Components.Inventory
local Hooks = Interfaces.Hooks
local Components = Client.Interfaces.Components
local Shared = ReplicatedStorage.Shared
local Modules = Shared.Modules

local Enum2 = require(Modules.Enum)
local RarityColors = require(Modules.RarityColors)
local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)
local ShopNameUtils = require(Modules.ShopNameUtils)
local Tooltip = require(Interfaces.Components.Tooltip)

local InventoryItem = require(Inventory.InventoryItem)
local TextLabel = require(Components.TextLabel)

local useEffect = React.useEffect
local useRef = React.useRef
local useMediaQuery = require(Hooks.useMediaQuery)

local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useAnimation = ReactFlow.useAnimation
local Spring = ReactFlow.Spring

local memo = React.memo
local createElement = React.createElement

local function createItem(props, k: number, setState)
	local kind = props.type
	local tower

	if kind == "skin" then
		tower = props.tower
	end

	local name = props.name or props.skin or tower or ""

	local towerDisplayName = ShopNameUtils.getTowerDisplayName(props.tower)
	local towerSkinDisplayName = ShopNameUtils.getTowerSkinDisplayName(props.tower, props.skin)
	local rarity = props.rarity or Enum2.SkinRarity.Common
	local v = Enum2.SkinRarity.ToString(rarity) or "Common"
	local v2 = RarityColors[rarity] or Color3.new(1, 1, 1)

	return createElement("Frame", {
		Size = UDim2.fromScale(0.85, 0.85),
		BackgroundTransparency = 1,
		LayoutOrder = k
	}, {
		AspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		InventoryItemBase = createElement(InventoryItem, {
			layOutOrder = k,
			native = {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.6, 0.5),
				Size = UDim2.fromScale(1, 1)
			},
			type = kind == "consumable" and "consumable" or "tower",
			towerName = tower,
			skin = props.skin,
			previewName = name,
			forcedText = name,
			forcedRarity = props.rarity,
			owned = true,
			equiped = false,
			selected = k == 1,
			darkened = k > 1,
			scale = k == 1 and 1 or 0.85,
			disableSpotlight = true,
			cantAnimate = false,
			onClick = function() end,
			onEnter = function()
				setState({
					Name = `CrateSkin:{props.tower}:{props.skin}`,
					Header = towerSkinDisplayName,
					Subject = towerDisplayName,
					Content = {
						{
							Text = `Rarity - <font color="#{v2:ToHex()}"><b>{v}</b></font>`
						}
					}
				})
			end,
			onLeave = function()
				setState(nil)
			end
		})
	})
end

local function ItemBar(p)
	local state, setState = React.useState(nil)

	local v = {}
	local count = 0

	for k, item in p.items do
		v[`{item.type}:{item.tower or ""}:{item.skin or item.name}:{k}`] = createItem(item, k, setState)
		count += 1
	end

	local v2 = not useMediaQuery("large")
	local ref = useRef(nil)

	local v3, v4 = useGroupAnimation({
		enabled = useSequenceAnimation({
			{
				timestamp = 0,
				panelPosition = Spring({
					target = UDim2.fromScale(0.5, 0),
					speed = 12,
					damper = 0.5
				}),
				panelScale = Spring({ target = 1, speed = 15, damper = 0.5 }),
				panelRotation = Spring({ target = 0, speed = 15, damper = 0.5 })
			}
		}),
		disabled = useAnimation({})
	}, { panelPosition = UDim2.fromScale(0.5, -0.4), panelRotation = 0, panelScale = 0.5 })

	useEffect(function()
		v4("enabled")
	end, {})

	useEffect(function()
		local current = ref.current

		if current then
			current.CanvasPosition = Vector2.zero
		end
	end, { p.items })

	return createElement("Frame", {
		Size = v2 and UDim2.fromScale(0.4, 0.4) or UDim2.new(0.3, 100, 0.3, 100),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = v3.panelPosition,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.5
	}, {
		Tooltip = state and createElement(Tooltip, {
			Name = state.Name,
			Header = state.Header,
			Subject = state.Subject,
			Content = state.Content,
			Bullets = false
		}),
		UIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.25, 0),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.75, 0),
				NumberSequenceKeypoint.new(1, 1)
			}),
			Rotation = 0
		}),
		UIScale = createElement("UIScale", { Scale = v3.panelScale }),
		AspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 3.25 }),
		PointerImage = createElement("ImageLabel", {
			Image = "rbxassetid://76216774416862",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1.25),
			Size = UDim2.fromScale(0.25, 0.25),
			BackgroundTransparency = 1,
			Rotation = 0,
			ZIndex = 10
		}, {
			AspectRatioConstraint = createElement("UIAspectRatioConstraint", {
				AspectRatio = 1623 / 512
			})
		}),
		NextUnlocksLabel = createElement(TextLabel, {
			Size = UDim2.fromScale(1, 0.15),
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.05),
			Text = "Next Unlocks",
			TextScaled = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
			StrokeThickness = 2,
			StrokeTransparency = 0.75
		}),
		ItemContainer = createElement("ScrollingFrame", {
			Active = true,
			AnchorPoint = Vector2.new(0.5, 1),
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromScale(0, 0),
			ClipsDescendants = true,
			ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
			HorizontalScrollBarInset = Enum.ScrollBarInset.None,
			Position = UDim2.fromScale(0.5, 0.95),
			ScrollBarImageTransparency = 1,
			ScrollBarThickness = 3,
			ScrollingDirection = Enum.ScrollingDirection.X,
			Selectable = true,
			Size = UDim2.fromScale(1, 0.75),
			ref = ref
		}, {
			UIListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = count > 4 and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalFlex = count > 4 and "SpaceBetween" or "None",
				Padding = UDim.new(0, 0)
			}),
			Items = createElement(React.Fragment, nil, v)
		})
	})
end

return memo(ItemBar)