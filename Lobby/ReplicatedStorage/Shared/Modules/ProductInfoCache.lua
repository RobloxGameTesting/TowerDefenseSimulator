local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local v = {}

return {
	getProductInfo = function(p: number, p2)
		if v[p] then
			return TypedPromise.resolve(v[p])
		end

		return TypedPromise.new(function(callback, callback2, callback3)
			local v2 = nil
			local v3 = nil
			local flag = false

			callback3(function()
				flag = true
			end)

			for _ = 1, 5 do
				if flag then
					return
				end

				local success, result = pcall(function()
					return MarketplaceService:GetProductInfo(p, p2)
				end)

				if success then
					v2 = result
					break
				end

				task.wait(1)
				v3 = result
			end

			if v2 then
				v[p] = v2
				callback(v2)
			else
				callback2(v3 or "unknown")
			end
		end)
	end
}