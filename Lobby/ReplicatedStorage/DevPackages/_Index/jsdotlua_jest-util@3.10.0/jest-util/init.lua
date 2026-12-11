local luaupolyfill = require(script.Parent:WaitForChild("luau-polyfill"))
local object = luaupolyfill.Object

local clearLine = require(script:WaitForChild("clearLine"))
local JestUtil = {}

JestUtil.clearLine = clearLine.default
local createDirectory = require(script:WaitForChild("createDirectory"))
JestUtil.createDirectory = createDirectory.default
local ErrorWithStack = require(script:WaitForChild("ErrorWithStack"))
JestUtil.ErrorWithStack = ErrorWithStack.default

local installCommonGlobals = require(script:WaitForChild("installCommonGlobals"))
JestUtil.installCommonGlobals = installCommonGlobals().default

local isInteractive = require(script:WaitForChild("isInteractive"))
JestUtil.isInteractive = isInteractive.default
local isPromise = require(script:WaitForChild("isPromise"))
JestUtil.isPromise = isPromise.default
local setGlobal = require(script:WaitForChild("setGlobal"))
JestUtil.setGlobal = setGlobal.default
local deepCyclicCopy = require(script:WaitForChild("deepCyclicCopy"))
JestUtil.deepCyclicCopy = deepCyclicCopy.default
local convertDescriptorToString = require(script:WaitForChild("convertDescriptorToString"))
JestUtil.convertDescriptorToString = convertDescriptorToString.default
local specialChars = require(script:WaitForChild("specialChars"))
object.assign(JestUtil, specialChars)
JestUtil.specialChars = specialChars

JestUtil.ARROW = specialChars.ARROW
JestUtil.ICONS = specialChars.ICONS
JestUtil.CLEAR = specialChars.CLEAR

local testPathPatternToRegExp = require(script:WaitForChild("testPathPatternToRegExp"))
JestUtil.testPathPatternToRegExp = testPathPatternToRegExp.default
local globsToMatcher = require(script:WaitForChild("globsToMatcher"))
JestUtil.globsToMatcher = globsToMatcher.default
local preRunMessage = require(script:WaitForChild("preRunMessage"))
JestUtil.preRunMessage = preRunMessage

JestUtil.print = preRunMessage.print
JestUtil.remove = preRunMessage.remove

local pluralize = require(script:WaitForChild("pluralize"))
JestUtil.pluralize = pluralize.default
local formatTime = require(script:WaitForChild("formatTime"))
JestUtil.formatTime = formatTime.default

return JestUtil