local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShopCostUtils = require(ReplicatedStorage.Shared.Modules.ShopCostUtils)

return {
	resolve = function(p, itemKey: string, p2, p3: number?, id: number?, id2: string?)
		local robuxProductId = ShopCostUtils.getRobuxProductId(p2, p3)

		if p and p2 then
			return {
				kind = "shopItem",
				item = p,
				itemKey = itemKey,
				robuxProductId = robuxProductId
			}
		end

		if id2 then
			return { kind = "subscription", id = id2 }
		end

		if id then
			return { kind = "gamepass", id = id }
		end

		if robuxProductId then
			return { kind = "product", id = robuxProductId }
		end

		if p and type(p.gamepassId) == "number" then
			return { kind = "gamepass", id = p.gamepassId }
		end

		return nil
	end
}