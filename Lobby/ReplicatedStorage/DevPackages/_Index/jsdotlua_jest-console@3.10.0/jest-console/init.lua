local JestConsole = {}

JestConsole.helpers = require(script:WaitForChild("helpers"))

JestConsole.Console = require(script:WaitForChild("Console"))

local BufferedConsole = require(script:WaitForChild("BufferedConsole"))
JestConsole.BufferedConsole = BufferedConsole.default

local CustomConsole = require(script:WaitForChild("CustomConsole"))
JestConsole.CustomConsole = CustomConsole.default

local NullConsole = require(script:WaitForChild("NullConsole"))
JestConsole.NullConsole = NullConsole.default

local getConsoleOutput = require(script:WaitForChild("getConsoleOutput"))
JestConsole.getConsoleOutput = getConsoleOutput.default

require(script:WaitForChild("types"))

return JestConsole