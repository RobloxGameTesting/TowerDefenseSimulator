local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local object = luaupolyfill.Object

local Template = {}

local convertRowToTable
local convertTableToTemplates

require(script.Parent.Parent.Parent:WaitForChild("jest-types"))

require(script.Parent:WaitForChild("interpolation"))

local interpolation = require(script.Parent:WaitForChild("interpolation"))
local interpolateVariables = interpolation.interpolateVariables

function Template.default(p: string, p2, p3)
	local v = convertRowToTable(p3, p2)
	local v2 = convertTableToTemplates(v, p2)
	return array.map(v2, function(p4, p5)
		return {
			arguments = { object.assign({}, p4) },
			title = interpolateVariables(p, p4, p5)
		}
	end)
end

convertRowToTable = function(p, _)
	return p
end

convertTableToTemplates = function(p, p2)
	return array.map(p, function(p3)
		return array.reduce(p3, function(p4, p5, p6)
			return object.assign(p4, { [p2[p6]] = p5 })
		end, {})
	end)
end

return Template