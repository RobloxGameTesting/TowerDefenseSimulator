local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local boolean = luaupolyfill.Boolean
require(script.Parent.Parent:WaitForChild("Types"))

local chalk = require(script.Parent.Parent.Parent:WaitForChild("chalk"))

local v = {
	[chalk.red.close] = "</>",
	[chalk.green.close] = "</>",
	[chalk.cyan.close] = "</>",
	[chalk.gray.close] = "</>",
	[chalk.white.close] = "</>",
	[chalk.yellow.close] = "</>",
	[chalk.bgRed.close] = "</>",
	[chalk.bgGreen.close] = "</>",
	[chalk.bgYellow.close] = "</>",
	[chalk.inverse.close] = "</>",
	[chalk.dim.close] = "</>",
	[chalk.bold.close] = "</>",
	[chalk.reset.open] = "</>",
	[chalk.reset.close] = "</>",
	[chalk.red.open] = "<red>",
	[chalk.green.open] = "<green>",
	[chalk.cyan.open] = "<cyan>",
	[chalk.gray.open] = "<gray>",
	[chalk.white.open] = "<white>",
	[chalk.yellow.open] = "<yellow>",
	[chalk.bgRed.open] = "<bgRed>",
	[chalk.bgGreen.open] = "<bgGreen>",
	[chalk.bgYellow.open] = "<bgYellow>",
	[chalk.inverse.open] = "<inverse>",
	[chalk.dim.open] = "<dim>",
	[chalk.bold.open] = "<bold>"
}
local ConvertAnsi = {}

function ConvertAnsi.test(value)
	return typeof(value) == "string" and boolean.toJSBoolean(value:match("\27%[%d+;?5?;?%d*m"))
end

function ConvertAnsi.serialize(value: string, p, p2: string, p3: number, p4, callback)
	return callback(value:gsub("\27%[%d+;?5?;?%d*m", function(p5)
		if v[p5] then
			return v[p5]
		end

		return ""
	end), p, p2, p3, p4)
end

ConvertAnsi.ansiRegex = "\27%[%d+;?5?;?%d*m"

function ConvertAnsi.toHumanReadableAnsi(value: string)
	return value:gsub("\27%[%d+;?5?;?%d*m", function(p)
		if v[p] then
			return v[p]
		end

		return ""
	end)
end

return ConvertAnsi