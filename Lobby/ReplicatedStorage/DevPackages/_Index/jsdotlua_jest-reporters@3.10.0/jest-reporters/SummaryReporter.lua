local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean
local set = luaupolyfill.Set

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local BaseReporter = require(script.Parent:WaitForChild("BaseReporter"))
local default = BaseReporter.default
local getResultHeader = require(script.Parent:WaitForChild("getResultHeader"))
local default2 = getResultHeader.default
local getSnapshotSummary = require(script.Parent:WaitForChild("getSnapshotSummary"))
local default3 = getSnapshotSummary.default
require(script.Parent:WaitForChild("types"))

local utils = require(script.Parent:WaitForChild("utils"))
local getSummary = utils.getSummary

local v = set.new({
	"prepublish",
	"publish",
	"postpublish",
	"preinstall",
	"install",
	"postinstall",
	"preuninstall",
	"uninstall",
	"postuninstall",
	"preversion",
	"version",
	"postversion",
	"pretest",
	"test",
	"posttest",
	"prestop",
	"stop",
	"poststop",
	"prestart",
	"start",
	"poststart",
	"prerestart",
	"restart",
	"postrestart"
})

local npm_config_user_agent = nil
local npm_lifecycle_event = nil
local npm_lifecycle_script = nil

local object = setmetatable({}, { __index = default })

object.__index = object
object.filename = "SummaryReporter"

function object.new(globalConfig, p)
	local self = setmetatable(default.new(p), object)

	if p then
		npm_lifecycle_script = p.env.npm_lifecycle_script
		npm_lifecycle_event = p.env.npm_lifecycle_event
		npm_config_user_agent = p.env.npm_config_user_agent
	end

	self._globalConfig = globalConfig
	self._estimatedTime = 0

	return self
end

function object:_write(p: string)
	self._process.stderr:write(p)
end

function object:onRunStart(p, p2)
	default.onRunStart(self, p, p2)
	self._estimatedTime = p2.estimatedTime
end

function object:onRunComplete(p, data)
	local numTotalTestSuites = data.numTotalTestSuites
	local testResults = data.testResults
	local wasInterrupted = data.wasInterrupted

	if boolean.toJSBoolean(numTotalTestSuites) then
		local testResult = testResults[#testResults]

		if
			boolean.toJSBoolean(self._globalConfig.verbose)
			and boolean.toJSBoolean(testResult)
			and not (boolean.toJSBoolean(testResult.numFailingTests) or boolean.toJSBoolean(testResult.testExecError))
		then
			self:log("")
		end

		self:_printSummary(data, self._globalConfig)
		self:_printSnapshotSummary(data.snapshot, self._globalConfig)

		if boolean.toJSBoolean(numTotalTestSuites) then
			local v2 = getSummary(data, { estimatedTime = self._estimatedTime })

			if not boolean.toJSBoolean(self._globalConfig.silent) then
				local v3

				if boolean.toJSBoolean(wasInterrupted) then
					v3 = chalk.bold(chalk.red("Test run was interrupted."))
				else
					v3 = self:_getTestSummary(p, self._globalConfig)
				end

				v2 ..= "\n" .. v3
			end

			self:log(v2)
		end
	end
end

function object:_printSnapshotSummary(data, p)
	if
		boolean.toJSBoolean(data.added)
		or boolean.toJSBoolean(data.filesRemoved)
		or boolean.toJSBoolean(data.unchecked)
		or boolean.toJSBoolean(data.unmatched)
		or boolean.toJSBoolean(data.updated)
	then
		local v2 = boolean.toJSBoolean(npm_lifecycle_event) and npm_lifecycle_event or ""
		local v3 = boolean.toJSBoolean(v:has(v2)) and "" or "run "
		local v4

		if typeof(npm_config_user_agent) == "string" then
			v4 = string.match(npm_config_user_agent or "", "yarn") ~= nil
		else
			v4 = false
		end

		local v5 = boolean.toJSBoolean(v4) and "yarn" or "npm"
		local v6 = typeof(npm_lifecycle_script) == "string"
			and boolean.toJSBoolean(string.match(npm_lifecycle_script or "", "jest"))

		local v7 = default3(
			data,
			p,
			not (boolean.toJSBoolean(v2) and v6) and "re-run jest with `-u`" or ("run `%s -u`"):format(v5 .. " " .. v3 .. v2 .. (v4 and "" or " --"))
		)
		array.forEach(v7, function(p2)
			self:log(p2)
		end)
		self:log("")
	end
end

function object:_printSummary(data, p)
	if (data.numFailedTests or 0) + (data.numRuntimeErrorTestSuites or 0) > 0 and data.numTotalTestSuites > 20 then
		self:log(chalk.bold("Summary of all failing tests"))
		array.forEach(data.testResults, function(p2)
			local failureMessage = p2.failureMessage

			if boolean.toJSBoolean(failureMessage) then
				self:_write(default2(p2, p) .. "\n" .. failureMessage .. "\n")
			end
		end)
		self:log("")
	end
end

function object:_getTestSummary(p, data)
	local function getMatchingTestsInfo() -- 1 equivalent call inferred from this helper
		return chalk.dim(" matching")
	end

	local v2 = ""

	if data.runTestsByPath then
		v2 = chalk.dim(" within paths")
	elseif boolean.toJSBoolean(data.testPathPattern) then
		v2 = getMatchingTestsInfo() -- inferred equivalent call
	end

	local v3 = ""

	if data.runTestsByPath then
		v3 = " " .. array.join(array.map(data.nonFlagArgs, function(p2)
			return ("\"%s\""):format(p2)
		end), ", ")
	elseif data.testNamePattern ~= nil then
		v3 = chalk.dim(" with tests matching ") .. ("\"%s\""):format(data.testNamePattern)
	end

	local v4 = not (p.size > 1) and "" or chalk.dim(" in ") .. tostring(p.size) .. chalk.dim(" projects")

	return chalk.dim("Ran all test suites") .. v2 .. v3 .. v4 .. chalk.dim(".")
end

return { default = object }