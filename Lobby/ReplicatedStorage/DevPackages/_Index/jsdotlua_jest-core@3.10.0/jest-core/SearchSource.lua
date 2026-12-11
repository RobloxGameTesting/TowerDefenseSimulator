local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean

local promise = require(script.Parent.Parent:WaitForChild("promise"))
local luauregexp = require(script.Parent.Parent:WaitForChild("luau-regexp"))

require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-types"))

require(script.Parent.Parent:WaitForChild("jest-runtime"))

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local globsToMatcher = jestutil.globsToMatcher
local testPathPatternToRegExp = jestutil.testPathPatternToRegExp
require(script.Parent:WaitForChild("types"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local getRelativePath = jestrobloxshared.getRelativePath

local function getAllFiles(context)
	local descendants = context.config.rootDir:GetDescendants()
	return array.map(array.filter(descendants, function(object)
		return object:isA("ModuleScript")
	end), function(Script)
		return {
			path = getRelativePath(Script, context.config.rootDir),
			script = Script
		}
	end)
end

local function regexToMatcher(p)
	local mapped = array.map(p, function(p2)
		return luauregexp(p2)
	end)

	return function(p2)
		return array.some(mapped, function(object)
			local v = object:test(p2)

			object.lastIndex = 0

			return v
		end)
	end
end

local function toTests(context, p) -- 1 equivalent call inferred from this helper
	return array.map(p, function(p2)
		return { context = context, duration = nil, path = p2.path, script = p2.script }
	end)
end

local class = {}
class.__index = class

function class.new(context)
	local object = setmetatable({}, class)
	object._testPathCases = {}
	local config = context.config
	object._context = context
	object._dependencyResolver = nil

	if #config.testMatch > 0 then
		table.insert(object._testPathCases, {
			isMatch = globsToMatcher(config.testMatch),
			stat = "testMatch"
		})
	end

	if #config.testPathIgnorePatterns > 0 then
		local v = luauregexp(array.join(config.testPathIgnorePatterns, "|"))
		table.insert(object._testPathCases, {
			isMatch = function(p): boolean
				return not v:test(p)
			end,
			stat = "testPathIgnorePatterns"
		})
	end

	if #config.testRegex > 0 then
		local testPathCases = object._testPathCases
		local testRegex = config.testRegex
		local mapped = array.map(testRegex, function(p)
			return luauregexp(p)
		end)

		table.insert(testPathCases, {
			isMatch = function(p)
				return array.some(mapped, function(object2)
					local v = object2:test(p)

					object2.lastIndex = 0

					return v
				end)
			end,
			stat = "testRegex"
		})
	end

	return object
end

function class:_filterTestPathsWithStats(list, p: string?)
	local v = {
		stats = { roots = 0, testMatch = 0, testPathIgnorePatterns = 0, testRegex = 0 },
		tests = {},
		total = #list
	}

	local v2 = array.from(self._testPathCases)

	if p ~= nil and boolean.toJSBoolean(p) then
		local v3 = testPathPatternToRegExp(p)
		table.insert(v2, {
			isMatch = function(p2: string)
				return v3:test(p2)
			end,
			stat = "testPathPattern"
		})

		v.stats.testPathPattern = 0
	end

	v.tests = array.filter(list, function(p2)
		local v3 = true

		for _, v4 in v2 do
			local isMatch = v4.isMatch
			local stat = v4.stat

			if isMatch(p2.path) then
				v.stats[stat] = v.stats[stat] or 0

				v.stats[stat] += 1
			else
				v3 = false
			end
		end

		return v3
	end)

	return v
end

function class:_getAllTestPaths(p: string?)
	return self:_filterTestPathsWithStats(toTests(self._context, getAllFiles(self._context)), p) -- inferred equivalent call
end

function class:isTestFilePath(p)
	return array.every(self._testPathCases, function(p2)
		return p2.isMatch(p)
	end)
end

function class:findMatchingTests(p: string?)
	return self:_getAllTestPaths(p)
end

function class:_getTestPaths(p, _)
	return promise.resolve():andThen(function()
		if p.testPathPattern == nil then
			return { tests = {} }
		end

		return self:findMatchingTests(p.testPathPattern)
	end)
end

function class:getTestPaths(p, p2, _)
	return promise.resolve():andThen(function()
		return (self:_getTestPaths(p, p2):expect())
	end)
end

return { default = class }