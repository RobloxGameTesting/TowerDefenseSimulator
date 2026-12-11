local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local err = luaupolyfill.Error
local number = luaupolyfill.Number
local object = luaupolyfill.Object
local instanceof = luaupolyfill.instanceof

require(script.Parent.Parent:WaitForChild("luau-regexp"))

local jestgettype = require(script.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType
local isPrimitive = jestgettype.isPrimitive

local jestmatcherutils = require(script.Parent.Parent:WaitForChild("jest-matcher-utils"))
local DIM_COLOR = jestmatcherutils.DIM_COLOR
local EXPECTED_COLOR = jestmatcherutils.EXPECTED_COLOR

local RECEIVED_COLOR = jestmatcherutils.RECEIVED_COLOR
local SUGGEST_TO_CONTAIN_EQUAL = jestmatcherutils.SUGGEST_TO_CONTAIN_EQUAL
local ensureExpectedIsNonNegativeInteger = jestmatcherutils.ensureExpectedIsNonNegativeInteger
local ensureNoExpected = jestmatcherutils.ensureNoExpected
local ensureNumbers = jestmatcherutils.ensureNumbers
local getLabelPrinter = jestmatcherutils.getLabelPrinter
local matcherErrorMessage = jestmatcherutils.matcherErrorMessage
local matcherHint = jestmatcherutils.matcherHint
local printDiffOrStringify = jestmatcherutils.printDiffOrStringify
local printExpected = jestmatcherutils.printExpected
local printReceived = jestmatcherutils.printReceived
local printWithType = jestmatcherutils.printWithType
local stringify = jestmatcherutils.stringify

local jasmineUtils = require(script.Parent:WaitForChild("jasmineUtils"))
local equals = jasmineUtils.equals

local Print = require(script.Parent:WaitForChild("print"))
local printCloseTo = Print.printCloseTo
local printExpectedConstructorName = Print.printExpectedConstructorName
local printExpectedConstructorNameNot = Print.printExpectedConstructorNameNot
local printReceivedArrayContainExpectedItem = Print.printReceivedArrayContainExpectedItem
local printReceivedConstructorName = Print.printReceivedConstructorName
local printReceivedConstructorNameNot = Print.printReceivedConstructorNameNot
local printReceivedStringContainExpectedResult = Print.printReceivedStringContainExpectedResult
local printReceivedStringContainExpectedSubstring = Print.printReceivedStringContainExpectedSubstring

require(script.Parent:WaitForChild("types"))

local utils = require(script.Parent:WaitForChild("utils"))

local getObjectSubset = utils.getObjectSubset
local getPath = utils.getPath
local iterableEquality = utils.iterableEquality
local pathAsArray = utils.pathAsArray

local subsetEquality = utils.subsetEquality
local typeEquality = utils.typeEquality

local jestrobloxshared = require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))
local instanceSubsetEquality = jestrobloxshared.RobloxInstance.instanceSubsetEquality
local getInstanceSubset = jestrobloxshared.RobloxInstance.getInstanceSubset

local function isExpand(expand: boolean?) -- 6 equivalent calls inferred from this helper
	return expand and true or false
end

local v = { typeEquality }

local function toBeNan(p, p2, p3: nil)
	local v2 = { isNot = p.isNot, promise = p.promise }

	ensureNoExpected(p3, "toBeNan", v2)

	return {
		message = function()
			return matcherHint("toBeNan", nil, "", v2) .. "\n\n" .. string.format("Received: %s", printReceived(p2))
		end,
		pass = number.isNaN(p2)
	}
end

local function toBeNil(p, p2, p3: nil)
	local v2 = { isNot = p.isNot, promise = p.promise }

	ensureNoExpected(p3, "toBeNil", v2)

	return {
		message = function()
			return matcherHint("toBeNil", nil, "", v2) .. "\n\n" .. string.format("Received: %s", printReceived(p2))
		end,
		pass = p2 == nil
	}
end

local Matchers = {}

function Matchers.toBe(data, actual, expected)
	local v2 = { comment = "Object.is equality", isNot = data.isNot, promise = data.promise }

	local pass = object.is(actual, expected)
	local message

	if pass then
		message = function()
			return matcherHint("toBe", nil, nil, v2) .. "\n\n" .. string.format("Expected: never %s", printExpected(expected))
		end
	else
		message = function()
			local v3 = equals(actual, expected, { iterableEquality }) and "toEqual" or nil

			local v4 = matcherHint("toBe", nil, nil, v2) .. "\n\n"

			if v3 ~= nil then
				v4 ..= DIM_COLOR(string.format(
					"If it should pass with deep equality, replace \"%s\" with \"%s\"",
					"toBe",
					v3
				)) .. "\n\n"
			end

			return v4 .. printDiffOrStringify(expected, actual, "Expected", "Received", isExpand(data.expand)) -- inferred equivalent call
		end
	end

	return {
		actual = actual,
		expected = expected,
		message = message,
		name = "toBe",
		pass = pass
	}
end

function Matchers.toBeCloseTo(p, value: number, value2: number, p2: number)
	local secondArgument

	if p2 then
		secondArgument = "precision"
	else
		p2 = 2
	end

	local isNot = p.isNot
	local v2 = {
		isNot = isNot,
		promise = p.promise,
		secondArgument = secondArgument,
		secondArgumentColor = function(p3: string)
			return p3
		end
	}

	if typeof(value2) ~= "number" then
		error(err(matcherErrorMessage(
			matcherHint("toBeCloseTo", nil, nil, v2),
			string.format("%s value must be a number", EXPECTED_COLOR("expected")),
			printWithType("Expected", value2, printExpected)
		)))
	end

	if typeof(value) ~= "number" then
		error(err(matcherErrorMessage(
			matcherHint("toBeCloseTo", nil, nil, v2),
			string.format("%s value must be a number", RECEIVED_COLOR("received")),
			printWithType("Received", value, printReceived)
		)))
	end

	local flag, v3, v4

	if value == 1e999 and value2 == 1e999 or value == -1e999 and value2 == -1e999 then
		flag = true
		v3 = 0
		v4 = 0
	else
		v4 = 10 ^ (-p2) / 2
		v3 = math.abs(value2 - value)
		flag = v3 < v4
	end

	local message

	if flag then
		message = function()
			local v5 = matcherHint("toBeCloseTo", nil, nil, v2) .. "\n\n" .. string.format("Expected: never %s\n", printExpected(value2))

			if v3 == 0 then
				return v5
			end

			return v5 .. string.format("Received:       %s\n", printReceived(value)) .. "\n" .. printCloseTo(v3, v4, p2, isNot)
		end
	else
		message = function()
			return matcherHint("toBeCloseTo", nil, nil, v2) .. "\n\n" .. string.format("Expected: %s\n", printExpected(value2)) .. string.format("Received: %s\n", printReceived(value)) .. "\n" .. printCloseTo(v3, v4, p2, isNot)
		end
	end

	return { message = message, pass = flag }
end

function Matchers.toBeDefined(p, p2, p3: nil)
	local v2 = { isNot = p.isNot, promise = p.promise }

	ensureNoExpected(p3, "toBeDefined", v2)

	return {
		message = function()
			return matcherHint("toBeDefined", nil, "", v2) .. "\n\n" .. string.format("Received: %s", printReceived(p2))
		end,
		pass = p2 ~= nil
	}
end

function Matchers.toBeFalsy(p, p2, p3: nil)
	local v2 = { isNot = p.isNot, promise = p.promise }

	ensureNoExpected(p3, "toBeFalsy", v2)

	return {
		message = function()
			return matcherHint("toBeFalsy", nil, "", v2) .. "\n\n" .. string.format("Received: %s", printReceived(p2))
		end,
		pass = not p2
	}
end

function Matchers.toBeGreaterThan(p, p2: number, p3: number)
	local isNot = p.isNot
	local v2 = { isNot = isNot, promise = p.promise }

	ensureNumbers(p2, p3, "toBeGreaterThan", v2)

	return {
		message = function()
			return matcherHint("toBeGreaterThan", nil, nil, v2) .. "\n\n" .. string.format(
				"Expected:%s > %s\n",
				isNot and " never" or "",
				printExpected(p3)
			) .. string.format("Received:%s   %s", isNot and "      " or "", printReceived(p2))
		end,
		pass = p3 < p2
	}
end

function Matchers.toBeGreaterThanOrEqual(p, p2: number, p3: number)
	local isNot = p.isNot
	local v2 = { isNot = isNot, promise = p.promise }

	ensureNumbers(p2, p3, "toBeGreaterThanOrEqual", v2)

	return {
		message = function()
			return matcherHint("toBeGreaterThanOrEqual", nil, nil, v2) .. "\n\n" .. string.format(
				"Expected:%s >= %s\n",
				isNot and " never" or "",
				printExpected(p3)
			) .. string.format("Received:%s    %s", isNot and "      " or "", printReceived(p2))
		end,
		pass = p3 <= p2
	}
end

function Matchers.toBeInstanceOf(p, p2, p3)
	local v2 = { isNot = p.isNot, promise = p.promise }

	if typeof(p3) ~= "table" then
		error(err(matcherErrorMessage(
			matcherHint("toBeInstanceOf", nil, nil, v2),
			string.format("%s value must be a prototype class", EXPECTED_COLOR("expected")),
			printWithType("Expected", p3, printExpected)
		)))
	end

	local pass = instanceof(p2, p3)
	local __index

	if typeof((getmetatable(p2))) == "table" and typeof(getmetatable(p2).__index) == "table" then
		__index = getmetatable(p2).__index
	else
		__index = nil
	end

	local message

	if pass then
		message = function()
			local v3 = matcherHint("toBeInstanceOf", nil, nil, v2) .. "\n\n" .. printExpectedConstructorNameNot("Expected constructor", p3)

			if __index and __index ~= p3 then
				return v3 .. printReceivedConstructorNameNot("Received constructor", __index, p3)
			end

			return v3
		end
	else
		message = function()
			local v3 = matcherHint("toBeInstanceOf", nil, nil, v2) .. "\n\n" .. printExpectedConstructorName("Expected constructor", p3)

			if isPrimitive(p2) or __index == nil then
				return v3 .. string.format("\nReceived value has no prototype\nReceived value: %s", printReceived(p2))
			end

			return v3 .. printReceivedConstructorName("Received constructor", __index)
		end
	end

	return { message = message, pass = pass }
end

function Matchers.toBeLessThan(p, p2: number, p3: number)
	local isNot = p.isNot
	local v2 = { isNot = isNot, promise = p.promise }

	ensureNumbers(p2, p3, "toBeLessThan", v2)

	return {
		message = function()
			return matcherHint("toBeLessThan", nil, nil, v2) .. "\n\n" .. string.format(
				"Expected:%s < %s\n",
				isNot and " never" or "",
				printExpected(p3)
			) .. string.format("Received:%s   %s", isNot and "      " or "", printReceived(p2))
		end,
		pass = p2 < p3
	}
end

function Matchers.toBeLessThanOrEqual(p, p2: number, p3: number)
	local isNot = p.isNot
	local v2 = { isNot = isNot, promise = p.promise }

	ensureNumbers(p2, p3, "toBeLessThanOrEqual", v2)

	return {
		message = function()
			return matcherHint("toBeLessThanOrEqual", nil, nil, v2) .. "\n\n" .. string.format(
				"Expected:%s <= %s\n",
				isNot and " never" or "",
				printExpected(p3)
			) .. string.format("Received:%s    %s", isNot and "      " or "", printReceived(p2))
		end,
		pass = p2 <= p3
	}
end

Matchers.toBeNan = toBeNan
Matchers.toBeNaN = toBeNan
Matchers.toBeNil = toBeNil
Matchers.toBeNull = toBeNil

function Matchers.toBeTruthy(p, p2, p3: nil)
	local v2 = { isNot = p.isNot, promise = p.promise }

	ensureNoExpected(p3, "toBeTruthy", v2)

	return {
		message = function()
			return matcherHint("toBeTruthy", nil, "", v2) .. "\n\n" .. string.format("Received: %s", printReceived(p2))
		end,
		pass = p2 and true or false
	}
end

function Matchers.toBeUndefined(p, p2, p3: nil)
	local v2 = { isNot = p.isNot, promise = p.promise }

	ensureNoExpected(p3, "toBeUndefined", v2)

	return {
		message = function()
			return matcherHint("toBeUndefined", nil, "", v2) .. "\n\n" .. string.format("Received: %s", printReceived(p2))
		end,
		pass = p2 == nil
	}
end

function Matchers.toContain(p, value, value2)
	local isNot = p.isNot
	local v2 = { comment = "string.find or table.find", isNot = isNot, promise = p.promise }

	if value == nil then
		error(err(matcherErrorMessage(
			matcherHint("toContain", nil, nil, v2),
			string.format("%s value must not be nil", RECEIVED_COLOR("received")),
			printWithType("Received", value, printReceived)
		)))
	end

	if typeof(value) == "string" then
		local formatted = ("%s value must be a string if %s value is a string"):format(
			EXPECTED_COLOR("expected"),
			RECEIVED_COLOR("received")
		)

		if typeof(value2) ~= "string" then
			error(err.new(matcherErrorMessage(
				matcherHint("toContain", value, tostring(value2), v2),
				formatted,
				tostring(printWithType("Expected", value2, printExpected)) .. "\n" .. tostring(printWithType("Received", value, printReceived))
			)))
		end

		local v3 = value:find(tostring(value2), 1, true)

		return {
			message = function()
				local v4 = string.format("Expected %s", typeof(value2) == "string" and "substring" or "value")

				local labelPrinter = getLabelPrinter(v4, "Received string")

				return matcherHint("toContain", nil, nil, v2) .. "\n\n" .. string.format(
					"%s%s%s\n",
					labelPrinter(v4),
					isNot and "never " or "",
					printExpected(value2)
				) .. string.format(
					"%s%s%s",
					labelPrinter("Received string"),
					isNot and "      " or "",
					isNot and printReceivedStringContainExpectedSubstring(value, v3, #tostring(value2)) or printReceived(value)
				)
			end,
			pass = v3 ~= nil
		}
	else
		local v3 = array.from(value)
		local index = table.find(v3, value2)

		return {
			message = function()
				local v4 = string.format("Received %s", getType(value))
				local labelPrinter = getLabelPrinter("Expected value", v4)

				local v5 = matcherHint("toContain", nil, nil, v2) .. "\n\n" .. string.format(
					"%s%s%s\n",
					labelPrinter("Expected value"),
					isNot and "never " or "",
					printExpected(value2)
				) .. string.format("%s%s", labelPrinter(v4), isNot and "      " or "")
				local v6

				if isNot and array.isArray(value) then
					v6 = v5 .. printReceivedArrayContainExpectedItem(value, index)
				else
					v6 = v5 .. printReceived(value)
				end

				if not isNot and array.findIndex(value, function(p2)
					return equals(p2, value2, { iterableEquality })
				end) ~= -1 then
					return v6 .. string.format("\n\n%s", SUGGEST_TO_CONTAIN_EQUAL)
				end

				return v6
			end,
			pass = index ~= nil
		}
	end
end

function Matchers.toContainEqual(p, p2, p3)
	local isNot = p.isNot
	local v2 = { comment = "deep equality", isNot = isNot, promise = p.promise }

	if p2 == nil then
		error(err(matcherErrorMessage(
			matcherHint("toContainEqual", nil, nil, v2),
			string.format("%s value must not be nil", RECEIVED_COLOR("received")),
			printWithType("Received", p2, printReceived)
		)))
	end

	local index = array.findIndex(array.from(p2), function(p4)
		return equals(p4, p3, { iterableEquality })
	end)

	return {
		message = function()
			local v3 = string.format("Received %s", getType(p2))
			local labelPrinter = getLabelPrinter("Expected value", v3)

			local v4 = matcherHint("toContainEqual", nil, nil, v2) .. "\n\n" .. string.format(
				"%s%s%s\n",
				labelPrinter("Expected value"),
				isNot and "never " or "",
				printExpected(p3)
			) .. string.format("%s%s", labelPrinter(v3), isNot and "      " or "")

			if isNot and array.isArray(p2) then
				return v4 .. printReceivedArrayContainExpectedItem(p2, index)
			end

			return v4 .. printReceived(p2)
		end,
		pass = index ~= -1
	}
end

function Matchers.toEqual(data, actual, expected)
	local v2 = { comment = "deep equality", isNot = data.isNot, promise = data.promise }

	local pass = equals(actual, expected, { iterableEquality })
	local message

	if pass then
		message = function()
			local v3 = matcherHint("toEqual", nil, nil, v2) .. "\n\n" .. string.format(
				"Expected: never %s\n",
				printExpected(expected)
			)

			if stringify(expected) ~= stringify(actual) then
				return v3 .. string.format("Received:       %s", printReceived(actual))
			end

			return v3
		end
	else
		message = function()
			return matcherHint("toEqual", nil, nil, v2) .. "\n\n" .. printDiffOrStringify(
				expected,
				actual,
				"Expected",
				"Received",
				isExpand(data.expand) -- inferred equivalent call
			)
		end
	end

	return {
		actual = actual,
		expected = expected,
		message = message,
		name = "toEqual",
		pass = pass
	}
end

function Matchers.toHaveLength(p, value, p2: number)
	local isNot = p.isNot
	local v2 = { isNot = isNot, promise = p.promise }
	local v3

	if typeof(value) == "table" then
		v3 = typeof(value.length) == "number"
	else
		v3 = false
	end

	if not array.isArray(value) and typeof(value) ~= "string" and not v3 then
		error(err(matcherErrorMessage(
			matcherHint("toHaveLength", nil, nil, v2),
			string.format(
				"%s value must have a length property whose value must be a number",
				RECEIVED_COLOR("received")
			),
			printWithType("Received", value, printReceived)
		)))
	end

	ensureExpectedIsNonNegativeInteger(p2, "toHaveLength", v2)
	local v4, pass

	if value.length == nil then
		v4 = #value
		pass = v4 == p2
	else
		v4 = value.length
		pass = v4 == p2
	end

	return {
		message = function()
			local v5 = string.format("Received %s", getType(value))
			local labelPrinter = getLabelPrinter("Expected length", "Received length", v5)

			local v6 = matcherHint("toHaveLength", nil, nil, v2) .. "\n\n" .. string.format(
				"%s%s%s\n",
				labelPrinter("Expected length"),
				isNot and "never " or "",
				printExpected(p2)
			)

			if not isNot then
				v6 ..= string.format("%s%s\n", labelPrinter("Received length"), printReceived(v4))
			end

			return v6 .. string.format("%s%s%s", labelPrinter(v5), isNot and "      " or "", printReceived(value))
		end,
		pass = pass
	}
end

function Matchers.toHaveProperty(data, p, value, p2)
	local v2 = p2 ~= nil
	local v3 = {
		isNot = data.isNot,
		promise = data.promise,
		secondArgument = v2 and "value" or ""
	}

	if p == nil then
		error(err(matcherErrorMessage(
			matcherHint("toHaveProperty", nil, "path", v3),
			string.format("%s value must not be nil", RECEIVED_COLOR("received")),
			printWithType("Received", nil, printReceived)
		)))
	end

	local kind = getType(value)

	if kind ~= "string" and kind ~= "table" then
		error(err(matcherErrorMessage(
			matcherHint("toHaveProperty", nil, "path", v3),
			string.format("%s path must be a string or array", EXPECTED_COLOR("expected")),
			printWithType("Expected", value, printExpected)
		)))
	end

	local v4

	if typeof(value) == "string" then
		v4 = #pathAsArray(value)
	else
		v4 = #value
	end

	if kind == "table" and v4 == 0 then
		error(err(matcherErrorMessage(
			matcherHint("toHaveProperty", nil, "path", v3),
			string.format("%s path must not be an empty array", EXPECTED_COLOR("expected")),
			printWithType("Expected", value, printExpected)
		)))
	end

	local path = getPath(p, value)
	local v5 = path.lastTraversedObject
	local hasEndProp = path.hasEndProp
	local traversedPath = path.traversedPath
	local v6 = #traversedPath == v4

	if v6 then
		v5 = path.value
	end

	local pass

	if v2 then
		pass = equals(path.value, p2, { iterableEquality })
	else
		pass = hasEndProp and true or false
	end

	local message

	if pass then
		message = function()
			local v7 = matcherHint("toHaveProperty", nil, "path", v3) .. "\n\n"

			if not v2 then
				return v7 .. string.format("Expected path: never %s\n\n", printExpected(value)) .. string.format("Received value: %s", printReceived(v5))
			end

			local v8 = v7 .. string.format("Expected path: %s\n\n", printExpected(value)) .. string.format("Expected value: never %s", printExpected(p2))

			if stringify(p2) == stringify(v5) then
				return v8
			end

			return v8 .. string.format("\nReceived value:       %s", printReceived(v5))
		end
	else
		message = function()
			local v7 = matcherHint("toHaveProperty", nil, "path", v3) .. "\n\n" .. string.format("Expected path: %s\n", printExpected(value))

			if v6 then
				return v7 .. "\n" .. printDiffOrStringify(
					p2,
					v5,
					"Expected value",
					"Received value",
					isExpand(data.expand) -- inferred equivalent call
				)
			end

			local v8 = v7 .. "Received path: "
			local v9

			if kind == "table" or #traversedPath == 0 then
				v9 = v8 .. string.format("%s\n\n", printReceived(traversedPath))
			else
				v9 = v8 .. string.format("%s\n\n", printReceived(table.concat(traversedPath, ".")))
			end

			if v2 then
				v9 ..= string.format("Expected value: %s\n", printExpected(p2))
			end

			return v9 .. string.format("Received value: %s", printReceived(v5))
		end
	end

	return { message = message, pass = pass }
end

function Matchers.toMatch(p, value: string, value2)
	local v2 = { isNot = p.isNot, promise = p.promise }

	if typeof(value) ~= "string" then
		error(err(matcherErrorMessage(
			matcherHint("toMatch", nil, nil, v2),
			string.format("%s value must be a string", RECEIVED_COLOR("received")),
			printWithType("Received", value, printReceived)
		)))
	end

	if typeof(value2) ~= "string" and getType(value2) ~= "regexp" then
		error(err(matcherErrorMessage(
			matcherHint("toMatch", nil, nil, v2),
			string.format("%s value must be a string or regular expression", EXPECTED_COLOR("expected")),
			printWithType("Expected", value2, printExpected)
		)))
	end

	local pass

	if typeof(value2) == "string" then
		value2 = string.gsub(value2, "\27%[", "\27%%[")
		pass = value:find(value2) ~= nil
	else
		pass = value2:test(value)
	end

	local message

	if pass then
		message = function()
			local v3 = matcherHint("toMatch", nil, nil, v2) .. "\n\n" .. string.format(
				"Expected pattern: never %s\n",
				printExpected(value2)
			)

			if typeof(value2) == "string" then
				return v3 .. string.format(
					"Received string:        %s",
					printReceivedStringContainExpectedSubstring(value, value:find(value2), #value2)
				)
			end

			return v3 .. string.format(
				"Received string:        %s",
				printReceivedStringContainExpectedResult(value, value2:exec(value))
			)
		end
	else
		message = function()
			local labelPrinter = getLabelPrinter("Expected pattern", "Received string")

			return matcherHint("toMatch", nil, nil, v2) .. "\n\n" .. string.format(
				"%s%s\n",
				labelPrinter("Expected pattern"),
				printExpected(value2)
			) .. string.format("%s%s", labelPrinter("Received string"), printReceived(value))
		end
	end

	return { message = message, pass = pass }
end

function Matchers.toMatchObject(data, p, p2)
	local v2 = { isNot = data.isNot, promise = data.promise }

	if typeof(p) ~= "table" or p == nil then
		error(err(matcherErrorMessage(
			matcherHint("toMatchObject", nil, nil, v2),
			string.format("%s value must be a non-nil object", RECEIVED_COLOR("received")),
			printWithType("Received", p, printReceived)
		)))
	end

	if typeof(p2) ~= "table" or p2 == nil then
		error(err(matcherErrorMessage(
			matcherHint("toMatchObject", nil, nil, v2),
			string.format("%s value must be a non-nil object", EXPECTED_COLOR("expected")),
			printWithType("Expected", p2, printExpected)
		)))
	end

	local pass = equals(p, p2, { iterableEquality, subsetEquality })
	local message

	if pass then
		message = function()
			local v3 = matcherHint("toMatchObject", nil, nil, v2) .. "\n\n" .. string.format("Expected: never %s", printExpected(p2))

			if stringify(p2) == stringify(p) then
				return v3
			end

			return v3 .. string.format("\nReceived:       %s", printReceived(p))
		end
	else
		message = function()
			return matcherHint("toMatchObject", nil, nil, v2) .. "\n\n" .. printDiffOrStringify(
				p2,
				getObjectSubset(p, p2),
				"Expected",
				"Received",
				isExpand(data.expand) -- inferred equivalent call
			)
		end
	end

	return { message = message, pass = pass }
end

function Matchers.toStrictEqual(data, actual, expected)
	local v2 = { comment = "deep equality", isNot = data.isNot, promise = data.promise }

	local pass = equals(actual, expected, v, true)
	local message

	if pass then
		message = function()
			local v3 = matcherHint("toStrictEqual", nil, nil, v2) .. "\n\n" .. string.format("Expected: not %s\n", printExpected(expected))

			if stringify(expected) ~= stringify(actual) then
				return v3 .. string.format("Received:     %s", printReceived(actual))
			end

			return v3
		end
	else
		message = function()
			return matcherHint("toStrictEqual", nil, nil, v2) .. "\n\n" .. printDiffOrStringify(
				expected,
				actual,
				"Expected",
				"Received",
				isExpand(data.expand) -- inferred equivalent call
			)
		end
	end

	return {
		actual = actual,
		expected = expected,
		message = message,
		name = "toStrictEqual",
		pass = pass
	}
end

function Matchers.toMatchInstance(data, p, p2)
	local v2 = { isNot = data.isNot, promise = data.promise }

	if getType(p) ~= "Instance" or p == nil then
		error(err(matcherErrorMessage(
			matcherHint("toMatchInstance", nil, nil, v2),
			string.format("%s value must be a Roblox Instance", RECEIVED_COLOR("received")),
			printWithType("Received", p, printReceived)
		)))
	end

	if typeof(p2) ~= "table" or p2 == nil then
		error(err(matcherErrorMessage(
			matcherHint("toMatchInstance", nil, nil, v2),
			string.format("%s value must be a table", EXPECTED_COLOR("expected")),
			printWithType("Expected", p2, printExpected)
		)))
	end

	local pass = equals(p, p2, { instanceSubsetEquality })
	local fn

	if pass then
		fn = function()
			local v3 = matcherHint("toMatchInstance", nil, nil, v2) .. "\n\n" .. string.format("Expected: never %s", printExpected(p2))

			if stringify(p2) == stringify(p) then
				return v3
			end

			return v3 .. string.format("\nReceived:       %s", printReceived(p))
		end
	else
		local instanceSubset, v3 = getInstanceSubset(p, p2)
		fn = function()
			return matcherHint("toMatchInstance", nil, nil, v2) .. "\n\n" .. printDiffOrStringify(
				v3,
				instanceSubset,
				"Expected",
				"Received",
				isExpand(data.expand) -- inferred equivalent call
			)
		end
	end

	return { message = fn, pass = pass }
end

return Matchers