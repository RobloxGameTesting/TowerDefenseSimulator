local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProductInfoCache = require(ReplicatedStorage.Shared.Modules.ProductInfoCache)
local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect
local useState = React.useState

local function useProductInfo(p, p2: number)
	local state, setState = useState(nil)
	local state2, setState2 = useState(true)

	useEffect(function()
		setState2(true)

		local v = ProductInfoCache.getProductInfo(p2, p):andThen(function(p3)
			setState(p3)
			setState2(false)
		end)

		return function()
			v:cancel()
		end
	end, { p2, p })

	return state2, state
end

return useProductInfo