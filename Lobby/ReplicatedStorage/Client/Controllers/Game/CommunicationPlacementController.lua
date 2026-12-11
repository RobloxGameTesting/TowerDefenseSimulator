local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CommunicationPlacementController = {}

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Communication = require(ReplicatedStorage.Shared.Data.Communication)

local CommunicationController = require(ReplicatedStorage.Client.Controllers.Game.CommunicationController)
local CommunicationTowerModel = require(ReplicatedStorage.Client.Modules.CommunicationTowerModel)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local NewPlacementController = require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)

local v = Maid.new()

local function isGame(): boolean -- 2 equivalent calls inferred from this helper
	return workspace:WaitForChild("Type").Value == "Game"
end

local function getYawDegrees(cframe: CFrame) -- 1 equivalent call inferred from this helper
	local _, v2 = cframe:ToOrientation()
	return (math.deg(v2))
end

function CommunicationPlacementController.stop()
	if not isGame() then -- inferred equivalent call
		return
	end

	v:Sweep()
	NewPlacementController:Stop()
end

function CommunicationPlacementController.start(targetUserId: number, p: string)
	if not isGame() then -- inferred equivalent call
		return
	end

	CommunicationPlacementController.stop()

	local v2 = true

	v:Mark(function()
		v2 = false
	end)

	v:Mark(task.spawn(function()
		local asset = Asset("Troops", p)
		local default = CommunicationTowerModel.get(p, "Default")

		if v2 and asset and default then
			local defaults = asset.Stats.Default.Defaults
			NewPlacementController:Start({
				Name = p,
				Class = asset.Properties.Class,
				Asset = asset,
				Model = default,
				Range = defaults.Range,
				Deadzone = defaults.Attributes and defaults.Attributes.Deadzone or 0,
				Buildzone = defaults.Attributes and defaults.Attributes.Buildzone or 0,
				QuickPlaceEnabled = false,
				OnPlace = function(position: Vector3, cframe: CFrame)
					CommunicationController.requestSuggestion({
						type = Communication.Type.PlaceTower,
						targetUserId = targetUserId,
						towerName = p,
						position = position,
						rotation = getYawDegrees(cframe) -- inferred equivalent call
					})
				end
			})
		end
	end))
end

return CommunicationPlacementController