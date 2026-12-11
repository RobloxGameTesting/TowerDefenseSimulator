local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.CommerceProductInfo)

local MerchLayout = {
	CARD_HEIGHT = 240,
	VERTICAL_GAP = 20,
	EMPTY_HEIGHT = 280,
	DEFAULT_VISIBLE_ROWS = 2
}

function MerchLayout.calculate(items, p: number)
	local multipleProducts = {}
	local singleProducts = {}

	for _, item in items do
		if item.rewards and item.rewards[1] then
			table.insert(multipleProducts, item)
		else
			table.insert(singleProducts, item)
		end
	end

	local v = math.ceil(#multipleProducts / 2)
	local v2 = math.ceil(#singleProducts / 3)
	local totalRows = v + v2
	local visibleRows = math.min(totalRows, (math.max(0, (math.floor(p)))))
	local visibleMultipleRows = math.min(v, visibleRows)
	local visibleSingleRows = math.min(v2, visibleRows - visibleMultipleRows)

	local v3 = {
		multipleProducts = multipleProducts,
		singleProducts = singleProducts,
		visibleMultipleRows = visibleMultipleRows,
		visibleSingleRows = visibleSingleRows,
		visibleMultipleCount = math.min(#multipleProducts, visibleMultipleRows * 2),
		visibleSingleCount = math.min(#singleProducts, visibleSingleRows * 3),
		visibleRows = visibleRows,
		totalRows = totalRows,
		height = 0,
		hasMore = 0
	}
	local height

	if visibleRows > 0 then
		height = visibleRows * 240 + (visibleRows + 1) * 20
	else
		height = MerchLayout.EMPTY_HEIGHT
	end

	v3.height = height

	v3.hasMore = visibleRows < totalRows
	return v3
end

return MerchLayout