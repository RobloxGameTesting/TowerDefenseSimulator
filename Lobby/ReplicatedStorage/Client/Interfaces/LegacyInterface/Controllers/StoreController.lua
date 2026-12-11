local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local Charm = require(ReplicatedStorage.Packages.Charm)
local Shared = ReplicatedStorage.Shared
local ui = Shared.UI
local UserPolicies = require(Shared.Modules.UserPolicies)

local Stores = script.Parent.Parent.Stores
local StarterPackStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.StarterPackStore)

local shopStore = nil
local legacyShopState = nil

local function getShopStore() -- 5 equivalent calls inferred from this helper
	if not shopStore then
		local Shop = require(Stores.Shop)
		shopStore = Shop
	end

	return shopStore
end

local function getFusion() -- 7 equivalent calls inferred from this helper
	return require(ui.Fusion)
end

local function getLegacyShopState()
	if legacyShopState then
		return legacyShopState
	end

	legacyShopState = getFusion().Value(getShopStore().getState()) -- inferred equivalent call

	Charm.listen(getShopStore().getState, function(p) -- inferred equivalent call
		legacyShopState:set(p)
	end)

	return legacyShopState
end

local inventory = nil
local function getInventory() -- 6 equivalent calls inferred from this helper
	if not inventory then
		local InventoryController = require(script.Parent.InventoryController)
		inventory = InventoryController
	end

	return inventory
end

local PlayerController = require(script.Parent.PlayerController)
Player = PlayerController
local ItemController = require(script.Parent.ItemController)
Items = ItemController
local LazyLoader2 = require(ui.LazyLoader)
LazyLoader = LazyLoader2
local Network2 = require(ui.Network)
Network = Network2
local Cache2 = require(ui.Cache)
Cache = Cache2

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
FFlagControllers = FFlagController
local Sound2 = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
Sound = Sound2
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
Enums = Enum2

local channel = Network.Channel("Shop")
local channel2 = Network.Channel("Rotation")
local channel3 = Network.Channel("Streaming")

local value = workspace:WaitForChild("Type").Value

local signal, v = Charm.signal(false)
local canPurchaseRandomItemsState = nil

local function getCanPurchaseRandomItemsState() -- 1 equivalent call inferred from this helper
	if not canPurchaseRandomItemsState then
		canPurchaseRandomItemsState = getFusion().Value(signal()) -- inferred equivalent call
	end

	return canPurchaseRandomItemsState
end

local function setCanPurchaseRandomItemsState(p)
	v(p)

	if canPurchaseRandomItemsState then
		canPurchaseRandomItemsState:set(p)
	end
end

local function shallowCopy(items) -- 1 equivalent call inferred from this helper
	local result = {}

	for k, item in pairs(items) do
		result[k] = item
	end

	return result
end

local class = {}
class.__index = class

function class:canPurchaseRandomItems()
	return signal()
end

function class.getCanPurchaseRandomItemsState(_)
	return getCanPurchaseRandomItemsState() -- inferred equivalent call
end

function class:init(callback)
	Player:init()
	Items:init()

	if value == "Lobby" then
		local shopStore2 = getShopStore() -- inferred equivalent call
		local v2 = Cache("Bundles")

		v2.Updated:Connect(function(p)
			shopStore2.setBundles(p)
			StarterPackStore.setBundles(p)
		end)

		v2:Get():andThen(function(p)
			shopStore2.setBundles(p)
			StarterPackStore.setBundles(p)
		end)

		self:_fetchRotations()
	end

	UserPolicies(LocalPlayer):andThen(function(p)
		local v2 = p.ArePaidRandomItemsRestricted == false
		v(v2)

		if canPurchaseRandomItemsState then
			canPurchaseRandomItemsState:set(v2)
		end
	end):finally(function()
		callback()
	end)
end

function class:purchaseItem(p)
	local canPurchase, v2 = self:canPurchase(p)

	if canPurchase then
		return
	end

	return false, v2
end

function class:canPurchase(p)
	if not self:canAfford(p) then
		return false, "You can't afford this!"
	end

	if getInventory():owns(p) then -- inferred equivalent call
		return false, "You already own this!"
	end

	local unlocked, v2 = self:isUnlocked(p)

	if unlocked then
		return true
	end

	return false, v2
end

function class:canAfford(p)
	local _, v2 = self:isOnSale(p)

	if Items:getGamepassData(p) and not v2 or Items:isRobuxPurchase(p) and not v2 then
		return true
	end

	local price = Items:getPrice(p)
	local purchaseType = Items:getPurchaseType(p)

	if purchaseType == "Free" or purchaseType == "Robux" then
		return true
	end

	return price and Player:canAfford(price, purchaseType)
end

local v2 = FFlagControllers.get("shop.real-prices", false)
local v3 = nil
local v4 = nil

local function getProductInfo(id: number, gamePass: number)
	if not v4 then
		v4 = getFusion().Value({ id = 0, info = nil }) -- inferred equivalent call
	end

	local v5 = v4:get()

	if v5.id == id then
		if not v5.info then
			return 0
		end

		if v5.info.IsForSale then
			return v5.info.PriceInRobux or 0
		end

		return -1
	else
		local ProductInfo = require(ui.ProductInfo)
		local productInfo = ProductInfo(id, gamePass)
		local info = productInfo:get(false)

		if info then
			v4:set({ id = id, info = info })

			return info.PriceInRobux or 0
		end

		if v3 then
			v3()
			v3 = nil
		end

		local v6 = nil
		v6 = getFusion().Observer(productInfo):onChange(function() -- inferred equivalent call
			v6()

			if v3 == v6 then
				v3 = nil
			end

			local v7 = v4:get(false)

			if v7 and v7.id == id then
				v4:set({ id = id, info = productInfo:get(false) })
			end
		end)

		v3 = v6
		v4:set({ id = id, info = nil })

		return 0
	end
end

function class:isOnSale(p)
	local purchaseData, showBoth = Items:getPurchaseData(p)
	local v5 = purchaseData ~= nil
	local price = 0
	local currency = ""
	local v6 = true
	local mapLocked = nil

	local id = nil
	local gamePass = p.type == "tower" and Enum.InfoType.GamePass or Enum.InfoType.Product

	if value ~= "Lobby" then
		v5 = false
	end

	if p.type == "crate" and not self:canPurchaseRandomItems() then
		v5 = false
	end

	if v5 then
		price = purchaseData.Value
		currency = Items:getPurchaseType(p)
		id = purchaseData.Id

		if purchaseData.IsEligible then
			v6 = purchaseData.IsEligible:get() ~= false
		elseif purchaseData.MapLocked then
			v6 = false
		end

		if v5 and not v6 then
			mapLocked = purchaseData.MapLocked
		end
	end

	if not v6 then
		v5 = false
	end

	if not mapLocked then
		local gamepassData = Items:getGamepassData(p)

		if v6 or not (gamepassData and gamepassData.Id) then
			if v6 and gamepassData and gamepassData.Id then
				id = gamepassData.Id
			end
		else
			price = gamepassData.Price or gamepassData.Value or price
			id = gamepassData.Id
			currency = "Robux"
			v5 = true
		end
	end

	if showBoth and not v6 then
		currency = (not currency or currency == "") and "Coins" or currency
		price = purchaseData.Value
		v5 = v6
	end

	if v2() and id then
		local productInfo = getProductInfo(id, gamePass)

		if productInfo == -1 then
			showBoth = nil
		else
			price = productInfo
		end

		if showBoth then
			showBoth.Value = price
		end
	end

	if showBoth and value == "Lobby" then
		currency = (not currency or currency == "") and "Coins" or currency
		price = purchaseData.Value
		v5 = v6
	elseif value ~= "Lobby" then
		v5 = false
		showBoth = false
	end

	return v5, { showBoth = showBoth, mapLocked = mapLocked, price = price, currency = currency }
end

function class:isUnlocked(p)
	local rank = Items:getRank(p)

	if Player:isLevel(rank) then
		return true
	end

	return false, "You need to be level " .. rank .. " to purchase this!"
end

function class:isSkinLocked(p): boolean
	return not self:isUnlocked(p.tower) or not getInventory():owns(p) -- inferred equivalent call
end

function class.isSkinPurchaseable(_, p)
	if not getInventory():owns(p) and getInventory():owns(p.tower) then -- inferred equivalent call
		return Items:isRobuxPurchase(p)
	end

	return false
end

function class:_fetchRotations()
	if not RunService:IsRunning() then
		return
	end

	local now = tick()
	self._nonce = now

	local function scheduleUpdate(duration) -- 2 equivalent calls inferred from this helper
		task.delay(duration, function()
			if self._nonce == now then
				self:_fetchRotations()
			end
		end)
	end

	local v5, v6 = channel2:InvokeServer("Request")

	if v5 then
		local v7 = {}

		for _, skin in v5.Data.Skins do
			if not v7[skin.Troop] then
				v7[skin.Troop] = {}
			end

			table.insert(v7[skin.Troop], skin.Skin)
		end

		if next(v7) then
			channel3:FireServer("SelectMultipleTowers", v7, true)
		end

		for k, v8 in pairs(v5.Data) do
			getShopStore().setRotation(k, v8) -- inferred equivalent call
		end

		local v8 = v5.Expires.UnixTimestamp - v5.Now.UnixTimestamp
		local dateTime = DateTime.fromUnixTimestamp(workspace:GetServerTimeNow() + v8)

		getShopStore().setExpires(dateTime) -- inferred equivalent call
		scheduleUpdate(v8) -- inferred equivalent call
	else
		scheduleUpdate(2) -- inferred equivalent call
		warn("Error getting rotation:", v6)
	end
end

local featuredItems = nil
function class.getFeaturedItems(_)
	if not featuredItems then
		local Rotation = require(ui.Rotation)
		featuredItems = Rotation("Featured")
	end

	return featuredItems
end

function class:getExpires()
	local fusion = getFusion() -- inferred equivalent call
	local legacyShopState2 = getLegacyShopState()

	return fusion.Computed(function()
		return legacyShopState2:get(false).Expires or DateTime.fromUnixTimestamp(workspace:GetServerTimeNow())
	end)
end

function class.getRotation(_, p)
	local fusion = getFusion() -- inferred equivalent call
	local legacyShopState2 = getLegacyShopState()

	return fusion.Computed(function()
		return (legacyShopState2:get(false).Rotations or {})[p] or {}
	end)
end

function class:getNextRotation(flag: boolean?)
	local expires = self:getExpires()
	local Timer = require(ui.Components.Timer)
	local timer = Timer(expires)

	return getFusion().Computed(function() -- inferred equivalent call
		local v5 = timer:get()

		if flag == false then
			return v5
		end

		local v6 = math.floor(v5 % 86400 / 3600)
		local v7 = math.floor(v5 % 3600 / 60)
		local v8 = math.floor(v5 % 60)

		return string.format("%.2d:%.2d:%.2d", v6, v7, v8)
	end)
end

function class:itemInfo(items)
	local owns = getInventory():owns(items) -- inferred equivalent call
	local equipped = getInventory():isEquipped(items) -- inferred equivalent call
	local v5 = not self:isUnlocked(items)
	local result = shallowCopy(items) -- inferred equivalent call

	if v5 then
		result.Locked = true
		return result
	end

	result.Owned = owns
	result.Equipped = equipped

	return result
end

function class:category(p)
	local category = Items:category(p)
	local result = {}

	for _, v5 in pairs(category) do
		table.insert(result, self:itemInfo(v5))
	end

	return result
end

function class.purchaseGamepass(_, p)
	MarketplaceService:PromptGamePassPurchase(LocalPlayer, p)
end

function class.purchaseSubscription(_, p)
	return channel:InvokeServer("SubscriptionPurchase", p)
end

local function withSound(_, ...)
	if ... then
		Sound("Purchase"):Play()
	end

	return ...
end

function class:purchase(data)
	if data.type == "crate" and not self:canPurchaseRandomItems() then
		return false, "Paid random items are restricted!"
	end

	return withSound(data, channel:InvokeServer("Purchase", data.type, data.name, data.skin))
end

function class.purchaseDaily(_, p: string, p2, flag: boolean?)
	local v5 = { channel:InvokeServer("DailyPurchase", p, p2) }

	if flag then
		return unpack(v5)
	end

	return withSound(p2, unpack(v5))
end

function class.promptCratePurchase(_, p: string)
	return channel:InvokeServer("PromptCratePurchase", p)
end

function class.purchaseCurrency(_, p, p2)
	return channel:InvokeServer("CurrencyPurchase", p, p2)
end

channel:On("Update", function(p)
	Items:setRemoteCrates(p)
	class:_fetchRotations()
end)

task.spawn(function()
	local v5 = channel:InvokeServer("GetCrates")
	Items:setRemoteCrates(v5)
end)

return LazyLoader(class)