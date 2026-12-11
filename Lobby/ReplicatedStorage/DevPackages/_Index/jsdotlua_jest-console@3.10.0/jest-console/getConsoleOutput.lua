local GetConsoleOutput = {}

local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array
local str = luaupolyfill.String

local chalk = require(script.Parent.Parent:WaitForChild("chalk"))

require(script.Parent.Parent:WaitForChild("jest-types"))

local jestmessageutil = require(script.Parent.Parent:WaitForChild("jest-message-util"))
local formatStackTrace = jestmessageutil.formatStackTrace

require(script.Parent:WaitForChild("types"))

function GetConsoleOutput.default(p, p2, p3)
	local v = p3.verbose and "  " or "    "
	local v2 = v .. "  "

	local reduced = array.reduce(p, function(p4: string, data)
		local kind = data.type
		local message = data.message
		local origin = data.origin

		local joined = array.join(array.map(str.split(message, "\n"), function(p5)
			return v2 .. p5
		end), "\n")

		local v3 = "console." .. kind
		local noStackTrace = true
		local noCodeFrame = true

		if kind == "warn" then
			joined = chalk.yellow(joined)
			v3 = chalk.yellow(v3)
			noStackTrace = p3.noStackTrace or false
			noCodeFrame = false
		elseif kind == "error" then
			joined = chalk.red(joined)
			v3 = chalk.red(v3)
			noStackTrace = p3.noStackTrace or false
			noCodeFrame = false
		end

		local v4 = formatStackTrace(origin, p2, {
			noStackTrace = noStackTrace,
			noCodeFrame = noCodeFrame
		})

		return p4 .. v .. chalk.dim(v3) .. "\n" .. str.trimEnd(joined) .. "\n" .. chalk.dim(str.trimEnd(v4)) .. "\n\n"
	end, "")

	return str.trimEnd(reduced) .. "\n"
end
return GetConsoleOutput