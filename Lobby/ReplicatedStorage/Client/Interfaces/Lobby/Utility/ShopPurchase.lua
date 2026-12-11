local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local ShopPurchaseRoute = require(script.Parent.ShopPurchaseRoute)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local arePaidRandomItemsRestricted = require(ReplicatedStorage.Client.Interfaces.Lobby.Utility.arePaidRandomItemsRestricted)

local LocalPlayer = Players.LocalPlayer
local channel = Network.Channel("Shop")
local channel2 = NewNetwork.Channel("NewShop")

local ShopPurchase = {}

ShopPurchase.resolveRoute = ShopPurchaseRoute.resolve

local function getItemReference(item) -- 1 equivalent call inferred from this helper
	return {
		type = item.type,
		name = item.name,
		tower = item.tower,
		skin = item.skin,
		stat = item.stat
	}
end

function ShopPurchase.execute(data)
	if not data then
		return
	end

	if data.kind == "shopItem" then
		local v, v2 = channel2:invokeServer("purchaseItem", data.itemKey, getItemReference(data.item), data.source) -- inferred equivalent call

		if not v then
			warn("[SHOP_REVAMP]: Failed to purchase item: ", v2)
			return false, v2
		end

		if data.item.type == "crate" and not data.robuxProductId and arePaidRandomItemsRestricted() then
			ViewController:getEmitter("Inventory"):Emit("OpenRestrictedCrate", data.item.name)
		end

		return true, v2
	elseif data.kind == "subscription" then
		local v, v2 = channel:InvokeServer("SubscriptionPurchase", data.id)

		if not v then
			warn("[SHOP_REVAMP]: Failed to purchase subscription: ", v2)
		end
	elseif data.kind == "gamepass" then
		MarketplaceService:PromptGamePassPurchase(LocalPlayer, data.id)
	elseif data.id == 1872969586 and arePaidRandomItemsRestricted() then
		Notification.Error("Spin tickets are unavailable for your account.")
	else
		MarketplaceService:PromptProductPurchase(LocalPlayer, data.id)
	end
end

function ShopPurchase.createHandler(p, p2: string, p3, p4: number?, p5: number?, p6: string?)
	local resolved = ShopPurchaseRoute.resolve(p, p2, p3, p4, p5, p6)

	return function()
		ShopPurchase.execute(resolved)
	end
end

return ShopPurchase