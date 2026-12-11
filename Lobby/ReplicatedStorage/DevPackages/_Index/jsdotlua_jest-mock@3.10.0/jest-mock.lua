local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local set = luaupolyfill.Set
local symbol = luaupolyfill.Symbol

local jestmockgenv = require(script.Parent:WaitForChild("jest-mock-genv"))

local globalMocker = jestmockgenv.GlobalMocker

require(script.Parent:WaitForChild("jest-types"))

local class = {}

class.__index = class
function class.new(projectConfig)
	local v = {
		_projectConfig = projectConfig,
		_mocksOnObjectsMap = setmetatable({}, { __mode = "k" }),
		_mockState = {},
		_mockConfigRegistry = {},
		_invocationCallCounter = 1,
		_spyState = set.new()
	}

	setmetatable(v, class)

	return v
end

function class:_ensureMockConfig(p)
	local mockConfig = self._mockConfigRegistry[p]

	if not mockConfig then
		mockConfig = self:_defaultMockConfig()
		self._mockConfigRegistry[p] = mockConfig
	end

	return mockConfig
end

function class:_ensureMockState(p)
	local mockState = self._mockState[p]

	if not mockState then
		mockState = self:_defaultMockState()
		self._mockState[p] = mockState
	end

	if #mockState.calls > 0 then
		mockState.lastCall = mockState.calls[#mockState.calls]
	end

	return mockState
end

function class._defaultMockConfig(_)
	return {
		mockImpl = nil,
		mockName = "jest.fn()",
		specificMockImpls = {},
		specificReturnValues = {}
	}
end

function class._defaultMockState(_)
	return {
		calls = {},
		contexts = {},
		instances = {},
		invocationCallOrder = {},
		results = {}
	}
end

function class:_makeComponent(p, callback)
	if p.type ~= "function" then
		error("Call to _makeComponent with non-function")

		return
	end

	local function fn(object, ...)
		local v = { ... }

		local mockState = self:_ensureMockState(object)
		local mockConfig = self:_ensureMockConfig(object)

		table.insert(mockState.instances, object)
		table.insert(mockState.contexts, v[1])

		for i = 1, select("#", ...) do
			if v[i] == nil then
				v[i] = symbol.for_("$$nil")
			end
		end

		table.insert(mockState.calls, v)

		local v2 = { type = "incomplete", value = nil }

		table.insert(mockState.results, v2)
		table.insert(mockState.invocationCallOrder, self._invocationCallCounter)
		self._invocationCallCounter += 1

		local success, result = pcall(function(list)
			local v3 = array.shift(mockConfig.specificMockImpls)

			if v3 == nil then
				v3 = mockConfig.mockImpl
			end

			if v3 then
				return v3(unpack(list))
			end

			return nil
		end, { ... })

		if not success then
			v2.type = "throw"
			v2.value = result

			error(result)
		end

		v2.type = "return"
		v2.value = result

		return result
	end

	local object = setmetatable({}, { __call = fn })

	object._isMockFunction = true
	function object.getMockImplementation()
		return self:_ensureMockConfig(object).mockImpl
	end

	if typeof(callback) == "function" then
		self._spyState:add(callback)
	end

	self._mockState[object] = self._defaultMockState()
	self._mockConfigRegistry[object] = self._defaultMockConfig()

	object.mock = setmetatable({}, {
		__index = function(_, p2)
			return self:_ensureMockState(object)[p2]
		end
	})

	function object.mockClear()
		self._mockState[object] = nil
		return object
	end

	function object.mockReset()
		object.mockClear()
		self._mockConfigRegistry[object] = nil
		return object
	end

	function object.mockRestore()
		object.mockReset()

		if callback then
			return callback()
		end

		return nil
	end

	function object.mockImplementationOnce(p2)
		table.insert(self:_ensureMockConfig(object).specificMockImpls, p2)
		return object
	end

	function object.mockImplementation(mockImpl)
		local mockConfig = self:_ensureMockConfig(object)
		mockConfig.mockImpl = mockImpl
		return object
	end

	function object.mockReturnValueOnce(p2)
		return object.mockImplementationOnce(function()
			return p2
		end)
	end

	function object.mockReturnValue(p2)
		return object.mockImplementation(function()
			return p2
		end)
	end

	function object.mockReturnThis()
		return object.mockImplementation(function(_)
			return object
		end)
	end

	function object.mockName(mockName)
		if mockName then
			local mockConfig = self:_ensureMockConfig(object)
			mockConfig.mockName = mockName
		end

		return object
	end

	function object.getMockName()
		return self:_ensureMockConfig(object).mockName or "jest.fn()"
	end

	function object.new(...)
		object(...)
		return object
	end

	if p.mockImpl then
		object.mockImplementation(p.mockImpl)
	end

	return object, function(...)
		return fn(object, ...)
	end
end

function class._createMockFunction(_, p, p2)
	if p.name then
	end

	return p2
end

function class.isMockFunction(_, p): boolean
	return typeof(p) == "table" and p._isMockFunction == true
end

function class:fn(callback)
	local component, v = self:_makeComponent({ length = 0, type = "function" })

	if callback then
		component.mockImplementation(callback)
	end

	return component, v
end

function class:spyOn(p, p2, p3: string?)
	if boolean.toJSBoolean(p3) then
		return self:_spyOnProperty(p, p2, p3)
	end

	if typeof(p) ~= "table" then
		error(err.new(("Cannot spyOn on a primitive value; %s given"):format((typeof(p)))))
	end

	local projectConfig = self._projectConfig
	local components = self._mocksOnObjectsMap[p]

	if components == nil then
		components = {}
		self._mocksOnObjectsMap[p] = components
	end

	if globalMocker:isMockGlobalLibrary(p) then
		local v = p._automocksRef[p2]

		if typeof(v) == "table" and v._isGlobalAutomockFn then
			if v._maybeMock == nil then
				error(err.new("globalEnv has not been initialised by Jest here"))
			end
		else
			error(err.new(("Cannot spy the %s property because it is not a function; %s given instead"):format(
				tostring(p2),
				(typeof(v))
			)))
		end

		return v._maybeMock
	else
		local v = p[p2]

		if components[p2] ~= nil then
			return components[p2]
		end

		local v2 = rawget(p, p2) ~= nil

		local v3 = nil

		if typeof(v) == "table" then
			local metatable = getmetatable(v)

			if typeof(metatable) == "table" and metatable.__call ~= nil then
				v3 = metatable
			end
		end

		local component, call = self:_makeComponent({ type = "function" }, function()
			local v4

			if v2 then
				v4 = v
			end

			p[p2] = v4
		end)

		if typeof(v) == "function" then
			if projectConfig.oldFunctionSpying then
				call = component
			end

			p[p2] = call
			components[p2] = component
			component.mockImplementation(function(...)
				return v(...)
			end)
		elseif v3 == nil then
			error(err.new(("Cannot spy the %s property because it is not a function or callable table; %s given instead"):format(
				tostring(p2),
				(typeof(v))
			)))
		else
			local success, result = pcall(table.clone, v)

			if not success then
				error(err.new(("Cannot spy the %s property because it cannot be cloned. (%s)"):format(
					tostring(p2),
					result:match("protected metatable") or result
				)))
			end

			local clone = table.clone(v3)
			clone.__call = call

			p[p2] = setmetatable(result, clone)
			components[p2] = component
			component.mockImplementation(function(...)
				return v3.__call(...)
			end)
		end

		return components[p2]
	end
end

function class:_spyOnProperty(_, _, _: string?)
	error("spyOn with accessors is not currently supported")
end

function class:clearAllMocks()
	self._mockState = {}
end

function class:resetAllMocks()
	self._mockConfigRegistry = {}
	self._mockState = {}
end

function class:restoreAllMocks()
	for _, v in self._spyState do
		v()
	end

	self._spyState = set.new()
end

function class.mocked(_, p, _: boolean?)
	return p
end

function class:mockGlobals(state, p)
	assert(not state.currentlyMocked, "Attempt to mock globals while they're already mocked")
	state.currentlyMocked = true
	local function implement(automocks, p2)
		for k, item in automocks do
			if item._isGlobalAutomockFn then
				local maybeUnmocked = p2[k]
				local maybeMock = nil
				local function mockOriginalImplementation() -- 1 equivalent call inferred from this helper
					maybeMock.mockImplementation(function(...)
						return maybeUnmocked(...)
					end)
				end
				maybeMock = self:_makeComponent({ type = "function" }, mockOriginalImplementation)
				mockOriginalImplementation() -- inferred equivalent call
				item._maybeUnmocked = maybeUnmocked
				item._maybeMock = maybeMock
			else
				implement(item, p2[k])
			end
		end
	end
	implement(state.automocks, p)
end

function class.unmockGlobals(_, p)
	p.currentlyMocked = false
	local function unimplement(automocks)
		for _, item in automocks do
			if item._isGlobalAutomockFn then
				item._maybeUnmocked = nil
				item._maybeMock = nil
			else
				unimplement(item)
			end
		end
	end
	unimplement(p.automocks)
end

return { ModuleMocker = class }