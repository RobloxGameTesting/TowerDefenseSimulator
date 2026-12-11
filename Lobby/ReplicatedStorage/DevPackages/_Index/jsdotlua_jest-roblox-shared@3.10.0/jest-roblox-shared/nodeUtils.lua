local Writeable = require(script.Parent:WaitForChild("Writeable"))
local writeable = Writeable.Writeable

local process = { stdout = writeable.new(), stderr = writeable.new() }

local HttpService = game:GetService("HttpService")
return {
	process = process,
	exit = function(p: number)
		error(("Exited with code: %d"):format(p))
	end,
	JSON = {
		stringify = function(p, ...)
			if select("#", ...) > 0 then
				warn("JSON.stringify doesn't currently support more than 1 argument. All additional arguments will be ignored.")
			end

			return HttpService:JSONEncode(p)
		end,
		parse = function(json: string, ...)
			if select("#", ...) > 0 then
				warn("JSON.parse doesn't currently support more than 1 argument. All additional arguments will be ignored.")
			end

			return HttpService:JSONDecode(json)
		end
	}
}