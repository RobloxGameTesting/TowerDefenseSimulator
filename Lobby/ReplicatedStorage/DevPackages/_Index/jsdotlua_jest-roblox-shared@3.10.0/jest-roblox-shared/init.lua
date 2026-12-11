local nodeUtils = require(script:WaitForChild("nodeUtils"))

local JestRobloxShared = {
	cleanLoadStringStack = require(script:WaitForChild("cleanLoadStringStack")),
	dedent = 0,
	escapePatternCharacters = 0,
	ensureDirectoryExists = 0,
	getDataModelService = 0,
	getParent = 0,
	expect = 0,
	getRelativePath = 0,
	RobloxInstance = 0,
	nodeUtils = 0,
	normalizePromiseError = 0,
	pruneDeps = 0,
	redactStackTrace = 0
}
local dedent = require(script:WaitForChild("dedent"))
JestRobloxShared.dedent = dedent.dedent
local escapePatternCharacters = require(script:WaitForChild("escapePatternCharacters"))
JestRobloxShared.escapePatternCharacters = escapePatternCharacters.escapePatternCharacters
JestRobloxShared.ensureDirectoryExists = require(script:WaitForChild("ensureDirectoryExists"))
JestRobloxShared.getDataModelService = require(script:WaitForChild("getDataModelService"))
JestRobloxShared.getParent = require(script:WaitForChild("getParent"))
JestRobloxShared.expect = require(script:WaitForChild("expect"))
JestRobloxShared.getRelativePath = require(script:WaitForChild("getRelativePath"))
JestRobloxShared.RobloxInstance = require(script:WaitForChild("RobloxInstance"))
JestRobloxShared.nodeUtils = nodeUtils
JestRobloxShared.normalizePromiseError = require(script:WaitForChild("normalizePromiseError"))
JestRobloxShared.pruneDeps = require(script:WaitForChild("pruneDeps"))
JestRobloxShared.redactStackTrace = require(script:WaitForChild("redactStackTrace"))

local Writeable = require(script:WaitForChild("Writeable"))
JestRobloxShared.Writeable = Writeable.Writeable

return JestRobloxShared