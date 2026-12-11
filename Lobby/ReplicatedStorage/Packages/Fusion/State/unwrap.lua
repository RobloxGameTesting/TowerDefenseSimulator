local parent = script.Parent.Parent
require(parent.PubTypes)
local xtypeof = require(parent.Utility.xtypeof)

local function unwrap(object, flag: boolean?)
	if xtypeof(object) == "State" then
		return (object:get(flag))
	end

	return object
end

return unwrap