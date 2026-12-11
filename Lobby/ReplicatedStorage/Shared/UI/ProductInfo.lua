local RunService = game:GetService("RunService")
local isServer = RunService:IsServer()

local ServerStorage = game:GetService("ServerStorage")

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared

local Fusion = require(Shared.UI.Fusion)
local value = Fusion.Value
local Promise

if isServer then
	Promise = require(ServerStorage.Server.Modules.Session.DataStore2.Promise)
else
	Promise = require(ReplicatedStorage.Shared.Modules.Promise)
end

local v = {}

local function getProductInfo(p, p2) -- 1 equivalent call inferred from this helper
	return Promise.new(function(callback, callback2)
		local v2 = nil
		local v3 = nil

		for _ = 1, 5 do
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
			callback(v2)
		else
			callback2(v3 or "unknown")
		end
	end)
end

return function(p, p2, p3)
	local v2 = v[p2]

	if not v2 then
		v2 = {}
		v[p2] = v2
	end

	local v3 = v2[p]

	if not v3 then
		v3 = value(p3)
		v2[p] = v3

		getProductInfo(p, p2):andThen(function(p4) -- inferred equivalent call
			v3:set(p4)
		end):catch(function(p4)
			warn("failed to get info for", p, "::", p4)

			if v2[p] == v3 then
				v2[p] = nil
			end
		end)
	end

	return v3
end