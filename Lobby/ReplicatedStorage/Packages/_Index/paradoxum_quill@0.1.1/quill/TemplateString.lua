return {
	format = function(value: string, p)
		if value == "" then
			return ""
		end

		return (value:gsub("{([%a_][%w_]*)}", function(p2)
			local v = p and p[p2]

			if v == nil then
				return "{" .. p2 .. "}"
			end

			return (tostring(v))
		end))
	end
}