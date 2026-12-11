local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Shop")

local usePlayerReplicator = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicator)

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect
local useCallback = React.useCallback

local function useVIPPlus()
	local state, setState = useState(false)
	local v = usePlayerReplicator()

	useEffect(function()
		if not v then
			return
		end

		local connection = v:GetStateChangedSignal("VIPPlus"):Connect(function(p)
			setState(p)
		end)

		setState(v:Get("VIPPlus") or false)

		return function()
			connection:Disconnect()
		end
	end, { v })

	return state, useCallback(function()
		if not state then
			channel:FireServer("SubscriptionPurchase", "EXP-5914385580085215338")
		end
	end, { state })
end

return useVIPPlus