local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rank = require(ReplicatedStorage.Shared.Modules.ProductRecs.Rank)
local Sift = require(ReplicatedStorage.Packages.Sift)

local function normalizeResponse(result) -- 2 equivalent calls inferred from this helper
	return Rank.normalizeCandidates(Rank.extractResponseProducts(result))
end

local function callMethod(p, p2: string, p3)
	local v = p[p2]

	if type(v) == "function" then
		return pcall(function()
			return v(p, p3)
		end)
	end

	return false, "unsupported"
end

local function buildIdentifierVariants(p)
	local candidates = Rank.normalizeCandidates(p)

	local identifierKeySet = {}
	local identifierVariants = { {}, {}, {}, {} }

	for _, candidate in candidates do
		if identifierKeySet[candidate.identifierKey] then
			continue
		end

		identifierKeySet[candidate.identifierKey] = true

		identifierVariants[1] = Sift.Array.push(identifierVariants[1], {
			productId = candidate.productId,
			infoType = candidate.infoType
		})

		identifierVariants[2] = Sift.Array.push(identifierVariants[2], {
			id = candidate.productId,
			infoType = candidate.infoType
		})

		identifierVariants[3] = Sift.Array.push(identifierVariants[3], {
			Id = candidate.productId,
			InfoType = candidate.infoType
		})

		identifierVariants[4] = Sift.Array.push(identifierVariants[4], {
			ProductId = candidate.productId,
			InfoType = candidate.infoType
		})
	end

	return identifierVariants
end

local Api = {}

function Api.rankProducts(p, p2)
	if #Rank.normalizeCandidates(p) == 0 then
		return { ok = false, source = "empty", error = "empty" }
	end

	local v = p2 or MarketplaceService
	local result = nil

	for _, v2 in buildIdentifierVariants(p) do
		local rankProductsAsync = v.RankProductsAsync
		local success

		if type(rankProductsAsync) == "function" then
			success, result = pcall(function()
				return rankProductsAsync(v, v2)
			end)
		else
			success = false
			result = "unsupported"
		end

		if success then
			local response = normalizeResponse(result) -- inferred equivalent call

			if #response == 0 then
				return { ok = false, source = "empty", error = "empty", raw = result }
			end

			return { ok = true, source = "rankProducts", products = response, raw = result }
		elseif result == "unsupported" then
			break
		end
	end

	return {
		ok = false,
		source = result == "unsupported" and "unsupported" or "error",
		error = result
	}
end

function Api.recommendTopProducts(list, p)
	if #list == 0 then
		return { ok = false, source = "empty", error = "empty" }
	end

	local v = p or MarketplaceService
	local recommendTopProductsAsync = v.RecommendTopProductsAsync
	local success, result

	if type(recommendTopProductsAsync) == "function" then
		success, result = pcall(function()
			return recommendTopProductsAsync(v, list)
		end)
	else
		success = false
		result = "unsupported"
	end

	if not success then
		return {
			ok = false,
			source = result == "unsupported" and "unsupported" or "error",
			error = result
		}
	end

	local response = normalizeResponse(result) -- inferred equivalent call

	if #response == 0 then
		return { ok = false, source = "empty", error = "empty", raw = result }
	end

	return { ok = true, source = "recommendTopProducts", products = response, raw = result }
end

return Api