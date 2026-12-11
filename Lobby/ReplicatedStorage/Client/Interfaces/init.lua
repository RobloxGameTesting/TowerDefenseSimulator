local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local value = workspace:WaitForChild("Type").Value

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local LegacyInterface = require(script:WaitForChild("LegacyInterface"))
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local SettingsStore = require(script.Stores.Shared.SettingsStore)
local ViewController = require(script.LegacyInterface.Controllers.ViewController)

local LocalPlayer = Players.LocalPlayer
local flag = false

local function startLegacyInterface()
	if flag then
		return
	end

	flag = true
	task.spawn(function()
		LegacyInterface:init()
	end)
end

local function getMissingGameUIReadiness()
	local missingGameUIReadiness = {}

	if not GameState.Replicator then
		table.insert(missingGameUIReadiness, "gameState")
	end

	local localPlayerRaw = PlayerReplicator.GetLocalPlayerRaw()

	if not localPlayerRaw or localPlayerRaw.SessionLoaded ~= true then
		table.insert(missingGameUIReadiness, "playerSession")
	end

	if SettingsStore.getGameSetting("Tower 1") == nil then
		table.insert(missingGameUIReadiness, "settings")
	end

	return missingGameUIReadiness
end

local function waitForGameUIReadiness()
	local lastTime = os.clock()
	local v = getMissingGameUIReadiness()

	while v[1] do
		if os.clock() - lastTime >= 15 then
			warn(`[UI] Timed out waiting for game UI readiness: {table.concat(v, ", ")}`)
			break
		end

		task.wait()
		v = getMissingGameUIReadiness()
	end
end

return {
	Init = function()
		ViewController:init()

		local function fn()
			LegacyInterface:init()
		end

		if value == "Lobby" then
			if not flag then
				flag = true
				task.spawn(fn)
			end

			local Lobby = require(script:WaitForChild("Lobby"))
			Lobby.Init()
		else
			waitForGameUIReadiness()

			if not flag then
				flag = true
				task.spawn(fn)
			end

			local Game = require(script:WaitForChild("Game"))
			Game.Init()
			local NPCViews = require(script:WaitForChild("NPCViews"))
			NPCViews.Init()
		end

		local Universal = require(script:WaitForChild("Universal"))
		Universal.Init()
	end
}