local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UserPolicies = require(ReplicatedStorage.Shared.Modules.UserPolicies)
local value = Fusion.Value

local v = {}
local LocalPlayer = Players.LocalPlayer

local function Policy(p: string, p2)
	if v[p] then
		return v[p]
	end

	local v2 = value(p2)
	v[p] = v2

	UserPolicies(LocalPlayer):andThen(function(p3)
		local v3 = p3[p]

		if v3 ~= nil then
			v2:set(v3)
		end
	end)

	return v2
end

return Policy