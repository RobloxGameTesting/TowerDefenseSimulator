local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))
require(script.Parent.Parent:WaitForChild("jest-types"))

local getProjectDisplayName = require(script.Parent:WaitForChild("getProjectDisplayName"))
local default = getProjectDisplayName.default

local getNoSelectionWarning
local getProjectsRunningMessage
local getProjectNameListElement

local function getSelectProjectsMessage(list, p)
	if #list == 0 then
		return getNoSelectionWarning(p)
	end

	return getProjectsRunningMessage(list)
end

getNoSelectionWarning = function(p)
	local toJSBoolean = boolean.toJSBoolean
	local v

	if boolean.toJSBoolean(p.ignoreProjects) then
		v = p.selectProjects
	else
		v = p.ignoreProjects
	end

	if toJSBoolean(v) then
		return chalk.yellow("You provided values for --selectProjects and --ignoreProjects, but no projects were found matching the selection.\nAre you ignoring all the selected projects?\n")
	end

	if boolean.toJSBoolean(p.ignoreProjects) then
		return chalk.yellow("You provided values for --ignoreProjects, but no projects were found matching the selection.\nAre you ignoring all projects?\n")
	end

	if boolean.toJSBoolean(p.selectProjects) then
		return chalk.yellow("You provided values for --selectProjects but no projects were found matching the selection.\n")
	end

	return chalk.yellow("No projects were found.\n")
end

getProjectsRunningMessage = function(list)
	if #list == 1 then
		local v = default(list[1])
		return ("Running one project: %s\n"):format(chalk.bold(v))
	end

	local joined = array.join(array.sort(array.map(list, getProjectNameListElement)), "\n")
	return ("Running %s projects:\n%s\n"):format(tostring(#list), (tostring(joined)))
end

getProjectNameListElement = function(p)
	local v = default(p)
	return ("- %s"):format((tostring(not boolean.toJSBoolean(v) and "<unnamed project>" or chalk.bold(v))))
end

return { default = getSelectProjectsMessage }