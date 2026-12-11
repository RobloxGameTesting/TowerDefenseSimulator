local jestgettype = require(script.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType

local jestmock = require(script.Parent:WaitForChild("jest-mock"))
local moduleMocker = jestmock.ModuleMocker

local delay = delay
local tick = tick
local time2 = time
local dateTime = DateTime
local os = os
local task2 = task

local JestFakeTimers = {}
JestFakeTimers.__index = JestFakeTimers
function JestFakeTimers.new()
	local mock = moduleMocker.new()

	local delayOverride = mock:fn(delay)
	local tickOverride = mock:fn(tick)
	local timeOverride = mock:fn(time2)
	local dateTimeOverride = {
		now = mock:fn(dateTime.now),
		fromUnixTimestamp = dateTime.fromUnixTimestamp,
		fromUnixTimestampMillis = dateTime.fromUnixTimestampMillis,
		fromUniversalTime = dateTime.fromUniversalTime,
		fromLocalTime = dateTime.fromLocalTime,
		fromIsoDate = dateTime.fromIsoDate
	}

	local osOverride = { time = mock:fn(os.time), clock = mock:fn(os.clock) }

	setmetatable(osOverride, { __index = os })
	local taskOverride = {
		delay = mock:fn(task2.delay),
		cancel = mock:fn(task2.cancel),
		wait = mock:fn(task2.wait)
	}

	setmetatable(taskOverride, { __index = task2 })

	local v = {
		_fakingTime = false,
		_timeouts = {},
		_mock = mock,
		_mockTimeMs = 0,
		_mockSystemTime = dateTime.now().UnixTimestamp,
		_engineFrameTime = 0,
		delayOverride = delayOverride,
		tickOverride = tickOverride,
		timeOverride = timeOverride,
		dateTimeOverride = dateTimeOverride,
		osOverride = osOverride,
		taskOverride = taskOverride
	}

	setmetatable(v, JestFakeTimers)
	return v
end

function JestFakeTimers:_advanceToTime(mockTimeMs)
	if self._mockTimeMs < mockTimeMs then
		if self._engineFrameTime > 0 then
			mockTimeMs = math.floor(mockTimeMs / self._engineFrameTime) * self._engineFrameTime
		end

		local v = mockTimeMs - self._mockTimeMs

		self._mockTimeMs = mockTimeMs

		self._mockSystemTime += v / 1000
	end
end

function JestFakeTimers:clearAllTimers()
	if self._fakingTime then
		self._timeouts = {}
	end
end

function JestFakeTimers:dispose()
	self:useRealTimers()
end

function JestFakeTimers:runAllTimers()
	if self:_checkFakeTimers() then
		for _, timeout in self._timeouts do
			self:_advanceToTime(timeout.time + self._engineFrameTime)
			timeout.callback(unpack(timeout.args))
		end
	end

	self._timeouts = {}
end

function JestFakeTimers:runOnlyPendingTimers()
	if self:_checkFakeTimers() then
		local timeouts = {}

		for _, timeout in self._timeouts do
			table.insert(timeouts, timeout)
		end

		self._timeouts = {}

		for _, v in timeouts do
			self:_advanceToTime(v.time + self._engineFrameTime)
			v.callback(unpack(v.args))
		end
	end
end

function JestFakeTimers:advanceTimersToNextTimer(value: number?)
	local v = value or 1

	if self:_checkFakeTimers() then
		local v2 = -1
		local timeouts = {}

		for _, timeout in self._timeouts do
			if v2 < timeout.time and v > 0 then
				if self._engineFrameTime > 0 then
					v2 = math.floor(timeout.time / self._engineFrameTime + 1) * self._engineFrameTime
				else
					v2 = timeout.time
				end

				self:_advanceToTime(v2)
				v -= 1
			end

			if self._mockTimeMs >= timeout.time then
				timeout.callback(unpack(timeout.args))
			else
				table.insert(timeouts, timeout)
			end
		end

		self._timeouts = timeouts
	end
end

function JestFakeTimers:advanceTimersByTime(p: number)
	if self:_checkFakeTimers() then
		local v = self._mockTimeMs + p

		if self._engineFrameTime > 0 then
			v = (math.floor(v / self._engineFrameTime) + 1) * self._engineFrameTime
		end

		local timeouts = {}

		for _, timeout in self._timeouts do
			if timeout.time <= v then
				self:_advanceToTime(timeout.time + self._engineFrameTime)
				timeout.callback(unpack(timeout.args))
			else
				table.insert(timeouts, timeout)
			end
		end

		self:_advanceToTime(v)
		self._timeouts = timeouts
	end
end

function JestFakeTimers:runAllTicks()
	if self:_checkFakeTimers() then
		error("not implemented")
	end
end

function JestFakeTimers:useRealTimers()
	if self._fakingTime then
		self.delayOverride.mockImplementation(delay)
		self.tickOverride.mockImplementation(tick)
		self.timeOverride.mockImplementation(time2)
		self.dateTimeOverride.now.mockImplementation(dateTime.now)
		self.osOverride.time.mockImplementation(os.time)
		self.osOverride.clock.mockImplementation(os.clock)
		self.taskOverride.delay.mockImplementation(task2.delay)
		self.taskOverride.cancel.mockImplementation(task2.cancel)
		self.taskOverride.wait.mockImplementation(task2.wait)
		self._fakingTime = false
	end
end

local function fakeClock(p) -- 4 equivalent calls inferred from this helper
	return p._mockTimeMs / 1000
end

local function fakeDelay(data, p, callback, ...)
	local v = data._engineFrameTime / 1000 + p * 1000
	local time = data._mockTimeMs + v

	local v2 = #data._timeouts + 1
	local v3 = {
		time = time,
		callback = callback,
		args = { ... }
	}

	for k, timeout in data._timeouts do
		if time < timeout.time then
			v2 = k
			break
		end
	end

	table.insert(data._timeouts, v2, v3)
	return v3
end

local function fakeCancel(object, p)
	for k, timeout in object._timeouts do
		if timeout == p then
			table.remove(object._timeouts, k)
			break
		end
	end
end

local function fakeWait(object, value: number?)
	local thread = coroutine.running()
	local v = fakeClock(object) -- inferred equivalent call
	fakeDelay(object, value or 0, function()
		task.spawn(thread, fakeClock(object) - v) -- inferred equivalent call
	end)
	return coroutine.yield()
end

function JestFakeTimers:useFakeTimers()
	if not self._fakingTime then
		self.delayOverride.mockImplementation(function(p, p2)
			return fakeDelay(self, p, p2)
		end)

		self.tickOverride.mockImplementation(function()
			return self._mockSystemTime
		end)

		self.timeOverride.mockImplementation(function()
			return fakeClock(self) -- inferred equivalent call
		end)

		self.dateTimeOverride.now.mockImplementation(function()
			return dateTime.fromUnixTimestamp(self._mockSystemTime)
		end)

		self.osOverride.time.mockImplementation(function(data)
			if typeof(data) ~= "table" then
				return self._mockSystemTime
			end

			local unixTimestamp = dateTime.fromUniversalTime(
				data.year or 1970,
				data.month or 1,
				data.day or 1,
				data.hour or 0,
				data.min or 0,
				data.sec or 0
			).UnixTimestamp
			return self._mockSystemTime - unixTimestamp
		end)

		self.osOverride.clock.mockImplementation(function()
			return fakeClock(self) -- inferred equivalent call
		end)

		self.taskOverride.delay.mockImplementation(function(p, p2, ...)
			return fakeDelay(self, p, p2, ...)
		end)

		self.taskOverride.cancel.mockImplementation(function(p)
			fakeCancel(self, p)
		end)

		self.taskOverride.wait.mockImplementation(function(p)
			return fakeWait(self, p)
		end)

		self._fakingTime = true
		self:reset()
	end
end

function JestFakeTimers:reset()
	if self:_checkFakeTimers() then
		self._mock:clearAllMocks()
		self._timeouts = {}
		self._mockTimeMs = 0
		self._mockSystemTime = dateTime.now().UnixTimestamp
		self._engineFrameTime = 0
	end
end

function JestFakeTimers:setSystemTime(mockSystemTime)
	if self:_checkFakeTimers() then
		mockSystemTime = mockSystemTime or dateTime.now()

		if getType(mockSystemTime) == "DateTime" then
			mockSystemTime = mockSystemTime.UnixTimestamp
		end

		self._mockSystemTime = mockSystemTime
	end
end

function JestFakeTimers:setEngineFrameTime(engineFrameTime: number)
	if self:_checkFakeTimers() then
		if engineFrameTime < 0 then
			error("Frame Time should be greater than 0")
		end

		self._engineFrameTime = engineFrameTime
	end
end

function JestFakeTimers:getEngineFrameTime()
	return if self:_checkFakeTimers() then self._engineFrameTime else 0
end

function JestFakeTimers.getRealSystemTime(_)
	return dateTime.now()
end

function JestFakeTimers:getTimerCount()
	if self:_checkFakeTimers() then
		return #self._timeouts
	end

	return 0
end

function JestFakeTimers:_checkFakeTimers()
	if not self._fakingTime then
		error("A function to advance timers was called but the timers API is not mocked with fake timers. Call `jest.useFakeTimers()` in this test.")
	end

	return self._fakingTime
end

return JestFakeTimers