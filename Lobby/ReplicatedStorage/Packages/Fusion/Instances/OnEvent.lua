local parent = script.Parent.Parent
require(parent.PubTypes)
local logError = require(parent.Logging.logError)

local function getProperty_unsafe(p, p2: string)
	return p[p2]
end

local function OnEvent(p: string)
	return {
		type = "SpecialKey",
		kind = "OnEvent",
		stage = "observer",
		apply = function(_, callback, p2, connections)
			local instance = p2.instance
			local success, result = pcall(getProperty_unsafe, instance, p)

			if not success or typeof(result) ~= "RBXScriptSignal" then
				logError("cannotConnectEvent", nil, instance.ClassName, p)
			elseif typeof(callback) == "function" then
				table.insert(connections, result:Connect(callback))
			else
				logError("invalidEventHandler", nil, p)
			end
		end
	}
end

return OnEvent