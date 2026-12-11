local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ChatColorUtil = require(ReplicatedStorage.Shared.Modules.ChatColorUtil)
local Communication = require(ReplicatedStorage.Shared.Data.Communication)
local CommunicationConfig = require(ReplicatedStorage.Shared.Data.CommunicationConfig)

local CommunicationController = require(ReplicatedStorage.Client.Controllers.Game.CommunicationController)

local CommunicationStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.CommunicationStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local SuggestionPing = require(ReplicatedStorage.Client.Interfaces.Game.Components.SuggestionPing)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)

local createElement = React.createElement
local useEffect = React.useEffect

local LocalPlayer = Players.LocalPlayer
local PlaceTower = CommunicationConfig.CompletionRadius.PlaceTower

local function getSuggestionChatColor(suggestion) -- 1 equivalent call inferred from this helper
	local playerByUserId = Players:GetPlayerByUserId(suggestion.sourceUserId)
	local name = playerByUserId and playerByUserId.Name or suggestion.sourceName

	return ChatColorUtil.getNameColor(name)
end

local function getSuggestionRequesterName(suggestion) -- 1 equivalent call inferred from this helper
	if suggestion.sourceUserId == LocalPlayer.UserId then
		return "YOU"
	end

	return suggestion.sourceName
end

local function getSuggestionTowerName(suggestion) -- 1 equivalent call inferred from this helper
	local data = suggestion.data or {}

	if typeof(data.towerName) == "string" and data.towerName ~= "" then
		return data.towerName
	end

	return nil
end

local function getReplicatedField(p, p2: string) -- 3 equivalent calls inferred from this helper
	local replicator = p and p.Replicator

	if replicator then
		return (replicator:Get(p2))
	end

	return nil
end

local function getTowerOwnerUserId(p) -- 1 equivalent call inferred from this helper
	local v

	if p then
		v = p.OwnerId or getReplicatedField(p, "OwnerId") -- inferred equivalent call
	else
		v = p
	end

	return if typeof(v) == "number" then v else nil
end

local function getTowerName(p) -- 1 equivalent call inferred from this helper
	local v

	if p then
		v = p.Name or p.TowerName or getReplicatedField(p, "Name") -- inferred equivalent call
	else
		v = p
	end

	return if typeof(v) == "string" then v else nil
end

local function getAttachmentPosition(humanoidRootPart) -- 2 equivalent calls inferred from this helper
	local height = humanoidRootPart:FindFirstChild("Height") or humanoidRootPart:FindFirstChild("HeightOffset")

	if height and height:IsA("Attachment") then
		return height.WorldPosition
	end

	return nil
end

local function getModelPosition(model) -- 1 equivalent call inferred from this helper
	local humanoidRootPart = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart

	if not humanoidRootPart then
		return model:GetPivot().Position
	end

	return getAttachmentPosition(humanoidRootPart) or humanoidRootPart.Position -- inferred equivalent call
end

local function getTowerPosition(data)
	if typeof(data.Position) == "Vector3" then
		return data.Position
	end

	if typeof(data.BottomPosition) == "Vector3" then
		return data.BottomPosition
	end

	if not data.Model then
		return nil
	end

	local model = data.Model
	local humanoidRootPart = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	local v

	if not humanoidRootPart then
		return model:GetPivot().Position
	end

	v = getAttachmentPosition(humanoidRootPart) -- inferred equivalent call
	return v or humanoidRootPart.Position
end

local function getTowerCreatedAt(p) -- 1 equivalent call inferred from this helper
	local v

	if p then
		v = p.CreatedAt or getReplicatedField(p, "CreatedAt") -- inferred equivalent call
	else
		v = p
	end

	return if typeof(v) == "number" then v else nil
end

local function isTowerPlacedAfterSuggestion(p, data): boolean -- 1 equivalent call inferred from this helper
	if typeof(data.gameCreatedAt) ~= "number" then
		return false
	end

	local towerCreatedAt = getTowerCreatedAt(p) -- inferred equivalent call
	return towerCreatedAt ~= nil and data.gameCreatedAt <= towerCreatedAt
end

local function isCompletedPlacementSuggestion(data): boolean
	if data.type ~= Communication.Type.PlaceTower then
		return false
	end

	local data2 = data.data or {}

	if typeof(data2.position) ~= "Vector3" or typeof(data2.towerName) ~= "string" then
		return false
	end

	for _, v in TowerReplicator.getTowers() do
		if not (getTowerOwnerUserId(v) == data.targetUserId and getTowerName(v) == data2.towerName and isTowerPlacedAfterSuggestion(v, data)) then -- inferred equivalent call
			continue
		end

		local v2

		if typeof(v.Position) == "Vector3" then
			v2 = v.Position
		elseif typeof(v.BottomPosition) == "Vector3" then
			v2 = v.BottomPosition
		elseif v.Model then
			v2 = getModelPosition(v.Model) -- inferred equivalent call
		end

		if v2 and (data2.position - v2).Magnitude <= PlaceTower then
			return true
		end
	end

	return false
end

local function shouldRemoveSuggestion(p, p2: number)
	return p.expiresAt <= p2 or isCompletedPlacementSuggestion(p)
end

local function getTowerPresentation(p: string?)
	if not p then
		return nil, nil, nil
	end

	local troops = Troops(p)
	local properties = troops and troops.Properties
	local displayName = properties and properties.DisplayName
	local default = properties and properties.SkinData and properties.SkinData.Default
	local preview = properties and properties.Preview
	local icon = default and default.Icon or preview and preview.Icon
	local boundarySize

	if troops then
		boundarySize = properties and properties.BoundarySize or SharedGameConstants.DEFAULT_BOUNDARY_SIZE
	end

	if typeof(displayName) == "string" and displayName ~= "" then
		p = displayName
	end

	return p, icon, boundarySize
end

local function getSuggestionHeader(suggestion, towerPresentation: string?)
	local v

	if suggestion.type == Communication.Type.PlaceTower then
		v = "PLACE"
	elseif suggestion.type == Communication.Type.SellTower then
		v = "SELL"
	elseif suggestion.type == Communication.Type.UpgradeTower then
		v = "UPGRADE"
	else
		v = nil
	end

	if v then
		return `{v} {towerPresentation or "TOWER"}`
	end

	return Communication.getTypeLabel(suggestion.type):upper()
end

local function getSuggestionRadius(suggestion, p: number?) -- 1 equivalent call inferred from this helper
	local radius = (suggestion.data or {}).radius or p

	if radius then
		return (math.max(radius * 1.5, 0))
	end

	return nil
end

return function()
	local v = ReactCharm.useSignalState(CommunicationStore.getState)

	useEffect(function()
		local thread = task.spawn(function()
			while true do
				CommunicationStore.removeSuggestions(function(p)
					return workspace:GetServerTimeNow() >= p.expiresAt or isCompletedPlacementSuggestion(p)
				end)

				task.wait(0.1)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	local children = {}

	for k, suggestion in v.suggestions do
		if v.dismissed[k] or not Communication.isMarkerType(suggestion.type) then
			continue
		end

		local suggestionPosition = CommunicationController.getSuggestionPosition(suggestion)

		if not suggestionPosition then
			continue
		end

		local towerPresentation, v2, v3 = getTowerPresentation(getSuggestionTowerName(suggestion)) -- inferred equivalent call

		children[k] = createElement(SuggestionPing, {
			position = suggestionPosition,
			header = getSuggestionHeader(suggestion, towerPresentation),
			requesterName = getSuggestionRequesterName(suggestion), -- inferred equivalent call
			endTimestamp = suggestion.expiresAt,
			imageId = v2 or Communication.getTypeIcon(suggestion.type),
			radius = getSuggestionRadius(suggestion, v3), -- inferred equivalent call
			color = getSuggestionChatColor(suggestion) -- inferred equivalent call
		})
	end

	return ReactRoblox.createPortal(children, workspace.CurrentCamera, "communicationSuggestions")
end