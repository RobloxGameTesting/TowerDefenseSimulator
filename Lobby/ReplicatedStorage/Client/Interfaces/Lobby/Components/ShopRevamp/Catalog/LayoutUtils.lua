local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)

local Constants = require(script.Parent.Constants)
require(script.Parent.Types)

local LayoutUtils = {}

function LayoutUtils.formatSectionId(value: string)
	return value:lower():gsub("%s+", "_")
end

function LayoutUtils.getSubsectionKey(p: string, p2: string)
	return `{p}:{LayoutUtils.formatSectionId(p2)}`
end

function LayoutUtils.getTowerCategory(data)
	if not data or data.type ~= "tower" then
		return nil
	end

	if data.category then
		return data.category
	end

	local tower = data.tower or data.name

	if not tower then
		return nil
	end

	local troops = Troops(tower)
	return troops and troops.Properties and troops.Properties.Category or nil
end

function LayoutUtils.getTowerCategoryName(p: number)
	return Enum2.TowerCategory.ToString(p) or tostring(p)
end

function LayoutUtils.getTimeUntilRefresh(p: number?)
	if not p then
		return nil
	end

	local v = p * 60
	local serverTimeNow = workspace:GetServerTimeNow()
	local v2 = serverTimeNow - serverTimeNow % Constants.SECONDS_PER_DAY
	return (math.max(0, v2 + (math.floor((serverTimeNow - v2) / v) + 1) * v - serverTimeNow))
end

function LayoutUtils.collectEntries(p, p2: string, p3: string?, options)
	local dataEntries = {}
	local v = options or {}
	local function append(items, p4: string, p5: string)
		for k, item in items do
			local formatted = `{p4}_{k}`

			if item.type == "Section" and item.children then
				local props = item.props or {}
				local v2

				if props.dataName or props.title then
					v2 = LayoutUtils.formatSectionId(props.dataName or props.title)
				else
					v2 = p5
				end

				append(item.children, formatted, v2)
			else
				v[p5] = (v[p5] or 0) + 1
				table.insert(dataEntries, {
					dataKey = `{p5}_{v[p5]}`,
					id = formatted,
					component = item
				})
			end
		end
	end

	append(p, p2, p3 or LayoutUtils.formatSectionId(p2))
	return dataEntries
end

function LayoutUtils.resolveItemsPerRow(data, p: number)
	if type(data) ~= "table" then
		return p
	end

	local itemsPerRow = data.itemsPerRow or data.items or data.cols

	if type(itemsPerRow) == "number" then
		return (math.max(1, (math.floor(itemsPerRow))))
	end

	return p
end

function LayoutUtils.resolveShopProductSize(p, p2)
	if p then
		local props = p.props or {}
		local productSize = props.productSize or props.shopProductSize or props.size

		if productSize ~= nil then
			return productSize
		end

		local kind = p.type

		if
			kind == Enum2.ShopProductSize.Card
			or kind == Enum2.ShopProductSize.Square
			or kind == Enum2.ShopProductSize.Featured_Duo
			or kind == Enum2.ShopProductSize.Featured_Thirds
			or kind == Enum2.ShopProductSize.Currency_Horizontal
			or kind == Enum2.ShopProductSize.Currency_Vertical
		then
			return kind
		end
	end

	if p2 then
		local productSize = p2.productSize or p2.shopProductSize

		if productSize ~= nil then
			return productSize
		end
	end

	return Constants.DEFAULT_SHOP_PRODUCT_SIZE
end

function LayoutUtils.resolveCollapsedRowLimit(p)
	if p and type(p.collapsedRowLimit) == "number" then
		return (math.max(0, (math.floor(p.collapsedRowLimit))))
	end

	return nil
end

function LayoutUtils.resolveLayoutRowSize(p)
	if not p then
		return nil
	end

	if typeof(p.rowSize) == "UDim2" then
		return p.rowSize
	end

	if type(p.rowHeight) == "number" then
		return (UDim2.fromScale(1, p.rowHeight))
	end

	return nil
end

function LayoutUtils.resolveRowSize(p)
	return Constants.ROW_SIZE_BY_PRODUCT_SIZE[p]
		or Constants.ROW_SIZE_BY_PRODUCT_SIZE[Constants.DEFAULT_SHOP_PRODUCT_SIZE]
end

function LayoutUtils.isRowGroup(p): boolean
	return p.children ~= nil
end

function LayoutUtils.getEffectiveWindowSize(vector2: Vector2?)
	if vector2 and vector2.X > 0 and vector2.Y > 0 then
		return vector2
	end

	return Constants.DEFAULT_WINDOW_SIZE
end

function LayoutUtils.resolvePixelHeight(udim: UDim2, vector2: Vector2)
	return (math.max(1, (math.floor(udim.Y.Scale * vector2.Y + udim.Y.Offset))))
end

function LayoutUtils.resolveResponsiveItemsPerRow(p: number, p2, vector2: Vector2)
	return (math.clamp(
		math.max(
			1,
			(math.floor(math.max(1, vector2.X * Constants.CONTENT_WIDTH_SCALE) / (Constants.MIN_PRODUCT_WIDTH_BY_PRODUCT_SIZE[p2] or Constants.MIN_PRODUCT_WIDTH_BY_PRODUCT_SIZE[Constants.DEFAULT_SHOP_PRODUCT_SIZE])))
		),
		1,
		(math.max(1, p))
	))
end

function LayoutUtils.resolveResponsiveRowSize(udim: UDim2, p: number, p2: number)
	local v = math.clamp(p / math.max(1, p2), 1, Constants.MAX_RESPONSIVE_ROW_HEIGHT_MULTIPLIER)

	return UDim2.new(udim.X.Scale, udim.X.Offset, udim.Y.Scale * v, udim.Y.Offset * v)
end

return LayoutUtils