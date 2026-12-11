require(script.Parent:WaitForChild("luau-polyfill"))

local class = {}

local v = {
	print = print,
	warn = warn,
	math = { random = math.random }
}

class.__index = class
function class.new()
	local self = setmetatable({}, class)

	self.automocks = self:_createGlobalAutomocks()
	self.envObject = self:_createGlobalEnv(self.automocks)
	self.currentlyMocked = false

	return self
end

function class.isMockGlobalLibrary(_, p): boolean
	return typeof(p) == "table" and p._isMockGlobalLibrary == true
end

function class:_createGlobalAutomocks()
	local function implement(items, globalAutomocks)
		for k, item in items do
			if typeof(item) == "function" then
				globalAutomocks[k] = {
					_isGlobalAutomockFn = true,
					_maybeMock = nil,
					_maybeUnmocked = nil
				}
			elseif typeof(item) == "table" then
				local v2 = {}
				implement(item, v2)
				globalAutomocks[k] = v2
			else
				error("Unexpected mockable global type - this is an internal bug")
			end
		end
	end
	local globalAutomocks = {}
	implement(v, globalAutomocks)
	return globalAutomocks
end

function class:_createGlobalEnv(p)
	local function makeSentinelForLibrary(automocksRef, items)
		local v2 = { _isMockGlobalLibrary = true, _automocksRef = automocksRef }

		for k, item in automocksRef do
			if typeof(item) ~= "table" or item._isGlobalAutomockFn then
				continue
			end

			local clone = table.clone(items)
			table.insert(clone, k)
			v2[k] = makeSentinelForLibrary(item, clone)
		end

		setmetatable(v2, {
			__index = function(_, value: string)
				if typeof(value) ~= "string" then
					error(`Cannot index globalEnv with {value} (expected string)`)
				end

				if string.sub(value, 1, 2) == "$$" then
					return nil
				end

				local item = automocksRef[value]

				if typeof(item) == "table" and item._isGlobalAutomockFn then
					return item._maybeUnmocked or error("globalEnv has not been initialised by Jest here")
				end

				local v3 = ""

				for _, item2 in items do
					v3 ..= item2 .. "."
				end

				local v4 = v3 .. value
				error(`Jest does not yet support mocking the {v4} global.`)
			end
		})

		return table.freeze(v2)
	end

	return (makeSentinelForLibrary(p, {}))
end

return { ["GlobalMocker"] = class, MOCKABLE_GLOBALS = v }