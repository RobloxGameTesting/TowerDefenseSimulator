local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local useEvent = require(script.Parent.useEvent)

return function(instance, childName: string, tag: string)
	local state, setState = React.useState(nil)
	local ref = React.useRef({})

	local function destroyFallback(p) -- 3 equivalent calls inferred from this helper
		if not p then
			return
		end

		local v = ref.current[p]

		if v then
			v.release()
			ref.current[p] = nil
		end
	end

	local function getReplicator(folder)
		if not (folder and folder:IsA("Folder") and CollectionService:HasTag(folder, tag)) then
			return nil
		end

		local trackedReplicator = TagReplicator.getTrackedReplicator(folder)

		if trackedReplicator then
			destroyFallback(folder) -- inferred equivalent call
			return trackedReplicator
		else
			local v = ref.current[folder]

			if not v then
				local replicatorEntityFromFolder, release = TagReplicator.acquireReplicatorEntityFromFolder(folder)
				v = { replicator = replicatorEntityFromFolder, release = release }

				ref.current[folder] = v
			end

			return v.replicator
		end
	end

	useEvent(instance and instance.ChildAdded, function(p)
		if p.Name ~= childName then
			return
		end

		local replicator = getReplicator(p)

		if replicator then
			setState(replicator)
		end
	end, { instance, childName, tag })

	React.useEffect(function()
		if not instance then
			setState(nil)
			return
		end

		local child = instance:FindFirstChild(childName)
		setState(getReplicator(child))
		local v

		if child then
			v = TagReplicator.watchTrackedReplicator(child, function(p)
				local v2 = child
				local v3 = v2 and ref.current[v2]

				if v3 then
					v3.release()
					ref.current[v2] = nil
				end

				setState(p)
			end, function()
				setState(getReplicator(child))
			end)
		else
			v = nil
		end

		return function()
			if v then
				v()
			end

			destroyFallback(child) -- inferred equivalent call
		end
	end, { instance, childName, tag })

	useEvent(instance and instance.ChildRemoved, function(p)
		if state and p == state.Folder then
			local v = p and ref.current[p]

			if v then
				v.release()
				ref.current[p] = nil
			end

			setState(nil)
		end
	end, { state, instance })

	React.useEffect(function()
		return function()
			for k in ref.current do
				destroyFallback(k) -- inferred equivalent call
			end
		end
	end, {})

	return state
end