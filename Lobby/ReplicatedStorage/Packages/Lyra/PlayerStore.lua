local Players = game:GetService("Players")

require(script.Parent.Log)
local Promise = require(script.Parent.Promise)
local Store = require(script.Parent.Store)
require(script.Parent.Types)

local function getUserIdKey(p) -- 10 equivalent calls inferred from this helper
	return (tostring(p.UserId))
end

local class = {}
class.__index = class

function class:_kickPlayer(value, p: string)
	if typeof(value) ~= "string" then
		value:Kick(p)
		return
	end

	local playerByUserId = Players:GetPlayerByUserId((tonumber(value)))

	if playerByUserId ~= nil then
		playerByUserId:Kick(p)
	end
end

function class:get(p)
	local userIdKey = getUserIdKey(p) -- inferred equivalent call
	return self._store:get(userIdKey)
end

function class:getAsync(p)
	return self:get(p):expect()
end

function class:load(p)
	local userIdKey = getUserIdKey(p) -- inferred equivalent call
	return self._store:load(userIdKey, { p.UserId }):catch(function(p2)
		self:_kickPlayer(p, "DataStore load failed, please rejoin the game.")
		return Promise.reject(p2)
	end)
end

function class:loadAsync(p)
	return self:load(p):expect()
end

function class:unload(p)
	local userIdKey = getUserIdKey(p) -- inferred equivalent call
	return self._store:unload(userIdKey)
end

function class:unloadAsync(p)
	return self:unload(p):expect()
end

function class:update(p, callback)
	local userIdKey = getUserIdKey(p) -- inferred equivalent call
	return self._store:update(userIdKey, callback)
end

function class:updateAsync(p, callback)
	return self:update(p, callback):expect()
end

function class:updateImmutable(p, callback)
	local userIdKey = getUserIdKey(p) -- inferred equivalent call
	return self._store:updateImmutable(userIdKey, callback)
end

function class:updateImmutableAsync(p, callback)
	return self:updateImmutable(p, callback):expect()
end

function class:tx(list, callback)
	local userIdKeys = table.create(#list)
	local v = {}

	for k, item in list do
		local userIdKey = getUserIdKey(item) -- inferred equivalent call
		userIdKeys[k] = userIdKey
		v[userIdKey] = item
	end

	local function wrapped(items)
		local v2 = {}

		for k, item in items do
			v2[v[k]] = item
		end

		local v3 = callback(v2)

		if v3 == false then
			return false
		end

		for k in items do
			items[k] = nil
		end

		for k, v4 in v2 do
			items[getUserIdKey(k)] = v4 -- inferred equivalent call
		end

		return v3
	end

	return self._store:tx(userIdKeys, wrapped)
end

function class:txAsync(p, callback)
	return self:tx(p, callback):expect()
end

function class:txImmutable(list, callback)
	local userIdKeys = table.create(#list)
	local v = {}

	for k, item in list do
		local userIdKey = getUserIdKey(item) -- inferred equivalent call
		userIdKeys[k] = userIdKey
		v[userIdKey] = item
	end

	local function wrapped(items)
		local v2 = {}

		for k, item in items do
			v2[v[k]] = item
		end

		local v3 = callback(v2)

		if v3 == false then
			return false
		end

		for k in items do
			items[k] = nil
		end

		for k, v4 in v3 do
			items[getUserIdKey(k)] = v4 -- inferred equivalent call
		end

		return items
	end

	return self._store:txImmutable(userIdKeys, wrapped)
end

function class:txImmutableAsync(p, callback)
	return self:txImmutable(p, callback):expect()
end

function class:save(p)
	local userIdKey = getUserIdKey(p) -- inferred equivalent call
	return self._store:save(userIdKey)
end

function class:saveAsync(p)
	return self:save(p):expect()
end

function class:close()
	return self._store:close()
end

function class:closeAsync()
	return self:close():expect()
end

function class:peek(p: number)
	local v = tostring(p)
	return self._store:peek(v)
end

function class:peekAsync(p: number)
	return self:peek(p):expect()
end

return {
	createPlayerStore = function(data)
		local playerStore = nil

		local v = {
			name = data.name,
			template = data.template,
			schema = data.schema,
			useDSSLocking = data.useDSSLocking,
			migrationSteps = data.migrationSteps,
			importLegacyData = data.importLegacyData,
			changedCallbacks = data.changedCallbacks,
			logCallback = data.logCallback,
			onLockLost = function(p: string)
				playerStore:_kickPlayer(p, "DataStore lock lost, please rejoin the game.")
			end,
			memoryStoreService = data.memoryStoreService,
			dataStoreService = data.dataStoreService
		}

		playerStore = setmetatable({ _store = Store.createStore(v) }, class)
		return playerStore
	end
}