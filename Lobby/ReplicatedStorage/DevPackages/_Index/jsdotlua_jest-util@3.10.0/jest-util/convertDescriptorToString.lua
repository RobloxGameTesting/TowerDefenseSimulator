local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))

local err = luaupolyfill.Error
local str = luaupolyfill.String

local function convertDescriptorToString(callback)
	local typeName = typeof(callback)

	if typeName == "function" then
		local trimmed = str.trim(debug.info(callback, "n"))

		if trimmed ~= nil and trimmed ~= "" then
			return trimmed
		end
	else
		if typeName == "number" or callback == nil then
			return ("%s"):format((tostring(callback)))
		end

		if typeName == "string" then
			return callback
		end
	end

	local v = typeof(callback) == "function" and "[Function anonymous]" or tostring(callback)

	error(err.new(("Invalid first argument, %s. It must be a named function, number, or string."):format(v)))
end

return { default = convertDescriptorToString }