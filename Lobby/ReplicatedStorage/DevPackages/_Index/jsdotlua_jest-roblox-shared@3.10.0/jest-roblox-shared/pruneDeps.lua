local v = { "JestRoblox._Index.", "@jsdotlua.jest.", "@jsdotlua.promise." }

local cleanLoadStringStack = require(script.Parent:WaitForChild("cleanLoadStringStack"))

local function pruneDeps(value: string?)
	if value == nil then
		return nil
	end

	local v2 = {}

	for _, v3 in value:split("\n") do
		local v4 = false

		for _, v5 in v do
			if string.find(v3, v5, 1, true) then
				v4 = true
				break
			end
		end

		if not v4 then
			table.insert(v2, v3)
		end

		table.insert(v2, (cleanLoadStringStack(v3)))
	end

	return table.concat(v2, "\n")
end

return pruneDeps