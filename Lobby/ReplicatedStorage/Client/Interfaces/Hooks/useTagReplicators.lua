local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect

local function updateValues(p, p2, p3)
	if p2[p3] then
		return p, p2
	end

	local clone = tbl.clone(p)
	local replicatorEntityFromFolder, release = TagReplicator.acquireReplicatorEntityFromFolder(p3)

	p2[p3] = { replicator = replicatorEntityFromFolder, release = release }

	tbl.insert(clone, replicatorEntityFromFolder)

	return clone, p2
end

local function removeValue(p, p2, p3)
	if not p2[p3] then
		return
	end

	local clone = tbl.clone(p)
	local v = p2[p3]
	local replicator = v.replicator

	p2[p3] = nil

	for k, v2 in pairs(clone) do
		if v2 == replicator then
			tbl.remove(clone, k)
			break
		end
	end

	v.release()

	return clone
end

local function useTagReplicators(tag: string)
	local state, setState = useState({})

	useEffect(function()
		local v = {}
		local v2 = {}

		local connection = CollectionService:GetInstanceAddedSignal(tag):Connect(function(p)
			v2 = updateValues(v2, v, p)
			setState(v2)
		end)

		local connection2 = CollectionService:GetInstanceRemovedSignal(tag):Connect(function(p)
			v2 = removeValue(v2, v, p)
			setState(v2)
		end)

		for _, v3 in pairs(CollectionService:GetTagged(tag)) do
			v2 = updateValues(v2, v, v3)
		end

		setState(v2)

		return function()
			connection:Disconnect()
			connection2:Disconnect()

			local v3 = {}

			for k in v do
				v3[#v3 + 1] = k
			end

			for _, v4 in v3 do
				v2 = removeValue(v2, v, v4) or v2
			end
		end
	end, { tag })

	return state
end

return useTagReplicators