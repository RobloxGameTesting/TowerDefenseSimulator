local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local err = luaupolyfill.Error
local instanceof = luaupolyfill.instanceof
local assertionError = luaupolyfill.AssertionError

local jestrobloxshared = require(script.Parent:WaitForChild("jest-roblox-shared"))
local cleanLoadStringStack = jestrobloxshared.cleanLoadStringStack

local jestgettype = require(script.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType

local jestmatcherutils = require(script.Parent:WaitForChild("jest-matcher-utils"))
local BOLD_WEIGHT = jestmatcherutils.BOLD_WEIGHT
local EXPECTED_COLOR = jestmatcherutils.EXPECTED_COLOR

local RECEIVED_COLOR = jestmatcherutils.RECEIVED_COLOR
local matcherErrorMessage = jestmatcherutils.matcherErrorMessage
local matcherHint = jestmatcherutils.matcherHint
local printWithType = jestmatcherutils.printWithType
local stringify = jestmatcherutils.stringify

local SnapshotResolver = require(script:WaitForChild("SnapshotResolver"))
local extension = SnapshotResolver.EXTENSION

local buildSnapshotResolver = SnapshotResolver.buildSnapshotResolver
local isSnapshotPath = SnapshotResolver.isSnapshotPath

local State = require(script:WaitForChild("State"))
local default = State.default

local plugins = require(script:WaitForChild("plugins"))
local addSerializer = plugins.addSerializer
local getSerializers = plugins.getSerializers

local printSnapshot = require(script:WaitForChild("printSnapshot"))
local PROPERTIES_ARG = printSnapshot.PROPERTIES_ARG

local bReceivedColor = printSnapshot.bReceivedColor
local matcherHintFromConfig = printSnapshot.matcherHintFromConfig

local printExpected = printSnapshot.printExpected
local printPropertiesAndReceived = printSnapshot.printPropertiesAndReceived
local printReceived = printSnapshot.printReceived
local printSnapshotAndReceived = printSnapshot.printSnapshotAndReceived

require(script:WaitForChild("types"))

local utils = require(script:WaitForChild("utils"))

local _toMatchSnapshot
local _toThrowErrorMatchingSnapshot

local v = "Snapshot matchers cannot be used with " .. BOLD_WEIGHT("never")

local function printSnapshotName(currentTestName: string?, hint: string?, p: number)
	local v2 = currentTestName or ""
	local v3 = hint or ""
	local v4 = v2:len() ~= 0
	local v5 = #v3 ~= 0

	local v6 = "Snapshot name: `"

	if v4 then
		v6 ..= utils.escapeBacktickString(v2)
	end

	if v4 and v5 then
		v6 ..= ": "
	end

	if v5 then
		v6 ..= BOLD_WEIGHT(utils.escapeBacktickString(v3))
	end

	return v6 .. " " .. p .. "`"
end

local function toMatchSnapshot(...)
	local v2 = { ... }
	local context = v2[1]
	local received = v2[2]
	local v3 = v2[3]
	local hint = v2[4]

	local properties = nil

	local v4 = select("#", ...)

	if v4 == 3 and typeof(v3) == "string" then
		hint = v3
	elseif v4 >= 3 then
		if typeof(v3) ~= "table" or typeof(v3) == nil then
			local v5 = { isNot = context.isNot, promise = context.promise }

			local v6 = printWithType("Expected properties", v3, printExpected)

			if v4 == 4 then
				v5.secondArgument = "hint"
				v5.secondArgumentColor = BOLD_WEIGHT

				if v3 == nil then
					v6 ..= "\n\nTo provide a hint without properties: toMatchSnapshot('hint')"
				end
			end

			error(assertionError.new({
				message = matcherErrorMessage(
					matcherHint("toMatchSnapshot", nil, PROPERTIES_ARG, v5),
					"Expected " .. EXPECTED_COLOR("properties") .. " must be an object",
					v6
				)
			}))
		end

		properties = v3
	end

	return _toMatchSnapshot({
		context = context,
		hint = hint,
		isInline = false,
		matcherName = "toMatchSnapshot",
		properties = properties,
		received = received
	})
end

_toMatchSnapshot = function(data)
	local context = data.context
	local hint = data.hint
	local inlineSnapshot = data.inlineSnapshot
	local isInline = data.isInline
	local matcherName = data.matcherName
	local properties = data.properties
	local received = data.received

	local currentTestName = context.currentTestName
	local isNot = context.isNot
	local snapshotState = context.snapshotState

	if isNot then
		error(assertionError.new({
			message = matcherErrorMessage(matcherHintFromConfig(data, false), v)
		}))
	end

	if snapshotState == nil then
		error(assertionError.new({
			message = matcherHintFromConfig(data, false) .. "\n\n" .. "Snapshot state must be initialized" .. "\n\n" .. printWithType("Snapshot state", snapshotState, stringify)
		}))
	end

	local testName = not (currentTestName and hint) and (currentTestName or "") or currentTestName .. ": " .. hint

	if typeof(properties) == "table" then
		if received == nil or typeof(received) ~= "table" and getType(received) ~= "Instance" then
			error(assertionError.new({
				message = matcherErrorMessage(
					matcherHintFromConfig(data, false),
					RECEIVED_COLOR("received") .. " value must be an object when the matcher has " .. EXPECTED_COLOR("properties"),
					printWithType("Received", received, printReceived)
				)
			}))
		end

		if context.equals(received, properties, { context.utils.iterableEquality, context.utils.subsetEquality }) then
			received = utils.deepMerge(received, properties)
		else
			local match = snapshotState:fail(testName, received):match("(%d+)$")

			local v2 = match == nil and 1 or tonumber(match)

			return {
				message = function()
					return matcherHintFromConfig(data, false) .. "\n\n" .. printSnapshotName(currentTestName, hint, v2) .. "\n\n" .. printPropertiesAndReceived(
						properties,
						received,
						snapshotState.expand
					)
				end,
				name = matcherName,
				pass = false
			}
		end
	end

	local match = snapshotState:match({
		error = context.error,
		inlineSnapshot = inlineSnapshot,
		isInline = isInline,
		received = received,
		testName = testName
	})

	local actual = match.actual
	local count = match.count
	local expected = match.expected

	if match.pass then
		return {
			message = function(): string
				return ""
			end,
			pass = true
		}
	end

	local message

	if expected == nil then
		message = function()
			local v2 = matcherHintFromConfig(data, true) .. "\n\n" .. printSnapshotName(currentTestName, hint, count) .. "\n\n" .. "New snapshot was " .. BOLD_WEIGHT("not written") .. [[
. The update flag must be explicitly passed to write a new snapshot.

This is likely because this test is run in a continuous integration (CI) environment in which snapshots are not written by default.

Received:]]
			local v3

			if actual:find("\n") then
				v3 = v2 .. "\n"
			else
				v3 = v2 .. " "
			end

			return v3 .. bReceivedColor(actual)
		end
	else
		message = function()
			return matcherHintFromConfig(data, true) .. "\n\n" .. printSnapshotName(currentTestName, hint, count) .. "\n\n" .. printSnapshotAndReceived(
				expected,
				actual,
				received,
				snapshotState.expand
			)
		end
	end

	return {
		actual = actual,
		expected = expected,
		message = message,
		name = matcherName,
		pass = false
	}
end

local function toThrowErrorMatchingSnapshot(context, received, hint, flag: boolean)
	return _toThrowErrorMatchingSnapshot({
		context = context,
		hint = hint,
		isInline = false,
		matcherName = "toThrowErrorMatchingSnapshot",
		received = received
	}, flag)
end

_toThrowErrorMatchingSnapshot = function(data, flag: boolean?)
	local context = data.context
	local hint = data.hint
	local inlineSnapshot = data.inlineSnapshot
	local isInline = data.isInline
	local matcherName = data.matcherName
	local received = data.received

	local isNot = context.isNot
	local promise = context.promise

	if not flag and typeof(received) ~= "function" then
		error(assertionError.new({
			message = matcherErrorMessage(
				matcherHint(matcherName, nil, "", { isNot = isNot, promise = promise }),
				RECEIVED_COLOR("received") .. " value must be a function",
				printWithType("Received", received, printReceived)
			)
		}))
	end

	if isNot then
		error(assertionError.new({
			message = matcherErrorMessage(matcherHintFromConfig(data, false), v)
		}))
	end

	local v2 = nil

	if flag then
		v2 = received
	else
		local success, result = pcall(function()
			received()
		end)

		if not success then
			v2 = result
		end
	end

	if v2 == nil then
		error(assertionError.new({
			message = matcherHintFromConfig(data, false) .. "\n\nReceived function did not throw"
		}))
	end

	if instanceof(v2, err) or typeof(v2) == "table" and rawget(v2, "message") ~= nil then
		v2 = v2.message
	elseif typeof(v2) ~= "string" then
		v2 = tostring(v2)
	end

	local received2 = cleanLoadStringStack(v2)

	return _toMatchSnapshot({
		context = context,
		hint = hint,
		inlineSnapshot = inlineSnapshot,
		isInline = isInline,
		matcherName = matcherName,
		received = received2
	})
end

return {
	EXTENSION = extension,
	SnapshotState = default,
	addSerializer = addSerializer,
	buildSnapshotResolver = buildSnapshotResolver,
	getSerializers = getSerializers,
	isSnapshotPath = isSnapshotPath,
	toMatchSnapshot = toMatchSnapshot,
	toThrowErrorMatchingSnapshot = toThrowErrorMatchingSnapshot,
	utils = utils,
	plugins = require(script:WaitForChild("plugins"))
}