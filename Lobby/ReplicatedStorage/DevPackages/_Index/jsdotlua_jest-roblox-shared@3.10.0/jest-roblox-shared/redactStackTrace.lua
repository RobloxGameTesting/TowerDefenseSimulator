local v = ("\nRedacted.Stack.Trace:1337 function epicDuck"):rep(4):sub(2)

local function redactStackTrace(value: string?)
	if value == nil then
		return nil
	end

	local v2 = false
	local v3 = {}

	for _, v4 in value:split("\n") do
		local v5 = v4:gsub("[%w_%-]+%.[%w_%-%.]+%:%d+[%w \t_]*", v2 and "" or v):gsub(
			"[%w_%-]+%.[%w_%-%.]+%:%d+%:[%w \t_]*",
			v2 and "" or "Redacted.Stack.Trace:1337: The epic duck is coming!"
		)
		v2 = v4 ~= v5

		if not v2 or v5:match("%S") then
			table.insert(v3, v5)
		end
	end

	return table.concat(v3, "\n")
end

return redactStackTrace