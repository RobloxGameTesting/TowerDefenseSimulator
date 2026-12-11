require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local diffsequences = require(script.Parent.Parent:WaitForChild("diff-sequences"))

local CleanupSemantic = require(script.Parent:WaitForChild("CleanupSemantic"))
local DIFF_DELETE = CleanupSemantic.DIFF_DELETE
local DIFF_EQUAL = CleanupSemantic.DIFF_EQUAL
local DIFF_INSERT = CleanupSemantic.DIFF_INSERT
local Diff = CleanupSemantic.Diff

local JoinAlignedDiffs = require(script.Parent:WaitForChild("JoinAlignedDiffs"))
local joinAlignedDiffsExpand = JoinAlignedDiffs.joinAlignedDiffsExpand
local JoinAlignedDiffs2 = require(script.Parent:WaitForChild("JoinAlignedDiffs"))
local joinAlignedDiffsNoExpand = JoinAlignedDiffs2.joinAlignedDiffsNoExpand

local NormalizeDiffOptions = require(script.Parent:WaitForChild("NormalizeDiffOptions"))
local normalizeDiffOptions = NormalizeDiffOptions.normalizeDiffOptions

require(script.Parent:WaitForChild("types"))

local diffLinesRaw

local function isEmptyString(list): boolean -- 6 equivalent calls inferred from this helper
	return #list == 1 and #list[1] == 0
end

local function countChanges(list)
	local count = 0
	local count2 = 0

	for _, item in ipairs(list) do
		local v = item[1]

		if v == DIFF_DELETE then
			count += 1
		elseif v == DIFF_INSERT then
			count2 += 1
		end
	end

	return { a = count, b = count2 }
end

local function printAnnotation(data, p)
	local aAnnotation = data.aAnnotation
	local aColor = data.aColor
	local aIndicator = data.aIndicator
	local bAnnotation = data.bAnnotation
	local bColor = data.bColor
	local bIndicator = data.bIndicator
	local includeChangeCounts = data.includeChangeCounts

	if data.omitAnnotationLines then
		return ""
	end

	local v, v2

	if includeChangeCounts then
		local a = tostring(p.a)
		local b = tostring(p.b)

		local v3 = #bAnnotation - #aAnnotation
		local v4 = string.rep(" ", (math.max(0, v3)))
		local v5 = string.rep(" ", (math.max(0, -v3)))

		local v6 = #b - #a
		local v7 = string.rep(" ", (math.max(0, v6)))
		local v8 = string.rep(" ", (math.max(0, -v6)))

		v = v4 .. "  " .. aIndicator .. " " .. v7 .. a
		v2 = v5 .. "  " .. bIndicator .. " " .. v8 .. b
	else
		v = ""
		v2 = ""
	end

	return aColor(aIndicator .. " " .. aAnnotation .. v) .. "\n" .. bColor(bIndicator .. " " .. bAnnotation .. v2) .. "\n\n"
end

local function printDiffLines(p, p2)
	if p2.expand then
		return printAnnotation(p2, countChanges(p)) .. joinAlignedDiffsExpand(p, p2)
	end

	return printAnnotation(p2, countChanges(p)) .. joinAlignedDiffsNoExpand(p, p2)
end

local function diffLinesUnified(list, list2, p)
	local v = isEmptyString(list) and {} or list -- inferred equivalent call
	local emptyString = isEmptyString(list2) -- inferred equivalent call
	return printDiffLines(diffLinesRaw(v, emptyString and {} or list2), normalizeDiffOptions(p))
end

local function diffLinesUnified2(list, list2, list3, list4, p)
	if isEmptyString(list) and isEmptyString(list3) then -- inferred equivalent call
		list = {}
		list3 = {}
	end

	if isEmptyString(list2) and isEmptyString(list4) then -- inferred equivalent call
		list2 = {}
		list4 = {}
	end

	if #list ~= #list3 or #list2 ~= #list4 then
		return diffLinesUnified(list, list2, p)
	end

	local v = diffLinesRaw(list3, list4)
	local count = 0
	local count2 = 0

	for _, v2 in ipairs(v) do
		local v3 = v2[1]

		if v3 == DIFF_DELETE then
			v2[2] = list[count + 1]
			count += 1
		else
			if v3 == DIFF_INSERT then
				v2[2] = list2[count2 + 1]
			else
				v2[2] = list2[count2 + 1]
				count += 1
			end

			count2 += 1
		end
	end

	return printDiffLines(v, normalizeDiffOptions(p))
end

diffLinesRaw = function(list, list2)
	local count = #list
	local count2 = #list2

	local result = {}
	local count3 = 0
	local count4 = 0
	diffsequences(count, count2, function(p: number, p2: number): boolean
		return list[p + 1] == list2[p2 + 1]
	end, function(p: number, p2: number, p3: number)
		while count3 ~= p2 do
			table.insert(result, Diff.new(DIFF_DELETE, list[count3 + 1]))
			count3 += 1
		end

		while count4 ~= p3 do
			table.insert(result, Diff.new(DIFF_INSERT, list2[count4 + 1]))
			count4 += 1
		end

		while p ~= 0 do
			table.insert(result, Diff.new(DIFF_EQUAL, list2[count4 + 1]))
			p -= 1
			count3 += 1
			count4 += 1
		end
	end)

	while count3 ~= count do
		table.insert(result, Diff.new(DIFF_DELETE, list[count3 + 1]))
		count3 += 1
	end

	while count4 ~= count2 do
		table.insert(result, Diff.new(DIFF_INSERT, list2[count4 + 1]))
		count4 += 1
	end

	return result
end

return {
	printDiffLines = printDiffLines,
	diffLinesUnified = diffLinesUnified,
	diffLinesUnified2 = diffLinesUnified2,
	diffLinesRaw = diffLinesRaw
}