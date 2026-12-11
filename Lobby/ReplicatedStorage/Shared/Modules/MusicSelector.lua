return {
	pickMusic = function(p, value: string)
		if type(p) ~= "table" or type(value) ~= "string" then
			error("Invalid arguments: musicList must be a table and musicType must be a string")
			return
		end

		local v = p[value]

		if not v then
			error(`No music choices found for type: {value}`)
			return
		end

		local v2 = math.random(1, #v)
		local v3 = v[v2]
		table.remove(v, v2)

		return v3
	end
}