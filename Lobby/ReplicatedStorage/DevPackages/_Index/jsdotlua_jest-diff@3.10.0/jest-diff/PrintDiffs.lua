local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array

local CleanupSemantic = require(script.Parent:WaitForChild("CleanupSemantic"))
local DIFF_EQUAL = CleanupSemantic.DIFF_EQUAL
local cleanupSemantic = CleanupSemantic.cleanupSemantic

local DiffLines = require(script.Parent:WaitForChild("DiffLines"))
local diffLinesUnified = DiffLines.diffLinesUnified
local printDiffLines = DiffLines.printDiffLines

local DiffStrings = require(script.Parent:WaitForChild("DiffStrings"))

local GetAlignedDiffs = require(script.Parent:WaitForChild("GetAlignedDiffs"))

local NormalizeDiffOptions = require(script.Parent:WaitForChild("NormalizeDiffOptions"))
local normalizeDiffOptions = NormalizeDiffOptions.normalizeDiffOptions

require(script.Parent:WaitForChild("types"))

local diffStringsRaw

local function hasCommonDiff(list, flag: boolean)
	if not flag then
		return array.some(list, function(list2): boolean
			return list2[1] == DIFF_EQUAL
		end)
	end

	local count = #list
	return array.some(list, function(list2, p): boolean
		return list2[1] == DIFF_EQUAL and (p ~= count or list2[2] ~= "\n")
	end)
end

local function diffStringsUnified(value: string, value2: string, p)
	if value ~= value2 and #value ~= 0 and #value2 ~= 0 then
		local v = value:find("\n") ~= nil or value2:find("\n") ~= nil

		local v2 = diffStringsRaw
		local v3

		if v then
			v3 = value .. "\n" or value
		else
			v3 = value
		end

		local v4

		if v then
			v4 = value2 .. "\n" or value2
		else
			v4 = value2
		end

		local v5 = v2(v3, v4, true)

		if hasCommonDiff(v5, v) then
			local diffOptions = normalizeDiffOptions(p)
			return printDiffLines(GetAlignedDiffs(v5, diffOptions.changeColor), diffOptions)
		end
	end

	return diffLinesUnified(value:split("\n"), value2:split("\n"), p)
end

diffStringsRaw = function(p: string, p2: string, flag: boolean)
	local diffStrings = DiffStrings(p, p2)

	if flag then
		cleanupSemantic(diffStrings)
	end

	return diffStrings
end

return { diffStringsUnified = diffStringsUnified, diffStringsRaw = diffStringsRaw }