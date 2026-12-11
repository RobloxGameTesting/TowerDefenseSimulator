local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")

if RunService:IsRunning() then
	return require(Shared.Modules.Network)
end

local v = {}
local function fn() end

return {
	["Emit"] = fn,
	Channel = function(channel)
		local v2 = v[channel]

		if not v2 then
			v2 = setmetatable({ Channel = channel }, {
				__index = function()
					return fn
				end
			})

			v[channel] = v2
		end

		return v2
	end
}