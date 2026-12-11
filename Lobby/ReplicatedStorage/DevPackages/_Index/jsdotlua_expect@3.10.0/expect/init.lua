local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local object = luaupolyfill.Object
local promise = require(script.Parent:WaitForChild("promise"))

local jestmatcherutils = require(script.Parent:WaitForChild("jest-matcher-utils"))

local asymmetricMatchers = require(script:WaitForChild("asymmetricMatchers"))
local any = asymmetricMatchers.any
local anything = asymmetricMatchers.anything
local arrayContaining = asymmetricMatchers.arrayContaining
local arrayNotContaining = asymmetricMatchers.arrayNotContaining
local closeTo = asymmetricMatchers.closeTo
local notCloseTo = asymmetricMatchers.notCloseTo
local nothing = asymmetricMatchers.nothing
local objectContaining = asymmetricMatchers.objectContaining
local objectNotContaining = asymmetricMatchers.objectNotContaining
local stringContaining = asymmetricMatchers.stringContaining
local stringMatching = asymmetricMatchers.stringMatching
local stringNotContaining = asymmetricMatchers.stringNotContaining
local stringNotMatching = asymmetricMatchers.stringNotMatching
local extractExpectedAssertionsErrors = require(script:WaitForChild("extractExpectedAssertionsErrors"))
local default = extractExpectedAssertionsErrors.default
local jasmineUtils = require(script:WaitForChild("jasmineUtils"))
local equals = jasmineUtils.equals

local jestMatchersObject = require(script:WaitForChild("jestMatchersObject"))

local getMatchers = jestMatchersObject.getMatchers
local getState = jestMatchersObject.getState
local setMatchers = jestMatchersObject.setMatchers
local setState = jestMatchersObject.setState
local matchers = require(script:WaitForChild("matchers"))
local spyMatchers = require(script:WaitForChild("spyMatchers"))
local toThrowMatchers = require(script:WaitForChild("toThrowMatchers"))
local matchers2 = toThrowMatchers.matchers
local createMatcher = toThrowMatchers.createMatcher

require(script:WaitForChild("types"))

local utils = require(script:WaitForChild("utils"))
local iterableEquality = utils.iterableEquality
local subsetEquality = utils.subsetEquality

local makeThrowingMatcher
local _validateResult

local object2 = setmetatable({}, { __index = err })

object2.__index = object2
function object2.new(p: string?)
	return (setmetatable(err.new(p), object2))
end

local function isPromise(value) -- 2 equivalent calls inferred from this helper
	local v = boolean.toJSBoolean(value) and true or false

	if v then
		if typeof(value) == "table" or typeof(value) == "function" then
			return typeof(value.andThen) == "function"
		end

		return false
	end

	return v
end

local function createToThrowErrorMatchingSnapshotMatcher(callback) -- 2 equivalent calls inferred from this helper
	return function(p, p2, p3: string?)
		return callback(p, table.unpack({ p2, p3, true }))
	end
end

local function getPromiseMatcher(p: string, callback)
	if p == "toThrow" or p == "toThrowError" then
		return createMatcher(p, true)
	end

	if p == "toThrowErrorMatchingSnapshot" or p == "toThrowErrorMatchingInlineSnapshot" then
		return createToThrowErrorMatchingSnapshotMatcher(callback) -- inferred equivalent call
	end

	return nil
end

local makeResolveMatcher
local makeRejectMatcher

local function expect_(_, p, ...)
	if #{ ... } ~= 0 then
		error("Expect takes at most one argument.")
	end

	local matchers3 = getMatchers()

	local v = object2.new()
	local result = {
		never = {},
		rejects = { never = {} },
		resolves = { never = {} }
	}

	for k, matcher in pairs(matchers3) do
		local v2

		if k == "toThrow" or k == "toThrowError" then
			v2 = createMatcher(k, true)
		else
			v2 = (k == "toThrowErrorMatchingSnapshot" or k == "toThrowErrorMatchingInlineSnapshot")
				and createToThrowErrorMatchingSnapshotMatcher(matcher) -- inferred equivalent call
				or nil
		end

		local v3

		if boolean.toJSBoolean(v2) then
			v3 = v2 or matcher
		else
			v3 = matcher
		end

		result[k] = makeThrowingMatcher(matcher, false, "", p)
		result.never[k] = makeThrowingMatcher(matcher, true, "", p)

		result.resolves[k] = makeResolveMatcher(k, v3, false, p, v)
		result.resolves.never[k] = makeResolveMatcher(k, v3, true, p, v)
		result.rejects[k] = makeRejectMatcher(k, v3, false, p, v)
		result.rejects.never[k] = makeRejectMatcher(k, v3, true, p, v)
	end

	return result
end

local function getMessage(message) -- 1 equivalent call inferred from this helper
	if message then
		return (message())
	end

	return (jestmatcherutils.RECEIVED_COLOR("No message was specified for this matcher."))
end

makeResolveMatcher = function(k: string, p, isNot: boolean, object3, p2)
	return function(...)
		local v = { ... }
		local v2 = { isNot = isNot, promise = "resolves" }

		if not isPromise(object3) then -- inferred equivalent call
			error(object2.new(jestmatcherutils.matcherErrorMessage(
				jestmatcherutils.matcherHint(k, nil, "", v2),
				("%s value must be a promise"):format((tostring(jestmatcherutils.RECEIVED_COLOR("received")))),
				jestmatcherutils.printWithType("Received", object3, jestmatcherutils.printReceived)
			)))
		end

		local v3 = object2.new()
		return object3:andThen(function(p3)
			return makeThrowingMatcher(p, isNot, "resolves", p3, v3)(table.unpack(v))
		end, function(p3)
			p2.message = tostring(jestmatcherutils.matcherHint(k, nil, "", v2)) .. "\n\n" .. "Received promise rejected instead of resolved\n" .. ("Rejected to value: %s"):format(jestmatcherutils.printReceived(p3))
			return promise.reject(p2)
		end)
	end
end

makeRejectMatcher = function(k: string, p, isNot: boolean, callback, p2)
	return function(...)
		local v = { ... }
		local v2 = { isNot = isNot, promise = "rejects" }
		local v3

		if typeof(callback) == "function" then
			v3 = callback()
		else
			v3 = callback
		end

		if not isPromise(v3) then -- inferred equivalent call
			error(object2.new(jestmatcherutils.matcherErrorMessage(
				jestmatcherutils.matcherHint(k, nil, "", v2),
				("%s value must be a promise or a function returning a promise"):format((tostring(jestmatcherutils.RECEIVED_COLOR("received")))),
				jestmatcherutils.printWithType("Received", callback, jestmatcherutils.printReceived)
			)))
		end

		local v4 = object2.new()
		return v3:andThen(function(p3)
			p2.message = tostring(jestmatcherutils.matcherHint(k, nil, "", v2)) .. "\n\n" .. "Received promise resolved instead of rejected\n" .. ("Resolved to value: %s"):format(jestmatcherutils.printReceived(p3))
			return promise.reject(p2)
		end, function(p3)
			return makeThrowingMatcher(p, isNot, "rejects", p3, v4)(table.unpack(v))
		end)
	end
end

makeThrowingMatcher = function(callback, isNot: boolean, promise2: string, p, err2)
	local function throwingMatcher(...)
		local flag = true
		local utils2 = object.assign(
			{ iterableEquality = iterableEquality, subsetEquality = subsetEquality },
			jestmatcherutils
		)

		local v = {
			dontThrow = function()
				flag = false
			end,
			equals = equals,
			error = err2,
			isNot = isNot,
			promise = promise2,
			utils = utils2
		}

		object.assign(v, getState())

		local function processResult(p2, p3)
			_validateResult(p2)

			local state = getState()
			state.assertionCalls = getState().assertionCalls + 1

			if p2.pass and isNot or not (p2.pass or isNot) then
				local message = getMessage(p2.message) -- inferred equivalent call
				local v2 = nil

				if err2 then
					v2 = err2
					v2.message = message
				elseif p3 then
					error("Currently async is not implemented")
				else
					v2 = object2.new(message)
				end

				v2.matcherResult = object.assign({}, p2, { message = message })

				if flag then
					error(v2)
				else
					table.insert(getState().suppressedErrors, v2)
				end
			end
		end

		local function handleError(result) -- 1 equivalent call inferred from this helper
			if err.captureStackTrace and typeof(result) == "table" then
				err.captureStackTrace(result, throwingMatcher)
			end

			error(result)
		end

		local success, result = pcall(function(...)
			processResult((callback(v, p, ...)))
		end, ...)

		if not success then
			handleError(result) -- inferred equivalent call
		end
	end
	return throwingMatcher
end

_validateResult = function(p)
	if
		typeof(p) ~= "table"
		or typeof(p.pass) ~= "boolean"
		or p.message and typeof(p.message) ~= "string" and typeof(p.message) ~= "function"
	then
		error("Unexpected return from a matcher function.\n" .. "Matcher functions should " .. "return an object in the following format:\n" .. "  {message?: string | function, pass: boolean}\n" .. jestmatcherutils.stringify(p) .. " was returned")
	end
end

local Expect = {}

function Expect.extend(p)
	setMatchers(p, false, Expect)
end

Expect.anything = anything
Expect.any = any
Expect.nothing = nothing

Expect.never = {
	arrayContaining = arrayNotContaining,
	closeTo = notCloseTo,
	objectContaining = objectNotContaining,
	stringContaining = stringNotContaining,
	stringMatching = stringNotMatching
}

Expect.objectContaining = objectContaining
Expect.arrayContaining = arrayContaining
Expect.closeTo = closeTo
Expect.stringContaining = stringContaining
Expect.stringMatching = stringMatching
local function assertions(expectedAssertionsNumber: number)
	local expectedAssertionsNumberError = err.new()

	if err.captureStackTrace then
		err.captureStackTrace(expectedAssertionsNumberError, assertions)
	end

	setState({
		expectedAssertionsNumber = expectedAssertionsNumber,
		expectedAssertionsNumberError = expectedAssertionsNumberError
	})
end

local function hasAssertions(...)
	local isExpectingAssertionsError = err.new()

	if err.captureStackTrace then
		err.captureStackTrace(isExpectingAssertionsError, hasAssertions)
	end

	jestmatcherutils.ensureNoExpected(({ ... })[1], ".hasAssertions")
	setState({
		isExpectingAssertions = true,
		isExpectingAssertionsError = isExpectingAssertionsError
	})
end

setMatchers(matchers, true, Expect)
setMatchers(spyMatchers, true, Expect)
setMatchers(matchers2, true, Expect)

local jestsnapshot = require(script.Parent:WaitForChild("jest-snapshot"))
Expect.addSnapshotSerializer = jestsnapshot.plugins.addSerializer

Expect.assertions = assertions
Expect.hasAssertions = hasAssertions
Expect.getState = getState
Expect.setState = setState
Expect.extractExpectedAssertionsErrors = default

local jestsnapshot2 = require(script.Parent:WaitForChild("jest-snapshot"))
setMatchers(
	{
		toMatchSnapshot = jestsnapshot2.toMatchSnapshot,
		toThrowErrorMatchingSnapshot = jestsnapshot2.toThrowErrorMatchingSnapshot
	},
	false,
	Expect
)

setmetatable(Expect, { __call = expect_ })

return Expect