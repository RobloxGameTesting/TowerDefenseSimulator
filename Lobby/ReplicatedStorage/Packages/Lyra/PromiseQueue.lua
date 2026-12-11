require(script.Parent.Log)
local Promise = require(script.Parent.Promise)
local Tables = require(script.Parent.Tables)

local PromiseQueue = {}
PromiseQueue.__index = PromiseQueue

function PromiseQueue.new(p)
	return (setmetatable({ _queue = {}, _logger = p.logger, _totalItemCount = 0 }, PromiseQueue))
end

function PromiseQueue:add(fn)
	local traceback = debug.traceback(nil, 2)
	return Promise.new(function(resolve, reject, callback)
		self._totalItemCount += 1

		local v = {
			id = self._totalItemCount,
			fn = fn,
			resolve = resolve,
			reject = reject,
			trace = traceback
		}

		table.insert(self._queue, v)

		self._logger:log("trace", "added item to queue", self:_getLogContext())

		callback(function()
			local index = table.find(self._queue, v)

			if index then
				table.remove(self._queue, index)
				self._logger:log("trace", "removed cancelled item from queue", self:_getLogContext(v))
			end
		end)

		if #self._queue == 1 then
			task.spawn(function()
				self:_processQueue()
			end)
		end
	end)
end

function PromiseQueue:_processQueue()
	self._logger:log("trace", "processing queue", self:_getLogContext())

	while #self._queue > 0 do
		local v = self._queue[1]

		local thread = task.delay(60, function()
			local logContext = self:_getLogContext(v)
			logContext.trace = v.trace
			self._logger:log("warn", "queue item taking > 60s", logContext)
		end)

		self._logger:log("trace", "processing queue item", self:_getLogContext(v))

		Promise.try(v.fn):timeout(60):andThen(v.resolve, function(err)
			local logContext = self:_getLogContext(v)
			logContext.error = err
			logContext.trace = v.trace

			local v2 = Promise.Error.isKind(err, Promise.Error.Kind.TimedOut) and "queue item timed out"
				or "queue item failed"

			self._logger:log("debug", v2, logContext)

			v.reject(`Queue item failed: {err}\nCreated at:\n{v.trace}`)
		end):finally(function()
			self._logger:log("trace", "finished processing queue item", self:_getLogContext(v))

			if self._queue[1] == v then
				table.remove(self._queue, 1)
			end

			task.cancel(thread)
		end):await()
	end

	self._logger:log("trace", "finished processing queue", self:_getLogContext())
end

local function addResumableBlock(object)
	return Promise.new(function(callback)
		object:add(function()
			return Promise.new(function(p)
				callback(p)
			end)
		end)
	end)
end

PromiseQueue._addResumableBlock = addResumableBlock

function PromiseQueue.multiQueueAdd(p, callback)
	local traceback = debug.traceback(nil, 2)
	return Promise.new(function(p2, callback2)
		local mapped = Tables.map(p, addResumableBlock)

		Promise.all(mapped):andThen(function(items)
			Promise.try(callback):andThen(p2, function(p3)
				callback2(`multiQueueAdd callback failed: {p3}\nCreated at:\n{traceback}`)
			end):finally(function()
				for _, item in items do
					item()
				end
			end)
		end)
	end)
end

function PromiseQueue:_getLogContext(p)
	return {
		queueLength = #self._queue,
		totalItems = self._totalItemCount,
		itemId = p and p.id
	}
end

return PromiseQueue