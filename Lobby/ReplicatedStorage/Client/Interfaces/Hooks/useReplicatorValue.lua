local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Modules.TagReplicator)

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect

local function useReplicatedState(object, p: string, p2)
	local state, setState = useState(function()
		if object then
			return object:Get(p)
		end

		return p2
	end)

	useEffect(function()
		if not object then
			return
		end

		local v = object:Get(p)

		if object and object.Maid then
			local changedConnection = object.Changed:Connect(function(p3, p4)
				if p3 == p then
					setState(p4)
				end
			end)

			setState(v)

			return function()
				changedConnection:Disconnect()
			end
		end
	end, { object, p })

	return state, React.useCallback(function(p3)
		object:Set(p, p3)
	end, { object, p })
end

return useReplicatedState