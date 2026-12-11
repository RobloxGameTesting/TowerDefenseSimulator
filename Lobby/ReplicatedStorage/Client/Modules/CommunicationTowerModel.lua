local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local channel = Network.Channel("Streaming")

local CommunicationTowerModel = {}

local function waitForChild(instance, childName: string, p: number) -- 5 equivalent calls inferred from this helper
	if instance then
		return instance:FindFirstChild(childName) or instance:WaitForChild(childName, p)
	end

	return nil
end

function CommunicationTowerModel.request(p: string, value: string?)
	if not RunService:IsRunning() then
		return
	end

	channel:FireServer("SelectTower", p, value or "Default", true)
end

function CommunicationTowerModel.get(childName: string, value: string?, value2: number?)
	local v = value or "Default"
	local v2 = value2 or 10

	CommunicationTowerModel.request(childName, v)

	if waitForChild( -- inferred equivalent call
		waitForChild( -- inferred equivalent call
			waitForChild(waitForChild(waitForChild(ReplicatedStorage, "Assets", v2), "Troops", v2), childName, v2), -- inferred equivalent call
			"Skins",
			v2
		),
		v,
		v2
	) then
		return Asset("TroopsModel", childName, v)
	end

	return nil
end

return CommunicationTowerModel