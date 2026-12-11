require(script.Parent.Parent.Parent:WaitForChild("jest-types"))

local types = require(script.Parent:WaitForChild("types"))
local STATE_SYM = types.STATE_SYM

return {
	ROOT_DESCRIBE_BLOCK_NAME = "ROOT_DESCRIBE_BLOCK",
	getState = function()
		return _G[STATE_SYM]
	end
}