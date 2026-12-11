local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean

local GetResultHeader = {}

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local formatTime = jestutil.formatTime

local utils = require(script.Parent:WaitForChild("utils"))
local formatTestPath = utils.formatTestPath
local printDisplayName = utils.printDisplayName

local function fn(...)
	return chalk.reset(chalk.bold(chalk.bgRed(...)))
end

local v = chalk.supportsColor ~= nil and chalk.supportsColor ~= true and "FAIL"
	or chalk.reset(chalk.inverse(chalk.bold(chalk.red(string.format(" %s ", "FAIL")))))

local v2 = chalk.supportsColor ~= nil and chalk.supportsColor ~= true and "PASS"
	or chalk.reset(chalk.inverse(chalk.bold(chalk.green(string.format(" %s ", "PASS")))))

function GetResultHeader:default(p, p2)
	local v3 = formatTestPath(p2 or p, self.testFilePath)

	if self.numFailingTests == nil then
		self.numFailingTests = 0
	end

	local v4

	if self.numFailingTests > 0 or self.testExecError ~= nil then
		v4 = v
	else
		v4 = v2
	end

	local v5 = {}

	if self.perfStats ~= nil and boolean.toJSBoolean(self.perfStats.slow) then
		local v6 = self.perfStats.runtime / 1000
		table.insert(v5, fn(formatTime(v6, 0)))
	end

	local function fn2(memoryUsage: number) -- 1 equivalent call inferred from this helper
		return (math.floor(memoryUsage / 1024 / 1024))
	end

	if self.memoryUsage ~= nil then
		table.insert(v5, (" %sMB heap size"):format((tostring(fn2(self.memoryUsage))))) -- inferred equivalent call
	end

	local v6 = (p2 == nil or not boolean.toJSBoolean(p2.displayName)) and "" or printDisplayName(p2) .. " "

	return string.format("%s %s%s %s", v4, v6, v3, table.concat(v5, " "))
end

return GetResultHeader