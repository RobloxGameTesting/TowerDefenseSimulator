local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local map = luaupolyfill.Map
local console = luaupolyfill.console

local promise = require(script.Parent:WaitForChild("promise"))

local jestrobloxshared = require(script.Parent:WaitForChild("jest-roblox-shared"))
local dataModelService = jestrobloxshared.getDataModelService("CoreScriptSyncService")

local emittery = require(script.Parent:WaitForChild("emittery"))
local default = emittery.default

local throat = require(script.Parent:WaitForChild("throat"))
local default2 = throat.default

require(script.Parent:WaitForChild("jest-test-result"))

require(script.Parent:WaitForChild("jest-types"))

local jestutil = require(script.Parent:WaitForChild("jest-util"))
local deepCyclicCopy = jestutil.deepCyclicCopy

local runTest = require(script:WaitForChild("runTest"))
local default3 = runTest.default

require(script:WaitForChild("types"))

local v = nil

local class = {}
class.__index = class

function class.new(globalConfig, p)
	local self = setmetatable({}, class)
	self.eventEmitter = default.new()
	self.__PRIVATE_UNSTABLE_API_supportsEventEmitters__ = true
	self._globalConfig = globalConfig
	self._context = boolean.toJSBoolean(p) and p or {}

	self._loadedModuleFns = map.new()

	return self
end

function class:runTests(p, p2, p3, p4, p5, p6)
	return promise.resolve():andThen(function()
		if boolean.toJSBoolean(p6.serial) then
			return (self:_createInBandTestRun(p, p2, p3, p4, p5):expect())
		end

		return (self:_createParallelTestRun(p, p2, p3, p4, p5):expect())
	end)
end

function class:_createInBandTestRun(p, object, callback, callback2, callback3)
	return promise.resolve():andThen(function()
		local v2 = default2(1)
		return array.reduce(p, function(object2, state)
			if dataModelService then
				state.path = dataModelService:GetScriptFilePath(state.script)
			end

			return v2(function()
				return (object2:andThen(function()
					return promise.resolve():andThen(function()
						if object:isInterrupted() then
							error(v.new())
						end

						if callback ~= nil then
							callback(state):expect()
							return default3(
								state.script,
								self._globalConfig,
								state.context.config,
								nil,
								self._context,
								nil,
								self._loadedModuleFns
							)
						end

						local function fn(p2: string, p3)
							return self.eventEmitter:emit(p2, deepCyclicCopy(p3, {
								keepPrototype = false
							}))
						end

						self.eventEmitter:emit("test-file-start", { state }):expect()
						return default3(
							state.script,
							self._globalConfig,
							state.context.config,
							nil,
							self._context,
							fn,
							self._loadedModuleFns
						)
					end)
				end):andThen(function(p2)
					if callback2 == nil then
						return self.eventEmitter:emit("test-file-success", { state, p2 })
					end

					return callback2(state, p2)
				end):catch(function(p2)
					if callback3 == nil then
						return self.eventEmitter:emit("test-file-failure", { state, p2 })
					end

					return callback3(state, p2)
				end))
			end)
		end, promise.resolve())
	end)
end

function class:_createParallelTestRun(p, p2, p3, p4, p5)
	return promise.resolve():andThen(function()
		console.warn("Parallel tests run not implemented yet\nRunning tests in band instead")
		return self:_createInBandTestRun(p, p2, p3, p4, p5)
	end)
end

function class:on(p, p2)
	return self.eventEmitter:on(p, p2)
end

function class:cleanup()
	self._loadedModuleFns:forEach(function(list)
		local item = list[3]

		if item ~= nil then
			item()
		end
	end)
end

v = setmetatable({}, { __index = err })
v.__index = v
function v.new(p: string?)
	local self = setmetatable(err.new(p), v)
	self.name = "CancelRun"
	return self
end

return { default = class }