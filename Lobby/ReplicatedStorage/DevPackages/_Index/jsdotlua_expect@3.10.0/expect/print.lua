local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local number = luaupolyfill.Number

local jestmatcherutils = require(script.Parent.Parent:WaitForChild("jest-matcher-utils"))
local EXPECTED_COLOR = jestmatcherutils.EXPECTED_COLOR
local INVERTED_COLOR = jestmatcherutils.INVERTED_COLOR
local RECEIVED_COLOR = jestmatcherutils.RECEIVED_COLOR
local printReceived = jestmatcherutils.printReceived
local stringify = jestmatcherutils.stringify

local function printSubstring(value: string) -- 3 equivalent calls inferred from this helper
	return (value:gsub("(\\)", "\\%1"):gsub("(\")", "\\%1"))
end

local function printReceivedStringContainExpectedSubstring(value: string, index: number, p: number)
	return RECEIVED_COLOR("\"" .. printSubstring(value:sub(0, index - 1))) .. INVERTED_COLOR(printSubstring(value:sub(index, index + p - 1))) .. RECEIVED_COLOR(printSubstring(value:sub(index + p, #value))) .. "\"" -- inferred equivalent call
end

local function printable(value): boolean
	if typeof(value) == "table" then
		return tostring(value):find("table: 0x") == nil
	end

	if typeof(value) == "function" then
		return tostring(value):find("function: 0x") == nil
	end

	if typeof(value) == "userdata" then
		return tostring(value):find("userdata: 0x") == nil
	end

	return typeof(value) ~= "thread" or tostring(value):find("thread: 0x") == nil
end

function printConstructorName(p: string, items, flag: boolean, flag2: boolean)
	local v = p .. ": "
	local v2

	if flag then
		if flag2 then
			v2 = v .. "never "
		else
			v2 = v .. "      "
		end
	else
		v2 = v .. ""
	end

	if printable(items) then
		if #tostring(items) == 0 then
			return string.format("%s name is an empty string", p)
		end

		if flag2 then
			return v2 .. EXPECTED_COLOR((tostring(items)))
		end

		return v2 .. RECEIVED_COLOR((tostring(items)))
	else
		local v3 = "{ "
		local v4 = false
		local flag3 = true

		for k, item in pairs(items) do
			local v5 = nil

			if printable(k) and printable(item) then
				v5 = string.format("%s: %s, ", stringify(k), stringify(item))
			elseif printable(k) and k:find("__") ~= 1 then
				v5 = string.format("%s, ", stringify(k))
			end

			if not v5 then
				continue
			end

			if #v3 + #v5 > 64 then
				flag3 = false
				break
			end

			v3 ..= v5
			v4 = true
		end

		if v4 == false then
			if flag2 then
				return v2 .. EXPECTED_COLOR((tostring(items)))
			end

			return v2 .. RECEIVED_COLOR((tostring(items)))
		else
			local v5

			if flag3 then
				v5 = v3:sub(1, -3) .. " }"
			else
				v5 = v3 .. "... }"
			end

			if flag2 then
				return v2 .. EXPECTED_COLOR(v5)
			end

			return v2 .. RECEIVED_COLOR(v5)
		end
	end
end

local Print = {}
Print.printReceivedStringContainExpectedSubstring = printReceivedStringContainExpectedSubstring

function Print.printReceivedStringContainExpectedResult(p: string, p2)
	if p2 == nil then
		return printReceived(p)
	end

	return printReceivedStringContainExpectedSubstring(p, p2.index, #p2[1])
end

function Print.printReceivedArrayContainExpectedItem(list, p: number)
	local v = {}

	for i, item in ipairs(list) do
		local v2 = stringify(item)

		if i == p then
			v[i] = INVERTED_COLOR(v2)
		else
			v[i] = RECEIVED_COLOR(v2)
		end
	end

	return RECEIVED_COLOR("{") .. table.concat(v, RECEIVED_COLOR(", ")) .. RECEIVED_COLOR("}")
end

function Print.printCloseTo(p: number, p2: number, p3: number, flag: boolean)
	local v = stringify(p)
	local v2

	if v:find("e") then
		v = v:gsub("%+0", "+"):gsub("%-0", "-")

		v2 = number.toExponential(p2, 0)
	elseif p3 >= 0 and p3 < 20 then
		local v3 = "%." .. p3 + 1 .. "f"
		v2 = string.format(v3, p2)
	else
		v2 = stringify(p2)
	end

	if flag then
		return string.format(
			"Expected precision:  %s  %s\nExpected difference: %s< %s\nReceived difference: %s  %s",
			"      ",
			stringify(p3),
			"never ",
			EXPECTED_COLOR(v2),
			"      ",
			RECEIVED_COLOR(v)
		)
	end

	return string.format(
		"Expected precision:  %s  %s\nExpected difference: %s< %s\nReceived difference: %s  %s",
		"",
		stringify(p3),
		"",
		EXPECTED_COLOR(v2),
		"",
		RECEIVED_COLOR(v)
	)
end

function Print.printExpectedConstructorName(p: string, p2)
	return printConstructorName(p, p2, false, true) .. "\n"
end

function Print.printExpectedConstructorNameNot(p: string, p2)
	return printConstructorName(p, p2, true, true) .. "\n"
end

function Print.printReceivedConstructorName(p: string, p2)
	return printConstructorName(p, p2, false, false) .. "\n"
end

function Print.printReceivedConstructorNameNot(p: string, p2, p3)
	if
		typeof((tostring(p3))) ~= "string"
		or #tostring(p3) == 0
		or typeof((tostring(p2))) ~= "string"
		or #tostring(p2) == 0
	then
		return printConstructorName(p, p2, false, false) .. "\n"
	end

	if not (printable(p3) and printable(p2)) then
		return printConstructorName(p, p2, true, false) .. "\n"
	end

	local v = printConstructorName(p, p2, true, false)
	local v2

	if getmetatable(p2) and getmetatable(p2).__index == p3 then
		v2 = v .. " extends "
	else
		v2 = v .. " extends … extends "
	end

	return v2 .. EXPECTED_COLOR((tostring(p3))) .. "\n"
end

return Print