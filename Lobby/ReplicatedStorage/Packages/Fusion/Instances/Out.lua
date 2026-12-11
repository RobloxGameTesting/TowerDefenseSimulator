local parent = script.Parent.Parent
require(parent.PubTypes)
local logError = require(parent.Logging.logError)
local xtypeof = require(parent.Utility.xtypeof)

local function Out(p: string)
	return {
		type = "SpecialKey",
		kind = "Out",
		stage = "observer",
		apply = function(_, object, p2, list)
			local instance = p2.instance
			local success, propertyChangedSignal = pcall(instance.GetPropertyChangedSignal, instance, p)

			if not success then
				logError("invalidOutProperty", nil, instance.ClassName, p)
				return
			end

			if xtypeof(object) ~= "State" or object.kind ~= "Value" then
				logError("invalidOutType")
				return
			end

			object:set(p2.instance[p])
			table.insert(list, propertyChangedSignal:Connect(function()
				if p2.instance ~= nil then
					object:set(p2.instance[p])
				end
			end))
			table.insert(list, function()
				object:set(nil)
			end)
		end
	}
end

return Out