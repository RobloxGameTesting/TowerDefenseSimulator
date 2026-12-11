local getResultHeader = require(script:WaitForChild("getResultHeader"))
local default = getResultHeader.default
local getSnapshotStatus = require(script:WaitForChild("getSnapshotStatus"))
local default2 = getSnapshotStatus.default
local getSnapshotSummary = require(script:WaitForChild("getSnapshotSummary"))
local default3 = getSnapshotSummary.default

local utils = require(script:WaitForChild("utils"))
local formatTestPath = utils.formatTestPath
local getSummary = utils.getSummary
local printDisplayName = utils.printDisplayName
local relativePath = utils.relativePath
local trimAndFormatPath = utils.trimAndFormatPath

local BaseReporter = require(script:WaitForChild("BaseReporter"))
local JestReporters = {}

JestReporters.BaseReporter = BaseReporter.default

local DefaultReporter = require(script:WaitForChild("DefaultReporter"))
JestReporters.DefaultReporter = DefaultReporter.default

local SummaryReporter = require(script:WaitForChild("SummaryReporter"))
JestReporters.SummaryReporter = SummaryReporter.default

local VerboseReporter = require(script:WaitForChild("VerboseReporter"))
JestReporters.VerboseReporter = VerboseReporter.default

require(script:WaitForChild("types"))

JestReporters.utils = {
	formatTestPath = formatTestPath,
	getResultHeader = default,
	getSnapshotStatus = default2,
	getSnapshotSummary = default3,
	getSummary = getSummary,
	printDisplayName = printDisplayName,
	relativePath = relativePath,
	trimAndFormatPath = trimAndFormatPath
}

return JestReporters