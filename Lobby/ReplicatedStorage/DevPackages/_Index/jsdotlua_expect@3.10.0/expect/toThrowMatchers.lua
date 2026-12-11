local jestgettype = require(script.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType

local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local instanceof = luaupolyfill.instanceof
local err = luaupolyfill.Error

require(script.Parent.Parent:WaitForChild("luau-regexp"))

local jestmatcherutils = require(script.Parent.Parent:WaitForChild("jest-matcher-utils"))
local EXPECTED_COLOR = jestmatcherutils.EXPECTED_COLOR
local RECEIVED_COLOR = jestmatcherutils.RECEIVED_COLOR
local matcherErrorMessage = jestmatcherutils.matcherErrorMessage
local matcherHint = jestmatcherutils.matcherHint
local printDiffOrStringify = jestmatcherutils.printDiffOrStringify
local printExpected = jestmatcherutils.printExpected
local printReceived = jestmatcherutils.printReceived
local printWithType = jestmatcherutils.printWithType
local stringify = jestmatcherutils.stringify

local jestmessageutil = require(script.Parent.Parent:WaitForChild("jest-message-util"))
local formatStackTrace = jestmessageutil.formatStackTrace

local Print = require(script.Parent:WaitForChild("print"))
local printExpectedConstructorName = Print.printExpectedConstructorName
local printExpectedConstructorNameNot = Print.printExpectedConstructorNameNot
local printReceivedConstructorName = Print.printReceivedConstructorName
local printReceivedConstructorNameNot = Print.printReceivedConstructorNameNot
local printReceivedStringContainExpectedResult = Print.printReceivedStringContainExpectedResult
local printReceivedStringContainExpectedSubstring = Print.printReceivedStringContainExpectedSubstring

require(script.Parent:WaitForChild("types"))

local utils = require(script.Parent:WaitForChild("utils"))
local isError = utils.isError

local toThrowExpectedRegExp
local toThrowExpectedAsymmetric
local toThrowExpectedObject
local toThrowExpectedClass
local toThrowExpectedString
local toThrow
local formatExpected
local formatReceived
local formatStack

local function getThrown(data)
	local hasMessage

	if data == nil then
		hasMessage = false
	else
		hasMessage = typeof(data.message) == "string" or typeof(data.message) == "table"
	end

	if hasMessage and typeof(data.name) == "string" and typeof(data.stack) == "string" then
		return { hasMessage = hasMessage, isError = true, message = data.message, value = data }
	end

	if hasMessage then
		return { hasMessage = hasMessage, isError = false, message = data.message, value = data }
	end

	return { hasMessage = hasMessage, isError = false, message = tostring(data), value = data }
end

local function createMatcher(p: string, flag: boolean?) -- 2 equivalent calls inferred from this helper
	return function(p2, callback, value)
		local v = { isNot = p2.isNot, promise = p2.promise }

		local v2 = nil

		if flag and isError(callback) then
			v2 = getThrown(callback)
		elseif
			typeof(callback) == "function"
			or typeof(callback) == "table" and getmetatable(callback) and getmetatable(callback).__call
		then
			local function getTopStackEntry(value2) -- 2 equivalent calls inferred from this helper
				return string.match(value2, "[^\n]+")
			end

			local function diffStack(traceback, value2)
				local topStackEntry = getTopStackEntry(traceback) -- inferred equivalent call
				local v3 = ""
				local v4 = ""

				for k in string.gmatch(value2, "[^\n]+") do
					if k == topStackEntry then
						return v3
					end

					v3 = v4
					v4 ..= "\n" .. k
				end

				return nil
			end

			local traceback = nil
			local success, result = xpcall(function()
				traceback = debug.traceback(nil, 2)
				callback()
			end, function(value2)
				if value2 == nil then
					value2 = "nil"
				elseif getType(value2) == "error" or typeof(value2) == "table" and value2.message then
					if value2.stack == nil then
						value2.stack = diffStack(traceback, debug.traceback())
						return value2
					end

					if not value2.stack:find("ThrowMatchers%-test%.js") then
						value2.stack = diffStack(traceback, value2.stack)
					end

					return value2
				elseif typeof(value2) == "string" then
					local _, _, v3 = value2:find("[%S+\\.]+:[0-9]+:%s(.*)")

					if v3 ~= nil then
						value2 = v3
					end
				elseif typeof(value2) == "table" then
					value2 = stringify(value2)
				end

				local v3 = err.new(value2)

				err.__captureStackTrace(v3, 3)
				local _, v4 = string.find(v3.stack, getTopStackEntry(v3.stack), 1, true) -- inferred equivalent call

				v3.stack = string.sub(v3.stack, v4 + 1 + 1)
				v3.stack = diffStack(traceback, v3.stack)
				v3["$$robloxInternalJestError"] = true

				return v3
			end)

			if not success then
				v2 = getThrown(result)
			end
		elseif not flag then
			local v3 = value == nil and "" or "expected"

			error(err(matcherErrorMessage(
				matcherHint(p, nil, v3, v),
				RECEIVED_COLOR("received") .. " value must be a function",
				printWithType("Received", callback, printReceived)
			)))
		end

		if value == nil then
			return toThrow(p, v, v2)
		end

		if typeof(value) == "table" and typeof(value.asymmetricMatch) == "function" then
			return toThrowExpectedAsymmetric(p, v, v2, value)
		end

		if typeof(value) == "string" then
			return toThrowExpectedString(p, v, v2, value)
		end

		if getType(value) == "regexp" then
			return toThrowExpectedRegExp(p, v, v2, value)
		end

		if typeof(value) == "table" and typeof(value.test) == "function" and typeof(value.exec) == "function" then
			return toThrowExpectedRegExp(p, v, v2, value)
		end

		if typeof(value) == "table" and not value.message then
			return toThrowExpectedClass(p, v, v2, value)
		end

		if typeof(value) == "table" then
			return toThrowExpectedObject(p, v, v2, value)
		end

		error(err(matcherErrorMessage(
			matcherHint(p, nil, nil, v),
			EXPECTED_COLOR("expected") .. " value must be a string or regular expression or class or error",
			printWithType("Expected", value, printExpected)
		)))
	end
end

local matchers = {
	toThrow = createMatcher("toThrow"), -- inferred equivalent call
	toThrowError = createMatcher("toThrowError") -- inferred equivalent call
}

toThrowExpectedRegExp = function(p: string, p2, data, object)
	local pass

	if data == nil then
		pass = false
	else
		pass = object:test(data.message)
	end

	local fn

	if pass then
		assert(data ~= nil)

		fn = function()
			local v = matcherHint(p, nil, nil, p2) .. "\n\n" .. formatExpected("Expected pattern: never ", object)

			if data == nil or not data.hasMessage or data.value["$$robloxInternalJestError"] then
				return v .. formatReceived("Received value:         ", data, "message") .. formatStack(data)
			end

			return v .. formatReceived("Received message:       ", data, "message", object) .. formatStack(data)
		end
	else
		fn = function()
			local v = matcherHint(p, nil, nil, p2) .. "\n\n" .. formatExpected("Expected pattern: ", object)

			if data == nil then
				return v .. "\nReceived function never threw"
			end

			if data.hasMessage and not data.value["$$robloxInternalJestError"] then
				return v .. formatReceived("Received message: ", data, "message") .. formatStack(data)
			end

			return v .. formatReceived("Received value:   ", data, "message") .. formatStack(data)
		end
	end

	return { message = fn, pass = pass }
end

toThrowExpectedAsymmetric = function(p: string, p2, p3, object)
	local pass

	if p3 == nil then
		pass = false
	else
		pass = object:asymmetricMatch(p3.value)
	end

	local fn

	if pass then
		assert(p3 ~= nil)

		fn = function()
			local v = matcherHint(p, nil, nil, p2) .. "\n\n" .. formatExpected(
				"Expected asymmetric matcher: never ",
				object
			) .. "\n"

			if p3 == nil or not p3.hasMessage or p3.value["$$robloxInternalJestError"] then
				return v .. formatReceived("Thrown value: ", p3, "message") .. formatStack(p3)
			end

			return v .. formatReceived("Received name:    ", p3, "name") .. formatReceived("Received message: ", p3, "message") .. formatStack(p3)
		end
	else
		fn = function()
			local v = matcherHint(p, nil, nil, p2) .. "\n\n" .. formatExpected("Expected asymmetric matcher: ", object) .. "\n"

			if p3 == nil then
				return v .. "Received function never threw"
			end

			if p3.hasMessage and not p3.value["$$robloxInternalJestError"] then
				return v .. formatReceived("Received name:    ", p3, "name") .. formatReceived("Received message: ", p3, "message") .. formatStack(p3)
			end

			return v .. formatReceived("Thrown value: ", p3, "message") .. formatStack(p3)
		end
	end

	return { message = fn, pass = pass }
end

toThrowExpectedObject = function(p: string, p2, data, value)
	local pass

	if data == nil then
		pass = false
	else
		pass = data.message == value.message
	end

	local fn

	if pass then
		assert(data ~= nil)

		fn = function()
			local v = matcherHint(p, nil, nil, p2) .. "\n\n" .. formatExpected("Expected message: never ", value.message)

			if data == nil or not data.hasMessage or data.value["$$robloxInternalJestError"] then
				return v .. formatReceived("Received value:         ", data, "message") .. formatStack(data)
			end

			return v .. formatStack(data)
		end
	else
		fn = function()
			local v = matcherHint(p, nil, nil, p2) .. "\n\n"

			if data == nil then
				return v .. formatExpected("Expected message: ", value.message) .. "\nReceived function never threw"
			end

			if data.hasMessage and not data.value["$$robloxInternalJestError"] then
				return v .. printDiffOrStringify(
					value.message,
					data.message,
					"Expected message",
					"Received message",
					true
				) .. "\n" .. formatStack(data)
			end

			return v .. formatExpected("Expected message: ", value.message) .. formatReceived("Received value:   ", data, "message") .. formatStack(data)
		end
	end

	return { message = fn, pass = pass }
end

toThrowExpectedClass = function(p: string, p2, p3, value)
	local function isClass(p4) -- 3 equivalent calls inferred from this helper
		return p4 and getmetatable(p4) and getmetatable(p4).__index
	end

	local pass

	if p3 == nil or p3.value == nil then
		pass = false
	else
		pass = instanceof(p3.value, value)
	end

	local message

	if pass then
		message = function()
			local v = matcherHint(p, nil, nil, p2) .. "\n\n" .. printExpectedConstructorNameNot(
				"Expected constructor",
				value
			)

			if
				p3 ~= nil
				and isClass(p3.value) -- inferred equivalent call
				and isClass(value) -- inferred equivalent call
				and getmetatable(p3.value).__index ~= value
				and not p3.value["$$robloxInternalJestError"]
			then
				v ..= printReceivedConstructorNameNot("Received constructor", getmetatable(p3.value), value)
			end

			local v2 = v .. "\n"

			if p3 == nil or not p3.hasMessage or p3.value["$$robloxInternalJestError"] then
				return v2 .. formatReceived("Received value: ", p3, "message") .. formatStack(p3)
			end

			return v2 .. formatReceived("Received message: ", p3, "message") .. formatStack(p3)
		end
	else
		message = function()
			local v = matcherHint(p, nil, nil, p2) .. "\n\n" .. printExpectedConstructorName("Expected constructor", value)

			if p3 == nil then
				return v .. "\nReceived function never threw"
			end

			if p3.value ~= nil and isClass(p3.value) and not p3.value["$$robloxInternalJestError"] then -- inferred equivalent call
				v ..= printReceivedConstructorName("Received constructor", (getmetatable(p3.value)))
			end

			local v2 = v .. "\n"

			if p3.hasMessage and not p3.value["$$robloxInternalJestError"] then
				return v2 .. formatReceived("Received message: ", p3, "message") .. formatStack(p3)
			end

			return v2 .. formatReceived("Received value: ", p3, "message") .. formatStack(p3)
		end
	end

	return { message = message, pass = pass }
end

toThrowExpectedString = function(p: string, p2, data, value: string)
	local pass = data ~= nil and typeof(data.message) == "string" and data.message:find(value, 1, true) and true
		or false
	local fn

	if pass then
		assert(data ~= nil)

		fn = function()
			local v = matcherHint(p, nil, nil, p2) .. "\n\n" .. formatExpected("Expected substring: never ", value)

			if data == nil or not data.hasMessage or data.value["$$robloxInternalJestError"] then
				return v .. formatReceived("Received value:           ", data, "message") .. formatStack(data)
			end

			return v .. formatReceived("Received message:         ", data, "message", value) .. formatStack(data)
		end
	else
		fn = function()
			local v = matcherHint(p, nil, nil, p2) .. "\n\n" .. formatExpected("Expected substring: ", value)

			if data == nil then
				return v .. "\nReceived function never threw"
			end

			if data.hasMessage and not data.value["$$robloxInternalJestError"] then
				return v .. formatReceived("Received message:   ", data, "message") .. formatStack(data)
			end

			return v .. formatReceived("Received value:     ", data, "message") .. formatStack(data)
		end
	end

	return { message = fn, pass = pass }
end

toThrow = function(p: string, p2, p3)
	local pass = p3 ~= nil
	local fn

	if pass then
		assert(p3 ~= nil)

		fn = function()
			local v = matcherHint(p, nil, "", p2) .. "\n\n"

			if p3 == nil or not p3.hasMessage or p3.value["$$robloxInternalJestError"] then
				return v .. formatReceived("Thrown value: ", p3, "message") .. formatStack(p3)
			end

			return v .. formatReceived("Error name:    ", p3, "name") .. formatReceived("Error message: ", p3, "message") .. formatStack(p3)
		end
	else
		fn = function()
			return matcherHint(p, nil, "", p2) .. "\n\nReceived function never threw"
		end
	end

	return { message = fn, pass = pass }
end

formatExpected = function(p: string, p2)
	return p .. printExpected(p2) .. "\n"
end

formatReceived = function(p: string, data, p2: string, value)
	if data == nil then
		return ""
	end

	if p2 == "message" then
		local message = data.message

		if typeof(value) == "string" then
			local v = message:find(value)

			if v then
				return p .. printReceivedStringContainExpectedSubstring(message, v, #value) .. "\n"
			end
		elseif getType(value) == "regexp" then
			return p .. printReceivedStringContainExpectedResult(message, value:exec(message)) .. "\n"
		end

		return p .. printReceived(message) .. "\n"
	elseif p2 == "name" then
		if data.isError then
			return p .. printReceived(data.value.name) .. "\n"
		end

		return ""
	else
		if p2 ~= "value" or data.isError then
			return ""
		end

		return p .. printReceived(data.value) .. "\n"
	end
end

formatStack = function(p)
	if p == nil or not p.isError then
		return ""
	end

	return formatStackTrace(p.value.stack, { testMatch = {} }, { noStackTrace = true })
end

return { createMatcher = createMatcher, matchers = matchers }