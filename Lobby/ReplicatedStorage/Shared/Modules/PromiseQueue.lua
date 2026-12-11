local PromiseQueue = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.PromiseTypes)

function PromiseQueue.new(value: number?, p: string?, p2)
	local v = {}
	v._queue = {}
	v._runningQueues = 0
	v._currentPromises = {}
	v._currentData = {}

	v._factoriesById = {}
	v._dataById = {}

	if p then
		local ServerStorage = game:GetService("ServerStorage")
		v._replicator = require(ServerStorage.Server.Modules.ServerTagReplicator).new(p, {
			Content = {}
		}, p2)
	end

	local v2 = math.min(value or 1, 1)

	function v.Mutate(p3: string, p4)
		v._dataById[p3] = p4

		v.OnChange()
	end

	function v.Enqueue(factory, id: string?, p3)
		table.insert(v._queue, { factory = factory, id = id })

		if id then
			v._factoriesById[id] = factory

			if p3 then
				v.Mutate(id, p3)
			end
		end

		v.Run()
		return v
	end

	function v.Remove(callback)
		local v3 = nil

		for k, v4 in v._queue do
			if v4.factory == callback then
				v3 = k
				break
			end
		end

		if v3 then
			local v4 = v._queue[v3]

			if v4.id then
				v._factoriesById[v4.id] = nil
			end

			table.remove(v._queue, v3)
		end

		v.Run()
		return v, v3 ~= nil
	end

	function v.RemoveById(p3: string)
		local factory = v._factoriesById[p3]

		if factory then
			return v.Remove(factory)
		end

		return v, false
	end

	function v.Run()
		v.OnChange()

		if v2 <= v._runningQueues then
			return
		end

		local v3 = table.remove(v._queue, 1)

		if v3 then
			local factory = v3.factory(function(p3)
				v.Mutate(v3.id, p3)
			end)
			v._runningQueues += 1

			factory:finally(function()
				v._runningQueues -= 1
				v._currentPromises[factory] = nil
				v._currentData[factory] = nil

				if v3.id then
					v._factoriesById[v3.id] = nil
				end

				return v.Run()
			end)

			factory:catch(warn)

			v._currentPromises[factory] = true
			v._currentData[factory] = v3

			v.OnChange()
		end
	end

	function v.Destroy()
		table.clear(v._queue)
		table.clear(v._factoriesById)
		v._running = false

		for k in v._currentPromises do
			k:cancel()
		end

		table.clear(v._currentPromises)

		if v._replicator then
			v._replicator:Destroy()
		end
	end

	function v.IsRunning()
		return v._running
	end

	function v.Clear()
		table.clear(v._queue)
		v._running = false
		v._currentPromise = nil

		v.OnChange()

		return v
	end

	function v.OnChange()
		if v._replicator then
			local v3 = {}

			for _, v4 in v._currentData do
				if v4.id then
					table.insert(v3, {
						id = v4.id,
						startTime = v4.startTime,
						data = v._dataById[v4.id]
					})
				end
			end

			for _, v4 in v._queue do
				if v4.id then
					table.insert(v3, {
						id = v4.id,
						startTime = v4.startTime,
						data = v._dataById[v4.id]
					})
				end
			end

			v._replicator:Set("Content", v3)
		end
	end

	return v
end

return PromiseQueue