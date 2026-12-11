local HttpService = game:GetService("HttpService")

local Tables = require(script.Parent.Tables)

local v = {
	GetAsync = { Base = 100, PlayerMultiplier = 10 },
	SetAsync = { Base = 100, PlayerMultiplier = 10 },
	UpdateAsync = { Base = 100, PlayerMultiplier = 10 },
	RemoveAsync = { Base = 100, PlayerMultiplier = 10 }
}

local function getNow() -- 4 equivalent calls inferred from this helper
	return DateTime.now().UnixTimestampMillis
end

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

local function shouldSimulateError(data, p: string)
	if #data.queuedErrors[p] > 0 then
		return true, table.remove(data.queuedErrors[p], 1)
	end

	if data._errorRates[p] and math.random() < data._errorRates[p] then
		return true, "InternalError: random error simulation"
	end

	if data._simulateThrottling then
		return true, "Throttled: MemoryStore request was throttled, try again later"
	end

	if data._simulateTimeout then
		return true, "Timeout: MemoryStore request timed out"
	end

	return false, nil
end

local function doLatency(data, p: string) -- 1 equivalent call inferred from this helper
	local latencyForRequest = getLatencyForRequest(data, p) -- inferred equivalent call

	if latencyForRequest > 0 then
		task.wait(latencyForRequest)
	end
end

local function doRateLimitAndQueue(service, p: string)
	local requestQueue = service.requestQueues[p]
	local v2 = v[p]

	if (service._customBudgets[p] or v2.Base + 15 * v2.PlayerMultiplier) <= #requestQueue then
		error("TotalRequestsOverLimit", 0)
	end

	if #requestQueue >= 30 then
		error("RequestThrottled", 0)
	end

	if service._forcedThrottles[p] then
		if service._forcedThrottles[p].endTime > os.time() then
			error("MemoryStore request is currently throttled", 0)
		else
			service._forcedThrottles[p] = nil
		end
	end

	table.insert(requestQueue, true)
	doLatency(service, p) -- inferred equivalent call
	local v3 = table.remove(requestQueue, 1)

	local v4, v5 = shouldSimulateError(service, p)

	if v4 then
		error(v5, 0)
	end

	if typeof(v3) == "function" then
		v3()
	end
end

local function enforceKeyLimits(value: string)
	if typeof(value) ~= "string" then
		error("InvalidRequest: key must be a string", 0)
	end

	if #value == 0 then
		error("InvalidRequest: key cannot be empty", 0)
	end

	if #value > 128 then
		error("InvalidRequest: key length exceeds limit", 0)
	end
end

local function enforceValueLimits(p)
	if p == nil then
		return
	end

	local success, result = pcall(function()
		local HttpService2 = game:GetService("HttpService")
		return HttpService2:JSONEncode(p)
	end)

	if not success then
		error("InvalidRequest: value cannot be encoded to JSON", 0)
	end

	if #result > 32768 then
		error("ItemValueSizeTooLarge", 0)
	end
end

local function enforceExpirationLimits(value: number) -- 2 equivalent calls inferred from this helper
	if typeof(value) ~= "number" then
		error("InvalidRequest: expiration must be a number", 0)
	end

	if value < 0 then
		error("InvalidRequest: expiration must be >= 0", 0)
	end

	if value > 3888000 then
		error("InvalidRequest: expiration exceeds maximum", 0)
	end
end

local function getScopedData(p) -- 4 equivalent calls inferred from this helper
	local scopedData = p.service.mockData[p.name]

	if not scopedData then
		scopedData = {}
		p.service.mockData[p.name] = scopedData
	end

	return scopedData
end

local function isExpired(p): boolean -- 2 equivalent calls inferred from this helper
	return not (p and p.expiration) or getNow() > p.expiration -- inferred equivalent call
end

local function sanitize(p) -- 2 equivalent calls inferred from this helper
	return Tables.copyDeep(p)
end

local v2 = {
	GetAsync = function(p, p2: string)
		enforceKeyLimits(p2)

		doRateLimitAndQueue(p.service, "GetAsync")
		local scopedData = getScopedData(p) -- inferred equivalent call
		local v2 = scopedData[p2]

		if isExpired(v2) then -- inferred equivalent call
			scopedData[p2] = nil
			return nil
		end

		return v2.value
	end,
	SetAsync = function(p, p2: string, p3, value: number): boolean
		local v2 = sanitize(p3) -- inferred equivalent call
		enforceKeyLimits(p2)
		enforceValueLimits(v2)
		enforceExpirationLimits(value) -- inferred equivalent call
		doRateLimitAndQueue(p.service, "SetAsync")
		local scopedData = getScopedData(p) -- inferred equivalent call

		if HttpService:JSONEncode(v2) == nil then
			return false
		end

		scopedData[p2] = {
			value = v2,
			expiration = getNow() + value * 1000 -- inferred equivalent call
		}

		return true
	end,
	UpdateAsync = function(p, p2: string, callback, value: number)
		enforceKeyLimits(p2)
		enforceExpirationLimits(value) -- inferred equivalent call
		doRateLimitAndQueue(p.service, "UpdateAsync")
		local scopedData = getScopedData(p) -- inferred equivalent call
		local count = 0

		while count < 3 do
			local v2 = scopedData[p2]
			local v3

			if not isExpired(v2) then -- inferred equivalent call
				v3 = Tables.copyDeep(v2.value)
			end

			local success, result = pcall(callback, v3)

			if not success then
				error("TransformCallbackFailed", 0)
			end

			if result == nil then
				return nil
			end

			local v4 = sanitize(result) -- inferred equivalent call
			enforceValueLimits(v4)

			if not v2 or not (v2 and v2.expiration) or getNow() > v2.expiration or Tables.equalsDeep(v2.value, v3) then -- inferred equivalent call
				scopedData[p2] = {
					value = v4,
					expiration = getNow() + value * 1000 -- inferred equivalent call
				}

				return v4
			end

			count += 1

			if count >= 3 then
				error("DataUpdateConflict", 0)
			end
		end

		error("UpdateConflict: Exceeded max number of retries", 0)
	end,
	RemoveAsync = function(p, p2: string)
		enforceKeyLimits(p2)

		doRateLimitAndQueue(p.service, "RemoveAsync")
		local scopedData = getScopedData(p) -- inferred equivalent call
		scopedData[p2] = nil
	end
}

local function createMockHashMap(service, name: string) -- 1 equivalent call inferred from this helper
	return (setmetatable({ service = service, name = name }, { __index = service.mockHashMapMeta }))
end

local MockMemoryStoreService = {}

function MockMemoryStoreService.new()
	local clone = table.clone(v2)
	clone.__index = clone

	local v3 = {
		mockData = {},
		hashMaps = {},
		mockHashMapMeta = clone,
		requestQueues = { GetAsync = {}, SetAsync = {}, UpdateAsync = {}, RemoveAsync = {} },
		queuedErrors = { GetAsync = {}, SetAsync = {}, UpdateAsync = {}, RemoveAsync = {} },
		_globalLatency = nil,
		_latencyByRequestType = {},
		_randomLatencyRange = nil,
		_errorRates = {},
		_simulateThrottling = false,
		_simulateTimeout = false,
		_customBudgets = {},
		_forcedThrottles = {}
	}

	function v3.GetHashMap(service, name: string)
		if not service.hashMaps[name] then
			service.hashMaps[name] = createMockHashMap(service, name) -- inferred equivalent call
		end

		return service.hashMaps[name]
	end

	return v3
end

function MockMemoryStoreService.mockHashMapMethod(p, p2: string, p3)
	local v3 = p.mockHashMapMeta[p2]
	local v4, v5 = p3.fn(v3)
	p.mockHashMapMeta[p2] = v5
	return v4, v3
end

function MockMemoryStoreService.setGlobalLatency(p, globalLatency: number)
	p._globalLatency = globalLatency
end
function MockMemoryStoreService.setLatencyForRequestType(p, p2: string, p3: number)
	p._latencyByRequestType[p2] = p3
end
function MockMemoryStoreService.setRandomLatency(p, min: number, max: number)
	p._randomLatencyRange = { min = min, max = max }
end
function MockMemoryStoreService.queueError(p, p2: string, p3: string, value: number?)
	for _ = 1, value or 1 do
		table.insert(p.queuedErrors[p2], p3)
	end
end
function MockMemoryStoreService.setErrorRate(p, p2: string, p3: number)
	p._errorRates[p2] = p3
end
function MockMemoryStoreService.simulateThrottling(p, simulateThrottling: boolean)
	p._simulateThrottling = simulateThrottling
end
function MockMemoryStoreService.simulateTimeout(p, simulateTimeout: boolean)
	p._simulateTimeout = simulateTimeout
end
function MockMemoryStoreService.setRequestBudget(p, p2: string, p3: number)
	p._customBudgets[p2] = p3
end
function MockMemoryStoreService.forceThrottle(p, p2: string, p3: number)
	p._forcedThrottles[p2] = {
		endTime = os.time() + p3
	}
end

function MockMemoryStoreService.snapshot(p)
	return HttpService:JSONEncode({ mockData = p.mockData })
end

function MockMemoryStoreService.restore(p, json: string)
	p.mockData = HttpService:JSONDecode(json).mockData
end

return MockMemoryStoreService