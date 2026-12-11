local combined = require(script.Parent:WaitForChild("combined"))
return {
	["injectGlobalErrorHandlers"] = combined.injectGlobalErrorHandlers,
	restoreGlobalErrorHandlers = combined.restoreGlobalErrorHandlers
}