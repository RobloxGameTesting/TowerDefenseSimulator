local HttpService = game:GetService("HttpService")

require(script.Parent.Types)
local Promise = require(script.Parent.Promise)
local Constants = require(script.Parent.Constants)

local dataStoreRetry = require(script.Parent.dataStoreRetry)
local hashMapRetry = require(script.Parent.hashMapRetry)
local Locks = {}

function Locks.acquireLock(data)
	local guid = HttpService:GenerateGUID(false)

	local v = {}

	local thread = nil

	local v2 = nil

	local v3 = nil

	local v4 = nil

	local storeContext = data.storeContext
	local key = data.key
	local extended = storeContext.logger:extend({ method = "acquireLock", key = key, lockId = guid })

	local function transitionTo(p: string)
		extended:log("trace", `lock transition: {v3 or "nil"} -> {p}`)
		v3 = p
	end

	local function spawnExpiryCallbacks()
		if v3 == "held" then
			extended:log("warn", "lock expiry timer fired or refresh failed, invoking onLockLost callbacks")
			extended:log("trace", `lock transition: {v3 or "nil"} -> released`)
			v3 = "released"

			for _, callback in v do
				task.spawn(callback)
			end
		end
	end

	local function tryUpdate(duration: number)
		extended:log("trace", `attempting UpdateAsync on key '{key}' with ttl {duration}`)

		local function transformFunction(p: string?, p2)
			if storeContext.useDSSLocking and p2 and os.time() - p2.UpdatedTime / 1000 >= data.duration then
				p = nil
			end

			return if p == nil or p == guid then guid else nil
		end

		local selected

		if storeContext.useDSSLocking then
			selected = {
				promise = dataStoreRetry(function()
					if duration ~= 0 then
						return (storeContext.lockHashMap:UpdateAsync(key, transformFunction))
					end

					storeContext.lockHashMap:RemoveAsync(key)
					return guid
				end),
				cancel = function() end
			}
		else
			selected = hashMapRetry(function()
				return storeContext.lockHashMap:UpdateAsync(key, transformFunction, duration)
			end)
		end

		selected.promise:tap(function(p)
			if p == nil then
				extended:log("trace", "UpdateAsync failed or returned nil (lock held by another?)")
			else
				v4 = os.clock() + duration - 0.2
				extended:log("trace", `UpdateAsync succeeded, lastConfirmedExpiry updated to {v4}`)

				if thread then
					task.cancel(thread)
				end

				if duration > 0 then
					extended:log("trace", `starting local expiry timer for {duration} seconds`)
					thread = task.delay(duration, spawnExpiryCallbacks)
				end
			end
		end)

		return selected
	end

	local function release()
		extended:log("trace", "release function called")

		if v3 ~= "held" then
			extended:log("trace", `lock not 'held' (status: {v3}), skipping release logic`)
			return Promise.resolve()
		end

		extended:log("trace", `lock transition: {v3 or "nil"} -> released`)
		v3 = "released"

		if thread then
			task.cancel(thread)
			thread = nil
			extended:log("trace", "cancelled expiryThread")
		end

		if v2 then
			v2:cancel()
			v2 = nil
			extended:log("trace", "cancelled refreshPromise")
		end

		local _useDSSLocking = data.storeContext.useDSSLocking

		if v4 and v4 > os.clock() then
			extended:log("trace", "attempting to clear lock in MemoryStore (UpdateAsync with TTL 0)")

			return tryUpdate(0).promise:catch(function(err)
				extended:log("warn", "failed during final UpdateAsync(ttl=0) on release", {
					error = err
				})
				return Promise.reject(err)
			end)
		end

		extended:log("trace", "lock likely already expired remotely, skipping final UpdateAsync")
		return Promise.resolve()
	end

	local function waitForLock()
		extended:log("trace", "entering waitForLock loop")
		extended:log("trace", `lock transition: {v3 or "nil"} -> acquiring`)
		v3 = "acquiring"

		local lastTime = os.clock()
		local v5 = nil
		local count = 0
		local duration = data.duration

		return Promise.new(function(callback, callback2, callback3)
			callback3(function()
				extended:log("trace", "waitForLock cancelled")
				local v6 = Promise.resolve()

				if v5 then
					v5.cancel()

					v6 = v5.promise
				end

				v6:finally(function()
					release():catch(function(err)
						extended:log("error", "failed to release lock during cancellation", {
							error = err
						})
					end)
				end)
			end)

			task.spawn(function()
				while os.clock() - lastTime < duration do
					if callback3() then
						extended:log("trace", "detected cancellation within loop")
						return
					end

					count += 1
					extended:log("trace", `acquisition attempt {count}`)
					v5 = tryUpdate(data.duration)

					local v6, err = v5.promise:await()
					v5 = nil

					if v6 and err ~= nil then
						extended:log("info", "lock acquired successfully")
						extended:log("trace", `lock transition: {v3 or "nil"} -> held`)
						v3 = "held"

						return callback()
					else
						if v6 then
							extended:log("trace", "lock currently held by another instance")
						else
							extended:log("warn", "attempt to acquire lock failed", {
								attemptCount = count,
								error = err
							})
						end

						if callback3() then
							extended:log("trace", "detected cancellation after attempt")
							return
						end

						local v7 = math.min(2 ^ (count - 1), 30)
						extended:log("trace", `waiting {v7}s before next attempt`)
						task.wait(v7)
					end
				end

				extended:log("error", "failed to acquire lock within time limit", {
					duration = duration
				})
				return callback2(`Failed to acquire lock for key '{key}' within {duration} seconds`)
			end)
		end)
	end

	local function setupLockRefresh() -- 1 equivalent call inferred from this helper
		extended:log("trace", "setting up background lock refresh loop")

		local v5 = nil

		v2 = Promise.new(function(callback, _, callback2)
			callback2(function()
				extended:log("trace", "refreshPromise cancelled")

				if v5 then
					v5.cancel()
				end
			end)

			task.spawn(function()
				while v3 == "held" do
					task.wait(data.refreshInterval)

					if callback2() or v3 ~= "held" then
						extended:log("trace", "exiting refresh loop due to cancellation or status change")
						break
					end

					extended:log("trace", "attempting lock refresh")

					v5 = tryUpdate(data.duration)

					local v6, err = v5.promise:await()
					v5 = nil

					if v3 ~= "held" then
						extended:log("trace", "exiting refresh loop, status changed during refresh attempt")
						break
					end

					if v6 and err ~= nil then
						extended:log("trace", "lock refreshed successfully")
					else
						extended:log("warn", "failed to refresh lock, lock considered lost", {
							error = err
						})

						spawnExpiryCallbacks()
						break
					end
				end

				extended:log("trace", "background refresh loop finished")
				callback()
			end)
		end)
	end

	local v5 = {
		release = release,
		isLocked = function(): boolean
			return v3 == "held" and (v4 or 0) > os.clock()
		end,
		onLockLost = function(callback)
			table.insert(v, callback)

			return function()
				local index = table.find(v, callback)

				if index then
					table.remove(v, index)
				end
			end
		end
	}

	return waitForLock():andThen(function()
		setupLockRefresh() -- inferred equivalent call
		return v5
	end):catch(function(err)
		extended:log("error", "failed to acquire lock", { error = err })
		return release():andThen(function()
			return Promise.reject(err)
		end)
	end)
end

function Locks.probeLockActive(p)
	local storeContext = p.storeContext
	local key = p.key
	local extended = storeContext.logger:extend({ method = "probeLockActive", key = key })

	extended:log("trace", "probing if lock is active via GetAsync")
	local v

	if storeContext.useDSSLocking then
		v = dataStoreRetry(function()
			local async, v2 = storeContext.lockHashMap:GetAsync(key)

			if v2 and os.time() - v2.UpdatedTime / 1000 >= Constants.LOCK_DURATION_SECONDS then
				async = nil
			end

			return async
		end)
	else
		v = hashMapRetry(function()
			return storeContext.lockHashMap:GetAsync(key)
		end).promise
	end

	return v:andThen(function(p2)
		local selected = p2 ~= nil
		extended:log("trace", `probe result: {selected}`)
		return selected
	end)
end

return Locks