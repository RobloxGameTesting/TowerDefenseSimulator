local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProductInfoCache = require(ReplicatedStorage.Shared.Modules.ProductInfoCache)
local React = require(ReplicatedStorage.Shared.UI.React)

local useState = React.useState
local useCallback = React.useCallback

local function getNonce()
	return HttpService:GenerateGUID(false)
end

local function useProductInfoMap()
	local ref = React.useRef({})
	local ref2 = React.useRef({})

	local state, setState = useState(getNonce)

	local v = useCallback(function(p: number, p2)
		local current = ref2.current
		local current2 = ref.current

		if current[p2] and current[p2][p] or current2[p2] and current2[p2][p] then
			return
		end

		if not current2[p2] then
			current2[p2] = {}
		end

		if not current[p2] then
			current[p2] = {}
		end

		task.defer(function()
			current2[p2][p] = true
			setState(getNonce())

			ProductInfoCache.getProductInfo(p, p2):andThen(function(p3)
				current[p2][p] = p3
			end):finally(function()
				current2[p2][p] = nil
				setState(getNonce())
			end)
		end)
	end, {})

	return state, useCallback(function(p: number, p2)
		local current = ref2.current
		local current2 = ref.current

		return (current2[p2] and current2[p2][p]) == true, current[p2] and current[p2][p]
	end, {}), v
end

return useProductInfoMap