local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local GameType = require(ReplicatedStorage.Shared.Modules.GameType)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)

local Charm = require(ReplicatedStorage.Packages.Charm)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local PlayerList = require(ReplicatedStorage.Shared.UI.Components.PlayerList)
local PlayerListStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.PlayerListStore)

local v = {}

local function waitForPlayerValue(player, value: string) -- 4 equivalent calls inferred from this helper
	local child = player:WaitForChild(value, 60)
	return if child and player.Parent ~= nil then child else nil
end

local function observeSignal(callback, fn)
	fn(callback())

	return Charm.subscribe(callback, fn)
end

local function getGameMode() -- 1 equivalent call inferred from this helper
	return GameState.GameMode or GameState.State and GameState.State.GameMode
end

local function getTowerStateName(): string -- 4 equivalent calls inferred from this helper
	if getGameMode() == "PVP" then -- inferred equivalent call
		return "EquippedPVPTowers"
	end

	return "EquippedTowers"
end

local function getReplicatorValue(p, p2: string) -- 3 equivalent calls inferred from this helper
	local v2 = p.Replicator:Get(p2)

	if v2 == nil then
		return p[p2]
	end

	return v2
end

local function getEquippedTowers(p) -- 2 equivalent calls inferred from this helper
	return getReplicatorValue(p, getTowerStateName()) or {} -- inferred equivalent call
end

local function addPlayer(player)
	local v2, v3 = PlayerReplicator.WaitForPlayer(player):timeout(60):await()

	if not v2 or not v3 or player.Parent == nil then
		return
	end

	local v4 = Maid.new()
	v[player] = v4
	local function cancelAddPlayer() -- 3 equivalent calls inferred from this helper
		v4:Sweep()
		v[player] = nil
	end

	local rank = waitForPlayerValue(player, "Rank") -- inferred equivalent call

	if rank then
		local v5 = {
			Username = player.Name,
			DisplayName = player.DisplayName,
			UserId = player.UserId,
			Verified = player.HasVerifiedBadge,
			Team = v3.Team,
			Towers = getEquippedTowers(v3), -- inferred equivalent call
			Status = nil,
			Rank = rank.Value,
			Blocked = false,
			Friended = false,
			Requested = false,
			VIP = false,
			Map = v3.Map,
			PVPWins = v3.PVPWins,
			PVPLosses = v3.PVPLosses,
			EnemiesSent = v3.EnemiesSent,
			EnemiesKilled = v3.EnemiesKilled,
			MapsCleared = v3.MapsCleared,
			LoginStreak = v3.LoginStreak,
			Medals = v3.Medals or { Easy = 0, Normal = 0, Insane = 0 },
			Stats = { Cash = getReplicatorValue(v3, "Cash"), Triumphs = 0, Deaths = 0, Level = 0 } -- inferred equivalent call
		}

		local v6 = false

		local function dispatchUpdate() -- 11 equivalent calls inferred from this helper
			if not v6 then
				return
			end

			PlayerListStore.update(v5)
		end

		for _, v7 in {
			"EquippedTowers",
			"EquippedPVPTowers",
			"MapsCleared",
			"Map",
			"LoginStreak",
			"Medals",
			"PVPWins",
			"PVPLosses",
			"EnemiesSent",
			"EnemiesKilled"
		} do
			local v8 = v7

			local function updateReplicatedField(p, flag: boolean)
				local v9 = v8

				if v8 == "EquippedTowers" or v8 == "EquippedPVPTowers" then
					if v8 ~= getTowerStateName() then -- inferred equivalent call
						return
					end

					v9 = "Towers"
				end

				v5[v9] = p

				if flag then
					dispatchUpdate() -- inferred equivalent call
				end
			end

			local v9 = v7
			v4:Mark(v3.Replicator:GetStateChangedSignal(v7):Connect(function(p)
				local v10 = v9

				if v9 == "EquippedTowers" or v9 == "EquippedPVPTowers" then
					if v9 ~= getTowerStateName() then -- inferred equivalent call
						return
					end

					v10 = "Towers"
				end

				v5[v10] = p
				dispatchUpdate() -- inferred equivalent call
			end))
			local replicatorValue = getReplicatorValue(v3, v7) -- inferred equivalent call

			if replicatorValue == nil then
				continue
			end

			if v7 == "EquippedTowers" or v7 == "EquippedPVPTowers" then
				if v7 ~= getTowerStateName() then -- inferred equivalent call
					continue
				end

				v7 = "Towers"
			end

			v5[v7] = replicatorValue
		end

		v4:Mark(GameState.Replicator:GetStateChangedSignal("GameMode"):Connect(function()
			v5.Towers = getEquippedTowers(v3) -- inferred equivalent call
			dispatchUpdate() -- inferred equivalent call
		end))

		if GameType:Get() == "Game" then
			v4:Mark(v3.Replicator:GetStateChangedSignal("Cash"):Connect(function(cash)
				v5.Stats.Cash = cash
				dispatchUpdate() -- inferred equivalent call
			end))
		end

		if player ~= LocalPlayer then
			v4:Mark(observeSignal(PlayerList.getBlocked, function(list)
				v5.Blocked = table.find(list, player) ~= nil

				if v5.Blocked then
					v5.Friended = false
					v5.Requested = false
				end

				dispatchUpdate() -- inferred equivalent call
			end))

			v4:Mark(observeSignal(PlayerList.getFriends, function(list)
				v5.Friended = table.find(list, player) ~= nil

				if v5.Friended then
					v5.Requested = false
					v5.Blocked = false
				end

				dispatchUpdate() -- inferred equivalent call
			end))
		end

		local flair = waitForPlayerValue(player, "Flair") -- inferred equivalent call

		if flair then
			local value = flair.Value
			local v7 = flair:GetAttribute("Enabled") == true

			local function dispatchFlairUpdate() -- 3 equivalent calls inferred from this helper
				local status

				if v7 then
					status = value
				end

				v5.Status = status
				dispatchUpdate() -- inferred equivalent call
			end

			v4:Mark(flair:GetPropertyChangedSignal("Value"):Connect(function()
				value = flair.Value
				dispatchFlairUpdate() -- inferred equivalent call
			end))

			v4:Mark(flair:GetAttributeChangedSignal("Enabled"):Connect(function()
				v7 = flair:GetAttribute("Enabled") == true
				dispatchFlairUpdate() -- inferred equivalent call
			end))

			v4:Mark(rank:GetPropertyChangedSignal("Value"):Connect(function()
				v5.Rank = rank.Value
				dispatchUpdate() -- inferred equivalent call
			end))
			local tag = waitForPlayerValue(player, "Tag") -- inferred equivalent call

			if tag then
				v5.Tag = tag.Value

				v4:Mark(tag:GetPropertyChangedSignal("Value"):Connect(function()
					v5.Tag = tag.Value
					dispatchUpdate() -- inferred equivalent call
				end))

				for _, v8 in {
					{ Name = "Triumphs", Value = "Triumphs" },
					{ Name = "Deaths", Value = "Loses" },
					{ Name = "Level", Value = "Level" }
				} do
					local child = waitForPlayerValue(player, v8.Value) -- inferred equivalent call

					if child then
						v5.Stats[v8.Name] = child.Value

						v4:Mark(child:GetPropertyChangedSignal("Value"):Connect(function()
							v5.Stats[v8.Name] = child.Value
							dispatchUpdate() -- inferred equivalent call
						end))
					else
						cancelAddPlayer() -- inferred equivalent call
						return
					end
				end

				task.spawn(function()
					pcall(function()
						v5.Friended = LocalPlayer:IsFriendsWith(player.UserId)
					end)
					dispatchUpdate() -- inferred equivalent call
				end)

				v6 = true
				dispatchFlairUpdate() -- inferred equivalent call
				return
			end
		end

		cancelAddPlayer() -- inferred equivalent call
	else
		cancelAddPlayer() -- inferred equivalent call
	end
end

local function removePlayer(p)
	local v2 = v[p]

	if v2 then
		v2:Sweep()
		v[p] = nil
	end

	PlayerListStore.remove(p.UserId)
end

task.spawn(function()
	Players.PlayerRemoving:Connect(removePlayer)
	Players.PlayerAdded:Connect(addPlayer)

	for _, v2 in ipairs(Players:GetPlayers()) do
		task.spawn(addPlayer, v2)
	end
end)

return true