local Constants = require(script.Parent.Parent.Constants)
local Items = require(script.Parent.Parent.Items)
local LayoutUtils = require(script.Parent.Parent.LayoutUtils)
local Placement = require(script.Parent.Parent.Placement)
require(script.Parent.Parent.Types)
local VirtualRows = require(script.Parent.Parent.VirtualRows)

local Container = require(script.Parent.Parent.Elements.Container)
local Product = require(script.Parent.Parent.Elements.Product)
local ProductRow = require(script.Parent.Parent.Elements.ProductRow)

return function(p, p2, count: number, p3, p4: number, productSize, udim: UDim2?, p5: number?, flag: boolean, p6, vector2: Vector2, flag2: boolean?)
	local filterRenderable = Items.filterRenderable(p2, p6)

	local responsiveItemsPerRow = LayoutUtils.resolveResponsiveItemsPerRow(p4, productSize, vector2)
	local count2 = 0
	local count3 = 0
	local v = flag2 ~= false

	if Placement.hasSpanningEntry(filterRenderable) then
		local v2 = {}
		local maxValue = 1
		local v3 = {}

		for _, entry in filterRenderable do
			local resolved = Items.resolve(p6.items, entry)
			local entryRowSpan = Placement.getEntryRowSpan(entry)

			local entryPlacement, column = Placement.getEntryPlacement(v2, responsiveItemsPerRow, entryRowSpan)

			maxValue = math.max(maxValue, entryPlacement + entryRowSpan - 1)
			count3 += 1
			table.insert(v3, {
				entry = entry,
				item = resolved,
				row = entryPlacement,
				column = column,
				rowSpan = entryRowSpan,
				productIndex = count3
			})
		end

		if not v or p5 and not (flag or maxValue <= p5) or not (#v3 > 0) then
			return count, maxValue
		end

		local responsiveRowSize = LayoutUtils.resolveResponsiveRowSize(
			udim or LayoutUtils.resolveRowSize(productSize),
			p4,
			responsiveItemsPerRow
		)
		local v4 = {}

		for _, v5 in v3 do
			local entry = v5.entry
			local shopProductSize = LayoutUtils.resolveShopProductSize(entry.component, {
				productSize = productSize
			})

			v4[entry.id] = Product(
				entry,
				v5.item,
				v5.productIndex,
				responsiveItemsPerRow,
				shopProductSize,
				p6,
				UDim2.fromScale(1 / responsiveItemsPerRow, v5.rowSpan / maxValue),
				UDim2.fromScale((v5.column - 1) / responsiveItemsPerRow, (v5.row - 1) / maxValue)
			)
		end

		VirtualRows.append(
			p,
			`{p3.key}_Row_{count}`,
			UDim2.new(
				responsiveRowSize.X.Scale,
				responsiveRowSize.X.Offset,
				responsiveRowSize.Y.Scale * maxValue,
				responsiveRowSize.Y.Offset * maxValue
			),
			vector2,
			Container(Constants.CONTENT_WIDTH_SCALE, v4),
			nil
		)

		count += 1

		return count, maxValue
	else
		local v2 = {}
		local v3 = nil
		local count4 = 0

		local function flushRow()
			if count4 == 0 then
				return
			end

			count2 += 1

			if v and (not p5 or flag or count2 <= p5) then
				local responsiveRowSize = LayoutUtils.resolveResponsiveRowSize(
					v3 or udim or LayoutUtils.resolveRowSize(productSize),
					p4,
					responsiveItemsPerRow
				)

				VirtualRows.append(p, `{p3.key}_Row_{count}`, responsiveRowSize, vector2, ProductRow(v2), nil)

				count += 1
			end

			v2 = {}
			v3 = nil
			count4 = 0
		end

		for _, v4 in filterRenderable do
			local resolved = Items.resolve(p6.items, v4)
			local shopProductSize = LayoutUtils.resolveShopProductSize(v4.component, {
				productSize = productSize
			})

			local v5 = udim or LayoutUtils.resolveRowSize(shopProductSize)

			if not v3 or v5.Y.Scale > v3.Y.Scale then
				v3 = v5
			end

			count3 += 1
			count4 += 1
			v2[v4.id] = Product(v4, resolved, count3, responsiveItemsPerRow, shopProductSize, p6)

			if count4 == responsiveItemsPerRow then
				flushRow()
			end
		end

		flushRow()
		return count, count2
	end
end