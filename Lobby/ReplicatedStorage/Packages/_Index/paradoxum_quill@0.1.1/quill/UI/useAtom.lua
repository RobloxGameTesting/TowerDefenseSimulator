local Dependencies = require(script.Parent.Parent.Dependencies)
local charm = Dependencies.get("Charm")
local react = Dependencies.get("React")

local useState = react.useState

return function(p)
	local state, setState = useState(p)

	react.useEffect(function()
		return charm.subscribe(p, setState)
	end, { p })

	return state
end