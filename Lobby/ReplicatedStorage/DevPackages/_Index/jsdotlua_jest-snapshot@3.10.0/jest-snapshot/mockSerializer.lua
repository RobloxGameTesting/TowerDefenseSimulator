require(script.Parent.Parent:WaitForChild("pretty-format"))
local MockSerializer = {}

function MockSerializer.serialize(p, data, p2: string, p3: number, p4, callback)
	local mockName = p.getMockName()

	local v = mockName == "jest.fn()" and "" or " " .. mockName
	local v2

	if #p.mock.calls == 0 then
		v2 = ""
	else
		local v3 = p2 .. data.indent

		local v4 = " {" .. data.spacingOuter .. v3 .. "\"calls\": " .. callback(p.mock.calls, data, v3, p3, p4)
		local v5

		if data.min then
			v5 = v4 .. ", "
		else
			v5 = v4 .. ","
		end

		local v6 = v5 .. data.spacingOuter .. v3 .. "\"results\": " .. callback(p.mock.results, data, v3, p3, p4)

		if not data.min then
			v6 ..= ","
		end

		v2 = v6 .. data.spacingOuter .. p2 .. "}"
	end

	return "[MockFunction" .. v .. "]" .. v2
end

function MockSerializer.test(p)
	if p then
		p = typeof(p) == "table" and p._isMockFunction
	end

	return p
end

return MockSerializer