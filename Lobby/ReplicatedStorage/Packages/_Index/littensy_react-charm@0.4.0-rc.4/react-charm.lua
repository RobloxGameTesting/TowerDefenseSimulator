local module = require("./Charm")
local module2 = require("./React")

local function useSignalState(callback, options)
	local state, setState = module2.useState(callback)

	module2.useLayoutEffect(function()
		return module.listen(callback, setState)
	end, options or {})

	return state
end

return table.freeze({
	useSignalState = useSignalState,
	useSignalBinding = function(callback, options)
		local v = module2.useMemo(callback, {})
		local v2, v3 = module2.useBinding(v)

		module2.useLayoutEffect(function()
			return module.listen(callback, v3)
		end, options or {})

		return v2
	end,
	useAtom = useSignalState
})