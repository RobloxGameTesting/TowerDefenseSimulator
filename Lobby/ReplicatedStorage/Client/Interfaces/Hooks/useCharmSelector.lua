local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local React = require(ReplicatedStorage.Shared.UI.React)

local useLayoutEffect = React.useLayoutEffect
local useRef = React.useRef
local useState = React.useState

return function(callback, current, p, current2)
	local v = useRef(current)
	local v2 = useRef(current2)

	local state, setState = useState(function()
		return current(callback())
	end)

	local v3 = useRef(state)

	useLayoutEffect(function()
		v.current = current
		v2.current = current2
	end)

	useLayoutEffect(function()
		local function getSelectedValue() -- 1 equivalent call inferred from this helper
			return v.current(callback())
		end

		local function update(current3) -- 1 equivalent call inferred from this helper
			local current4 = v3.current
			local current5 = v2.current

			if
				current5 and current4 ~= nil and current5(current4, current3)
				or not current5 and current4 == current3
			then
				return
			end

			v3.current = current3
			setState(current3)
		end

		update(getSelectedValue()) -- inferred equivalent call
		return Charm.listen(getSelectedValue, update)
	end, p or { callback })

	return state
end