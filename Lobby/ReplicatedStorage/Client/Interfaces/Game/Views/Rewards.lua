local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

require(ReplicatedStorage.Shared.Modules.GameState)
local NewMaps = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewMaps)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReviveTicketsController = require(ReplicatedStorage.Client.Controllers.Game.ReviveTicketsController)
local Rewards = require(ReplicatedStorage.Client.Interfaces.Game.Components.Rewards)
local UserTowerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UserTowerStore)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicator)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local useState = React.useState
local useEffect = React.useEffect
local createElement = React.createElement

local isRunning = RunService:IsRunning()

local function GetRewards(state)
	local rewards = {}

	for k, item in state do
		if type(item) == "table" then
			item.Type = item.Type or k
		else
			item = { Type = k, Value = item }
		end

		table.insert(rewards, item)
	end

	return rewards
end

local function GameOver(p)
	local replicator = p.Replicator
	local playerReplicator = p.PlayerReplicator

	if not (replicator and playerReplicator) then
		return
	end

	local v = ReactCharm.useSignalState(UserTowerStore.getState)
	local skins = {}

	for k, v2 in v.equipped do
		local v3 = v.inventory[v2]

		if v3 then
			skins[k] = v3.skin or "Default"
		end
	end

	local v2 = useReplicatedState(replicator, "GameOver")
	local duration = useReplicatedState(replicator, "GameDuration")
	local gameMode = useReplicatedState(replicator, "GameMode")
	local v3 = useReplicatedState(replicator, "Difficulty")
	local challengeMap = useReplicatedState(replicator, "ChallengeMap")
	local v4 = useReplicatedState(replicator, "MapName")
	local currentTeam = useReplicatedState(playerReplicator, "Team")
	local wave = useReplicatedState(replicator, "Wave")
	local winningTeam = useReplicatedState(replicator, "WinningTeam")
	local v5 = useGameStateValue("RevivesDisabled")
	local v6 = useGameStateValue("ReviveAllowed", true)
	local win = winningTeam == currentTeam
	local v7

	if v3 == "ClassicRoblox" and gameMode == "Event" then
		v7 = challengeMap == true
	else
		v7 = false
	end

	local v8 = gameMode == "Halloween2024"
	local v9

	if gameMode == "Halloween2024" then
		v9 = v3 == "Act3"
	else
		v9 = false
	end

	local v10 = useReplicatedState(replicator, "NextNightReady")

	local state, setState = useState({})

	useEffect(function()
		if not playerReplicator then
			return
		end

		local v11 = {}

		local function onStateChange(value: string, p2)
			local match = value:match("^(.+)Reward$")

			if not match then
				return
			end

			local v12 = match:gsub("_", " ")
			v11[v12] = p2
			setState(table.clone(v11))
		end

		local changedConnection = playerReplicator.Changed:Connect(onStateChange)

		for k, v12 in playerReplicator:GetAllStates() do
			local match = k:match("^(.+)Reward$")

			if not match then
				continue
			end

			v11[match:gsub("_", " ")] = v12
			setState(table.clone(v11))
		end

		return function()
			table.clear(v11)
			changedConnection:Disconnect()
			setState({})
		end
	end, { playerReplicator })

	useEffect(function()
		if not isRunning then
			return
		end

		local music = workspace:FindFirstChild("Music")

		if music and (music.Value == "Intermission" or music.Value == "PVP Intermission") then
			return
		end

		local value = music and music.Value or ""
		local oldValue = music and music:GetAttribute("OldValue") or ""

		if value ~= "Triumph" and value ~= "Lose" and music then
			music:SetAttribute("OldValue", value)
		end

		if music and v2 and win ~= nil then
			if v7 and win then
				local sound = Instance.new("Sound")
				sound.Ended:Connect(function()
					sound:Destroy()
				end)

				sound.SoundId = "rbxassetid://17582539144"
				sound.Parent = Players.LocalPlayer:FindFirstChild("PlayerGui")
				sound:Play()
			end

			local v11

			if v7 or v8 or not win then
				if v8 then
					v11 = win and "HalloweenTriumph" or "HalloweenLose"
				else
					v11 = v7 and "" or "Lose"
				end
			else
				v11 = "Triumph"
			end

			music.Value = v11
		elseif music then
			music.Value = oldValue
		end
	end, { v2, win })

	local v11 = {
		Visible = v2 and winningTeam ~= nil,
		Wave = wave,
		Map = v4 and (NewMaps(v4).DisplayName or v4),
		GameMode = gameMode,
		Duration = duration,
		ChallengeMap = challengeMap,
		Win = win,
		Rewards = GetRewards(state),
		WinningTeam = winningTeam,
		CurrentTeam = currentTeam,
		Towers = v.equipped,
		Skins = skins,
		ReviveAllowed = not v5 and v6 ~= false,
		PromptRevive = function()
			ReviveTicketsController.showPrompt()
		end,
		ReturnToLobby = function()
			local localPlayer = Players.LocalPlayer
			localPlayer:SetAttribute("Teleporting", true)

			while not localPlayer:GetAttribute("ReadyToTeleport") do
				localPlayer:GetAttributeChangedSignal("ReadyToTeleport"):Wait()
			end

			task.wait(2)

			NewNetwork.Channel("Teleport"):fireServer("backToLobby")
		end,
		ContinueDisabled = 0,
		Continue = 0
	}
	local continueDisabled

	if v7 and v4 ~= "Classic Castle" or v10 and v8 and not v9 then
		continueDisabled = not win or Players.LocalPlayer:GetAttribute("IsPartyHost") == false
	end

	v11.ContinueDisabled = continueDisabled
	local continue

	if v7 and v4 ~= "Classic Castle" then
		continue = function()
			local v12, v13 = Network.Channel("EventMissions"):InvokeServer("StartNextMission")

			if not v12 then
				ViewController:notify(v13, 5, Color3.new(1, 0, 0))
			end
		end
	else
		continue = v10 and v8 and not v9 and function()
			local v12, v13 = NewNetwork.Channel("Halloween2024"):invokeServer("NextNight")

			if not v12 then
				ViewController:notify(v13, 5, Color3.new(1, 0, 0))
			end
		end or nil
	end

	v11.Continue = continue
	return createElement(Rewards, v11)
end

return function(_) end