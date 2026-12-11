local luaupolyfill = require(script.Parent.Parent.Parent:WaitForChild("luau-polyfill"))
local naN = luaupolyfill.Number.NaN

local HttpService = game:GetService("HttpService")

return function(...)
	local v = 2
	local v2 = { ... }
	local v3 = v2[1]
	local count = #v2
	return (v3:gsub("%%[sdj%%]", function(p)
		if p == "%%" then
			return "%"
		end

		if count < v then
			return p
		end

		if p == "%s" then
			local v4 = typeof(v2[v]) == "function" and "Function" or tostring(v2[v])

			v += 1
			return v4
		elseif p == "%d" then
			local v4 = tonumber(v2[v]) or naN
			v += 1
			return (tostring(v4))
		else
			if p ~= "%j" then
				return p
			end

			local success, result = pcall(function()
				local jsonEncode = HttpService:JSONEncode(v2[v])
				v += 1
				return jsonEncode
			end)

			if success then
				return result
			end

			v += 1
			return "[Circular]"
		end
	end))
end