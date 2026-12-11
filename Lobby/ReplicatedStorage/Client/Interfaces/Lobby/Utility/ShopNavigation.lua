local v = { Coins = "Coins", Gems = "Gems" }
local ShopNavigation = {}

function ShopNavigation.getCurrencySection(p: string)
	return v[p]
end

function ShopNavigation.findScrollOffset(items, p: string)
	for _, item in items do
		if item.scrollTarget == p or item.sectionTitle == p then
			return item.offset
		end
	end

	return nil
end

return ShopNavigation