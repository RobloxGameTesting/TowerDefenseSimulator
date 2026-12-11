local SearchSource = require(script:WaitForChild("SearchSource"))
local JestCore = {}

JestCore.SearchSource = SearchSource.default
local TestScheduler = require(script:WaitForChild("TestScheduler"))
JestCore.createTestScheduler = TestScheduler.createTestScheduler
local TestWatcher = require(script:WaitForChild("TestWatcher"))
JestCore.TestWatcher = TestWatcher.default
local cli = require(script:WaitForChild("cli"))
JestCore.runCLI = cli.runCLI

return JestCore