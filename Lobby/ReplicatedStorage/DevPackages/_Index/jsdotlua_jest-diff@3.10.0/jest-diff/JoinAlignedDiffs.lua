local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array

local CleanupSemantic = require(script.Parent:WaitForChild("CleanupSemantic"))
local DIFF_DELETE = CleanupSemantic.DIFF_DELETE
local DIFF_EQUAL = CleanupSemantic.DIFF_EQUAL
local DIFF_INSERT = CleanupSemantic.DIFF_INSERT

require(script.Parent:WaitForChild("types"))

local function formatTrailingSpaces(value: string, callback) -- 1 equivalent call inferred from this helper
	return value:gsub("%s+$", function(p)
		return callback(p)
	end)
end

local function printDiffLine(list: string, flag: boolean, callback, p: string, callback2, emptyFirstOrLastLinePlaceholder: string)
	if #list ~= 0 then
		return callback(p .. " " .. formatTrailingSpaces(list, callback2)) -- inferred equivalent call
	end

	if p ~= " " then
		return callback(p)
	end

	if flag and #emptyFirstOrLastLinePlaceholder ~= 0 then
		return callback(p .. " " .. emptyFirstOrLastLinePlaceholder)
	end

	return ""
end

local function printDeleteLine(p: string, flag: boolean, data)
	return printDiffLine(
		p,
		flag,
		data.aColor,
		data.aIndicator,
		data.changeLineTrailingSpaceColor,
		data.emptyFirstOrLastLinePlaceholder
	)
end

local function printInsertLine(p: string, flag: boolean, data)
	return printDiffLine(
		p,
		flag,
		data.bColor,
		data.bIndicator,
		data.changeLineTrailingSpaceColor,
		data.emptyFirstOrLastLinePlaceholder
	)
end

local function printCommonLine(p: string, flag: boolean, data)
	return printDiffLine(
		p,
		flag,
		data.commonColor,
		data.commonIndicator,
		data.commonLineTrailingSpaceColor,
		data.emptyFirstOrLastLinePlaceholder
	)
end

local function createPatchMark(p: number, p2: number, p3: number, p4: number, p5) -- 2 equivalent calls inferred from this helper
	return p5.patchColor(string.format("@@ -%d,%d +%d,%d @@", p + 1, p2 - p, p3 + 1, p4 - p3))
end

local JoinAlignedDiffs = {}

function JoinAlignedDiffs.joinAlignedDiffsNoExpand(list, p)
	local count = #list
	local contextLines = p.contextLines
	local v = contextLines + contextLines
	local v2 = count
	local count2 = 0
	local count3 = 0
	local flag = false

	while count2 ~= count do
		local v3 = count2

		while count2 ~= count and list[count2 + 1][1] == DIFF_EQUAL do
			count2 += 1
		end

		if v3 ~= count2 then
			if v3 == 0 then
				if contextLines < count2 then
					v2 -= count2 - contextLines
					flag = true
				end
			elseif count2 == count then
				local v4 = count2 - v3

				if contextLines < v4 then
					v2 -= v4 - contextLines
					flag = true
				end
			else
				local v4 = count2 - v3

				if v < v4 then
					v2 -= v4 - v
					count3 += 1
				end
			end
		end

		while count2 ~= count and list[count2 + 1][1] ~= DIFF_EQUAL do
			count2 += 1
		end
	end

	local v3 = count3 ~= 0 or flag

	if count3 == 0 then
		if flag then
			v2 += 1
		end
	else
		v2 += count3 + 1
	end

	local v4 = v2 - 1

	local v5 = {}

	local v6 = 0

	if v3 then
		table.insert(v5, "")
	end

	local v7 = 0
	local v8 = 0
	local v9 = 0
	local v10 = 0
	local count4 = 0

	local function fn(p2: string) -- 5 equivalent calls inferred from this helper
		local count5 = #v5
		table.insert(v5, printCommonLine(p2, count5 == 0 or count5 == v4, p))
		v9 += 1
		v10 += 1
	end

	local function fn2(p2: string) -- 1 equivalent call inferred from this helper
		local count5 = #v5
		table.insert(v5, printDeleteLine(p2, count5 == 0 or count5 == v4, p))
		v9 += 1
	end

	local function fn3(p2: string) -- 1 equivalent call inferred from this helper
		local count5 = #v5
		table.insert(v5, printInsertLine(p2, count5 == 0 or count5 == v4, p))
		v10 += 1
	end

	while count4 ~= count do
		local v11 = count4

		while count4 ~= count and list[count4 + 1][1] == DIFF_EQUAL do
			count4 += 1
		end

		if v11 ~= count4 then
			if v11 == 0 then
				if contextLines < count4 then
					v11 = count4 - contextLines

					v9 = v11
					v10 = v11
					v8 = v11
					v7 = v8
				end

				while v11 ~= count4 do
					fn(list[v11 + 1][2]) -- inferred equivalent call
					v11 += 1
				end
			elseif count4 == count then
				local v12

				if contextLines < count4 - v11 then
					v12 = v11 + contextLines
				else
					v12 = count4
				end

				while v11 ~= v12 do
					fn(list[v11 + 1][2]) -- inferred equivalent call
					v11 += 1
				end
			else
				local v12 = count4 - v11

				if v < v12 then
					local v13 = v11 + contextLines

					while v11 ~= v13 do
						fn(list[v11 + 1][2]) -- inferred equivalent call
						v11 += 1
					end

					local v14 = v6 + 1
					v5[v14] = createPatchMark(v7, v9, v8, v10, p) -- inferred equivalent call
					v6 = #v5
					table.insert(v5, "")

					local v15 = v12 - v
					v7 = v9 + v15
					v8 = v10 + v15
					v9 = v7
					v10 = v8

					local v16 = count4 - contextLines

					while v16 ~= count4 do
						fn(list[v16 + 1][2]) -- inferred equivalent call
						v16 += 1
					end
				else
					while v11 ~= count4 do
						fn(list[v11 + 1][2]) -- inferred equivalent call
						v11 += 1
					end
				end
			end
		end

		while count4 ~= count and list[count4 + 1][1] == DIFF_DELETE do
			fn2(list[count4 + 1][2]) -- inferred equivalent call
			count4 += 1
		end

		while count4 ~= count and list[count4 + 1][1] == DIFF_INSERT do
			fn3(list[count4 + 1][2]) -- inferred equivalent call
			count4 += 1
		end
	end

	if v3 then
		local v11 = v6 + 1
		v5[v11] = createPatchMark(v7, v9, v8, v10, p) -- inferred equivalent call
	end

	return table.concat(v5, "\n")
end

function JoinAlignedDiffs.joinAlignedDiffsExpand(p, p2)
	return table.concat(array.map(p, function(list, p3: number, list2)
		local item = list[2]

		local v = p3 == 1 or p3 == #list2

		local item2 = list[1]

		if item2 == DIFF_DELETE then
			return printDeleteLine(item, v, p2)
		end

		if item2 == DIFF_INSERT then
			return printInsertLine(item, v, p2)
		end

		return printCommonLine(item, v, p2)
	end), "\n")
end

return JoinAlignedDiffs