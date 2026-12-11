local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

local function getNoTestFoundPassWithNoTests()
	return chalk.bold("No tests found, exiting with code 0")
end

return { default = getNoTestFoundPassWithNoTests }