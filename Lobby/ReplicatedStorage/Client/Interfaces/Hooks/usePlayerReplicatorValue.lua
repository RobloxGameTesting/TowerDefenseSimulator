local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local useOtherPlayerReplicator = require(ReplicatedStorage.Client.Interfaces.Hooks.useOtherPlayerReplicator)

local useState = React.useState
local useEffect = React.useEffect

local function usePlayerReplicatorValue(p, p2: string, p3)
	local v = useOtherPlayerReplicator(p)
	local state, setState = useState(function()
		local selected

		if v then
			selected = v:Get(p2)
		end

		return if selected == nil then p3 else selected
	end)

	useEffect(function()
		if not v then
			setState(p3)
			return
		end

		local v2 = v:Get(p2)

		if v2 == nil then
			v2 = p3
		end

		setState(v2)

		local connection = v:GetStateChangedSignal(p2):Connect(function(p4)
			setState(p4)
		end)

		return function()
			connection:Disconnect()
		end
	end, { v, p2 })

	return state
end

return usePlayerReplicatorValue