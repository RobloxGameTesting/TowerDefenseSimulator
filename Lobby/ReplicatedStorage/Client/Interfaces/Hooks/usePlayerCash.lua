local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local usePlayerReplicator = require(script.Parent.usePlayerReplicator)

local useEffect = React.useEffect
local useState = React.useState

return function()
	local v = usePlayerReplicator()
	local state, setState = useState(0)

	useEffect(function()
		local connection

		if v then
			setState(v:Get("Cash"))
			connection = v:GetStateChangedSignal("Cash"):Connect(function(p)
				setState(p)
			end)
		else
			connection = nil
		end

		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, { v })

	return state
end