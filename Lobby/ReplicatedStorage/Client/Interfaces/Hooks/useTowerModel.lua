local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local TowerModelResolver = require(ReplicatedStorage.Client.Modules.TowerModelResolver)

local useEffect = React.useEffect
local useState = React.useState

return function(p)
	local v

	if p == nil then
		v = nil
	else
		v = tostring(p)
	end

	local state, setState = useState(function()
		return TowerModelResolver.getModel(v)
	end)

	useEffect(function()
		if not v then
			setState(nil)
			return
		end

		local function refresh() -- 2 equivalent calls inferred from this helper
			setState(TowerModelResolver.getModel(v))
		end

		refresh() -- inferred equivalent call
		return TowerModelResolver.observe(function()
			refresh() -- inferred equivalent call
		end)
	end, { v })

	return state
end