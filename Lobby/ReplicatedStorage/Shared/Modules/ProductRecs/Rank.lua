local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sift = require(ReplicatedStorage.Packages.Sift)

local Rank = {}

local v = {
	DeveloperProduct = Enum.InfoType.Product,
	DevProduct = Enum.InfoType.Product,
	Gamepass = Enum.InfoType.GamePass,
	Pass = Enum.InfoType.GamePass,
	Product = Enum.InfoType.Product,
	GamePass = Enum.InfoType.GamePass
}

local function getInfoTypeName(p) -- 2 equivalent calls inferred from this helper
	return p.Name or tostring(p)
end

local function resolveInfoType(value)
	if typeof(value) == "EnumItem" and value.EnumType == Enum.InfoType then
		return value
	end

	if type(value) == "string" then
		local v2 = v[value]

		if v2 then
			return v2
		end

		local v3 = Enum.InfoType[value]

		if v3 then
			return v3
		end
	elseif type(value) == "number" then
		for _, v2 in Enum.InfoType:GetEnumItems() do
			if v2.Value == value then
				return v2
			end
		end
	end

	return nil
end

local function getProductId(value) -- 1 equivalent call inferred from this helper
	if type(value) == "number" then
		return value
	end

	if type(value) ~= "table" then
		return nil
	end

	local productId = value.productId or value.ProductId or value.id or value.Id or value.targetId or value.TargetId

	return if type(productId) == "number" then productId else nil
end

local function getNestedIdentifier(source) -- 1 equivalent call inferred from this helper
	if type(source) == "table" then
		return source.productIdentifier or source.ProductIdentifier or source.identifier or source.Identifier
	end

	return nil
end

local function getCandidateInfoType(data) -- 1 equivalent call inferred from this helper
	if type(data) == "table" then
		return resolveInfoType(data.infoType)
			or resolveInfoType(data.InfoType)
			or resolveInfoType(data.type)
			or resolveInfoType(data.Type)
	end

	return Enum.InfoType.Product
end

local function getCandidateKey(source, identifierKey: string) -- 1 equivalent call inferred from this helper
	if type(source) == "table" then
		local key = source.key or source.Key

		if type(key) == "string" and key ~= "" then
			return key
		end
	end

	return identifierKey
end

function Rank.getIdentifierKey(p: number, p2)
	return `{getInfoTypeName(p2)}:{p}` -- inferred equivalent call
end

function Rank.normalizeCandidate(source, value: number?)
	local v2 = getNestedIdentifier(source) or source -- inferred equivalent call
	local productId = getProductId(v2) -- inferred equivalent call
	local candidateInfoType = getCandidateInfoType(v2) -- inferred equivalent call

	if
		not productId
		or productId <= 0
		or not candidateInfoType
		or candidateInfoType ~= Enum.InfoType.Product and candidateInfoType ~= Enum.InfoType.GamePass
	then
		return nil
	end

	local identifierKey = Rank.getIdentifierKey(productId, candidateInfoType)

	return {
		key = getCandidateKey(source, identifierKey), -- inferred equivalent call
		productId = productId,
		infoType = candidateInfoType,
		identifierKey = identifierKey,
		source = source,
		index = value or 0
	}
end

function Rank.normalizeCandidates(options)
	return Sift.Array.map(options or {}, function(p, p2)
		return Rank.normalizeCandidate(p, p2)
	end)
end

function Rank.createCandidateSignature(options)
	local v2 = {}

	for _, v3 in options or {} do
		if type(v3) == "string" then
			v2 = Sift.Array.push(v2, `key:{v3}`)
		else
			local candidate = Rank.normalizeCandidate(v3)

			if candidate then
				v2 = Sift.Array.push(v2, `{candidate.key}@{candidate.identifierKey}`)
			end
		end
	end

	return table.concat(v2, "|")
end

function Rank.getInfoTypes(p)
	local infoTypeNameSet = {}
	local infoTypes = {}

	for _, v2 in Rank.normalizeCandidates(p) do
		local infoTypeName = getInfoTypeName(v2.infoType) -- inferred equivalent call

		if infoTypeNameSet[infoTypeName] then
			continue
		end

		infoTypeNameSet[infoTypeName] = true
		infoTypes = Sift.Array.push(infoTypes, v2.infoType)
	end

	return infoTypes
end

function Rank.toProductIdentifiers(p)
	local identifierKeySet = {}
	local productIdentifiers = {}

	for _, v2 in Rank.normalizeCandidates(p) do
		if identifierKeySet[v2.identifierKey] then
			continue
		end

		identifierKeySet[v2.identifierKey] = true
		productIdentifiers = Sift.Array.push(productIdentifiers, {
			productId = v2.productId,
			infoType = v2.infoType
		})
	end

	return productIdentifiers
end

function Rank.extractResponseProducts(p)
	if type(p) ~= "table" then
		return {}
	end

	for _, v2 in {
		"products",
		"Products",
		"productIdentifiers",
		"ProductIdentifiers",
		"recommendedProducts",
		"RecommendedProducts",
		"items",
		"Items"
	} do
		local v3 = p[v2]

		if type(v3) == "table" then
			return v3
		end
	end

	return p
end

local function getCandidateLookup(p)
	local result = {}
	local result2 = {}

	for _, v2 in Rank.normalizeCandidates(p) do
		result[v2.key] = v2.key

		result2[v2.identifierKey] = Sift.Array.push(result2[v2.identifierKey] or {}, v2.key)
	end

	return result, result2
end

function Rank.buildRankByKey(options, options2)
	local candidateLookup, v2 = getCandidateLookup(options or {})
	local rankByKey = {}
	local count = 0

	for _, v3 in options2 or {} do
		local candidate = Rank.normalizeCandidate(v3)
		local v4 = {}

		if type(v3) == "string" and candidateLookup[v3] then
			v4 = Sift.Array.push(v4, v3)
		elseif candidate then
			local candidate2 = candidateLookup[candidate.key]

			if candidate2 then
				v4 = Sift.Array.push(v4, candidate2)
			end

			for _, v5 in v2[candidate.identifierKey] or {} do
				v4 = Sift.Array.push(v4, v5)
			end
		end

		for _, v5 in v4 do
			if rankByKey[v5] ~= nil then
				continue
			end

			count += 1
			rankByKey[v5] = count
		end
	end

	return rankByKey
end

function Rank.orderByRank(p, p2, callback)
	local mapped = Sift.Array.map(p, function(p3, p4)
		local v2 = callback(p3)
		return {
			value = p3,
			index = p4,
			rank = v2 and p2 and p2[v2] or nil
		}
	end)

	local sorted = Sift.Array.sort(mapped, function(p3, p4): boolean
		if p3.rank and p4.rank and p3.rank ~= p4.rank then
			return p3.rank < p4.rank
		end

		if p3.rank and not p4.rank then
			return true
		end

		return not (p4.rank and not p3.rank) and p3.index < p4.index
	end)

	return Sift.Array.map(sorted, function(p3)
		return p3.value
	end)
end

function Rank.orderCandidates(options, p)
	local copy = Sift.Array.copy(options or {})

	return Rank.orderByRank(copy, p, function(p2)
		local candidate = Rank.normalizeCandidate(p2)
		return candidate and candidate.key or nil
	end)
end

return Rank