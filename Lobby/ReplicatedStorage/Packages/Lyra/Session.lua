local HttpService = game:GetService("HttpService")

local Constants = require(script.Parent.Constants)
local Files = require(script.Parent.Files)
local Locks = require(script.Parent.Locks)
require(script.Parent.Log)
local Migrations = require(script.Parent.Migrations)
local PromiseQueue = require(script.Parent.PromiseQueue)
local Promise = require(script.Parent.Promise)
local Tables = require(script.Parent.Tables)
local t = require(script.Parent.Parent.t)
require(script.Parent.Types)
local Transactions = require(script.Parent.Transactions)
local dataStoreRetry = require(script.Parent.dataStoreRetry)
local noYield = require(script.Parent.noYield)

local strictInterface = t.strictInterface({
	key = t.string,
	storeContext = t.any,
	userIds = t.optional(t.array(t.number))
})

local function load(p)
	local storeContext = p.storeContext
	local key = p.key

	local extended = storeContext.logger:extend({ method = "load", key = p.key })
	extended:log("trace", "loading key")

	local appliedMigrations = Migrations.getStepNames(storeContext.migrationSteps)
	local orphanedFiles = {}
	local currentFile = nil
	local keyInfo = nil

	return dataStoreRetry(function()
		return storeContext.recordStore:GetAsync(key)
	end):andThen(function(p2, p3)
		extended:log("trace", "got record")
		local v = p2 == nil and {} or p2

		assert(v, "luau")

		keyInfo = p3

		if v.appliedMigrations then
			appliedMigrations = v.appliedMigrations
		end

		if v.orphanedFiles then
			orphanedFiles = v.orphanedFiles
		end

		local file = v.file

		if not file then
			extended:log("trace", "no file reference in record")
			return nil
		end

		if Files.isLargeFile(file) then
			currentFile = file
		end

		extended:log("trace", "reading file", { file = HttpService:JSONEncode(file) })
		local v2 = { store = storeContext.shardStore, file = file }

		return Files.read(v2)
	end):andThen(function(txInfo)
		if not txInfo then
			extended:log("trace", "no txInfo from file")
			return Promise.resolve(nil)
		end

		extended:log("trace", "got txInfo, resolving transaction", { txInfo = txInfo })

		local v = { store = storeContext.txStore, txInfo = txInfo }

		return Transactions.readTx(v)
	end):andThen(function(p2)
		if p2 ~= nil then
			extended:log("trace", "got data from file/transaction")
			return p2
		end

		local importLegacyData = storeContext.importLegacyData

		if importLegacyData == nil then
			extended:log("trace", "no data, no importLegacyData function provided")
			return nil
		end

		extended:log("trace", "no data, attempting to import legacy data")
		local success, result = pcall(importLegacyData, key)

		if not success then
			extended:log("error", "failed to import legacy data", { error = result })
			return Promise.reject(`Failed to import legacy data for key {key}: {result}`)
		end

		if result == nil then
			extended:log("trace", "legacy import returned nil")
			return nil
		end

		appliedMigrations = {}
		extended:log("trace", "imported legacy data", { oldData = result })
		return result
	end):andThen(function(p2)
		if p2 == nil then
			extended:log("trace", "no data found, using template")
			p2 = Tables.copyDeep(storeContext.template)
		end

		assert(p2, "luau")

		if #storeContext.migrationSteps > 0 then
			extended:log("debug", "applying migrations if necessary")
			local v = {
				logger = extended:extend({ component = "Migrations" }),
				data = p2,
				steps = storeContext.migrationSteps,
				appliedMigrations = appliedMigrations
			}

			return Migrations.apply(v):andThen(function(p3)
				appliedMigrations = p3.appliedMigrations
				extended:log("trace", "migrations applied", {
					data = p3.data,
					appliedMigrations = appliedMigrations
				})

				return p3.data
			end)
		end

		extended:log("trace", "data loaded (no migrations run)")
		return p2
	end):andThen(function(p2)
		extended:log("trace", "load process complete")
		return {
			data = p2,
			appliedMigrations = appliedMigrations,
			orphanedFiles = orphanedFiles,
			currentFile = currentFile,
			keyInfo = keyInfo
		}
	end)
end

local Session = {}
Session.__index = Session

local function createSession(data)
	local extended = data.storeContext.logger:extend({ key = data.key })

	local queue = PromiseQueue.new({
		logger = extended:extend({ component = "PromiseQueue" })
	})

	return (setmetatable({
		key = data.key,
		ctx = data.storeContext,
		lockHandle = data.lockHandle,
		userIds = data.userIds,
		data = nil,
		appliedMigrations = data.appliedMigrations,
		changeSet = {},
		orphanedFiles = data.orphanedFiles,
		currentFile = data.currentFile,
		queue = queue,
		txLockPromise = nil,
		closed = false,
		unloadPromise = nil,
		keyInfo = data.keyInfo,
		logger = extended,
		_cleanupAutosave = nil
	}, Session))
end

function Session.load(data)
	assert(strictInterface(data))

	local storeContext = data.storeContext
	local extended = storeContext.logger:extend({ method = "load", key = data.key })

	local v = {
		storeContext = storeContext,
		key = data.key,
		duration = Constants.LOCK_DURATION_SECONDS,
		refreshInterval = Constants.LOCK_REFRESH_INTERVAL_SECONDS
	}

	return Locks.acquireLock(v):andThen(function(data2)
		return load({ storeContext = storeContext, key = data.key }):andThen(function(data3)
			if not data2.isLocked() then
				extended:log("error", "lock was lost while loading key")

				return Promise.reject("Lock was lost while loading key")
			end

			local session = createSession({
				storeContext = storeContext,
				key = data.key,
				lockHandle = data2,
				userIds = data.userIds,
				appliedMigrations = data3.appliedMigrations,
				orphanedFiles = data3.orphanedFiles,
				currentFile = data3.currentFile,
				keyInfo = data3.keyInfo
			})

			data2.onLockLost(function()
				extended:log("warn", "lock was lost, closing session and stopping autosave")
				session.closed = true
				session:stopAutosaving()

				session.unloadPromise = Promise.resolve()

				if storeContext.onLockLost then
					storeContext.onLockLost(data.key)
				end
			end)

			for _, orphanedFile in data3.orphanedFiles do
				session:orphanFile(orphanedFile)
			end

			extended:log("trace", "loaded key, setting initial data", { data = data3.data })
			session:mutateKey(data3.data)

			return session
		end):finally(function(p)
			if p ~= Promise.Status.Resolved then
				extended:log("trace", "failed to load key, releasing lock")

				data2.release():catch(function(err)
					extended:log("warn", "failed to release lock after load failure", {
						error = err
					})
				end)
			end
		end)
	end)
end

function Session:updateRecord()
	local extended = self.logger:extend({ method = "updateRecord" })
	extended:log("trace", "updateRecord called")

	if self:isSaved() then
		extended:log("trace", "no changes detected, skipping write")
		return Promise.resolve()
	end

	local txInfo = { committedData = self.data }

	extended:log("trace", "writing record via writeRecord", { txInfo = txInfo })

	return self:writeRecord(txInfo)
end

function Session:orphanFile(file)
	if not Files.isLargeFile(file) then
		return
	end

	local extended = self.ctx.logger:extend({
		method = "orphanFile",
		key = self.key,
		shard = file.shard
	})

	extended:log("trace", "adding file to orphaned list", { file = file })

	table.insert(self.orphanedFiles, file)

	task.spawn(function()
		while true do
			local requestBudgetForRequestType = self.ctx.dataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.SetIncrementAsync)

			if not (requestBudgetForRequestType < 100) then
				break
			end

			extended:log("debug", "insufficient budget for orphan cleanup, waiting", {
				curBudget = requestBudgetForRequestType,
				minBudget = 100
			})

			task.wait(1)
		end

		extended:log("debug", "sufficient budget, processing orphaned file")

		local v = {}

		for i = 1, file.count do
			extended:log("trace", `Queueing removal of shard {i} of {file.count}`)
			table.insert(v, dataStoreRetry(function()
				return self.ctx.shardStore:RemoveAsync(`{file.shard}-{i}`)
			end))
		end

		Promise.all(v):andThen(function()
			extended:log("trace", "successfully removed all shards for orphaned file")

			for k, orphanedFile in self.orphanedFiles do
				if Tables.equalsDeep(file, orphanedFile) then
					table.remove(self.orphanedFiles, k)
					break
				end
			end
		end):catch(function(p)
			extended:log("error", `failed to remove shards for orphaned file: {p}`)
		end):finally(function()
			extended:log("trace", "finished processing orphaned file task")
		end)
	end)
end

function Session:writeRecord(p)
	local extended = self.logger:extend({ method = "writeRecord" })
	extended:log("trace", "writeRecord called")

	local writeParams = {
		store = self.ctx.shardStore,
		data = p,
		maxShardSize = Constants.MAX_CHUNK_SIZE,
		key = self.key,
		userIds = self.userIds
	}

	extended:log("trace", "calling Files.write", { writeParams = writeParams })

	return Files.write(writeParams):catch(function(p2)
		extended:log("error", "Files.write failed", { error = p2.error })

		self:orphanFile(p2.file)
		return Promise.reject(p2.error)
	end):andThen(function(file)
		extended:log("trace", "Files.write succeeded", { file = file })

		if self.lockHandle.isLocked() then
			local clone = table.clone(self.orphanedFiles)

			if self.currentFile then
				table.insert(clone, self.currentFile)
			end

			local record = {
				appliedMigrations = self.appliedMigrations,
				file = file,
				orphanedFiles = clone
			}

			extended:log("trace", "writing main record", { record = record })
			return dataStoreRetry(function()
				return self.ctx.recordStore:SetAsync(self.key, record, self.userIds)
			end):andThen(function()
				extended:log("trace", "main record written successfully")

				if self.currentFile then
					self:orphanFile(self.currentFile)
				end

				local currentFile

				if Files.isLargeFile(file) then
					currentFile = file
				end

				self.currentFile = currentFile

				return record
			end):catch(function(err)
				extended:log("error", "failed to write main record", { error = err })

				self:orphanFile(file)
				return Promise.reject(err)
			end)
		end

		extended:log("error", "lock was lost while writing file")

		self:orphanFile(file)
		return Promise.reject("lock was lost while writing file")
	end)
end

function Session:isSaved(): boolean
	return next(self.changeSet) == nil
end

function Session:setData(p)
	local guid = HttpService:GenerateGUID(false)
	self.changeSet[guid] = true

	Tables.freezeDeep(p)
	self.data = p
end

function Session:mutateKey(p)
	local data = self.data

	self:setData(p)

	for _, callback in self.ctx.changedCallbacks do
		task.spawn(callback, self.key, self.data, data)
	end
end

function Session:startAutosaving()
	local extended = self.logger:extend({ method = "startAutosaving" })

	if self._cleanupAutosave then
		extended:log("warn", "autosave already started")
		return
	end

	if self.closed then
		extended:log("warn", "Session is closed, not starting autosave")
		return
	end

	extended:log("trace", "starting autosave loop")
	local stop = false

	task.spawn(function()
		while true do
			task.wait(Constants.AUTOSAVE_INTERVAL_SECONDS)

			if self.closed or stop then
				break
			end

			extended:log("trace", "autosave triggered")
			local v, err = self:save():await()

			if v then
				extended:log("trace", "autosave completed successfully")
			else
				extended:log("warn", "failed to autosave key", { error = err })
			end
		end

		extended:log("trace", "autosave loop stopping", { closed = self.closed, stop = stop })
	end)

	function self._cleanupAutosave()
		extended:log("trace", "cleanup function called, signaling autosave loop to stop")
		stop = true
		self._cleanupAutosave = nil
	end
end

function Session:stopAutosaving()
	if not self._cleanupAutosave then
		self.logger:log("trace", "autosave loop not running or already stopped")

		return
	end

	self.logger:log("trace", "stopping autosave loop")
	self._cleanupAutosave()
end

function Session:unload()
	local extended = self.logger:extend({ method = "unload" })
	extended:log("trace", "unload called")

	if self.unloadPromise then
		extended:log("trace", "unload already in progress, returning existing promise")
		return self.unloadPromise
	end

	self.closed = true

	self:stopAutosaving()

	extended:log("trace", "queueing final save and lock release")

	self.unloadPromise = self.queue:add(function()
		extended:log("trace", "performing final updateRecord before unloading")
		return self:updateRecord()
	end):andThenReturn(nil):finally(function()
		extended:log("trace", "releasing lock as part of unload")

		return self.lockHandle.release():catch(function(err)
			extended:log("warn", "failed to release lock during unload", { error = err })
		end)
	end)

	return self.unloadPromise
end

function Session.get(p)
	return (Promise.resolve(p.data))
end

local function updateInternal(object, callback, flag: boolean, object2)
	return Promise.new(function(callback2, callback3)
		while object.txLockPromise ~= nil do
			object2:log("trace", "waiting for txLockPromise to resolve")
			object.txLockPromise:await()

			if object.closed then
				object2:log("warn", "Session closed while waiting for txLockPromise, rejecting update")
				return callback3("Session is closed")
			end
		end

		object2:log("trace", "txLockPromise resolved or was nil, proceeding with update")

		local data = object.data
		local v

		if flag then
			v = object.data
		else
			v = Tables.copyDeep(object.data)
		end

		local success, result = pcall(noYield, callback, v)

		if not success then
			object2:log("error", "transformFunction errored", { error = result })
			return callback3(`transformFunction failed: {result}`)
		end

		if flag == false then
			if typeof(result) ~= "boolean" then
				object2:log("error", "transformFunction did not return a boolean")
				return callback3("transformFunction must return a boolean")
			end
		elseif typeof(result) ~= "table" and result ~= false then
			object2:log("error", "transformFunction returned a boolean when it should return data or false")
			return callback3("transformFunction must return data or false")
		end

		if result == false then
			object2:log("trace", "transformFunction returned false, update aborted")
			return callback2(false)
		end

		if flag then
			v = result
		end

		local schema, err = object.ctx.schema(v)

		if not schema then
			object2:log("error", "schema validation failed after transform", { error = err })
			return callback3(`Store:update schema validation failed: {err}`)
		end

		Tables.freezeDeep(v)

		if Tables.equalsDeep(v, data) then
			object2:log("trace", "transform resulted in no data change, resolving true")
			return callback2(true)
		end

		if flag == false then
			v = Tables.reconcileDeep(data, v)
		end

		object:mutateKey(v)

		object2:log("trace", "update applied successfully")

		return callback2(true)
	end)
end

function Session.update(p, callback)
	assert(t.callback(callback))

	local extended = p.logger:extend({ method = "update" })
	extended:log("trace", "update called")

	if not p.closed then
		return updateInternal(p, callback, false, extended)
	end

	extended:log("warn", "Session is closed, rejecting update")
	return Promise.reject("Session is closed")
end

function Session.updateImmutable(p, callback)
	assert(t.callback(callback))

	local extended = p.logger:extend({ method = "updateImmutable" })
	extended:log("trace", "updateImmutable called")

	if not p.closed then
		return updateInternal(p, callback, true, extended)
	end

	extended:log("warn", "Session is closed, rejecting update")
	return Promise.reject("Session is closed")
end

function Session:save()
	local extended = self.logger:extend({ method = "save" })
	extended:log("trace", "save called")

	if self.closed then
		extended:log("warn", "Session is closed, rejecting save")
		return Promise.reject("Session is closed")
	end

	if self:isSaved() then
		extended:log("trace", "no changes pending, resolving save immediately")
		return Promise.resolve()
	end

	local clone = table.clone(self.changeSet)

	extended:log("trace", "queueing save operation")

	return self.queue:add(function()
		extended:log("trace", "save task running from queue")
		local flag = true

		for k in self.changeSet do
			if clone[k] then
				flag = false
				break
			end
		end

		if flag then
			extended:log("trace", "changes were already saved by another task, skipping redundant save")
			return Promise.resolve()
		end

		local clone2 = table.clone(self.changeSet)

		extended:log("trace", "saving current changes", { changes = clone2 })

		return self:updateRecord():andThen(function()
			for k in clone2 do
				self.changeSet[k] = nil
			end

			extended:log("trace", "changes saved successfully, updated changeSet", {
				latestChangeSet = self.changeSet
			})
		end)
	end)
end

return Session