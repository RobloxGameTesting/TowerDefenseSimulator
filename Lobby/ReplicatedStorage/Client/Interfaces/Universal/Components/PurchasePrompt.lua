local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Interfaces = ReplicatedStorage.Client.Interfaces

local React = require(Packages.React)
local Sift = require(Packages.Sift)

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local Prompt = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Prompt)
local ShopCostUtils = require(ReplicatedStorage.Shared.Modules.ShopCostUtils)
local ShopFocusStore = require(Interfaces.Stores.Lobby.ShopFocusStore)
local SpotlightStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SpotlightStore)
local ViewController = require(Interfaces.LegacyInterface.Controllers.ViewController)

local createElement = React.createElement
local useCallback = React.useCallback
local useRef = React.useRef
local useState = React.useState

local LocalPlayer = Players.LocalPlayer
local v = utf8.char(57346)

local function getCurrencyType(value)
	if type(value) == "string" then
		return tonumber(value) or value
	end

	return value
end

local function normalizePriceData(priceData)
	if not priceData then
		return {}
	end

	local result = {}

	for _, v2 in (priceData[1] == nil or typeof(priceData[1]) ~= "table") and { priceData } or priceData do
		if not (type(v2) == "table" and v2.Type ~= nil) then
			continue
		end

		if not (type(v2.Value) == "number" or type(v2.Id) == "number") then
			continue
		end

		table.insert(result, v2)
	end

	return result
end

local function getPriceIcon(p, icon) -- 2 equivalent calls inferred from this helper
	if icon then
		return icon
	end

	local toString = Enum2.CurrencyType.ToString
	local v2 = p.Type
	v2 = type(v2) == "string" and tonumber(v2) or v2

	return Icons[toString(v2)]
end

local function isRobuxPrice(p) -- 2 equivalent calls inferred from this helper
	return ShopCostUtils.isRobuxCost(p)
end

local function promptRobuxPurchase(data, p)
	if p.Id then
		if data.robuxPurchaseType == "Product" or data.type == "Crate" or data.type == "Tower Skin" then
			MarketplaceService:PromptProductPurchase(LocalPlayer, p.Id)
		else
			MarketplaceService:PromptGamePassPurchase(LocalPlayer, p.Id)
		end
	elseif data.onPurchase then
		data.onPurchase()
	end
end

local function PurchasePrompt(p)
	local state, setState = useState(nil)
	local v2 = useRef(nil)

	local v3 = nil
	v3 = useCallback(function(data)
		if data then
			local displayName = data.displayName or data.selectedItem
			local description = `Are you sure you want to purchase "{displayName}"?`
			local priceData = normalizePriceData(data.priceData)
			local v4

			if data.priceDataMode == "Options" then
				v4 = #priceData == 2
			else
				v4 = false
			end

			if #priceData == 1 then
				local v5 = priceData[1].Type
				v5 = type(v5) == "string" and tonumber(v5) or v5

				if v5 == Enum2.CurrencyType.Free then
					description = `Are you sure you want to purchase "{displayName}" for free?`
				end
			end

			local items = {}

			if not v4 then
				for _, v5 in priceData do
					local robuxPrice = isRobuxPrice(v5) -- inferred equivalent call
					local comma = Comma(v5.Value or 0)
					local icon

					if not robuxPrice then
						icon = data.icon
						icon = getPriceIcon(v5, icon) -- inferred equivalent call
					end

					if robuxPrice then
						comma = `{v} {comma}`
					end

					table.insert(items, { icon = icon, value = comma })
				end
			end

			local v5 = {
				[`cancelPrompt {data.selectedItem} {data.type}`] = {
					icon = nil,
					color = Color3.fromRGB(32, 32, 32),
					text = "Cancel",
					onClick = function()
						SpotlightStore.fire("CancelPurchase")
						v3(nil)
					end,
					layoutOrder = 3
				}
			}

			if not v4 then
				v5[`{data.selectedItem} {data.type}`] = {
					icon = nil,
					color = Color3.fromRGB(85, 255, 93),
					text = "Purchase",
					onClick = function()
						if data.onPurchase then
							data.onPurchase()
						end

						SpotlightStore.fire("PromptPurchase")
						v3(nil)
					end,
					layoutOrder = 1
				}
			end

			local horizontalActions = {}

			if v4 then
				for k, v6 in priceData do
					local robuxPrice = isRobuxPrice(v6) -- inferred equivalent call
					local text = v6.Value == nil and "..." or Comma(v6.Value)

					local formatted = `PriceOption_{k}`
					local icon

					if not robuxPrice then
						icon = data.icon
						icon = getPriceIcon(v6, icon) -- inferred equivalent call
					end

					local iconSize

					if not robuxPrice then
						iconSize = UDim2.fromScale(0.55, 0.55)
					end

					local v7 = {
						icon = icon,
						iconSize = iconSize,
						color = Color3.fromRGB(85, 255, 93),
						text = 0,
						onClick = 0,
						layoutOrder = 0
					}

					if robuxPrice then
						text = `{v} {text}`
					end

					v7.text = text
					function v7.onClick()
						if robuxPrice then
							if v6.Id then
								promptRobuxPurchase(data, v6)
							else
								warn(
									"PurchasePrompt: Robux option is missing a purchase ID for item:",
									data.selectedItem
								)

								return
							end
						elseif data.onPurchase then
							data.onPurchase()
						end

						SpotlightStore.fire("PromptPurchase")
						v3(nil)
					end
					v7.layoutOrder = k
					horizontalActions[formatted] = v7
				end
			end

			local join = Sift.Dictionary.join
			local v6

			if data.canPreview then
				v6 = {
					[`preview {data.selectedItem} {data.type}`] = {
						icon = nil,
						color = Color3.fromRGB(85, 178, 255),
						onClick = function()
							if not data.previewData then
								warn("PurchasePrompt: No preview data provided for item:", data.selectedItem)

								return
							end

							ShopFocusStore.setShopFocusData(data.previewData)
							ViewController:setView("ShopFocus")
						end,
						text = "Preview",
						layoutOrder = 2
					}
				} or {}
			else
				v6 = {}
			end

			local actions = join(v5, v6)

			local current = {
				icon = Icons.Shop,
				title = "Confirm Purchase?",
				description = description,
				items = items,
				actions = actions,
				horizontalActions = horizontalActions
			}

			setState(current)
			v2.current = current
		else
			local current = v2.current

			if current then
				current.visible = false
				setState(table.clone(current))
			end
		end
	end, {})

	local fragment = React.Fragment
	local v4 = { Content = p.render(v3), Prompt = 0 }

	if state then
		if p.enabled == false then
			state = false
		else
			state = createElement(Prompt, state)
		end
	end

	v4.Prompt = state
	return createElement(fragment, nil, v4)
end

return PurchasePrompt