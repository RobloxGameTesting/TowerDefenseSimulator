local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local err = luaupolyfill.Error
local number = luaupolyfill.Number
local str = luaupolyfill.String
local symbol = luaupolyfill.Symbol

local jestgettype = require(script.Parent.Parent:WaitForChild("jest-get-type"))
local getType = jestgettype.getType
local jestgettype2 = require(script.Parent.Parent:WaitForChild("jest-get-type"))
local isPrimitive = jestgettype2.isPrimitive

local jestmatcherutils = require(script.Parent.Parent:WaitForChild("jest-matcher-utils"))
local DIM_COLOR = jestmatcherutils.DIM_COLOR
local EXPECTED_COLOR = jestmatcherutils.EXPECTED_COLOR
local RECEIVED_COLOR = jestmatcherutils.RECEIVED_COLOR
local diff = jestmatcherutils.diff
local ensureExpectedIsNonNegativeInteger = jestmatcherutils.ensureExpectedIsNonNegativeInteger
local ensureNoExpected = jestmatcherutils.ensureNoExpected
local matcherErrorMessage = jestmatcherutils.matcherErrorMessage
local matcherHint = jestmatcherutils.matcherHint
local printExpected = jestmatcherutils.printExpected
local printReceived = jestmatcherutils.printReceived
local printWithType = jestmatcherutils.printWithType
local stringify = jestmatcherutils.stringify

local jasmineUtils = require(script.Parent:WaitForChild("jasmineUtils"))
local equals = jasmineUtils.equals

local utils = require(script.Parent:WaitForChild("utils"))
local iterableEquality = utils.iterableEquality

local printCommon
local isEqualValue
local printDiffCall
local isLineDiffableCall
local isLineDiffableArg
local isSpy
local ensureMockOrSpy
local ensureMock

local function isExpand(expand: boolean?): boolean
	return expand ~= false
end

local function printExpectedArgs(list)
	if #list == 0 then
		return "called with 0 arguments"
	end

	return array.join(array.map(list, function(p)
		return printExpected(p)
	end), ", ")
end

local function printReceivedArgs(list, options)
	local v = options or {}

	if #list == 0 then
		return "called with 0 arguments"
	end

	return array.join(array.map(list, function(p, p2)
		if array.isArray(v) and p2 <= #v and isEqualValue(v[p2], p) then
			return printCommon(p)
		end

		return printReceived(p)
	end), ", ")
end

printCommon = function(p)
	return DIM_COLOR(stringify(p))
end

isEqualValue = function(p, p2)
	return equals(p, p2, { iterableEquality })
end

local function isEqualCall(p, p2)
	return isEqualValue(p, p2)
end

local function isEqualReturn(p, p2)
	return p2.type == "return" and isEqualValue(p, p2.value)
end

local function countReturns(results)
	return array.reduce(results, function(p: number, p2)
		if p2.type == "return" then
			return p + 1
		end

		return p
	end, 0)
end

local function printNumberOfReturns(p: number, p2: number)
	local v = string.format("\nNumber of returns: %s", printReceived(p))

	if p2 ~= p then
		return v .. string.format("\nNumber of calls:   %s", printReceived(p2))
	end

	return v
end

local function getRightAlignedPrinter(value: string)
	local v = value:find(":")
	local v2 = value:sub(v)

	return function(list: string, flag: boolean)
		local v3

		if flag then
			v3 = "->" .. string.rep(" ", (math.max(0, v - 3 - #list)))
		else
			v3 = string.rep(" ", (math.max(0, v - 1 - #list)))
		end

		return v3 .. list .. v2
	end
end

local function printReceivedCallsNegative(p, list, flag: boolean, p2: number?)
	if #list == 0 then
		return ""
	end

	if flag then
		return "Received:       " .. printReceivedArgs(list[1], p) .. "\n"
	end

	local rightAlignedPrinter = getRightAlignedPrinter("Received:       ")

	return "Received\n" .. array.reduce(list, function(p3: string, list2)
		local item = list2[1]
		local item2 = list2[2]

		return p3 .. rightAlignedPrinter(tostring(item), item == p2) .. printReceivedArgs(item2, p) .. "\n"
	end, "")
end

local function printExpectedReceivedCallsPositive(list, list2, flag: boolean, flag2: boolean, p: number?)
	local v = string.format("Expected: %s\n", printExpectedArgs(list))

	if #list2 == 0 then
		return v
	end

	if not flag2 or p ~= 1 and p ~= nil then
		local rightAlignedPrinter = getRightAlignedPrinter("Received: ")

		return v .. "Received\n" .. array.reduce(list2, function(p2: string, list3)
			local item = list3[1]
			local item2 = list3[2]

			local v2 = rightAlignedPrinter(tostring(item), item == p)

			if (item == p or p == nil) and isLineDiffableCall(list, item2) then
				return p2 .. v2:sub(1, v2:find(":") - 1) .. "\n" .. v2:sub(v2:find(":") + 1, #v2) .. printDiffCall(list, item2, flag) .. "\n"
			end

			return p2 .. v2 .. printReceivedArgs(item2, list) .. "\n"
		end, "")
	end

	local v2 = list2[1][2]

	if not isLineDiffableCall(list, v2) then
		return v .. "Received: " .. printReceivedArgs(v2, list) .. "\n"
	end

	local v3 = { EXPECTED_COLOR("- Expected"), RECEIVED_COLOR("+ Received"), "" }

	for i = 1, math.max(#list, #v2) do
		local v4 = false
		local v5

		if i <= #list and i <= #v2 then
			if isEqualValue(list[i], v2[i]) then
				table.insert(v3, "  " .. printCommon(v2[i]) .. ",")
				v4 = true
			end

			if v4 or not isLineDiffableArg(list[i], v2[i]) then
				v5 = i
			else
				local diff2 = diff(list[i], v2[i], { flag })

				if typeof(diff2) == "string" and diff2:find("%- Expected") and diff2:find("%+ Received") then
					v5 = i
					local v6 = {}

					for k in diff2:gmatch("[^\n]+") do
						table.insert(v6, k)
					end

					local slice = array.slice(v6, 3)
					table.insert(v3, array.join(slice, "\n") .. ",")
					v4 = true
				else
					v5 = i
				end
			end
		else
			v5 = i
		end

		if not v4 then
			if v5 <= #list then
				table.insert(v3, EXPECTED_COLOR("- " .. stringify(list[v5])) .. ",")
			end

			if v5 <= #v2 then
				table.insert(v3, RECEIVED_COLOR("+ " .. stringify(v2[v5])) .. ",")
			end
		end

		v5 += 1
	end

	return table.concat(v3, "\n") .. "\n"
end

local v = string.gsub("Received", "[a-zA-Z0-9_]", " ")

printDiffCall = function(list, item, expand: boolean)
	return array.join(array.map(item, function(p, p2)
		if p2 <= #list then
			if isEqualValue(list[p2], p) then
				return v .. "  " .. printCommon(p) .. ","
			end

			if isLineDiffableArg(list[p2], p) then
				local diff2 = diff(list[p2], p, { expand = expand })

				if typeof(diff2) == "string" and diff2:find("%- Expected") and diff2:find("%+ Received") then
					local v2 = {}

					for k in diff2:gmatch("[^\n]+") do
						table.insert(v2, k)
					end

					return array.join(array.map(array.slice(v2, 3), function(p3)
						return v .. p3
					end), "\n") .. ","
				end
			end
		end

		local v2

		if p2 <= #list then
			v2 = "  " .. printReceived(p)
		else
			v2 = RECEIVED_COLOR("+ " .. stringify(p))
		end

		return v .. v2 .. ","
	end), "\n")
end

isLineDiffableCall = function(list, list2)
	return array.some(list, function(p, p2)
		return p2 <= #list2 and isLineDiffableArg(p, list2[p2])
	end)
end

isLineDiffableArg = function(p, p2): boolean
	local kind = getType(p)
	local kind2 = getType(p2)

	if kind ~= kind2 or isPrimitive(p) then
		return false
	end

	if kind == "date" or kind == "function" or kind == "regexp" or kind == "error" then
		return false
	end

	if kind == "table" and typeof(p.asymmetricMatch) == "function" then
		return false
	end

	return kind2 ~= "table" or typeof(p2.asymmetricMatch) ~= "function"
end

local function printResult(p, p2)
	if p.type == "throw" then
		return "function call threw an error"
	end

	if p.type == "incomplete" then
		return "function call has not returned yet"
	end

	if isEqualValue(p2, p.value) then
		return printCommon(p.value)
	end

	return printReceived(p.value)
end

local function printReceivedResults(value: string, p, list, flag: boolean, p2: number?)
	if #list == 0 then
		return ""
	end

	if flag and (p2 == 1 or p2 == nil) then
		return value .. printResult(list[1][2], p) .. "\n"
	end

	local rightAlignedPrinter = getRightAlignedPrinter(value)

	local v2 = value:find(":") or 1

	return str.trim(value:sub(1, v2 - 1) .. value:sub(v2 + 1, #value)) .. "\n" .. array.reduce(list, function(p3: string, list2)
		local item = list2[1]
		local item2 = list2[2]
		return p3 .. rightAlignedPrinter(tostring(item), item == p2) .. printResult(item2, p) .. "\n"
	end, "")
end

local function createToBeCalledMatcher(p: string) -- 2 equivalent calls inferred from this helper
	return function(p2, data, p3)
		local v2 = { isNot = p2.isNot, promise = p2.promise }

		ensureNoExpected(p3, p, v2)
		ensureMockOrSpy(data, p, "", v2)

		local v3 = isSpy(data)

		local v4 = v3 and "spy" or data.getMockName()
		local v5

		if v3 then
			v5 = data.calls:count()
		else
			v5 = #data.mock.calls
		end

		local v6

		if v3 then
			v6 = array.map(data.calls:all(), function(p4)
				return p4.args
			end)
		else
			v6 = data.mock.calls
		end

		local pass = v5 > 0
		local message

		if pass then
			message = function()
				return matcherHint(p, v4, "", v2) .. "\n\n" .. ("Expected number of calls: %s\n"):format(printExpected(0)) .. ("Received number of calls: %s\n\n"):format(printReceived(v5)) .. array.join(array.reduce(v6, function(list, p4, p5: number)
					if #list < 3 then
						table.insert(list, ("%s: %s"):format(tostring(p5), printReceivedArgs(p4)))
					end

					return list
				end, {}), "\n")
			end
		else
			message = function()
				return matcherHint(p, v4, "", v2) .. "\n\n" .. ("Expected number of calls: >= %s\n"):format(printExpected(1)) .. ("Received number of calls:    %s"):format(printReceived(v5))
			end
		end

		return { message = message, pass = pass }
	end
end

local function createToReturnMatcher(p: string) -- 2 equivalent calls inferred from this helper
	return function(p2, p3, p4)
		local v2 = { isNot = p2.isNot, promise = p2.promise }

		ensureNoExpected(p4, p, v2)
		ensureMock(p3, p, "", v2)

		local mockName = p3.getMockName()

		local reduced = array.reduce(p3.mock.results, function(p5: number, p6)
			if p6.type == "return" then
				return p5 + 1
			end

			return p5
		end, 0)
		local pass = reduced > 0
		local message

		if pass then
			message = function()
				local v3 = matcherHint(p, mockName, "", v2) .. "\n\n" .. ("Expected number of returns: %s\n"):format(printExpected(0)) .. ("Received number of returns: %s\n\n"):format(printReceived(reduced)) .. array.join(
					array.reduce(p3.mock.results, function(list, p5, p6: number)
						if p5.type == "return" and #list < 3 then
							table.insert(list, ("%s: %s"):format(tostring(p6), printReceived(p5.value)))
						end

						return list
					end, {}),
					"\n"
				)

				if #p3.mock.calls ~= reduced then
					return v3 .. "\n\nReceived number of calls:   " .. printReceived(#p3.mock.calls)
				end

				return v3
			end
		else
			message = function()
				local v3 = matcherHint(p, mockName, "", v2) .. "\n\n" .. ("Expected number of returns: >= %s\n"):format(printExpected(1)) .. ("Received number of returns:    %s"):format(printReceived(reduced))

				if #p3.mock.calls ~= reduced then
					return v3 .. ("\nReceived number of calls:      %s"):format(printReceived(#p3.mock.calls))
				end

				return v3
			end
		end

		return { message = message, pass = pass }
	end
end

local function createToBeCalledTimesMatcher(p: string) -- 2 equivalent calls inferred from this helper
	return function(p2, data, p3: number)
		local v2 = { isNot = p2.isNot, promise = p2.promise }

		ensureExpectedIsNonNegativeInteger(p3, p, v2)
		ensureMockOrSpy(data, p, "expected", v2)

		local v3 = isSpy(data)

		local v4 = v3 and "spy" or data.getMockName()
		local v5

		if v3 then
			v5 = data.calls:count()
		else
			v5 = #data.mock.calls
		end

		local pass = v5 == p3
		local message

		if pass then
			message = function()
				return matcherHint(p, v4, "expected", v2) .. "\n\n" .. ("Expected number of calls: never %s"):format(printExpected(p3))
			end
		else
			message = function()
				return matcherHint(p, v4, "expected", v2) .. "\n\n" .. ("Expected number of calls: %s\n"):format(printExpected(p3)) .. ("Received number of calls: %s"):format(printReceived(v5))
			end
		end

		return { message = message, pass = pass }
	end
end

local function createToReturnTimesMatcher(p: string) -- 2 equivalent calls inferred from this helper
	return function(p2, p3, p4: number)
		local v2 = { isNot = p2.isNot, promise = p2.promise }

		ensureExpectedIsNonNegativeInteger(p4, p, v2)
		ensureMock(p3, p, "expected", v2)

		local mockName = p3.getMockName()

		local reduced = array.reduce(p3.mock.results, function(p5: number, p6)
			if p6.type == "return" then
				return p5 + 1
			end

			return p5
		end, 0)
		local pass = reduced == p4
		local message

		if pass then
			message = function()
				local v3 = matcherHint(p, mockName, "expected", v2) .. "\n\n" .. ("Expected number of returns: never %s"):format(printExpected(p4))

				if #p3.mock.calls ~= reduced then
					return v3 .. ("\n\nReceived number of calls:         %s"):format(printReceived(#p3.mock.calls))
				end

				return v3
			end
		else
			message = function()
				local v3 = matcherHint(p, mockName, "expected", v2) .. "\n\n" .. ("Expected number of returns: %s\n"):format(printExpected(p4)) .. ("Received number of returns: %s"):format(printReceived(reduced))

				if #p3.mock.calls ~= reduced then
					return v3 .. ("\nReceived number of calls:   %s"):format(printReceived(#p3.mock.calls))
				end

				return v3
			end
		end

		return { message = message, pass = pass }
	end
end

local function createToBeCalledWithMatcher(p: string) -- 2 equivalent calls inferred from this helper
	return function(data, data2, ...)
		local v2 = { ... }

		for i = 1, select("#", ...) do
			if v2[i] == nil then
				v2[i] = symbol.for_("$$nil")
			end
		end

		local v3 = { isNot = data.isNot, promise = data.promise }

		ensureMockOrSpy(data2, p, "...expected", v3)

		local v4 = isSpy(data2)

		local v5 = v4 and "spy" or data2.getMockName()
		local v6

		if v4 then
			v6 = array.map(data2.calls:all(), function(p2)
				return p2.args
			end)
		else
			v6 = data2.mock.calls
		end

		local some = array.some(v6, function(p2)
			return isEqualCall(v2, p2)
		end)
		local message

		if some then
			message = function()
				local v7 = 1
				local v8 = {}

				while v7 <= #v6 and #v8 < 3 do
					if isEqualCall(v2, v6[v7]) then
						table.insert(v8, { v7, v6[v7] })
					end

					v7 += 1
				end

				local v9 = matcherHint(p, v5, "...expected", v3) .. "\n\n" .. ("Expected: never %s\n"):format(printExpectedArgs(v2))

				if #v6 ~= 1 or stringify(v6[1]) ~= stringify(v2) then
					v9 ..= printReceivedCallsNegative(v2, v8, #v6 == 1)
				end

				return v9 .. ("\nNumber of calls: %s"):format(printReceived(#v6))
			end
		else
			message = function()
				local v7 = 1
				local v8 = {}

				while v7 <= #v6 and #v8 < 3 do
					table.insert(v8, { v7, v6[v7] })
					v7 += 1
				end

				return matcherHint(p, v5, "...expected", v3) .. "\n\n" .. printExpectedReceivedCallsPositive(
					v2,
					v8,
					isExpand(data.expand),
					#v6 == 1
				) .. ("\nNumber of calls: %s"):format(printReceived(#v6))
			end
		end

		return { message = message, pass = some }
	end
end

local function createToReturnWithMatcher(p: string) -- 2 equivalent calls inferred from this helper
	return function(p2, p3, p4)
		local v2 = { isNot = p2.isNot, promise = p2.promise }

		ensureMock(p3, p, "expected", v2)

		local mockName = p3.getMockName()
		local mock = p3.mock
		local calls = mock.calls
		local results = mock.results

		local some = array.some(results, function(p5)
			return isEqualReturn(p4, p5)
		end)
		local message

		if some then
			message = function()
				local v3 = 1
				local v4 = {}

				while v3 <= #results and #v4 < 3 do
					if isEqualReturn(p4, results[v3]) then
						table.insert(v4, { v3, results[v3] })
					end

					v3 += 1
				end

				local v5 = matcherHint(p, mockName, "expected", v2) .. "\n\n" .. ("Expected: never %s\n"):format(printExpected(p4))

				if #results ~= 1 or results[1].type ~= "return" or stringify(results[1].value) ~= stringify(p4) then
					v5 ..= printReceivedResults("Received:       ", p4, v4, #results == 1)
				end

				return v5 .. printNumberOfReturns(countReturns(results), #calls)
			end
		else
			message = function()
				local v3 = 1
				local v4 = {}

				while v3 <= #results and #v4 < 3 do
					table.insert(v4, { v3, results[v3] })
					v3 += 1
				end

				return matcherHint(p, mockName, "expected", v2) .. "\n\n" .. ("Expected: %s\n"):format(printExpected(p4)) .. printReceivedResults("Received: ", p4, v4, #results == 1) .. printNumberOfReturns(countReturns(results), #calls)
			end
		end

		return { message = message, pass = some }
	end
end

local function createLastCalledWithMatcher(p: string) -- 2 equivalent calls inferred from this helper
	return function(data, data2, ...)
		local v2 = { ... }

		for i = 1, select("#", ...) do
			if v2[i] == nil then
				v2[i] = symbol.for_("$$nil")
			end
		end

		local v3 = { isNot = data.isNot, promise = data.promise }

		ensureMockOrSpy(data2, p, "...expected", v3)

		local v4 = isSpy(data2)

		local v5 = v4 and "spy" or data2.getMockName()
		local v6

		if v4 then
			v6 = array.map(data2.calls:all(), function(p2)
				return p2.args
			end)
		else
			v6 = data2.mock.calls
		end

		local count = #v6
		local pass

		if count >= 1 then
			pass = isEqualCall(v2, v6[count])
		else
			pass = false
		end

		local message

		if pass then
			message = function()
				local v7 = {}

				if count > 1 then
					table.insert(v7, { count - 1, v6[count - 1] })
				end

				table.insert(v7, { count, v6[count] })

				local v8 = matcherHint(p, v5, "...expected", v3) .. "\n\n" .. ("Expected: never %s\n"):format(printExpectedArgs(v2))

				if #v6 ~= 1 or stringify(v6[1]) ~= stringify(v2) then
					v8 ..= printReceivedCallsNegative(v2, v7, #v6 == 1, count)
				end

				return v8 .. ("\nNumber of calls: %s"):format(printReceived(#v6))
			end
		else
			message = function()
				local v7 = {}

				if count >= 1 then
					if count > 1 then
						local v8 = count - 1

						while v8 >= 1 and not isEqualCall(v2, v6[v8]) do
							v8 -= 1
						end

						if v8 < 1 then
							v8 = count - 1
						end

						table.insert(v7, { v8, v6[v8] })
					end

					table.insert(v7, { count, v6[count] })
				end

				return matcherHint(p, v5, "...expected", v3) .. "\n\n" .. printExpectedReceivedCallsPositive(
					v2,
					v7,
					isExpand(data.expand),
					#v6 == 1,
					count
				) .. ("\nNumber of calls: %s"):format(printReceived(#v6))
			end
		end

		return { message = message, pass = pass }
	end
end

local function createLastReturnedMatcher(p: string) -- 2 equivalent calls inferred from this helper
	return function(p2, p3, p4)
		local v2 = { isNot = p2.isNot, promise = p2.promise }

		ensureMock(p3, p, "expected", v2)

		local mockName = p3.getMockName()

		local mock = p3.mock
		local calls = mock.calls
		local results = mock.results
		local count = #results
		local pass

		if count >= 1 then
			pass = isEqualReturn(p4, results[count])
		else
			pass = false
		end

		local message

		if pass then
			message = function()
				local v3 = {}

				if count > 1 then
					table.insert(v3, { count - 1, results[count - 1] })
				end

				table.insert(v3, { count, results[count] })

				local v4 = matcherHint(p, mockName, "expected", v2) .. "\n\n" .. ("Expected: never %s\n"):format(printExpected(p4))

				if #results ~= 1 or results[1].type ~= "return" or stringify(results[1].value) ~= stringify(p4) then
					v4 ..= printReceivedResults("Received:       ", p4, v3, #results == 1, count)
				end

				return v4 .. printNumberOfReturns(countReturns(results), #calls)
			end
		else
			message = function()
				local v3 = {}

				if count >= 1 then
					if count > 1 then
						local v4 = count - 1

						while v4 >= 1 and not isEqualReturn(p4, results[v4]) do
							v4 -= 1
						end

						if v4 < 1 then
							v4 = count - 1
						end

						table.insert(v3, { v4, results[v4] })
					end

					table.insert(v3, { count, results[count] })
				end

				return matcherHint(p, mockName, "expected", v2) .. "\n\n" .. ("Expected: %s\n"):format(printExpected(p4)) .. printReceivedResults(
					"Received: ",
					p4,
					v3,
					#results == 1,
					count
				) .. printNumberOfReturns(countReturns(results), #calls)
			end
		end

		return { message = message, pass = pass }
	end
end

local function createNthCalledWithMatcher(p: string) -- 2 equivalent calls inferred from this helper
	return function(data, data2, p2: number, ...)
		local v2 = { ... }

		for i = 1, select("#", ...) do
			if v2[i] == nil then
				v2[i] = symbol.for_("$$nil")
			end
		end

		local v3 = {
			expectedColor = function(p3)
				return p3
			end,
			isNot = data.isNot,
			promise = data.promise,
			secondArgument = "...expected"
		}

		ensureMockOrSpy(data2, p, "n", v3)

		if not number.isSafeInteger(p2) or p2 < 1 then
			error(err(matcherErrorMessage(
				matcherHint(p, nil, "n", v3),
				("%s must be a positive integer"):format("n"),
				printWithType("n", p2, stringify)
			)))
		end

		local v4 = isSpy(data2)

		local v5 = v4 and "spy" or data2.getMockName()
		local v6

		if v4 then
			v6 = array.map(data2.calls:all(), function(p3)
				return p3.args
			end)
		else
			v6 = data2.mock.calls
		end

		local count = #v6
		local pass

		if p2 <= count then
			pass = isEqualCall(v2, v6[p2])
		else
			pass = false
		end

		local message

		if pass then
			message = function()
				local v7 = {}

				if p2 - 1 >= 1 then
					table.insert(v7, { p2 - 1, v6[p2 - 1] })
				end

				table.insert(v7, { p2, v6[p2] })

				if p2 + 1 <= count then
					table.insert(v7, { p2 + 1, v6[p2 + 1] })
				end

				local v8 = matcherHint(p, v5, "n", v3) .. "\n\n" .. ("n: %s\n"):format((tostring(p2))) .. ("Expected: never %s\n"):format(printExpectedArgs(v2))

				if #v6 ~= 1 or stringify(v6[1]) ~= stringify(v2) then
					v8 ..= printReceivedCallsNegative(v2, v7, #v6 == 1, p2)
				end

				return v8 .. ("\nNumber of calls: %s"):format(printReceived(#v6))
			end
		else
			message = function()
				local v7 = {}

				if p2 <= count then
					if p2 - 1 >= 1 then
						local v8 = p2 - 1

						while v8 >= 1 and not isEqualCall(v2, v6[v8]) do
							v8 -= 1
						end

						if v8 < 1 then
							v8 = p2 - 1
						end

						table.insert(v7, { v8, v6[v8] })
					end

					table.insert(v7, { p2, v6[p2] })

					if p2 + 1 <= count then
						local v8 = p2 + 1

						while v8 <= count and not isEqualCall(v2, v6[v8]) do
							v8 += 1
						end

						if count <= v8 then
							v8 = p2 + 1
						end

						table.insert(v7, { v8, v6[v8] })
					end
				elseif count > 1 then
					local v8 = count - 1

					while v8 >= 1 and not isEqualCall(v2, v6[v8]) do
						v8 -= 1
					end

					if v8 < 1 then
						v8 = count - 1
					end

					table.insert(v7, { v8, v6[v8] })
				end

				return matcherHint(p, v5, "n", v3) .. "\n\n" .. ("n: %s\n"):format((tostring(p2))) .. printExpectedReceivedCallsPositive(
					v2,
					v7,
					isExpand(data.expand),
					#v6 == 1,
					p2
				) .. ("\nNumber of calls: %s"):format(printReceived(#v6))
			end
		end

		return { message = message, pass = pass }
	end
end

local function createNthReturnedWithMatcher(p: string) -- 2 equivalent calls inferred from this helper
	return function(p2, p3, p4: number, p5)
		local v2 = {
			expectedColor = function(p6)
				return p6
			end,
			isNot = p2.isNot,
			promise = p2.promise,
			secondArgument = "expected"
		}

		ensureMock(p3, p, "n", v2)

		if not number.isSafeInteger(p4) or p4 < 1 then
			error(err(matcherErrorMessage(
				matcherHint(p, nil, "n", v2),
				("%s must be a positive integer"):format("n"),
				printWithType("n", p4, stringify)
			)))
		end

		local mockName = p3.getMockName()
		local mock = p3.mock
		local calls = mock.calls
		local results = mock.results
		local count = #results
		local pass

		if p4 <= count then
			pass = isEqualReturn(p5, results[p4])
		else
			pass = false
		end

		local message

		if pass then
			message = function()
				local v3 = {}

				if p4 - 1 >= 1 then
					table.insert(v3, { p4 - 1, results[p4 - 1] })
				end

				table.insert(v3, { p4, results[p4] })

				if p4 + 1 <= count then
					table.insert(v3, { p4 + 1, results[p4 + 1] })
				end

				local v4 = matcherHint(p, mockName, "n", v2) .. "\n\n" .. ("n: %s\n"):format((tostring(p4))) .. ("Expected: never %s\n"):format(printExpected(p5))

				if #results ~= 1 or results[1].type ~= "return" or stringify(results[1].value) ~= stringify(p5) then
					v4 ..= printReceivedResults("Received:       ", p5, v3, #results == 1, p4)
				end

				return v4 .. printNumberOfReturns(countReturns(results), #calls)
			end
		else
			message = function()
				local v3 = {}

				if p4 <= count then
					if p4 - 1 >= 1 then
						local v4 = p4 - 1

						while v4 >= 1 and not isEqualReturn(p5, results[v4]) do
							v4 -= 1
						end

						if v4 < 1 then
							v4 = p4 - 1
						end

						table.insert(v3, { v4, results[v4] })
					end

					table.insert(v3, { p4, results[p4] })

					if p4 + 1 <= count then
						local v4 = p4 + 1

						while v4 <= count and not isEqualReturn(p5, results[v4]) do
							v4 += 1
						end

						if count < v4 then
							v4 = p4 + 1
						end

						table.insert(v3, { v4, results[v4] })
					end
				elseif count > 0 then
					local v4 = count

					while v4 >= 1 and not isEqualReturn(p5, results[v4]) do
						v4 -= 1
					end

					if v4 < 1 then
						v4 = count - 1
					end

					table.insert(v3, { v4, results[v4] })
				end

				return matcherHint(p, mockName, "n", v2) .. "\n\n" .. ("n: %s\n"):format((tostring(p4))) .. ("Expected: %s\n"):format(printExpected(p5)) .. printReceivedResults(
					"Received: ",
					p5,
					v3,
					#results == 1,
					p4
				) .. printNumberOfReturns(countReturns(results), #calls)
			end
		end

		return { message = message, pass = pass }
	end
end

local SpyMatchers = {
	lastCalledWith = createLastCalledWithMatcher("lastCalledWith"), -- inferred equivalent call
	lastReturnedWith = createLastReturnedMatcher("lastReturnedWith"), -- inferred equivalent call
	nthCalledWith = createNthCalledWithMatcher("nthCalledWith"), -- inferred equivalent call
	nthReturnedWith = createNthReturnedWithMatcher("nthReturnedWith"), -- inferred equivalent call
	toBeCalled = createToBeCalledMatcher("toBeCalled"), -- inferred equivalent call
	toBeCalledTimes = createToBeCalledTimesMatcher("toBeCalledTimes"), -- inferred equivalent call
	toBeCalledWith = createToBeCalledWithMatcher("toBeCalledWith"), -- inferred equivalent call
	toHaveBeenCalled = createToBeCalledMatcher("toHaveBeenCalled"), -- inferred equivalent call
	toHaveBeenCalledTimes = createToBeCalledTimesMatcher("toHaveBeenCalledTimes"), -- inferred equivalent call
	toHaveBeenCalledWith = createToBeCalledWithMatcher("toHaveBeenCalledWith"), -- inferred equivalent call
	toHaveBeenLastCalledWith = createLastCalledWithMatcher("toHaveBeenLastCalledWith"), -- inferred equivalent call
	toHaveBeenNthCalledWith = createNthCalledWithMatcher("toHaveBeenNthCalledWith"), -- inferred equivalent call
	toHaveLastReturnedWith = createLastReturnedMatcher("toHaveLastReturnedWith"), -- inferred equivalent call
	toHaveNthReturnedWith = createNthReturnedWithMatcher("toHaveNthReturnedWith"), -- inferred equivalent call
	toHaveReturned = createToReturnMatcher("toHaveReturned"), -- inferred equivalent call
	toHaveReturnedTimes = createToReturnTimesMatcher("toHaveReturnedTimes"), -- inferred equivalent call
	toHaveReturnedWith = createToReturnWithMatcher("toHaveReturnedWith"), -- inferred equivalent call
	toReturn = createToReturnMatcher("toReturn"), -- inferred equivalent call
	toReturnTimes = createToReturnTimesMatcher("toReturnTimes"), -- inferred equivalent call
	toReturnWith = createToReturnWithMatcher("toReturnWith") -- inferred equivalent call
}

local function isMock(p): boolean
	return p ~= nil and typeof(p) == "table" and p._isMockFunction == true
end

isSpy = function(p): boolean
	return p ~= nil
		and typeof(p) == "table"
		and p.calls ~= nil
		and typeof(p.calls.all) == "function"
		and typeof(p.calls.count) == "function"
end

ensureMockOrSpy = function(data, p: string, p2: string, p3)
	if not (isMock(data) or isSpy(data)) then
		error(err(matcherErrorMessage(
			matcherHint(p, nil, p2, p3),
			("%s value must be a mock or spy function"):format(RECEIVED_COLOR("received")),
			printWithType("Received", data, printReceived)
		)))
	end
end

ensureMock = function(p, p2: string, p3: string, p4)
	if not isMock(p) then
		error(err(matcherErrorMessage(
			matcherHint(p2, nil, p3, p4),
			("%s value must be a mock function"):format(RECEIVED_COLOR("received")),
			printWithType("Received", p, printReceived)
		)))
	end
end

return SpyMatchers