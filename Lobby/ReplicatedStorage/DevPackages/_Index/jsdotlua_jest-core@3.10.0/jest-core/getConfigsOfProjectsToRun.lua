local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean

require(script.Parent.Parent:WaitForChild("jest-types"))

local getProjectDisplayName = require(script.Parent:WaitForChild("getProjectDisplayName"))
local default = getProjectDisplayName.default

local createProjectFilter

local function getConfigsOfProjectsToRun(p, p2)
	local v = createProjectFilter(p2)
	return array.filter(p, function(p3)
		return v((default(p3)))
	end)
end

createProjectFilter = function(p)
	local v = not array.isArray(p.selectProjects) and {} or p.selectProjects
	local v2 = not array.isArray(p.ignoreProjects) and {} or p.ignoreProjects

	local function always(): boolean
		return true
	end

	local fn = #v > 0 and function(p2: string?)
		if boolean.toJSBoolean(p2) then
			return (array.includes(v, p2))
		end

		return p2
	end or always

	local fn2 = #v2 > 0 and function(p2: string?): boolean
		local toJSBoolean = boolean.toJSBoolean

		if boolean.toJSBoolean(p2) then
			p2 = array.includes(v2, p2)
		end

		return not toJSBoolean(p2)
	end or always

	local function test(p2: string?)
		return boolean.toJSBoolean(fn(p2)) and boolean.toJSBoolean(fn2(p2))
	end

	return test
end

return { default = getConfigsOfProjectsToRun }