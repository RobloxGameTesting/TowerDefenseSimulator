local parent = script.Parent.Parent
require(parent.PubTypes)
local logError = require(parent.Logging.logError)
local xtypeof = require(parent.Utility.xtypeof)

return {
	type = "SpecialKey",
	kind = "Ref",
	stage = "observer",
	apply = function(_, object, p, list)
		if xtypeof(object) ~= "State" or object.kind ~= "Value" then
			logError("invalidRefType")
			return
		end

		object:set(p.instance)
		table.insert(list, function()
			object:set(nil)
		end)
	end
}