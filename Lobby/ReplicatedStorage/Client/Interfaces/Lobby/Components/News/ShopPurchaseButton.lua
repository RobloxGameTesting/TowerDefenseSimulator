local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Interfaces = ReplicatedStorage.Client.Interfaces

local Button = require(Interfaces.Universal.Components.Inventory.Button)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Icons = require(Interfaces.LegacyInterface.Icons)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
require(Interfaces.Universal.Components.PurchasePrompt)
local React = require(ReplicatedStorage.Shared.UI.React)
local ShopCostUtils = require(ReplicatedStorage.Shared.Modules.ShopCostUtils)
local ShopPurchase = require(Interfaces.Lobby.Utility.ShopPurchase)
require(ReplicatedStorage.Shared.Types.ShopTypes)
local TowerDisplayName = require(ReplicatedStorage.Shared.Modules.TowerDisplayName)
local useCache = require(Interfaces.Hooks.useCache)
local useShopData = require(Interfaces.Hooks.useShopData)
local useTowerPurchaseData = require(Interfaces.Hooks.useTowerPurchaseData)

local createElement = React.createElement
local useRef = React.useRef
local channel = NewNetwork.Channel("Monetization")
local rbxassetfontsfamiliesGothamSSmjson = Font.new(
	"rbxasset://fonts/families/GothamSSm.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

local function priceLabel(text: string, layoutOrder: number)
	return createElement("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		FontFace = rbxassetfontsfamiliesGothamSSmjson,
		LayoutOrder = layoutOrder,
		Text = text,
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 22
	}, {
		stroke = createElement("UIStroke", {
			LineJoinMode = Enum.LineJoinMode.Bevel,
			Thickness = 2,
			Transparency = 0.5
		})
	})
end

local function ShopPurchaseOffer(props)
	local v = useShopData()
	local v2 = props.itemType == "tower"
	local v3 = useCache("Inventory.Troops", {}, v2)
	local v4

	if v2 then
		v4 = props.itemName
	end

	local v5, v6 = useTowerPurchaseData(v4)
	local v7 = useCache("Values.Coins", 0)
	local v8 = useCache("Values.Gems", 0)
	local v9 = useRef(false)
	local v10 = v2 and v3[props.itemName] ~= nil
	local v11 = nil
	local itemKey = nil

	for k, item in v.items do
		if
			item.type == props.itemType
			and (item.tower or item.name or item.stat) == props.itemName
			and item.skin == props.skin
		then
			itemKey = k
			v11 = item
			break
		end
	end

	local v12 = not v2 and {} or v5

	if not v2 then
		for _, v13 in ShopCostUtils.normalizeCosts(v11) do
			table.insert(v12, {
				Type = v13.currency,
				Value = v13.value,
				Eligible = not v11.locked
			})
		end
	end

	local priceData = {}
	local v13 = true
	local v14 = true

	for _, v15 in v12 do
		if not (v15.Value ~= nil and (v15.Type == Enum2.CurrencyType.Coins or v15.Type == Enum2.CurrencyType.Gems)) then
			continue
		end

		table.insert(priceData, v15)
		v13 = v13 and v15.Eligible
		local v16

		if v15.Type == Enum2.CurrencyType.Gems then
			v16 = v8
		else
			v16 = v7
		end

		v14 = v14 and v15.Value <= v16
	end

	local loading = v.loading or v2 and v6
	local v15

	if v11 == nil or not (#priceData > 0) then
		v15 = false
	else
		v15 = not (v10 or loading)
	end

	local displayName

	if v2 then
		displayName = TowerDisplayName.fromAsset(props.itemName)
	else
		displayName = props.skin or props.itemName
	end

	local function purchase()
		if v9.current then
			return
		end

		v9.current = true
		local success, result, v16 = pcall(ShopPurchase.execute, {
			kind = "shopItem",
			itemKey = itemKey,
			item = v11,
			source = props.source
		})

		v9.current = false

		if success and result then
			Notification.Create({
				Text = `Purchased {displayName}!`,
				Color = Color3.fromRGB(85, 255, 93),
				Sound = "Purchase"
			})
		else
			Notification.Error((not success or type(v16) ~= "string") and "Unable to purchase this item right now." or v16)
		end
	end

	local function confirmPurchase()
		if v9.current or not props.purchasePrompt then
			return
		end

		if v14 then
			props.purchasePrompt({
				selectedItem = props.skin or props.itemName,
				displayName = displayName,
				type = v11 and v11.evolutionLevel and "Evolution" or v2 and "Tower" or props.itemType,
				priceData = priceData,
				onPurchase = purchase
			})

			return
		end

		for _, v16 in priceData do
			local v17 = channel:invokeServer("GetClosestProductCurrency", v16.Type, v16.Value)

			if v17 then
				MarketplaceService:PromptProductPurchase(Players.LocalPlayer, v17.Id)
			end
		end
	end

	local children = {}

	if v15 and v13 then
		for i = 2, #priceData do
			local v16 = priceData[i]
			local layoutOrder = i * 3
			children[`separator_{i}`] = priceLabel("+", layoutOrder - 2)
			children[`icon_{i}`] = createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Image = Icons[Enum2.CurrencyType.ToString(v16.Type)],
				LayoutOrder = layoutOrder - 1,
				Size = UDim2.fromScale(0.8, 0.8)
			}, {
				aspect = createElement("UIAspectRatioConstraint")
			})

			children[`value_{i}`] = priceLabel(Comma(v16.Value), layoutOrder)
		end
	end

	local v16 = {
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		Size = props.Size or UDim2.new(1, 0, 0, 50),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Visible = props.Visible ~= false
	}
	local v17 = {
		layout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		button = 0
	}

	local v18 = {
		textSize = 22,
		text = v10 and "Owned" or loading and "" or not v15 and "Off Sale" or not v13 and "LOCKED" or Comma(priceData[1].Value),
		loading = loading,
		icon = 0,
		color = 0,
		padding = 0,
		onClick = 0
	}
	local icon

	if loading then
		icon = Icons.Loading
	elseif v15 and not v13 then
		icon = Icons.Locked
	elseif v15 then
		icon = Icons[Enum2.CurrencyType.ToString(priceData[1].Type)]
	end

	v18.icon = icon
	local color

	if v15 and v13 and v14 then
		color = Color3.fromRGB(80, 255, 86)
	else
		color = Color3.fromRGB(108, 108, 108)
	end

	v18.color = color

	v18.padding = { left = UDim.new(0, 34), right = UDim.new(0, 34) }

	if not (v15 and v13) then
		confirmPurchase = nil
	end

	v18.onClick = confirmPurchase
	v17.button = createElement(Button, v18, children)
	return createElement("Frame", v16, v17)
end

local function ShopPurchaseButton(p)
	if RunService:IsRunning() then
		return (createElement(ShopPurchaseOffer, p))
	end

	return nil
end

return ShopPurchaseButton