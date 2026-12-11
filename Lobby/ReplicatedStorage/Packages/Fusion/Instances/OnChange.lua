local parent = script.Parent.Parent
require(parent.PubTypes)
local logError = require(parent.Logging.logError)

local function OnChange(p: string)
	return {
		type = "SpecialKey",
		kind = "OnChange",
		stage = "observer",
		apply = function(_, callback, p2, connections)
			local instance = p2.instance
			local success, propertyChangedSignal = pcall(instance.GetPropertyChangedSignal, instance, p)

			if not success then
				logError("cannotConnectChange", nil, instance.ClassName, p)
			elseif typeof(callback) == "function" then
				table.insert(connections, propertyChangedSignal:Connect(function()
					if p2.instance ~= nil then
						callback(p2.instance[p])
					end
				end))
			else
				logError("invalidChangeHandler", nil, p)
			end
		end
	}
end

return OnChange