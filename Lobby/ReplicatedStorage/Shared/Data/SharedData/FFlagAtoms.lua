local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local v

if RunService:IsServer() then
	v = require(ServerStorage.Server.Services.Shared.FFlagService)
else
	v = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
end

local getValues = {}
local v2 = {}
local v3 = {}
v.Updated:Connect(function()
	for k, v4 in v3 do
		v2[k] = v4()
	end
end)

return function(p: string, p2)
	if getValues[p] then
		return getValues[p]
	end

	v2[p] = p2
	v3[p] = v.get(p, p2)
	v2[p] = v3[p]()

	local function getValue()
		return v2[p]
	end

	getValues[p] = getValue

	return getValue
end