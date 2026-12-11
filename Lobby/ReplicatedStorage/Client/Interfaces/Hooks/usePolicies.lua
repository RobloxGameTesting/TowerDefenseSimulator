local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local UserPolicies = require(ReplicatedStorage.Shared.Modules.UserPolicies)

local useEffect = React.useEffect
local useState = React.useState

local function usePolicies()
	local state, setState = useState(true)
	local state2, setState2 = useState({})

	useEffect(function()
		local v = UserPolicies(Players.LocalPlayer):andThen(function(p)
			setState2(p)
		end):finally(function()
			setState(false)
		end)

		return function()
			v:cancel()
		end
	end, {})

	return state, state2
end

return usePolicies