require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))

require(script.Parent.Parent.Parent:WaitForChild("jest-types"))

local jestrobloxshared = require(script.Parent.Parent.Parent:WaitForChild("jest-roblox-shared"))
local json = jestrobloxshared.nodeUtils.JSON

local function logDebugMessages(globalConfig, configs, object)
	object:write(json.stringify({
		configs = configs,
		globalConfig = globalConfig,
		version = "27.4.7"
	}, nil, "  ") .. "\n")
end

return { default = logDebugMessages }