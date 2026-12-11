local Constants = require(script.Parent.Parent.Constants)
local Items = require(script.Parent.Parent.Items)
local LayoutUtils = require(script.Parent.Parent.LayoutUtils)
require(script.Parent.Parent.Types)
local VirtualRows = require(script.Parent.Parent.VirtualRows)

local Rows = require(script.Parent.Rows)
local CategorySection = require(script.Parent.CategorySection)
local Chrome = require(script.Parent.Chrome)
local ShowMore = require(script.Parent.Parent.Elements.ShowMore)
local Subsection = require(script.Parent.Parent.Elements.Subsection)

local v = {
	Towers = {
		order = Constants.TOWER_CATEGORY_ORDER,
		getEntriesByCategory = Items.getTowerEntriesByCategory,
		getCategoryName = LayoutUtils.getTowerCategoryName
	},
	Crates = {
		order = Constants.CRATE_CATEGORY_ORDER,
		getOrder = Items.getCrateCategoryOrder,
		getEntriesByCategory = Items.getCrateEntriesByCategory,
		getCategoryName = Items.getCrateCategoryName
	}
}

return function(p, data, p2: number, flag: boolean, data2, vector2: Vector2)
	local v2 = v[data.title]

	if v2 then
		return CategorySection(
			p,
			data,
			p2,
			flag,
			data2,
			vector2,
			LayoutUtils.collectEntries(data.components, data.key, LayoutUtils.formatSectionId(data.key), {}),
			v2
		)
	end

	local chrome = Chrome(p, data, p2, vector2)

	local v3 = {}
	local v4 = {}
	local total = 0
	local v5 = nil
	local v6 = true
	local v7 = true

	local function flushDefaultEntries()
		if #v3 == 0 then
			return
		end

		local v8, v9 = Rows(
			p,
			v3,
			chrome,
			data,
			data.itemsPerRow,
			data.shopProductSize,
			data.rowSize,
			data.collapsedRowLimit,
			flag,
			data2,
			vector2,
			v7
		)
		chrome = v8

		total += v9
		v3 = {}
	end

	for k, component in data.components do
		if component.type == "Subsection" then
			flushDefaultEntries()

			local props = component.props or {}
			local title = props.title or props.name or "Products"
			v5 = LayoutUtils.getSubsectionKey(data.key, title)
			local collapsedRowLimit = LayoutUtils.resolveCollapsedRowLimit(props)

			v7 = not (data2.collapsedSubsections[v5] == true)

			v6 = not collapsedRowLimit or data2.expandedSubsections[v5] == true

			if not data.collapsedRowLimit or flag or total < data.collapsedRowLimit then
				local append = VirtualRows.append

				local formatted = `{data.key}_Subsection_{k}`
				local udim = UDim2.fromScale(1, 0.035)

				local v8 = v7
				local v9 = chrome
				append(
					p,
					formatted,
					udim,
					vector2,
					Subsection(title, v5, v8, v9, data2.onToggleSubsection, props.refreshes),
					nil,
					title
				)

				chrome += 1
			end

			total += 1
		elseif LayoutUtils.isRowGroup(component) then
			flushDefaultEntries()

			local props = component.props or {}
			local layout = props.layout or props
			local itemsPerRow = LayoutUtils.resolveItemsPerRow(layout, data.itemsPerRow)
			local shopProductSize = LayoutUtils.resolveShopProductSize(component, layout)
			local v8 = LayoutUtils.resolveLayoutRowSize(layout) or data.rowSize
			local collapsedRowLimit = LayoutUtils.resolveCollapsedRowLimit(layout)

			local v9 = collapsedRowLimit or data.collapsedRowLimit
			local v10 = if collapsedRowLimit then v6 else flag
			local v11

			if collapsedRowLimit or not v5 then
				v11 = v6
			else
				v10 = flag
				v11 = true
			end

			if v5 and not v7 then
				v9 = 0
				v10 = false
			end

			local dataName = props.dataName or props.title or data.key
			local v12

			if component.type == "Section" then
				v12 = LayoutUtils.collectEntries(
					{ component },
					`{data.key}_{k}`,
					LayoutUtils.formatSectionId(dataName),
					v4
				)
			else
				v12 = LayoutUtils.collectEntries(
					component.children or {},
					`{data.key}_{k}`,
					LayoutUtils.formatSectionId(dataName),
					v4
				)
			end

			local v13, v14 = Rows(p, v12, chrome, data, itemsPerRow, shopProductSize, v8, v9, v10, data2, vector2, true)
			chrome = v13

			total += v14

			if v5 and v7 and collapsedRowLimit and collapsedRowLimit < v14 then
				local v15 = v5
				VirtualRows.append(
					p,
					`{data.key}_SubsectionShowMore_{k}`,
					UDim2.fromScale(1, 0.06),
					vector2,
					ShowMore(v11 and "Show Less" or "Show More", chrome, function()
						data2.onShowMoreSubsection(v15)
					end),
					nil
				)

				chrome += 1
			end
		else
			for _, v8 in LayoutUtils.collectEntries(
				{ component },
				`{data.key}_{k}`,
				LayoutUtils.formatSectionId(data.key),
				v4
			) do
				table.insert(v3, v8)
			end
		end
	end

	flushDefaultEntries()

	if data.collapsedRowLimit and data.collapsedRowLimit < total then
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

		chrome += 1
	end

	return chrome
end