local LayoutUtils = require(script.Parent.Parent.LayoutUtils)
require(script.Parent.Parent.Types)
local VirtualRows = require(script.Parent.Parent.VirtualRows)

local Rows = require(script.Parent.Rows)
local Chrome = require(script.Parent.Chrome)
local ShowMore = require(script.Parent.Parent.Elements.ShowMore)
local Subsection = require(script.Parent.Parent.Elements.Subsection)

return function(p, data, p2: number, flag: boolean, data2, vector2: Vector2, p3, data3)
	local entriesByCategory = data3.getEntriesByCategory(p3, data2)

	if next(entriesByCategory) == nil then
		return p2
	end

	local chrome = Chrome(p, data, p2, vector2)
	local v = 0
	local v2

	if data3.getOrder then
		v2 = data3.getOrder(p3, data2)
	else
		v2 = data3.order
	end

	for _, v3 in v2 do
		local entry = entriesByCategory[v3]

		if not (entry and #entry ~= 0) then
			continue
		end

		local categoryName = data3.getCategoryName(v3)
		local subsectionKey = LayoutUtils.getSubsectionKey(data.key, categoryName)
		local v4 = data2.collapsedSubsections[subsectionKey] ~= true
		local v5 = not data.collapsedRowLimit or flag or v < data.collapsedRowLimit

		if v5 then
			VirtualRows.append(
				p,
				`{data.key}_Subsection_{v3}`,
				UDim2.fromScale(1, 0.035),
				vector2,
				Subsection(categoryName, subsectionKey, v4, chrome, data2.onToggleSubsection),
				nil,
				categoryName
			)

			chrome += 1
		end

		local v6 = v + 1
		local v7
		chrome, v7 = Rows(
			p,
			entry,
			chrome,
			data,
			data.itemsPerRow,
			data.shopProductSize,
			data.rowSize,
			0,
			v4,
			data2,
			vector2,
			v5
		)

		v = v6 + v7
	end

	if data.collapsedRowLimit and data.collapsedRowLimit < v then
		VirtualRows.append(
			p,
			`{data.key}_ShowMore`,
			UDim2.fromScale(1, 0.06),
			vector2,
			ShowMore(flag and "Show Less" or "Show More", chrome, function()
				data2.onShowMore(data.key)
			end),
			nil
		)

		return chrome + 1
	end

	return chrome
end