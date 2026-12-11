local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local inspect = luaupolyfill.util.inspect

require(script.Parent:WaitForChild("types"))

function concatRestArgs(list)
	return not (#list > 0) and "" or " " .. table.concat(list, " ")
end

function getFormattedValue(value, p)
	if type(value) == "string" then
		return value
	end

	return (inspect(value, p))
end

function format(...)
	return formatter(nil, ...)
end

function formatWithOptions(p, p2, ...)
	return formatter(p, p2, ...)
end

function formatter(p, formatString, ...)
	local v = { ... }

	local formattedValues = {}
	local v2 = {}

	if type(formatString) == "string" then
		local _, v3 = formatString:gsub("%%[sdj%%]", "")

		for k, v4 in pairs(v) do
			local formattedValue = getFormattedValue(v4, p)

			if k <= v3 then
				table.insert(formattedValues, formattedValue)
			else
				table.insert(v2, formattedValue)
			end
		end
	else
		formatString = inspect(formatString, p)

		for _, v3 in pairs(v) do
			table.insert(v2, getFormattedValue(v3, p))
		end
	end

	return string.format(formatString, table.unpack(formattedValues)) .. concatRestArgs(v2)
end

return { format = format, formatWithOptions = formatWithOptions, concatRestArgs = concatRestArgs }