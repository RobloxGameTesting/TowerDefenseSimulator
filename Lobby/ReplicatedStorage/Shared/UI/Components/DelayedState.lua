local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")

local Fusion = require(Packages.Fusion)
require(Packages.Fusion.PubTypes)
local value = Fusion.Value
local Computed = Fusion.Computed

local function isSimilar(p, p2): boolean -- 1 equivalent call inferred from this helper
	return type(p) ~= "table" and type(p2) ~= "table" and p == p2
end

local function nonce() -- 3 equivalent calls inferred from this helper
	return math.random(1, 999999999)
end

local function DelayedState(duration: number, object, p)
	local v = nonce() -- inferred equivalent call
	local v2 = value(object:get(false))
	local v3 = p or value(true)

	return (Computed(function()
		local v4 = v2:get()
		local v5 = object:get()

		if isSimilar(v4, v5) then -- inferred equivalent call
			return v4
		end

		if v3:get(false) then
			local v6 = nonce() -- inferred equivalent call
			v = v6

			task.delay(duration, function()
				if v == v6 then
					v2:set(v5)
				end
			end)
			return v4
		end

		v2:set(v5)
		v = nonce() -- inferred equivalent call
		return v5
	end))
end

return DelayedState