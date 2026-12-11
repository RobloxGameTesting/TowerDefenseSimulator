local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerReplicator = {}
PlayerReplicator.__index = PlayerReplicator
function PlayerReplicator.__tostring(p)
	return string.format("PlayerReplicator_%s", p.Player.Name)
end

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local LocalPlayer = Players.LocalPlayer
local players = {}
local bindableEvent = Instance.new("BindableEvent")
local playerAdded = Signal.new()
local playerRemoving = Signal.new()

PlayerReplicator.PlayerAdded = playerAdded
PlayerReplicator.PlayerRemoving = playerRemoving

local function getEntityFromPlayer(p) -- 2 equivalent calls inferred from this helper
	for entity in players do
		if entity.Player == p then
			return entity
		end
	end
end

local function mapReplicatorValueToModifier(p: string, replicator)
	if workspace.Type.Value ~= "Game" then
		return
	end

	local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

	local function onUpdate(flag: boolean)
		local clientModifiers = GameState.State.ClientModifiers

		if flag then
			if clientModifiers[p] then
				return
			end

			GameState.State.ClientModifiers[p] = true
		elseif clientModifiers[p] then
			GameState.State.ClientModifiers[p] = nil
		else
			return
		end

		GameState.Replicator:Set("ClientModifiers", GameState.State.ClientModifiers)
	end

	replicator:GetStateChangedSignal(p):Connect(onUpdate)
	local v = replicator:Get(p)
	local clientModifiers = GameState.State.ClientModifiers

	if v then
		if clientModifiers[p] then
			return
		end

		GameState.State.ClientModifiers[p] = true
	elseif clientModifiers[p] then
		GameState.State.ClientModifiers[p] = nil
	else
		return
	end

	GameState.Replicator:Set("ClientModifiers", GameState.State.ClientModifiers)
end

function PlayerReplicator.new(_, replicator)
	local object = setmetatable({}, PlayerReplicator)

	object.Maid = Maid.new()

	if replicator:WaitForState("UserId") then
		object.Player = Players:GetPlayerByUserId(replicator:Get("UserId"))
	end

	object.Character = nil

	object.Replicator = replicator

	object.EquippedTowers = {}
	object.Cash = replicator:Get("Cash")

	replicator:Hook(object)

	if object.Player == Players.LocalPlayer then
		mapReplicatorValueToModifier("LegacyVIP", replicator)
		mapReplicatorValueToModifier("VIPPlus", replicator)
	end

	players[object] = true
	playerAdded:Fire(object)

	object.Maid:Mark(function()
		playerRemoving:Fire(object)
		players[object] = nil
	end)

	if object.Player then
		bindableEvent:Fire(object.Player)
		object:RefreshCharacterConnections()
	end

	return object
end

function PlayerReplicator:RefreshCharacterConnections()
	local player = self.Player

	if not player then
		return
	end

	local function onCharacterAdded(instance)
		if not instance then
			return
		end

		local character = PlayerCharacterReplicator.new(self, instance)
		self.Character = character

		instance:GetPropertyChangedSignal("Parent"):Connect(function()
			if not instance:IsDescendantOf(workspace) then
				instance:Destroy()
			end
		end)

		instance.Destroying:Connect(function()
			if self.Chracter == character then
				self.Character = nil
			end

			character:Destroy()
		end)
	end

	if self.characterAddedConnection then
		self.characterAddedConnection:Disconnect()
	end

	self.characterAddedConnection = player.CharacterAdded:Connect(onCharacterAdded)

	if player.Character then
		task.spawn(onCharacterAdded, player.Character)
	end
end

function PlayerReplicator.GetEntityFromPlayer(p)
	return getEntityFromPlayer(p)
end

function PlayerReplicator.GetPlayers()
	return players
end

function PlayerReplicator.WaitForPlayer(p)
	return Promise.new(function(callback, _, callback2)
		local entity = getEntityFromPlayer(p) -- inferred equivalent call

		if entity then
			callback(entity)
			return
		end

		local eventConnection = nil
		eventConnection = bindableEvent.Event:Connect(function(p2)
			if p2 ~= p then
				return
			end

			eventConnection:Disconnect()
			entity = getEntityFromPlayer(p) -- inferred equivalent call
			callback(entity)
		end)

		callback2(function()
			if eventConnection.Connected then
				eventConnection:Disconnect()
			end
		end)
	end)
end

function PlayerReplicator.GetLocalPlayer()
	return PlayerReplicator.WaitForPlayer(LocalPlayer)
end

function PlayerReplicator.GetLocalPlayerRaw()
	return PlayerReplicator.GetEntityFromPlayer(LocalPlayer)
end

function PlayerReplicator:Destroy()
	if self.Maid then
		self.Maid:Sweep()
		self.Maid = nil
	end
end

TagReplicator.hook("Player", function(p, p2)
	return PlayerReplicator.new(p, p2)
end)

return PlayerReplicator