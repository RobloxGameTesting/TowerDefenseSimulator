local Promise = require(script.Parent.Promise)

local v = {
	301,
	302,
	303,
	304,
	305,
	306,
	500,
	501,
	502,
	503,
	504,
	505
}

local function dataStoreRetry(callback)
	return (Promise.new(function(callback2, callback3)
		local v2 = nil

		for i = 1, 5 do
			if i > 1 then
				task.wait(2 ^ (i - 1))
			end

			local v3 = table.pack(pcall(callback))

			if v3[1] == true then
				return callback2(table.unpack(v3, 2))
			end

			v2 = v3[2]
			local match = v2:match("^(%d+):")
			local v4

			if match then
				v4 = tonumber(match)
			end

			if v4 == nil or not table.find(v, v4) then
				return callback3(v2)
			end
		end

		return callback3(`DataStore error: too many retries ({5}). Last error: {v2}`)
	end))
end

return dataStoreRetry