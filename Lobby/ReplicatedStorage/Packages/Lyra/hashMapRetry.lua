local Promise = require(script.Parent.Promise)
require(script.Parent.Types)

local v = {
	"TotalRequestsOverLimit",
	"InternalError",
	"RequestThrottled",
	"PartitionRequestsOverLimit",
	"Throttled",
	"Timeout"
}

local function hashMapRetry(callback)
	local flag = false

	return {
		promise = Promise.new(function(callback2, callback3)
			local v2 = nil

			for i = 1, 5 do
				if i > 1 and not flag then
					task.wait(2 ^ (i - 1))
				end

				if flag then
					return callback3("HashMap error: operation cancelled")
				end

				local v3 = table.pack(pcall(callback))

				if v3[1] == true then
					return callback2(table.unpack(v3, 2))
				end

				v2 = v3[2]
				local v4 = false

				for _, v5 in v do
					if v2:find(v5, 1, true) then
						v4 = true
						break
					end
				end

				if not v4 then
					return callback3(`HashMap error: {v2}`)
				end
			end

			if flag then
				return callback3("HashMap error: operation cancelled")
			end

			return callback3(`HashMap error: too many retries ({5}). Last error: {v2}`)
		end),
		cancel = function()
			flag = true
		end
	}
end

return hashMapRetry