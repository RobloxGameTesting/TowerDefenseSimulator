local jestcore = require(script.Parent:WaitForChild("jest-core"))
return {
	["SearchSource"] = jestcore.SearchSource,
	TestWatcher = jestcore.TestWatcher,
	createTestScheduler = jestcore.createTestScheduler,
	runCLI = jestcore.runCLI
}