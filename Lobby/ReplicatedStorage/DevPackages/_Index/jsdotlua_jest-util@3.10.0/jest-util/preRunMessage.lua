local PreRunMessage = {}

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))
local clearLine = require(script.Parent:WaitForChild("clearLine"))
local default = clearLine.default
local isInteractive = require(script.Parent:WaitForChild("isInteractive"))
local default2 = isInteractive.default

require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))

function PreRunMessage.print(object)
	if default2 then
		object:write(chalk.bold.dim("Determining test suites to run..."))
	end
end

function PreRunMessage.remove(p)
	if default2 then
		default(p)
	end
end

return PreRunMessage