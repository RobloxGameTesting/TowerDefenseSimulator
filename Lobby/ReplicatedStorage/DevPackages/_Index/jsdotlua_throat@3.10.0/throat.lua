local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local err = luaupolyfill.Error

local promise = require(script.Parent:WaitForChild("promise"))

local class = {}
local v = nil

local function isCallable(value): boolean -- 4 equivalent calls inferred from this helper
	if typeof(value) == "function" then
		return true
	elseif typeof(value) == "table" and typeof((getmetatable(value))) == "table" then
		return typeof(getmetatable(value).__call) == "function"
	else
		return false
	end
end

local function throatInternal(p: number)
	local runDelayed
	local onFulfill
	local onReject
	local release

	local v2 = v.new()
	local v3 = bit32.bor(p, 0)
	local function run(callback, list)
		if bit32.bor(v3, 0) == 0 then
			return promise.new(function(p2)
				v2:push(class.new(p2, callback, list))
			end):andThen(runDelayed)
		end

		v3 = bit32.bor(v3, 0) - 1
		return promise.new(function(callback2)
			callback2(callback(table.unpack(list)))
		end):andThen(onFulfill, onReject)
	end

	runDelayed = function(p2)
		local success, result, v4 = pcall(function()
			return promise.resolve(p2.fn(table.unpack(p2.args))):andThen(onFulfill, onReject), true
		end)

		if not success then
			onReject(result)
		end

		if v4 then
			return result
		end
	end

	onFulfill = function(p2)
		release()
		return p2
	end

	onReject = function(result)
		release()
		error(result)
	end
	release = function()
		local shift = v2:shift()

		if shift == nil then
			v3 = bit32.bor(v3, 0) + 1
		else
			shift:resolve(shift)
		end
	end
	return run
end

local function earlyBound(p: number, callback) -- 1 equivalent call inferred from this helper
	local v2 = throatInternal(bit32.bor(p, 0))
	return function(...)
		local v3 = { ... }
		local v4 = {}

		for i = 0, #v3 - 1 do
			v4[i + 1] = v3[i + 1]
		end

		return v2(callback, v4)
	end
end

local function lateBound(p: number) -- 1 equivalent call inferred from this helper
	local v2 = throatInternal(bit32.bor(p, 0))
	return function(value, ...)
		local v3 = { value, ... }

		if not isCallable(value) then -- inferred equivalent call
			error(err.new("Expected throat fn to be a function but got " .. tostring((typeof(value)))))
		end

		local v4 = {}

		for i = 1, #v3 - 1 do
			v4[i] = v3[i + 1]
		end

		return v2(value, v4)
	end
end

class.__index = class
function class.new(resolve, fn, args)
	local self = setmetatable({}, class)
	self.resolve = resolve
	self.fn = fn
	self.args = args
	return self
end

local class2 = {}
class2.__index = class2
function class2.new()
	local self = setmetatable({}, class2)
	self._s1 = {}
	self._s2 = {}
	self._pushBlock = {}
	self._shiftBlock = self._pushBlock
	self._pushIndex = 0
	self._shiftIndex = 0
	return self
end

function class2:push(p)
	if self._pushIndex == 64 then
		self._pushIndex = 0
		self._pushBlock = {}
		self._s1[#self._s1 + 1] = self._pushBlock
	end

	self._pushBlock[self._pushIndex + 1] = p
	self._pushIndex += 1
end

function class2:shift()
	if self._shiftIndex == 64 then
		self._shiftIndex = 0
		local s2 = self._s2

		if #s2 == 0 then
			local s1 = self._s1

			if #s1 == 0 then
				return nil
			end

			self._s1 = s2
			self._s2 = array.reverse(s1)
			s2 = self._s2
		end

		self._shiftBlock = table.remove(s2)
	end

	if self._pushBlock == self._shiftBlock and self._pushIndex == self._shiftIndex then
		return nil
	end

	local v2 = self._shiftBlock[self._shiftIndex + 1]
	self._shiftBlock[self._shiftIndex + 1] = nil
	self._shiftIndex += 1

	return v2
end

v = class2
return {
	default = function(value: number, callback)
		if isCallable(value) then -- inferred equivalent call
			callback, value = value, callback
		end

		if typeof(value) ~= "number" then
			error(err.new("Expected throat size to be a number but got " .. tostring((typeof(value)))))
		end

		if callback ~= nil and not isCallable(callback) then -- inferred equivalent call
			error(err.new("Expected throat fn to be a function but got " .. tostring((typeof(callback)))))
		end

		if callback ~= nil and isCallable(callback) then -- inferred equivalent call
			return earlyBound(bit32.bor(value, 0), callback) -- inferred equivalent call
		end

		return lateBound(bit32.bor(value, 0)) -- inferred equivalent call
	end
}