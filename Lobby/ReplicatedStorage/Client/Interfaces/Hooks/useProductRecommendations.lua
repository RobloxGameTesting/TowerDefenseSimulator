local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProductRecs = ReplicatedStorage.Shared.Modules.ProductRecs
local Api = require(ProductRecs.Api)
local Rank = require(ProductRecs.Rank)
local React = require(ReplicatedStorage.Shared.UI.React)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useState = React.useState

local v = {}

local function buildState(candidates, options, loading: boolean, err, source: string, refresh)
	local rankByKey = options or {}

	return {
		orderedCandidates = Rank.orderCandidates(candidates, rankByKey),
		rankByKey = rankByKey,
		loading = loading,
		error = err,
		source = source,
		refresh = refresh
	}
end

local function buildFallbackRank(candidates, manualOrder, enabled: boolean) -- 1 equivalent call inferred from this helper
	if enabled and manualOrder and #manualOrder ~= 0 then
		return Rank.buildRankByKey(candidates, manualOrder)
	end

	return {}
end

local function getRecommendation(mode: string, candidates) -- 1 equivalent call inferred from this helper
	if mode == "recommendTop" or mode == "top" then
		return Api.recommendTopProducts(Rank.getInfoTypes(candidates))
	end

	return Api.rankProducts(candidates)
end

local function useProductRecommendations(data)
	local candidates = data.candidates or {}
	local mode = data.mode or "rank"
	local enabled = data.enabled == true
	local state, setState = useState(0)
	local v2 = useCallback(function()
		setState(function(p)
			return p + 1
		end)
	end, {})

	local candidateSignature = Rank.createCandidateSignature(candidates)
	local candidateSignature2 = Rank.createCandidateSignature(data.manualOrder)

	local formatted = `{tostring(data.cacheKey or "default")}:{mode}:{candidateSignature}:{candidateSignature2}:{state}`

	local state2, setState2 = useState(function()
		return buildState(candidates, {}, false, nil, "disabled", v2)
	end)

	useEffect(function()
		if not enabled then
			setState2(buildState(candidates, {}, false, nil, "disabled", v2))
			return
		end

		local candidates2 = Rank.normalizeCandidates(candidates)

		if #candidates2 == 0 then
			setState2(buildState(candidates, {}, false, "empty", "empty", v2))
			return
		end

		local v3 = v[formatted]

		if v3 and v3.refreshKey == data.refreshKey then
			setState2(buildState(candidates, v3.rankByKey, false, v3.error, v3.source, v2))

			return
		end

		local flag = false
		local fallbackRank = buildFallbackRank(candidates, data.manualOrder, enabled) -- inferred equivalent call
		setState2(buildState(candidates, fallbackRank, true, nil, "loading", v2))

		task.spawn(function()
			local recommendation = getRecommendation(mode, candidates2) -- inferred equivalent call
			local rankByKey2 = fallbackRank
			local source = next(fallbackRank) and "manual" or recommendation.source
			local err = recommendation.error

			if recommendation.ok and recommendation.products then
				local rankByKey = Rank.buildRankByKey(candidates, recommendation.products)

				if next(rankByKey) then
					source = recommendation.source
					rankByKey2 = rankByKey
					err = nil
				end
			end

			v[formatted] = {
				rankByKey = rankByKey2,
				error = err,
				source = source,
				refreshKey = data.refreshKey
			}

			if flag then
				return
			end

			setState2(buildState(candidates, rankByKey2, false, err, source, v2))
		end)

		return function()
			flag = true
		end
	end, { enabled, formatted, data.refreshKey, state })

	return buildState(candidates, state2.rankByKey, state2.loading, state2.error, state2.source, v2)
end

return useProductRecommendations