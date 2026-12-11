local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Packages = ReplicatedStorage.Packages

local InventoryItem = require(Interfaces.Universal.Components.Inventory.InventoryItem)
local React = require(Packages.React)

local createElement = React.createElement

local function createPreviewTile(props, k: number, selectedIndex: number, onSelect)
	local kind = props.type
	local tower = props.tower or props.name or ""
	local name = props.name or props.skin or tower

	return createElement(InventoryItem, {
		layOutOrder = k,
		type = kind == "skin" and "tower" or kind,
		towerName = tower,
		skin = props.skin,
		previewName = name,
		forcedText = name,
		forcedRarity = props.rarity,
		owned = true,
		equiped = false,
		selected = k == selectedIndex,
		disableSpotlight = true,
		noAspect = true,
		cantAnimate = true,
		onClick = function()
			onSelect(k)
		end
	})
end

local function CrateRewardPreviewRow(props)
	local v = {}

	for k, item in props.items do
		v[`Item_{k}`] = createPreviewTile(item, k, props.selectedIndex, props.onSelect)
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.965),
		Size = UDim2.fromScale(0.52, 0.22),
		ZIndex = 20
	}, {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.025, 0)
		}),
		UISizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(780, 170) }),
		Children = createElement(React.Fragment, nil, v)
	})
end

return React.memo(CrateRewardPreviewRow)