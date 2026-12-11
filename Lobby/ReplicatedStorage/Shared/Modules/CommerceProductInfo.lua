local CommerceService = game:GetService("CommerceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = {}
local v2 = {}

local v3 = {}

local function isErrorValid(value: string): boolean
	for _, v4 in { 429, 500 } do
		if value:find(`HTTP {v4}`) then
			return true
		end
	end

	return false
end

local function fetchDevProductsById(list)
	local v4 = {}

	for i = #list, 1, -1 do
		local item = list[i]

		if not v2[item] then
			continue
		end

		v4[tostring(item)] = v2[item]
		tbl.remove(list, i)
	end

	if next(list) then
		return TypedPromise.new(function(callback, callback2)
			if RunService:IsServer() then
				callback2("FetchDevProductsById can only be called from client")
				return
			end

			for k, v5 in NewNetwork.Channel("Shopify"):invokeServer("GetDevProductInfo", list) or {} do
				local v6 = tonumber(k)

				if not v6 then
					continue
				end

				v2[v6] = v5
				v4[tostring(k)] = v5
			end

			callback(v4)
		end)
	end

	return TypedPromise.resolve(v4)
end

local function fetchCommerceProductById(p: string)
	if v[p] then
		return TypedPromise.resolve(v[p])
	end

	if v3[p] then
		return v3[p]
	end

	local v4 = TypedPromise.new(function(callback, callback2)
		local v4 = nil
		local result

		while true do
			local success
			success, result = pcall(function()
				return CommerceService:GetCommerceProductInfoAsync(p)
			end)

			if success then
				break
			end

			v4 = result or "unknown"

			if isErrorValid(v4) then
				task.wait(1)
			else
				callback2(v4)
				return
			end
		end

		if result then
			callback(result)
		else
			callback2(v4 or "unknown")
		end
	end)

	v3[p] = v4

	v4:andThen(function(p2)
		v[p] = p2
	end):finally(function()
		v3[p] = nil
	end)

	return v4
end

return {
	fetchProductsInfo = function(p)
		return TypedPromise.new(function(callback, callback2)
			local v4 = {}
			local v5 = {}

			local reduced = tbl.reduce(p, function(p2, id2)
				local v6 = fetchCommerceProductById(id2):andThen(function(product)
					if not product.IsForSale then
						return nil
					end

					for _, benefit in product.Benefits do
						if benefit.BenefitType ~= Enum.BenefitType.DeveloperProduct then
							continue
						end

						local id = tonumber(benefit.Id)

						if not id or tbl.find(v4, id) then
							continue
						end

						tbl.insert(v4, id)
					end

					return { id = id2, product = product }
				end):catch(function(p3)
					warn(`Error fetching product {id2}: {p3}`)
				end)

				tbl.insert(p2, v6)
				return p2
			end, {})

			local v6, v7 = TypedPromise.all(reduced):await()

			if not v6 then
				callback2(v7)
				return
			end

			if #v4 > 0 then
				local v8, v9 = fetchDevProductsById(v4):await()

				if v8 then
					v5 = v9
				else
					warn("Unable to fetch merchandise reward icons:", v9)
				end
			end

			callback((tbl.reduce(v7, function(p2, p3)
				local product = p3.product
				local id = p3.id

				if not product.IsForSale then
					return p2
				end

				local items = {}

				tbl.insert(items, { icon = product.Item.IconImageAssetId, text = product.Item.Name })
				local rewards = {}

				for _, benefit in product.Benefits do
					if benefit.BenefitType ~= Enum.BenefitType.DeveloperProduct then
						continue
					end

					local name = benefit.Name
					local v8 = string.lower(name)
					local v9 = v5[benefit.Id]
					local icon

					if v9 then
						icon = v9.icon
					else
						icon = product.Item.IconImageAssetId
					end

					local v10 = {
						icon = icon,
						text = name,
						benefitType = benefit.BenefitType,
						description = benefit.Description,
						banner = v8:find("crate") and "FREE CRATE!" or v8:find("skin") and "FREE SKIN!" or v8:find("plush") and "FREE CHARM!" or "REWARD!"
					}

					tbl.insert(rewards, v10)
					tbl.insert(items, v10)
				end

				tbl.insert(p2, {
					id = id,
					name = product.Item.Name,
					description = product.Item.Description,
					price = product.Item.DisplayPrice,
					icon = product.Item.IconImageAssetId,
					purchasable = product.Item.IsPurchasable,
					productType = "Merchandise",
					rewards = rewards,
					items = items
				})

				return p2
			end, {})))
		end)
	end,
	fetchCommerceProductById = fetchCommerceProductById,
	fetchDevProductsById = fetchDevProductsById
}