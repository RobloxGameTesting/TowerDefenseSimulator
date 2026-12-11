local FeaturedMerch = {}

function FeaturedMerch.findProduct(data, value: string?)
	if not data or not data.enabled or data.loading or type(value) ~= "string" or value == "" then
		return nil
	end

	for _, v in data.products or {} do
		if v.purchasable and v.id == value then
			return v
		end
	end

	return nil
end

function FeaturedMerch.select(items, p)
	local v = {}
	local v2 = {}

	for _, item in items do
		local props = item.component.props or {}

		if item.component.type ~= "FeaturedHero" then
			continue
		end

		if props.merch == true then
			table.insert(v2, item)
		elseif props.fallback == "Left" or props.fallback == "Right" then
			v[props.fallback] = item
		end
	end

	local v3 = nil
	local v4 = nil
	local v5 = nil

	for _, v6 in v2 do
		local props = v6.component.props
		local side = props.side
		local v7 = v[side]

		if v7 then
			if FeaturedMerch.findProduct(p, props.merchProductId) then
				v5 = side
				v4 = v7
				v3 = v6
			else
				v5 = side
				v4 = v7
			end

			break
		end
	end

	local result = {}

	for _, item in items do
		local props = item.component.props or {}

		if (item.component.type ~= "FeaturedHero" or props.merch ~= true) and (not v3 or item ~= v4) then
			table.insert(result, item)
		end
	end

	local v6 = v3 or v4

	if v6 and v5 then
		for k, v7 in result do
			if v7 == v6 then
				table.remove(result, k)
				break
			end
		end

		table.insert(result, v5 == "Left" and 1 or math.min(2, #result + 1), v6)
	end

	return result, v3
end

return FeaturedMerch