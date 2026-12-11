local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ShopTypes)

local Constants = require(script.Parent.Constants)
local LayoutUtils = require(script.Parent.LayoutUtils)
require(script.Parent.Types)

return function(items)
	local result = {}

	for k, item in items do
		local title = item.title or `Section {k}`
		local layout = item.layout or {}

		table.insert(result, {
			key = title:gsub("%s+", "_"),
			title = title,
			icon = item.icon,
			refreshes = item.refreshes,
			components = item.components or {},
			itemsPerRow = LayoutUtils.resolveItemsPerRow(layout, Constants.DEFAULT_ITEMS_PER_ROW),
			shopProductSize = LayoutUtils.resolveShopProductSize(nil, layout),
			rowSize = LayoutUtils.resolveLayoutRowSize(layout),
			collapsedRowLimit = LayoutUtils.resolveCollapsedRowLimit(layout)
		})
	end

	return result
end