local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local RunService = game:GetService("RunService")

local Constants = require(script.Parent.Constants)
local Files = require(script.Parent.Files)
local JsonPatch = require(script.Parent.JsonPatch)
local Locks = require(script.Parent.Locks)
local Session = require(script.Parent.Session)
local Log = require(script.Parent.Log)
local MockDataStoreService = require(script.Parent.MockDataStoreService)
local MockMemoryStoreService = require(script.Parent.MockMemoryStoreService)
local PromiseQueue = require(script.Parent.PromiseQueue)
local Transactions = require(script.Parent.Transactions)
local Promise = require(script.Parent.Promise)
local Tables = require(script.Parent.Tables)
require(script.Parent.Types)
local dataStoreRetry = require(script.Parent.dataStoreRetry)
local noYield = require(script.Parent.noYield)
local t = require(script.Parent.Parent.t)

local strictInterface = t.strictInterface({
	name = t.string,
	template = t.any,
	schema = t.callback,
	migrationSteps = t.optional(t.array(t.strictInterface({ name = t.string, apply = t.callback }))),
	importLegacyData = t.optional(t.callback),
	dataStoreService = t.optional(t.any),
	memoryStoreService = t.optional(t.any),
	changedCallbacks = t.optional(t.array(t.callback)),
	logCallback = t.optional(t.callback),
	onLockLost = t.optional(t.callback),
	useDSSLocking = t.optional(t.boolean),
	useMock = t.optional(t.boolean)
})

local class = {}
class.__index = class

function class:load(p: string, userIds)
	assert(t.string(p))
	assert(t.optional(t.array(t.number))(userIds))

	local extended = self._ctx.logger:extend({ method = "load", key = p })
	extended:log("trace", "attempting to load key")

	if self._closed then
		extended:log("warn", "attempted to load key while store is closed")
		return Promise.reject("Store is closed")
	end

	if self._sessions[p] and not self._unloadPromises[p] then
		extended:log("trace", "key is already loaded")
		return Promise.resolve()
	end

	if self._loadPromises[p] then
		extended:log("trace", "key is currently being loaded")

		return Promise.reject("Load already in progress")
	end

	local v = Promise.try(function()
		local unloadPromis = self._unloadPromises[p]

		if unloadPromis then
			extended:log("trace", "waiting for unload to complete")
			unloadPromis:await()
		end
	end)

	local v2 = { storeContext = self._ctx, key = p, userIds = userIds }

	local v3 = v:andThenCall(Session.load, v2):andThen(function(object)
		if self._closed then
			extended:log("warn", "store closed before key loaded, unloading immediately")

			self._unloadPromises[p] = object:unload():finally(function()
				extended:log("trace", "key unloaded after store closed during load")
				self._unloadPromises[p] = nil
			end)
			return Promise.reject("Store closed before key loaded")
		end

		self._sessions[p] = object

		object:startAutosaving()

		object.lockHandle.onLockLost(function()
			extended:log("warn", "lock lost for key, removing session")

			if self._ctx.onLockLost then
				pcall(self._ctx.onLockLost, p)
			end

			self._sessions[p] = nil
		end)
		extended:log("debug", "key loaded successfully")
	end)

	self._loadPromises[p] = v3

	v3:finally(function()
		self._loadPromises[p] = nil
	end):catch(function() end)

	return v3:finally(function(p2)
		if p2 ~= Promise.Status.Cancelled then
			return
		end

		extended:log("trace", "load was cancelled")
		return Promise.reject("Load was cancelled")
	end)
end

function class:loadAsync(p: string, p2)
	self:load(p, p2):expect()
end

function class:unload(p: string)
	assert(t.string(p))

	local extended = self._ctx.logger:extend({ method = "unload", key = p })
	extended:log("trace", "attempting to unload key")

	if self._closed then
		extended:log("warn", "attempted to unload key while store is closed")
		return Promise.reject("Store is closed")
	end

	if self._loadPromises[p] then
		extended:log("trace", "key is being loaded, cancelling load instead of unloading")
		self._loadPromises[p]:cancel()

		return Promise.resolve()
	else
		if self._unloadPromises[p] then
			extended:log("trace", "key is already being unloaded")
			return self._unloadPromises[p]
		end

		local session = self._sessions[p]

		if not session then
			extended:log("warn", "key not loaded, nothing to unload")
			return Promise.resolve()
		end

		extended:log("trace", "unloading key")

		self._unloadPromises[p] = session:unload():finally(function()
			extended:log("trace", "key unload finished, cleaning up state")
			self._sessions[p] = nil
			self._unloadPromises[p] = nil
		end)

		return self._unloadPromises[p] or Promise.resolve()
	end
end

function class:unloadAsync(p: string)
	self:unload(p):expect()
end

function class:_withSession(p: string, callback)
	local extended = self._ctx.logger:extend({ method = "_withSession", key = p })

	return Promise.new(function(callback2, callback3)
		if self._closed then
			extended:log("warn", "attempted to use key while store is closed")
			return callback3("Store is closed")
		end

		local loadPromis = self._loadPromises[p]

		if loadPromis then
			extended:log("trace", "key being loaded, waiting for load promise")
			local v, v2 = loadPromis:await()

			if not v then
				if loadPromis:getStatus() == Promise.Status.Cancelled then
					extended:log("trace", "load was cancelled while waiting")
					return callback3("Load was cancelled")
				end

				extended:log("warn", "load failed while waiting")
				return callback3(v2)
			end
		end

		if self._unloadPromises[p] then
			extended:log("warn", "key is being unloaded")
		end

		local session = self._sessions[p]

		if session then
			callback2(Promise.try(callback, session))
		else
			extended:log("warn", "key not loaded")
			return callback3("Key not loaded")
		end
	end)
end

function class:_getKeyInfo(p: string)
	return self:_withSession(p, function(p2)
		return p2.keyInfo
	end)
end

function class:get(p: string)
	assert(t.string(p))

	return self:_withSession(p, function(object)
		return object:get()
	end)
end

function class:getAsync(p: string)
	return self:get(p):expect()
end

function class:update(p: string, callback)
	assert(t.string(p))
	assert(t.callback(callback))

	return self:_withSession(p, function(object)
		return object:update(callback)
	end)
end

function class:updateAsync(p: string, callback)
	return self:update(p, callback):expect()
end

function class:updateImmutable(p: string, callback)
	assert(t.string(p))
	assert(t.callback(callback))

	return self:_withSession(p, function(object)
		return object:updateImmutable(callback)
	end)
end

function class:updateImmutableAsync(p: string, callback)
	return self:updateImmutable(p, callback):expect()
end

local function txInternal(data, keys, callback, immutable: boolean)
	local guid = HttpService:GenerateGUID(false)
	local extended = data._ctx.logger:extend({
		method = "tx",
		keys = keys,
		txId = guid,
		immutable = immutable
	})

	extended:log("trace", "starting transaction")

	if data._closed then
		extended:log("warn", "attempted to start transaction while store is closed")
		return Promise.reject("Store is closed")
	end

	for _, item in keys do
		local session = data._sessions[item]

		if not session then
			extended:log("error", `key not loaded: {item}`)
			return Promise.reject(`Key not loaded: {item}`)
		end

		if session.txLockPromise then
			extended:log("error", `key is already locked by another transaction: {item}`)
			return Promise.reject(`Key is already locked by another transaction: {item}`)
		end

		if session.closed then
			extended:log("error", `key is closed: {item}`)
			return Promise.reject(`Key is closed: {item}`)
		end
	end

	local v = nil
	local txLockPromise = Promise.new(function(p)
		v = p
	end)

	local mapped = Tables.map(keys, function(p)
		return data._sessions[p].queue
	end)

	local function withTxLock(fn)
		for _, item in keys do
			data._sessions[item].txLockPromise = txLockPromise
		end

		extended:log("trace", "set txLockPromise on Sessions")

		return Promise.try(fn):finally(function()
			for _, item in keys do
				local session = data._sessions[item]

				if session and session.txLockPromise == txLockPromise then
					session.txLockPromise = nil
				end
			end

			extended:log("trace", "cleared txLockPromise on Sessions")

			v()
		end)
	end

	extended:log("trace", "acquiring PromiseQueue lock on keys")

	return PromiseQueue.multiQueueAdd(mapped, function()
		extended:log("trace", "acquired PromiseQueue lock on keys")

		return withTxLock(function()
			local data2 = {}

			for _, item in keys do
				data2[item] = data._sessions[item].data
			end

			local v2

			if immutable then
				table.freeze(data2)
				v2 = data2
			else
				v2 = Tables.copyDeep(data2)
			end

			local success, result = pcall(noYield, callback, v2)

			if not success then
				extended:log("error", "tx transformFunction failed", { error = result })
				return Promise.reject(`Store:tx transformFunction failed: {result}`)
			end

			if immutable == false then
				assert(typeof(result) == "boolean", "Mutable transaction transform function must return a boolean")
			else
				assert(
					typeof(result) == "table" or result == false,
					"Immutable transaction transform function must return a table or false"
				)
			end

			if result == false then
				extended:log("trace", "tx transformFunction returned false, aborting")
				return Promise.resolve(false)
			end

			if immutable then
				v2 = result
			end

			Tables.freezeDeep(v2)
			local flag = false

			for k in data2 do
				if v2[k] == nil then
					flag = true
					break
				end
			end

			if not flag then
				for k in v2 do
					if data2[k] == nil then
						flag = true
						break
					end
				end
			end

			if flag then
				extended:log("error", "keys changed in transaction")
				return Promise.reject("Keys changed in transaction")
			end

			for _, item in keys do
				local schema, v3 = data._ctx.schema(v2[item])

				if not schema then
					extended:log("error", `schema validation for key {item} failed: {v3}`)
					return Promise.reject(`Store:tx schema validation failed for key '{item}': {v3}`)
				end
			end

			local v3 = {}

			for k in data2 do
				if not Tables.equalsDeep(data2[k], v2[k]) then
					table.insert(v3, k)
				end
			end

			if #v3 == 0 then
				extended:log("trace", "tx had no mutations, skipping update")
				return Promise.resolve(true)
			end

			if #v3 == 1 then
				extended:log("trace", `tx only changed one key ('{v3[1]}'), treating as Session:update`)

				local v4 = v3[1]
				local v5 = v2[v4]

				if immutable == false then
					local v6 = data2[v4]
					v5 = Tables.reconcileDeep(v6, v5)
				end

				data._sessions[v4]:mutateKey(v5)

				return Promise.resolve(true)
			else
				extended:log("trace", "tx changed multiple keys, beginning multi-key update")
				local v4 = {}

				for k, v5 in v2 do
					v4[k] = JsonPatch.createPatch(data2[k], v5)
				end

				local function revert(err)
					extended:log("error", "multi-key update or tx commit failed, reverting", {
						error = err
					})

					local mapped2 = Tables.map(keys, function(p)
						local v5 = { committedData = data2[p] }
						return data._sessions[p]:writeRecord(v5)
					end)

					return Promise.all(mapped2):andThen(function()
						extended:log("trace", "multi-key update reverted, cleaning up tx status")
						return dataStoreRetry(function()
							return data._ctx.txStore:RemoveAsync(guid)
						end)
					end):finally(function()
						extended:log("trace", "tx status cleanup attempted after failure")

						return Promise.reject(err)
					end)
				end

				return dataStoreRetry(function()
					return data._ctx.txStore:SetAsync(guid, false)
				end):catch(function(err)
					extended:log("error", "failed to prepare txId", { error = err })
					return Promise.reject("Failed to prepare tx")
				end):andThen(function()
					extended:log("trace", "tx status prepared, writing records with TxInfo")

					return Promise.all(Tables.map(keys, function(p)
						local v5 = { txId = guid, txPatch = v4[p], committedData = data2[p] }

						return data._sessions[p]:writeRecord(v5)
					end))
				end):andThen(function()
					extended:log(
						"trace",
						"multi-key records written successfully, committing transaction by removing tx status"
					)

					return dataStoreRetry(function()
						return data._ctx.txStore:RemoveAsync(guid)
					end)
				end):catch(revert):andThen(function(): boolean
					extended:log("debug", "transaction committed successfully")

					for _, item in keys do
						local session = data._sessions[item]

						if not session then
							continue
						end

						local v5 = v2[item]

						if immutable == false then
							local v6 = data2[item]
							v5 = Tables.reconcileDeep(v6, v5)
						end

						session:mutateKey(v5)
						session.changeSet = {}
					end

					return true
				end):finally(function()
					extended:log("trace", "tx finished")
				end)
			end
		end)
	end)
end

function class:tx(p, callback)
	assert(t.array(t.string)(p))
	assert(t.callback(callback))

	return txInternal(self, p, callback, false)
end

function class:txAsync(p, callback)
	self:tx(p, callback):expect()
end

function class:txImmutable(p, callback)
	assert(t.array(t.string)(p))
	assert(t.callback(callback))

	return txInternal(self, p, callback, true)
end

function class:txImmutableAsync(p, callback)
	return self:txImmutable(p, callback):expect()
end

function class:save(p: string)
	assert(t.string(p))

	return self:_withSession(p, function(object)
		return object:save()
	end)
end

function class:saveAsync(p: string)
	self:save(p):expect()
end

function class:close()
	local extended = self._ctx.logger:extend({ method = "close" })
	extended:log("trace", "closing store")

	for k, loadPromis in self._loadPromises do
		extended:log("trace", "cancelling in-progress load", { key = k })
		loadPromis:cancel()
	end

	local v = {}
	local v2 = {}

	for k, _ in self._sessions do
		if self._unloadPromises[k] then
			extended:log("trace", "key already being unloaded", { key = k })
			table.insert(v, self._unloadPromises[k])
		else
			extended:log("trace", "unloading key", { key = k })
			table.insert(v, self:unload(k):catch(function(err)
				extended:log("error", "error unloading key during close", { key = k, error = err })
				table.insert(v2, { key = k, error = err })
			end))
		end
	end

	self._closed = true
	extended:log("trace", "store marked as closed")

	return Promise.allSettled(v):andThen(function()
		extended:log("debug", "store closed")

		if #v2 > 0 then
			return Promise.reject(v2)
		end
	end)
end

function class:closeAsync()
	self:close():expect()
end

function class:peek(p: string)
	return dataStoreRetry(function()
		return self._ctx.recordStore:GetAsync(p)
	end):andThen(function(p2)
		if p2 == nil then
			return nil
		end

		assert(p2, "luau")

		local file = p2.file

		if not file then
			return nil
		end

		local v = { store = self._ctx.shardStore, file = file }

		return Files.read(v)
	end):andThen(function(txInfo)
		if txInfo == nil then
			return nil
		end

		assert(txInfo, "luau")

		local v = { store = self._ctx.txStore, txInfo = txInfo }

		return Transactions.readTx(v)
	end)
end

function class:peekAsync(p: string)
	return self:peek(p):expect()
end

function class:probeLockActive(p: string)
	return Locks.probeLockActive({ storeContext = self._ctx, key = p })
end

function class:probeLockActiveAsync(p: string)
	return self:probeLockActive(p):expect()
end

function class:listVersions(data)
	return dataStoreRetry(function()
		return self._ctx.recordStore:ListVersionsAsync(
			data.key,
			data.sortDirection,
			data.minDate,
			data.maxDate,
			data.pageSize
		)
	end)
end

function class:listVersionsAsync(p)
	return self:listVersions(p):expect()
end

function class:readVersion(p: string, p2: string)
	return dataStoreRetry(function()
		return self._ctx.recordStore:GetVersionAsync(p, p2)
	end):andThen(function(p3, p4)
		if p3 and p4 then
			local v = { store = self._ctx.recordStore, file = p3.file }

			return Files.read(v):andThen(function(p5)
				return p5, p4
			end)
		end

		return Promise.reject("Record not found for the specified version")
	end):andThen(function(txInfo, p3)
		local v = { store = self._ctx.txStore, txInfo = txInfo }

		return Transactions.readTx(v):andThen(function(p4)
			return p4, p3
		end)
	end)
end

function class:readVersionAsync(p: string, p2: string)
	return self:readVersion(p, p2):expect()
end

return {
	createStore = function(data)
		assert(strictInterface(data))

		local logger = Log.createLogger(data.logCallback or function() end, {
			lib = "lyra",
			store = data.name
		})

		logger:log("debug", "creating store")

		local dataStoreService = data.dataStoreService

		if dataStoreService == nil then
			if data.useMock then
				assert(RunService:IsStudio(), "useMock can only be true in Studio")
				logger:log("info", "using mock DataStoreService")
				dataStoreService = MockDataStoreService.new()
			else
				logger:log("trace", "using real DataStoreService")
				dataStoreService = DataStoreService
			end
		end

		assert(dataStoreService, "luau")

		local memoryStoreService = data.memoryStoreService

		if memoryStoreService == nil then
			if data.useMock then
				assert(RunService:IsStudio(), "useMock can only be true in Studio")
				logger:log("info", "using mock MemoryStoreService")
				memoryStoreService = MockMemoryStoreService.new()
			else
				logger:log("trace", "using real MemoryStoreService")
				memoryStoreService = MemoryStoreService
			end
		end

		assert(memoryStoreService, "luau")

		local migrationSteps = data.migrationSteps or {}

		local ctx = {
			name = data.name,
			template = data.template,
			schema = data.schema,
			migrationSteps = migrationSteps,
			importLegacyData = data.importLegacyData,
			dataStoreService = dataStoreService,
			memoryStoreService = memoryStoreService,
			changedCallbacks = data.changedCallbacks or {},
			logger = logger,
			onLockLost = data.onLockLost,
			useDSSLocking = data.useDSSLocking == true,
			recordStore = dataStoreService:GetDataStore(`{Constants.RECORD_SCOPE}/{data.name}`),
			shardStore = dataStoreService:GetDataStore(`{Constants.SHARD_SCOPE}/{data.name}`),
			txStore = dataStoreService:GetDataStore(`{Constants.TX_SCOPE}/{data.name}`),
			lockHashMap = 0
		}
		local lockHashMap

		if data.useDSSLocking then
			lockHashMap = dataStoreService:GetDataStore(`{Constants.LOCK_SCOPE}/{data.name}`)
		else
			lockHashMap = memoryStoreService:GetHashMap(`{Constants.LOCK_SCOPE}/{data.name}`)
		end

		ctx.lockHashMap = lockHashMap

		local schema, v = ctx.schema(ctx.template)

		if not schema then
			error(`Failed to validate template for store '{data.name}': {v}`)
		end

		local object = setmetatable({
			_ctx = ctx,
			_closed = false,
			_sessions = {},
			_loadPromises = {},
			_unloadPromises = {}
		}, class)

		logger:log("trace", "created store")
		return object
	end
}