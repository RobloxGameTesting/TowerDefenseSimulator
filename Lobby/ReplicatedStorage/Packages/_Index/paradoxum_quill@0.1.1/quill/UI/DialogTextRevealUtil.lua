local v2 = nil
local v = {
	setPlayBlip = function(callback)
		v2 = callback
	end,
	splitGraphemes = function(value: string)
		local result = {}

		for k, v in utf8.graphemes(value) do
			table.insert(result, value:sub(k, v))
		end

		return result
	end,
	substringByGraphemes = function(value: string, p: number)
		if p <= 0 then
			return ""
		end

		local v = utf8.offset(value, p + 1)

		if v then
			return (string.sub(value, 1, v - 1))
		end

		return value
	end,
	playDialogBlip = function(_, value: string, p: string?)
		if v2 == nil or value:match("^%s+$") then
			return
		end

		v2(value, p)
	end
}

return table.freeze(v)