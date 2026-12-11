return {
	Matches = function(data, value: string): boolean
		local v = string.lower(data.label .. " " .. data.id .. " " .. (data.rawId or "") .. " " .. (data.searchNames or ""))

		local v2 = string.gsub(v, "[%W_]", "")

		for k in string.lower(value):gmatch("%S+") do
			local v3 = string.gsub(k, "[%W_]", "")

			if not string.find(v2, v3, 1, true) then
				return false
			end
		end

		return true
	end
}