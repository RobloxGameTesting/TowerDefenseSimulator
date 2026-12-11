local function isFinite(p: number): boolean -- 7 equivalent calls inferred from this helper
	return p == p and p ~= 1e999 and p ~= -1e999
end

local function validatePosition(value, p: string)
	if type(value) == "number" then
		if not isFinite(value) or value < 0 or value % 1 ~= 0 then -- inferred equivalent call
			error(`{p} must be a nonnegative integer`, 3)
		end
	else
		error(`{p} must be a nonnegative integer`, 3)
	end

	if value > 9007199254740991 then
		error(`{p} must not exceed {9007199254740991}`, 3)
	end

	return value
end

local function normalizeSeed(value) -- 1 equivalent call inferred from this helper
	if type(value) == "number" then
		if not isFinite(value) then -- inferred equivalent call
			error("seed must be a finite number", 3)
		end
	else
		error("seed must be a finite number", 3)
	end

	return math.floor(value) % 4294967296
end

local function add32(p: number, p2: number) -- 7 equivalent calls inferred from this helper
	return (p + p2) % 4294967296
end

local function multiply32(p: number, p2: number) -- 5 equivalent calls inferred from this helper
	local v = p % 65536
	local v2 = (p - v) / 65536
	local v3 = p2 % 65536
	local v4 = (p2 - v3) / 65536

	return (v * v3 + (v2 * v3 + v * v4) * 65536) % 4294967296
end

local function multiplyHigh32(uInt32: number, p: number) -- 1 equivalent call inferred from this helper
	local v = uInt32 % 65536
	local v2 = (uInt32 - v) / 65536
	local v3 = p % 65536
	local v4 = (p - v3) / 65536

	local v5 = v * v3
	local v6 = v2 * v3 + v * v4 + math.floor(v5 / 65536)
	return v2 * v4 + math.floor(v6 / 65536)
end

local function stepState(p: number)
	local v = p % 65536
	local v2 = (p - v) / 65536

	return add32((v * 30645 + (v2 * 30645 + v * 11410) * 65536) % 4294967296, 2891336453) -- inferred equivalent call
end

local function outputState(state: number) -- 1 equivalent call inferred from this helper
	local v = bit32.bxor(bit32.rshift(state, bit32.rshift(state, 28) + 4), state)
	local v2 = v % 65536
	local v3 = (v - v2) / 65536

	local v4 = (v2 * 62169 + (v3 * 62169 + v2 * 4238) * 65536) % 4294967296

	return (bit32.bxor(bit32.rshift(v4, 22), v4))
end

local function advanceState(p: number, p2: number)
	local v = 747796405
	local v2 = 2891336453
	local v3 = 1
	local v4 = 0

	while p2 > 0 do
		if p2 % 2 == 1 then
			v3 = multiply32(v3, v) -- inferred equivalent call
			v4 = add32(multiply32(v4, v), v2) -- inferred equivalent call
		end

		v2 = multiply32(add32(v, 1), v2) -- inferred equivalent call
		v = multiply32(v, v) -- inferred equivalent call

		p2 = math.floor(p2 / 2)
	end

	return add32(multiply32(v3, p), v4) -- inferred equivalent call
end

local class = {}
class.__index = class

function class.new(value: number, p: number?)
	local seed = normalizeSeed(value) -- inferred equivalent call
	local v = add32((0 + 2891336453) % 4294967296, seed) -- inferred equivalent call

	local v2 = v % 65536
	local v3 = (v - v2) / 65536

	local initialState = add32((v2 * 30645 + (v3 * 30645 + v2 * 11410) * 65536) % 4294967296, 2891336453) -- inferred equivalent call

	local position = p == nil and 0 or validatePosition(p, "position")
	return (setmetatable(
		{
			_initialState = initialState,
			_position = position,
			_seed = seed,
			_state = advanceState(initialState, position)
		},
		class
	))
end

function class:Advance(p: number)
	local v = validatePosition(p, "distance")
	local position = self._position + v

	if position > 9007199254740991 then
		error(`position must not exceed {9007199254740991}`, 2)
	end

	self._state = advanceState(self._state, v)
	self._position = position
	return self
end

function class:At(p: number)
	local position = validatePosition(p, "position")
	return (setmetatable(
		{
			_initialState = self._initialState,
			_position = position,
			_seed = self._seed,
			_state = advanceState(self._initialState, position)
		},
		class
	))
end

function class:Clone()
	return (setmetatable(
		{
			_initialState = self._initialState,
			_position = self._position,
			_seed = self._seed,
			_state = self._state
		},
		class
	))
end

function class:GetPosition()
	return self._position
end

function class:GetSeed()
	return self._seed
end

function class:NextUInt32()
	if self._position == 9007199254740991 then
		error(`position must not exceed {9007199254740991}`, 2)
	end

	local uInt32 = outputState(self._state) -- inferred equivalent call
	local state = self._state
	local v = state % 65536
	local v2 = (state - v) / 65536

	self._state = add32((v * 30645 + (v2 * 30645 + v * 11410) * 65536) % 4294967296, 2891336453) -- inferred equivalent call
	self._position += 1
	return uInt32
end

function class.NextNumber(p, value: number?, value2: number?)
	if value == nil and value2 == nil then
		return class.NextUInt32(p) / 4294967296
	end

	if value == nil or value2 == nil then
		error("NextNumber requires both minimum and maximum, or neither", 2)
	end

	if type(value) == "number" then
		if not isFinite(value) then -- inferred equivalent call
			error("minimum must be a finite number", 2)
		end
	else
		error("minimum must be a finite number", 2)
	end

	if type(value2) == "number" then
		if not isFinite(value2) then -- inferred equivalent call
			error("maximum must be a finite number", 2)
		end
	else
		error("maximum must be a finite number", 2)
	end

	if value2 < value then
		error("maximum must be greater than or equal to minimum", 2)
	end

	local v = value2 - value

	if not isFinite(v) then -- inferred equivalent call
		error("number range must be finite", 2)
	end

	return value + v * (class.NextUInt32(p) / 4294967296)
end

function class.NextInteger(p, value: number, value2: number)
	if type(value) == "number" then
		if not isFinite(value) or value % 1 ~= 0 then -- inferred equivalent call
			error("minimum must be a finite integer", 2)
		end
	else
		error("minimum must be a finite integer", 2)
	end

	if type(value2) == "number" then
		if not isFinite(value2) or value2 % 1 ~= 0 then -- inferred equivalent call
			error("maximum must be a finite integer", 2)
		end
	else
		error("maximum must be a finite integer", 2)
	end

	if math.abs(value) > 9007199254740991 or math.abs(value2) > 9007199254740991 then
		error(`integer bounds must not exceed {9007199254740991} in magnitude`, 2)
	end

	if value2 < value then
		error("maximum must be greater than or equal to minimum", 2)
	end

	local v = value2 - value + 1

	if v > 4294967296 then
		error(`integer range must contain at most {4294967296} values`, 2)
	end

	local uInt32 = class.NextUInt32(p)

	if v ~= 4294967296 then
		uInt32 = multiplyHigh32(uInt32, v) -- inferred equivalent call
	end

	return value + uInt32
end

function class.Shuffle(p, list)
	for i = #list, 2, -1 do
		local integer = class.NextInteger(p, 1, i)
		local item = list[integer]
		local item2 = list[i]
		list[i] = item
		list[integer] = item2
	end
end

return table.freeze(class)