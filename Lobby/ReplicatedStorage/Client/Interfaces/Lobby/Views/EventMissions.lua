local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Challenges = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Challenges)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local EventMissionStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.EventMissionStore)

local MissionMapSelection = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Missions.MissionMapSelection)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local React = require(ReplicatedStorage.Shared.UI.React)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
require(ReplicatedStorage.Client.Interfaces.Hooks.useView)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local MatchmakingStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.MatchmakingStore)
local MatchmakingStates = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.MatchmakingStates)

local createElement = React.createElement

local function getChallengeData(challenges)
	local challengeData = {}

	if not challenges then
		return challengeData
	end

	for _, item in challenges do
		local maps = Challenges(item).maps

		if not maps then
			continue
		end

		local _, map = next(maps)

		if map then
			tbl.insert(challengeData, { map = map })
		end
	end

	return challengeData
end

return function()
	local v, v2 = useViewEnabled("EventMissions")
	local v3 = useCharmSelector(EventMissionStore.getState, function(list)
		return list[1]
	end)
	local visible = v and v3 ~= nil
	local challenges = v3 and v3.challenges
	local gameMode = v3 and v3.gameMode or Enum2.Gamemode.Survival
	local modes = v3 and v3.modes
	local challengeData = getChallengeData(challenges)
	local useMatchmaking = v3 and v3.useMatchmaking

	local mapped = tbl.map(challengeData, function(p)
		return p.map
	end)

	if challengeData and visible then
		local function removeView() -- 2 equivalent calls inferred from this helper
			if v3 then
				EventMissionStore.remove(v3.id)
			end

			v2("Hotbar")
		end

		return createElement(MissionMapSelection, {
			Visible = visible,
			filterMapName = function(value)
				return value:gsub("Classic ", "")
			end,
			mode = gameMode,
			matchmakeModes = modes,
			maps = mapped,
			tooltips = tbl.map(challenges, function(p)
				local challenges2 = Challenges(p)

				if challenges2 then
					return {
						header = challenges2.title or p,
						subject = challenges2.description or "Some sort of challenge..."
					}
				end
			end),
			cancelled = removeView,
			chosen = function(p: string, mode: string?)
				local v4 = tbl.find(mapped, p) or 0
				local challenge = v3 and v3.challenges[v4]
				local v5 = challenge and Challenges(challenge)

				if not v5 then
					return
				end

				local title = v5.title or p

				v2("MissionPrompt")

				if not useMatchmaking then
					ViewController:prompt({
						Override = true,
						Subject = "Start Mission",
						Description = `Would you like to start "{title}"?`,
						Icon = "rbxassetid://13691899952",
						Buttons = {
							{
								Text = "Confirm",
								Color = Color3.fromRGB(10, 220, 80),
								Clicked = function()
									ViewController:closePrompt()
									v2("Loading")

									local v6, v7 = Network.Channel("EventMissions"):InvokeServer("Start", challenge)

									if not v6 then
										ViewController:notify(v7, 5, Color3.new(1, 0, 0))
									end

									removeView() -- inferred equivalent call
								end
							},
							{
								Text = "Cancel",
								Color = Color3.fromRGB(39, 39, 39),
								Clicked = function()
									ViewController:closePrompt()
									removeView() -- inferred equivalent call
								end
							}
						}
					})
					return
				end

				MatchmakingStore.updateSelectionState({
					mode = mode,
					matchState = MatchmakingStates.SELECTING,
					challenge = challenge,
					christmas = false
				})

				v2("Matchmaking")
			end
		})
	end
end