local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local symbol = luaupolyfill.Symbol
local object = luaupolyfill.Object
local err = luaupolyfill.Error

local jestgettype = require(script.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType
local asymmetricMatchers = require(script.Parent:WaitForChild("asymmetricMatchers"))
local asymmetricMatcher = asymmetricMatchers.AsymmetricMatcher

require(script.Parent:WaitForChild("types"))

local jestMatchersObject_extracted = require(script.Parent:WaitForChild("jestMatchersObject_extracted"))

local JEST_MATCHERS_OBJECT = jestMatchersObject_extracted.JEST_MATCHERS_OBJECT

local for_ = symbol.for_("$$jest-internal-matcher")

if not _G[JEST_MATCHERS_OBJECT] then
	_G[JEST_MATCHERS_OBJECT] = {
		matchers = {},
		state = {
			assertionCalls = 0,
			expectedAssertionsNumber = nil,
			isExpectingAssertions = false,
			suppressedErrors = {}
		}
	}
end

local JestMatchersObject = {}
JestMatchersObject.INTERNAL_MATCHER_FLAG = for_
JestMatchersObject.getState = jestMatchersObject_extracted.getState

function JestMatchersObject.setState(p)
	object.assign(_G[JEST_MATCHERS_OBJECT].state, p)
end

function JestMatchersObject.getMatchers()
	return _G[JEST_MATCHERS_OBJECT].matchers
end

function JestMatchersObject.setMatchers(items, flag: boolean, p)
	for k, item in pairs(items) do
		if flag then
			continue
		end

		if typeof(item) ~= "function" then
			error(err.new(("expect.extend: `%s` is not a valid matcher. Must be a function, is \"%s\""):format(
				tostring(k),
				(tostring(getType(item)))
			)))
		end

		local class = {}
		class.__index = class
		setmetatable(class, asymmetricMatcher)

		function class.new(flag2: boolean?, ...)
			if flag2 == nil then
				flag2 = false
			end

			local v = asymmetricMatcher.new({ ... }, flag2)
			setmetatable(v, class)
			return v
		end

		function class.asymmetricMatch(object2, p2)
			local pass = item(object2:getMatcherContext(), p2, unpack(object2.sample)).pass

			if object2.inverse then
				return not pass
			end

			return pass
		end

		function class:toString()
			if self.inverse then
				return string.format("never.%s", k)
			end

			return (tostring(k))
		end

		function class.getExpectedType(_): string
			return "any"
		end

		function class:toAsymmetricMatcher()
			local sample = self.sample
			local v = 1
			local v2 = ""

			while v < #sample do
				v2 ..= tostring(sample[v]) .. ", "
				v += 1
			end

			local v3 = v2 .. tostring(sample[v])
			return string.format("%s<%s>", self:toString(), v3)
		end

		p[k] = function(...)
			return class.new(false, ...)
		end

		if not p.never then
			p.never = {}
		end

		p.never[k] = function(...)
			return class.new(true, ...)
		end
	end

	object.assign(_G[JEST_MATCHERS_OBJECT].matchers, items)
end

return JestMatchersObject