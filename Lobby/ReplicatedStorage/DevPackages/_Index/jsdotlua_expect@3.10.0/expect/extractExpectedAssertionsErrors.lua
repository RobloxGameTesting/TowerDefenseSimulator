local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean
local err = luaupolyfill.Error
local object = luaupolyfill.Object

local jestmatcherutils = require(script.Parent.Parent:WaitForChild("jest-matcher-utils"))
local EXPECTED_COLOR = jestmatcherutils.EXPECTED_COLOR
local RECEIVED_COLOR = jestmatcherutils.RECEIVED_COLOR
local matcherHint = jestmatcherutils.matcherHint
local pluralize = jestmatcherutils.pluralize
local jestMatchersObject = require(script.Parent:WaitForChild("jestMatchersObject"))
local getState = jestMatchersObject.getState
local setState = jestMatchersObject.setState
require(script.Parent:WaitForChild("types"))

local function resetAssertionsLocalState() -- 1 equivalent call inferred from this helper
	setState({
		assertionCalls = 0,
		expectedAssertionsNumber = object.None,
		isExpectingAssertions = false
	})
end

local function extractExpectedAssertionsErrors()
	local expectedAssertionsErrors = {}

	local state = getState()

	local assertionCalls = state.assertionCalls
	local expectedAssertionsNumber = state.expectedAssertionsNumber
	local expectedAssertionsNumberError = state.expectedAssertionsNumberError
	local isExpectingAssertions = state.isExpectingAssertions
	local isExpectingAssertionsError = state.isExpectingAssertionsError
	resetAssertionsLocalState() -- inferred equivalent call

	if typeof(expectedAssertionsNumber) == "number" and assertionCalls ~= expectedAssertionsNumber then
		local v = EXPECTED_COLOR(pluralize("assertion", expectedAssertionsNumber))
		expectedAssertionsNumberError.message = matcherHint(".assertions", "", tostring(expectedAssertionsNumber), {
			isDirectExpectCall = true
		}) .. "\n\n" .. ("Expected %s to be called but received "):format((tostring(v))) .. tostring(RECEIVED_COLOR(pluralize(
			"assertion call",
			boolean.toJSBoolean(assertionCalls) and assertionCalls or 0
		))) .. "."

		if typeof(err.__recalculateStacktrace) == "function" then
			err.__recalculateStacktrace(expectedAssertionsNumberError)
		end

		table.insert(expectedAssertionsErrors, {
			actual = tostring(assertionCalls),
			error = expectedAssertionsNumberError,
			expected = tostring(expectedAssertionsNumber)
		})
	end

	if not isExpectingAssertions or assertionCalls ~= 0 then
		return expectedAssertionsErrors
	end

	local v = EXPECTED_COLOR("at least one assertion")
	local v2 = RECEIVED_COLOR("received none")
	isExpectingAssertionsError.message = tostring(matcherHint(".hasAssertions", "", "", {
		isDirectExpectCall = true
	})) .. "\n\n" .. ("Expected %s to be called but %s."):format(tostring(v), (tostring(v2)))

	if typeof(err.__recalculateStacktrace) == "function" then
		err.__recalculateStacktrace(isExpectingAssertionsError)
	end

	table.insert(expectedAssertionsErrors, {
		actual = "none",
		error = isExpectingAssertionsError,
		expected = "at least one"
	})

	return expectedAssertionsErrors
end

return { default = extractExpectedAssertionsErrors }