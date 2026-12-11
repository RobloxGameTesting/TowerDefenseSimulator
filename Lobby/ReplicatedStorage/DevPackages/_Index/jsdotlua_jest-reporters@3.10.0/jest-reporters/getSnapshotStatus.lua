local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean
local array = luaupolyfill.Array

local GetSnapshotStatus = {}

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))
require(script.Parent.Parent:WaitForChild("jest-test-result"))

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local pluralize = jestutil.pluralize

local function fn(...)
	return chalk.bold(chalk.red(...))
end

local function fn2(...)
	return chalk.bold(chalk.green(...))
end

local function fn3(...)
	return chalk.bold(chalk.green(...))
end

local function fn4(...)
	return chalk.bold(chalk.yellow(...))
end

function GetSnapshotStatus.default(data, flag: boolean)
	local v = {}

	if boolean.toJSBoolean(data.added) then
		table.insert(v, fn2(" › " .. pluralize("snapshot", data.added) .. " written."))
	end

	if boolean.toJSBoolean(data.updated) then
		table.insert(v, fn3(" › " .. pluralize("snapshot", data.updated) .. " updated."))
	end

	if boolean.toJSBoolean(data.unmatched) then
		table.insert(v, fn(" › " .. pluralize("snapshot", data.unmatched) .. " failed."))
	end

	if boolean.toJSBoolean(data.unchecked) then
		if flag then
			table.insert(v, fn3(" › " .. pluralize("snapshot", data.unchecked) .. " removed."))
		else
			table.insert(v, fn4(" › " .. pluralize("snapshot", data.unchecked) .. " obsolete."))
		end

		array.forEach(data.uncheckedKeys, function(p: string)
			table.insert(v, "\t" .. " • " .. p)
		end)
	end

	if data.fileDeleted then
		table.insert(v, fn3(" › snapshot file removed."))
	end

	return v
end

return GetSnapshotStatus