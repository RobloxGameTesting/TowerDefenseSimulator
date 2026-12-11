local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local str = luaupolyfill.String

local Utils = {}

local path = require(script.Parent.Parent:WaitForChild("path"))
local path2 = path.path
local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

local function fn(value: string)
	return value:gsub("\\", "/")
end

require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local formatTime = jestutil.formatTime
local pluralize = jestutil.pluralize

require(script.Parent:WaitForChild("types"))

local relativePath
local renderTime

function Utils.printDisplayName(p)
	local displayName = p.displayName

	local function fn2(...)
		return chalk.reset(chalk.inverse(chalk.white(...)))
	end

	if not boolean.toJSBoolean(displayName) then
		return ""
	end

	local color, v

	if displayName == nil then
		color = nil
	else
		v = displayName.name
		color = displayName.color
	end

	local function fn3(...)
		if boolean.toJSBoolean(color) and chalk[color] ~= nil then
			return chalk.reset(chalk.inverse(chalk[color](...)))
		end

		return fn2(...)
	end

	if chalk.supportsColor == nil or chalk.supportsColor == true then
		return (fn3((" %s "):format(v)))
	end

	return v
end

function Utils.trimAndFormatPath(p: number, p2, p3: string, p4: number)
	local v = p4 - p
	local v2 = relativePath(p2, p3)
	local basename = v2.basename
	local dirname = v2.dirname

	local v3 = utf8.len(dirname .. path2.sep .. basename)
	assert(v3 ~= nil)

	if v3 <= v then
		return fn(chalk.dim(dirname .. path2.sep) .. chalk.bold(basename))
	end

	local v4 = utf8.len(basename)
	assert(v4)

	if v4 + 4 < v then
		local v5 = v - 4 - v4

		local v6 = "..." .. str.slice(dirname, utf8.len(dirname) - v5 + 1, utf8.len(dirname) + 1)

		return fn(chalk.dim(v6 .. path2.sep) .. chalk.bold(basename))
	elseif v4 + 4 == v then
		return fn(chalk.dim("..." .. path2.sep) .. chalk.bold(basename))
	else
		return fn(chalk.bold("..." .. str.slice(basename, v4 - v - 4, v4 + 1)))
	end
end

function Utils.formatTestPath(p, p2)
	local v = relativePath(p, p2)
	local dirname = v.dirname
	local basename = v.basename
	return fn(chalk.dim(dirname .. path2.sep) .. chalk.bold(basename))
end

relativePath = function(_, p: string)
	local dirname = path2:dirname(p)
	return { basename = path2:basename(p), dirname = dirname }
end

Utils.relativePath = relativePath

local function getValuesCurrentTestCases(p)
	local v = p == nil and {} or p

	local count = 0
	local count2 = 0
	local count3 = 0
	local count4 = 0
	local count5 = 0
	array.forEach(v, function(p2)
		local status = p2.testCaseResult.status

		if status == "failed" then
			count += 1
		elseif status == "passed" then
			count2 += 1
		elseif status == "skipped" then
			count3 += 1
		elseif status == "todo" then
			count4 += 1
		end

		count5 += 1
	end)

	return {
		numFailingTests = count,
		numPassingTests = count2,
		numPendingTests = count3,
		numTodoTests = count4,
		numTotalTests = count5
	}
end

function Utils.getSummary(data, data2)
	local v = (DateTime.now().UnixTimestampMillis - data.startTime) / 1000

	if data2 ~= nil and data2.roundTime then
		v = math.floor(v)
	end

	local v2

	if data2 ~= nil then
		v2 = data2.currentTestCases
	end

	local valuesCurrentTestCases = getValuesCurrentTestCases(v2)

	local v3 = data2 == nil and 0 or data2.estimatedTime or 0
	local snapshot = data.snapshot
	local added = snapshot.added
	local unmatched = snapshot.unmatched
	local unchecked = snapshot.unchecked
	local filesRemoved = snapshot.filesRemoved
	local didUpdate = snapshot.didUpdate
	local matched = snapshot.matched
	local total = snapshot.total
	local updated = snapshot.updated
	local numFailedTestSuites = data.numFailedTestSuites or 0
	local numPassedTestSuites = data.numPassedTestSuites or 0
	local numPendingTestSuites = data.numPendingTestSuites or 0
	local v4 = numFailedTestSuites + numPassedTestSuites
	local numTotalTestSuites = data.numTotalTestSuites or 0
	local numFailedTests = data.numFailedTests or 0
	local numPassedTests = data.numPassedTests or 0
	local numPendingTests = data.numPendingTests or 0
	local numTodoTests = data.numTodoTests or 0
	local numTotalTests = data.numTotalTests or 0
	local v5 = data2 == nil and 0 or data2.width or 0

	local bold = chalk.bold("Test Suites: ")
	local v6 = not (numFailedTestSuites > 0) and ""
		or chalk.bold(chalk.red(("%d failed"):format(numFailedTestSuites))) .. ", "
	local v7 = not (numPendingTestSuites > 0) and ""
		or chalk.bold(chalk.yellow(("%d skipped"):format(numPendingTestSuites))) .. ", "
	local v8 = not (numPassedTestSuites > 0) and ""
		or chalk.bold(chalk.green(("%d passed"):format(numPassedTestSuites))) .. ", "
	local v9

	if v4 == numTotalTestSuites then
		v9 = tostring(numTotalTestSuites)
	else
		v9 = tostring(v4) .. " of " .. tostring(numTotalTestSuites)
	end

	local v10 = bold .. v6 .. v7 .. v8 .. v9 .. " total"

	local v11 = numFailedTests + valuesCurrentTestCases.numFailingTests
	local v12 = numPendingTests + valuesCurrentTestCases.numPendingTests
	local v13 = numTodoTests + valuesCurrentTestCases.numTodoTests
	local v14 = numPassedTests + valuesCurrentTestCases.numPassingTests
	local v15 = numTotalTests + valuesCurrentTestCases.numTotalTests

	local v16 = {
		v10,
		chalk.bold("Tests:       ") .. (not (v11 > 0) and "" or chalk.bold(chalk.red(("%d failed"):format(v11))) .. ", ") .. (not (v12 > 0) and "" or chalk.bold(chalk.yellow(("%d skipped"):format(v12))) .. ", ") .. (not (v13 > 0) and "" or chalk.bold(chalk.magenta(("%d todo"):format(v13))) .. ", ") .. (not (v14 > 0) and "" or chalk.bold(chalk.green(("%d passed"):format(v14))) .. ", ") .. ("%d total"):format(v15),
		chalk.bold("Snapshots:   ") .. (not (unmatched > 0) and "" or chalk.bold(chalk.red(("%d failed"):format(unmatched))) .. ", ") .. ((not boolean.toJSBoolean(unchecked) or didUpdate) and "" or chalk.bold(chalk.yellow(("%d obsolete"):format(unchecked))) .. ", ") .. (not (boolean.toJSBoolean(unchecked) and didUpdate) and "" or chalk.bold(chalk.green(("%d removed"):format(unchecked))) .. ", ") .. ((not boolean.toJSBoolean(filesRemoved) or didUpdate) and "" or chalk.bold(chalk.yellow(pluralize("file", filesRemoved) .. " obsolete")) .. ", ") .. (not (boolean.toJSBoolean(filesRemoved) and didUpdate) and "" or chalk.bold(chalk.green(pluralize("file", filesRemoved) .. " removed")) .. ", ") .. (not boolean.toJSBoolean(updated) and "" or chalk.bold(chalk.green(("%d updated"):format(updated))) .. ", ") .. (not boolean.toJSBoolean(added) and "" or chalk.bold(chalk.green(("%d written"):format(added))) .. ", ") .. (not boolean.toJSBoolean(matched) and "" or chalk.bold(chalk.green(("%d passed"):format(matched))) .. ", ") .. ("%d total"):format(total),
		(renderTime(v, v3, v5))
	}
	return array.join(v16, "\n")
end

renderTime = function(p: number, p2: number, p3: number)
	local v

	if boolean.toJSBoolean(p2) and p2 + 1 <= p then
		v = chalk.bold(chalk.yellow(formatTime(p, 0)))
	else
		v = formatTime(p, 0)
	end

	local time = chalk.bold("Time:") .. ("        %s"):format(v)

	if p < p2 then
		time ..= (", estimated %s"):format(formatTime(p2, 0))
	end

	local toJSBoolean = boolean.toJSBoolean
	local v2

	if p2 > 2 then
		v2 = p < p2 and p3
	else
		v2 = false
	end

	if not toJSBoolean(v2) then
		return time
	end

	local v3 = math.min(40, p3)
	local v4 = math.min(math.floor(p / p2 * v3), v3)

	if v3 >= 2 then
		time ..= "\n" .. chalk.green("█"):rep(v4) .. tostring(chalk.white("█"):rep(v3 - v4))
	end

	return time
end

function Utils.wrapAnsiString(p: string, _: number)
	return p
end

return Utils