local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local useEffect = React.useEffect
local useState = React.useState

local function useNPCReplicators(p)
	local state, setState = useState({})

	useEffect(function()
		local v = Maid.new()

		local function onAdd(p2)
			setState(function(p3)
				local clone = table.clone(p3)
				table.insert(clone, p2)

				return clone
			end)
		end

		local function onRemove(p2)
			setState(function(p3)
				local clone = table.clone(p3)

				warn(table.find(clone, p2) ~= nil)
				table.remove(clone, table.find(clone, p2))

				return clone
			end)
		end

		v:Mark(TagReplicator.getChangedReplicators(p, onAdd, onRemove))

		return function()
			v:Sweep()
		end
	end, {})

	return state
end

return useNPCReplicators