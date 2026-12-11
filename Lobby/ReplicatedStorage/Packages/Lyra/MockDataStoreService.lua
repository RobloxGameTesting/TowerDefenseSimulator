local HttpService = game:GetService("HttpService")

local Tables = require(script.Parent.Tables)

local v = {
	GetAsync = { Base = 60, PlayerMultiplier = 10 },
	SetAsync = { Base = 60, PlayerMultiplier = 10 },
	UpdateAsync = { Base = 60, PlayerMultiplier = 10 },
	RemoveAsync = { Base = 60, PlayerMultiplier = 10 },
	GetVersion = { Base = 5, PlayerMultiplier = 2 }
}

local function getLatencyForRequest(data, p: string) -- 1 equivalent call inferred from this helper
	if data._latencyByRequestType[p] then
		return data._latencyByRequestType[p]
	end

	if not data._randomLatencyRange then
		return data._globalLatency or 0.1
	end

	local min = data._randomLatencyRange.min
	local max = data._randomLatencyRange.max
	return min + math.random() * (max - min)
end

local function shouldSimulateError(service, p: string)
	if #service.queuedErrors[p] > 0 then
		return true, table.remove(service.queuedErrors[p], 1)
	end

	if service._errorRates[p] and math.random() < service._errorRates[p] then
		return true, "DataStore request failed due to random error simulation"
	end

	if service._simulateThrottling then
		return true, "DataStore request was throttled, try again later"
	end

	if service._simulateTimeout then
		return true, "DataStore request timed out"
	end

	return false, nil
end

local function doLatency(service, p: string) -- 1 equivalent call inferred from this helper
	local latencyForRequest = getLatencyForRequest(service, p) -- inferred equivalent call

	if latencyForRequest > 0 then
		task.wait(latencyForRequest)
	end
end

local function getNow() -- 10 equivalent calls inferred from this helper
	return DateTime.now().UnixTimestampMillis
end

local function msToHours(p: number) -- 4 equivalent calls inferred from this helper
	return (math.floor(p / 3600000))
end

local function getUtcHour()
	return msToHours(getNow()) -- inferred equivalent call
end

local function createVersion(p, options, options2)
	return {
		Value = p,
		UserIds = options or {},
		Metadata = options2 or {},
		CreatedTime = getNow(), -- inferred equivalent call
		Version = tostring(getNow()) -- inferred equivalent call
	}
end

local function createMockKeyInfo(options, options2)
	return {
		CreatedTime = getNow(), -- inferred equivalent call
		UpdatedTime = getNow(), -- inferred equivalent call
		Version = tostring(getNow()), -- inferred equivalent call
		userIds = options or {},
		metadata = options2 or {},
		GetUserIds = function(self)
			return self.userIds
		end,
		GetMetadata = function(self)
			return self.metadata
		end
	}
end

local function validateMetadata(p)
	if p == nil then
		return
	end

	if typeof(p) ~= "table" then
		error("DataStoreService: Metadata must be a table", 0)
	end

	local HttpService2 = game:GetService("HttpService")

	if #HttpService2:JSONEncode(p) > 300 then
		error(`DataStoreService: Metadata size exceeds {300} limit`, 0)
	end
end

local function getScopedData(data)
	local scopedDatasByScope = data._service.mockData[data.datastoreName]

	if not scopedDatasByScope then
		scopedDatasByScope = {}
		data._service.mockData[data.datastoreName] = scopedDatasByScope
	end

	local scopedData = scopedDatasByScope[data.scope]

	if not scopedData then
		scopedData = {}
		scopedDatasByScope[data.scope] = scopedData
	end

	return scopedData
end

local function getVersionsForKey(data, p: string) -- 3 equivalent calls inferred from this helper
	local formatted = `{data.datastoreName}|{data.scope}|{p}`

	if not data._service.mockVersions[formatted] then
		data._service.mockVersions[formatted] = {}
	end

	return data._service.mockVersions[formatted]
end

local function getCacheKey(p, p2: string) -- 3 equivalent calls inferred from this helper
	return `{p.datastoreName}|{p.scope}|{p2}`
end

local function getCachedValue(data, p: string) -- 1 equivalent call inferred from this helper
	local cacheKey = getCacheKey(data, p) -- inferred equivalent call
	local v2 = data._service.mockCache[cacheKey]

	if v2 and os.time() - v2.timestamp < 4 then
		return v2.value, v2.keyInfo
	end

	return nil, nil
end

local function setCachedValue(data, p: string, p2, keyInfo) -- 3 equivalent calls inferred from this helper
	local cacheKey = getCacheKey(data, p) -- inferred equivalent call
	data._service.mockCache[cacheKey] = { value = p2, keyInfo = keyInfo, timestamp = os.time() }
end

local function enforceKeyLimits(value)
	if typeof(value) ~= "string" then
		error("DataStoreService: Key must be a string", 0)
	end

	if #value == 0 then
		error("DataStoreService: Key name can't be empty", 0)
	end

	if #value > 50 then
		error(`DataStoreService: Key name exceeds the {50} character limit`, 0)
	end
end

local function enforceDataLimits(p)
	if p == nil then
		return
	end

	local success, result = pcall(function()
		local HttpService2 = game:GetService("HttpService")
		return HttpService2:JSONEncode(p)
	end)

	if not success then
		error(`DataStoreService: Cannot store {typeof(p)} in DataStore`, 0)
	end

	if #result > 4194304 then
		error(`DataStoreService: Serialized value exceeds {4194304} limit`, 0)
	end
end

local function doRateLimitAndQueue(data, p: string): boolean
	local requestQueue = data._service.requestQueues[p]
	local v2 = v[p] or v.GetAsync

	if (data._service._customBudgets[p] or v2.Base + 15 * v2.PlayerMultiplier) <= #requestQueue then
		return false
	end

	if #requestQueue >= 30 then
		error(`DataStoreService:{p}() request dropped. Request was throttled, but throttled request queue was full`, 0)
	end

	if data._service._forcedThrottles[p] then
		if data._service._forcedThrottles[p].endTime > os.time() then
			error("DataStoreService: Request is currently throttled", 0)
		else
			data._service._forcedThrottles[p] = nil
		end
	end

	table.insert(requestQueue, true)
	doLatency(data._service, p) -- inferred equivalent call
	local v3 = table.remove(requestQueue, 1)

	local v4, v5 = shouldSimulateError(data._service, p)

	if v4 then
		error(v5, 0)
	end

	if typeof(v3) == "function" then
		v3()
	end

	return true
end

local function sanitize(p) -- 2 equivalent calls inferred from this helper
	return Tables.copyDeep(p)
end

local v2 = {
	SetAsync = function(data, p, p2, userIds, object)
		local v2 = sanitize(p2) -- inferred equivalent call
		enforceKeyLimits(p)
		enforceDataLimits(v2)

		if object then
			validateMetadata(object:GetMetadata())
		end

		doRateLimitAndQueue(data, "SetAsync")

		local scopedData = getScopedData(data)
		local versionsForKey = getVersionsForKey(data, p) -- inferred equivalent call
		local v3 = msToHours(getNow()) -- inferred equivalent call

		if #versionsForKey == 0 or msToHours(versionsForKey[#versionsForKey].CreatedTime) ~= v3 then -- inferred equivalent call
			table.insert(versionsForKey, createVersion(v2, userIds, object and object:GetMetadata()))
		else
			local v4 = versionsForKey[#versionsForKey]
			v4.Value = v2

			if userIds then
				v4.UserIds = userIds
			end

			if object then
				v4.Metadata = object:GetMetadata() or {}
			end
		end

		local version = versionsForKey[#versionsForKey].Version
		scopedData[p] = v2
		local mockKeyInfo = createMockKeyInfo(userIds, object and object:GetMetadata())
		data._service.mockKeyInfo[`{data.datastoreName}|{data.scope}|{p}`] = mockKeyInfo
		setCachedValue(data, p, v2, mockKeyInfo) -- inferred equivalent call
		return version
	end,
	GetAsync = function(data, p, p2)
		enforceKeyLimits(p)

		if p2 == nil or p2.UseCache == true then
			local cachedValue, v2 = getCachedValue(data, p) -- inferred equivalent call

			if cachedValue ~= nil then
				return cachedValue, v2
			end
		end

		doRateLimitAndQueue(data, "GetAsync")

		local v2 = getScopedData(data)[p]
		local keyInfo = data._service.mockKeyInfo[`{data.datastoreName}|{data.scope}|{p}`]

		if v2 ~= nil then
			setCachedValue(data, p, v2, keyInfo) -- inferred equivalent call
		end

		return v2, keyInfo
	end,
	UpdateAsync = function(data, p, callback)
		enforceKeyLimits(p)

		doRateLimitAndQueue(data, "UpdateAsync")

		while true do
			local scopedData = getScopedData(data)
			local result = data._service.mockKeyInfo[`{data.datastoreName}|{data.scope}|{p}`] or createMockKeyInfo()
			local v2 = scopedData[p]
			local v3

			if v2 == nil then
				v3 = false
			else
				v3 = Tables.copyDeep(v2)
			end

			local v4, userIds, metadata = callback(v3, result)

			if v4 == nil then
				return v2, result
			end

			local v5 = sanitize(v4) -- inferred equivalent call
			enforceDataLimits(v5)
			validateMetadata(metadata)

			if Tables.equalsDeep(v2, scopedData[p]) then
				local versionsForKey = getVersionsForKey(data, p) -- inferred equivalent call
				local v6 = msToHours(getNow()) -- inferred equivalent call

				if #versionsForKey == 0 or versionsForKey[#versionsForKey].CreatedTime ~= v6 then
					table.insert(
						versionsForKey,
						createVersion(v5, userIds or result:GetUserIds(), metadata or result:GetMetadata())
					)
				else
					local v7 = versionsForKey[#versionsForKey]
					v7.Value = v5

					if userIds then
						v7.UserIds = userIds
					end

					if metadata then
						v7.Metadata = metadata
					end
				end

				scopedData[p] = v5

				if userIds ~= nil then
					result.userIds = userIds
				end

				if metadata ~= nil then
					result.metadata = metadata
				end

				result.UpdatedTime = getNow() -- inferred equivalent call
				result.Version = tostring(getNow()) -- inferred equivalent call
				setCachedValue(data, p, v5, result) -- inferred equivalent call
				return v5, result
			end
		end
	end,
	RemoveAsync = function(data, p)
		enforceKeyLimits(p)

		doRateLimitAndQueue(data, "RemoveAsync")

		local scopedData = getScopedData(data)
		local v2 = scopedData[p]
		local v3 = data._service.mockKeyInfo[`{data.datastoreName}|{data.scope}|{p}`]

		if v2 ~= nil then
			table.insert(getVersionsForKey(data, p), createVersion(nil, nil, nil)) -- inferred equivalent call
		end

		scopedData[p] = nil
		local cacheKey = getCacheKey(data, p) -- inferred equivalent call
		data._service.mockCache[cacheKey] = nil

		return v2, v3
	end,
	GetVersionAsync = function(data, p, p2)
		enforceKeyLimits(p)

		doRateLimitAndQueue(data, "GetVersion")
		local formatted = `{data.datastoreName}|{data.scope}|{p}`

		if not data._service.mockVersions[formatted] then
			data._service.mockVersions[formatted] = {}
		end

		for _, v2 in data._service.mockVersions[formatted] do
			if v2.Version == p2 then
				return v2.Value, createMockKeyInfo(v2.UserIds, v2.Metadata)
			end
		end

		return nil, nil
	end,
	ListVersionsAsync = function(data, p, p2, p3, p4)
		enforceKeyLimits(p)

		doRateLimitAndQueue(data, "GetVersion")
		local formatted = `{data.datastoreName}|{data.scope}|{p}`

		if not data._service.mockVersions[formatted] then
			data._service.mockVersions[formatted] = {}
		end

		local currentPage = {}

		for _, v2 in data._service.mockVersions[formatted] do
			if (not p3 or p3 <= v2.CreatedTime) and (not p4 or v2.CreatedTime <= p4) then
				table.insert(currentPage, { Version = v2.Version, CreatedTime = v2.CreatedTime })
			end
		end

		if p2 == Enum.SortDirection.Descending then
			table.sort(currentPage, function(a, b): boolean
				return a.CreatedTime > b.CreatedTime
			end)
		else
			table.sort(currentPage, function(a, b): boolean
				return a.CreatedTime < b.CreatedTime
			end)
		end

		return {
			IsFinished = true,
			GetCurrentPage = function()
				return currentPage
			end
		}
	end
}

local function createMockStore(service, datastoreName: string, value: string?) -- 1 equivalent call inferred from this helper
	return (setmetatable({
		datastoreName = datastoreName,
		scope = value or "global",
		_service = service
	}, service.mockStoreMeta))
end

local MockDataStoreService = {}

function MockDataStoreService.new()
	local clone = table.clone(v2)
	clone.__index = clone

	local v3 = {
		dataStores = {},
		mockData = {},
		mockKeyInfo = {},
		mockVersions = {},
		mockCache = {},
		requestQueues = {
			GetAsync = {},
			SetAsync = {},
			UpdateAsync = {},
			RemoveAsync = {},
			GetVersion = {}
		},
		queuedErrors = {
			GetAsync = {},
			SetAsync = {},
			UpdateAsync = {},
			RemoveAsync = {},
			GetVersion = {}
		},
		mockStoreMeta = clone,
		_globalLatency = nil,
		_latencyByRequestType = {},
		_randomLatencyRange = nil,
		_errorRates = {},
		_simulateThrottling = false,
		_simulateTimeout = false,
		_customBudgets = {},
		_forcedThrottles = {}
	}

	function v3.GetDataStore(service, datastoreName: string, value: string?)
		local v4 = service.dataStores[`{datastoreName}{value or ""}`]

		if not v4 then
			v4 = createMockStore(service, datastoreName, value) -- inferred equivalent call
			service.dataStores[`{datastoreName}{value or ""}`] = v4
		end

		return v4
	end

	function v3:GetRequestBudgetForRequestType(p)
		local name = p.Name

		local v4 = name == "GetVersionAsync" and "GetVersion" or name

		local v5 = name == "GetIncrementAsync" and "GetAsync" or v4

		local v6 = name == "SetIncrementAsync" and "SetAsync" or v5

		if self._customBudgets[v6] then
			return self._customBudgets[v6]
		end

		local v7 = v[v6] or v.GetAsync

		return (math.max(0, v7.Base + 15 * v7.PlayerMultiplier - #self.requestQueues[v6]))
	end

	return v3
end

function MockDataStoreService.mockStoreMethod(p, p2: string, p3)
	local v3 = p.mockStoreMeta[p2]
	local v4, v5 = p3.fn(v3)
	p.mockStoreMeta[p2] = v5
	return v4, v3
end

function MockDataStoreService.setGlobalLatency(p, globalLatency: number)
	p._globalLatency = globalLatency
end
function MockDataStoreService.setLatencyForRequestType(p, p2: string, p3: number)
	p._latencyByRequestType[p2] = p3
end
function MockDataStoreService.setRandomLatency(p, min: number, max: number)
	p._randomLatencyRange = { min = min, max = max }
end
function MockDataStoreService.queueError(p, p2: string, p3: string, value: number?)
	for _ = 1, value or 1 do
		table.insert(p.queuedErrors[p2], p3)
	end
end
function MockDataStoreService.setErrorRate(p, p2: string, p3: number)
	p._errorRates[p2] = p3
end
function MockDataStoreService.simulateThrottling(p, simulateThrottling: boolean)
	p._simulateThrottling = simulateThrottling
end
function MockDataStoreService.simulateTimeout(p, simulateTimeout: boolean)
	p._simulateTimeout = simulateTimeout
end
function MockDataStoreService.setRequestBudget(p, p2: string, p3: number)
	p._customBudgets[p2] = p3
end
function MockDataStoreService.forceThrottle(p, p2: string, p3: number)
	p._forcedThrottles[p2] = {
		endTime = os.time() + p3
	}
end
function MockDataStoreService.snapshot(data)
	return HttpService:JSONEncode({
		mockData = data.mockData,
		mockKeyInfo = data.mockKeyInfo,
		mockVersions = data.mockVersions,
		mockCache = data.mockCache
	})
end

function MockDataStoreService.restore(p, json: string)
	local jsonDecode = HttpService:JSONDecode(json)
	p.mockData = jsonDecode.mockData
	p.mockKeyInfo = jsonDecode.mockKeyInfo
	p.mockVersions = jsonDecode.mockVersions
	p.mockCache = jsonDecode.mockCache
end

return MockDataStoreService