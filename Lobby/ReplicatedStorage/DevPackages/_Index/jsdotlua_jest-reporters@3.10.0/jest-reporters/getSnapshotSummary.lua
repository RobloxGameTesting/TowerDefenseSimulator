local GetSnapshotSummary = {}

local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local boolean = luaupolyfill.Boolean

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

require(script.Parent.Parent:WaitForChild("jest-test-result"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestutil = require(script.Parent.Parent:WaitForChild("jest-util"))
local pluralize = jestutil.pluralize
local utils = require(script.Parent:WaitForChild("utils"))
local formatTestPath = utils.formatTestPath

local function fn(...)
	return chalk.bold(chalk.red(...))
end

local function fn2(...)
	return chalk.bold(chalk.yellow(...))
end

local function fn3(...)
	return chalk.bold(chalk.green(...))
end

local dim = chalk.dim
local function fn4(...)
	return chalk.bold(chalk.green(...))
end

local bold = chalk.bold
local function fn5(...)
	return chalk.bold(chalk.green(...))
end

function GetSnapshotSummary.default(data, p, p2: string)
	local v = {}
	table.insert(v, bold("Snapshot Summary"))

	if boolean.toJSBoolean(data.added) then
		table.insert(
			v,
			fn3(" › " .. pluralize("snapshot", data.added) .. " written ") .. "from " .. pluralize("test suite", data.filesAdded) .. "."
		)
	end

	if boolean.toJSBoolean(data.unmatched) then
		table.insert(
			v,
			fn(" › " .. pluralize("snapshot", data.unmatched) .. " failed") .. " from " .. pluralize("test suite", data.filesUnmatched) .. ". " .. dim("Inspect your code changes or " .. p2 .. " to update them.")
		)
	end

	if boolean.toJSBoolean(data.updated) then
		table.insert(
			v,
			fn5(" › " .. pluralize("snapshot", data.updated) .. " updated ") .. "from " .. pluralize("test suite", data.filesUpdated) .. "."
		)
	end

	if boolean.toJSBoolean(data.filesRemoved) then
		if data.didUpdate then
			table.insert(
				v,
				fn4(" › " .. pluralize("snapshot file", data.filesRemoved) .. " removed ") .. "from " .. pluralize("test suite", data.filesRemoved) .. "."
			)
		else
			table.insert(
				v,
				fn2(" › " .. pluralize("snapshot file", data.filesRemoved) .. " obsolete ") .. "from " .. pluralize("test suite", data.filesRemoved) .. ". " .. dim("To remove " .. (data.filesRemoved == 1 and "it" or "them all") .. ", " .. p2 .. ".")
			)
		end
	end

	if data.filesRemovedList and #data.filesRemovedList > 0 then
		local filesRemoved = data.filesRemovedList[1]
		local v2 = table.pack(table.unpack(data.filesRemovedList, 2))
		table.insert(v, "  " .. " ↳ " .. " " .. " • " .. formatTestPath(p, filesRemoved))
		array.forEach(v2, function(p3)
			table.insert(v, "    " .. " • " .. formatTestPath(p, p3))
		end)
	end

	if boolean.toJSBoolean(data.unchecked) then
		if data.didUpdate then
			table.insert(
				v,
				fn4(" › " .. pluralize("snapshot", data.unchecked) .. " removed ") .. "from " .. pluralize("test suite", #data.uncheckedKeysByFile) .. "."
			)
		else
			table.insert(
				v,
				fn2(" › " .. pluralize("snapshot", data.unchecked) .. " obsolete ") .. "from " .. pluralize("test suite", #data.uncheckedKeysByFile) .. ". " .. dim("To remove " .. (data.unchecked == 1 and "it" or "them all") .. ", " .. p2 .. ".")
			)
		end
	end

	array.forEach(data.uncheckedKeysByFile, function(p3)
		table.insert(v, "  " .. " ↳ " .. formatTestPath(p, p3.filePath))

		array.forEach(p3.keys, function(p4)
			table.insert(v, "    " .. " • " .. p4)
		end)
	end)

	return v
end

return GetSnapshotSummary