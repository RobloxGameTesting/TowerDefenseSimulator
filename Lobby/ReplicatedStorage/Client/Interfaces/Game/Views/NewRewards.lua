local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Experience = require(ReplicatedStorage.Shared.Modules.Experience)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NewMaps = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewMaps)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local NewRewards = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewRewards)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local ReviveTicketsController = require(ReplicatedStorage.Client.Controllers.Game.ReviveTicketsController)
local UserTowerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UserTowerStore)

local useCheckAdAvailability = require(ReplicatedStorage.Client.Interfaces.Hooks.useCheckAdAvailability)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local useAttribute = require(ReplicatedStorage.Client.Interfaces.Hooks.useAttribute)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useIsTutorialMatch = require(ReplicatedStorage.Client.Interfaces.Hooks.useIsTutorialMatch)
local useNewNetworkCall = require(ReplicatedStorage.Client.Interfaces.Hooks.useNewNetworkCall)
local usePlayerReplicator = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicator)
local useProductInfo = require(ReplicatedStorage.Client.Interfaces.Hooks.useProductInfo)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useVIP = require(ReplicatedStorage.Client.Interfaces.Hooks.useVIP)
local useVote = require(ReplicatedStorage.Client.Interfaces.Hooks.useVote)

local useState = React.useState
local useMemo = React.useMemo
local useEffect = React.useEffect
local createElement = React.createElement
local useRef = React.useRef

local LocalPlayer = Players.LocalPlayer

local isRunning = RunService:IsRunning()

local v = { "Timescale", "Spin" }

local v2 = { "Coins", "Gems", "Experience", "Elo" }

local v3 = {
	PVP_lowRanks = "Basic Arena",
	PVP_midRanks = "Molten Arena",
	PVP_highRanks = "Fallen Arena",
	SummerEasy = "Noob",
	SummerMedium = "Pro",
	SummerHard = "Master",
	SummerExperimental = "Extreme"
}

local v4 = { Halloween2026 = "Solar Requiem" }

local function normalizeExperience(count: number, p: number)
	local experience = Experience(count)

	while experience <= p do
		count += 1
		p = math.floor((math.clamp(p - experience, 0, 1e999)))
		experience = Experience(count)
	end

	return count, p
end

local function useProfileValueChange(childName: string)
	local child = LocalPlayer:FindFirstChild(childName)
	local v5 = not child and -1 or child.Value

	local state, setState = useState(v5)
	local v6 = useRef(v5)
	local v7 = useRef(v5)

	useEffect(function()
		local childAddedConnection = nil
		local changedConnection = nil

		local function bind(child2) -- 2 equivalent calls inferred from this helper
			v6.current = child2.Value
			v7.current = child2.Value
			setState(child2.Value)
			changedConnection = child2.Changed:Connect(function(current)
				v6.current = v7.current
				v7.current = current
				setState(current)
			end)
		end

		local child2 = LocalPlayer:FindFirstChild(childName)

		if child2 then
			bind(child2) -- inferred equivalent call
		else
			childAddedConnection = LocalPlayer.ChildAdded:Connect(function(child3)
				if child3.Name ~= childName then
					return
				end

				if childAddedConnection then
					childAddedConnection:Disconnect()
					childAddedConnection = nil
				end

				bind(child3) -- inferred equivalent call
			end)
		end

		return function()
			if childAddedConnection then
				childAddedConnection:Disconnect()
			end

			if changedConnection then
				changedConnection:Disconnect()
			end
		end
	end, {})

	return state, v6.current
end

local function parseRewardAmount(value) -- 3 equivalent calls inferred from this helper
	if typeof(value) == "number" then
		return value
	end

	if typeof(value) ~= "string" then
		return nil
	end

	local v5 = value:gsub("[^%d]", "")

	if v5 == "" then
		return nil
	end

	return (tonumber(v5))
end

local function getRewardAmount(p, p2: string)
	local v5 = p[p2]

	if type(v5) == "table" then
		return parseRewardAmount(v5.Value) -- inferred equivalent call
	end

	return parseRewardAmount(v5) -- inferred equivalent call
end

local function getRewards(items) -- 1 equivalent call inferred from this helper
	return useMemo(function()
		local result = {}

		for k, item in items do
			if type(item) == "table" then
				local v5 = {
					type = item.Type and item.Type:lower(),
					skin = item.Skin,
					tower = item.Tower,
					icon = item.Icon
				}

				if item.Label then
					v5.name = item.Label
				end

				if item.Icon and not v5.type then
					v5.type = "icon"
					v5.icon = item.Icon
				end

				if typeof(item.Value) == "number" then
					v5.amount = item.Value
				elseif typeof(item.Value) == "string" then
					v5.name = item.Value
				else
					if v5.type ~= "tower" or not v5.tower then
						continue
					end

					local label

					if item.Skin and item.Skin ~= "Default" then
						label = `{item.Skin} {item.Tower}`
					else
						label = item.Tower
					end

					v5.label = label
				end

				if v5.type == "towerexp" then
					v5.type = "tower"
				end

				table.insert(result, v5)
			elseif table.find(v, k) then
				table.insert(result, { type = "stat", stat = `{k}Tickets`, amount = item })
			elseif table.find(v2, k) then
				table.insert(result, {
					type = "stat",
					stat = k,
					amount = tostring(item):gsub(" XP", "")
				})
			end
		end

		return result
	end, { items })
end

local function getDuration(p: number)
	local v5 = math.floor(p / 86400)
	local v6 = math.floor(p / 3600)
	local v7 = math.floor(p / 60)
	local v8 = math.floor(p % 60)

	local v9 = ""

	if v5 > 0 then
		v9 ..= v5 .. "d "
		v6 -= v5 * 24
	end

	if v6 > 0 then
		v9 ..= v6 .. "h "
		v7 -= v6 * 60
	end

	if v7 > 0 then
		v9 ..= v7 .. "m "
	end

	return v9 .. v8 .. "s"
end

local function GameOver(p)
	local replicator = p.Replicator
	local playerReplicator = p.PlayerReplicator

	if not (replicator and playerReplicator) then
		return
	end

	local v5 = ReactCharm.useSignalState(UserTowerStore.getState)
	local v6 = useReplicatedState(playerReplicator, "EquippedTowers")
	local v7 = {}

	local v8 = v6 and #v6 > 0

	if not v8 then
		v6 = v5.equipped
	end

	for _, v9 in v6 do
		local v10 = v5.inventory[v9]

		if v10 then
			v7[v9] = v10.Skin or "Default"
		elseif v8 then
			v7[v9] = "Default"
		end
	end

	local v9, current = useProfileValueChange("Level")
	local v10, current2 = useProfileValueChange("Experience")

	local experience, currentXP = normalizeExperience(math.max(v9, 0), math.max(v10, 0))
	local experience2 = normalizeExperience(math.max(current, 0), math.max(current2, 0))

	local v11, v12 = useProductInfo(Enum.InfoType.GamePass, 10518590)

	local vipPrice = not (v11 and v12) and 300 or v12.PriceInRobux

	local v13 = useReplicatedState(replicator, "GameOver")
	local v14 = useReplicatedState(replicator, "GameDuration")
	local gameMode = useReplicatedState(replicator, "GameMode")
	local v15 = useReplicatedState(replicator, "Difficulty")
	local v16 = useReplicatedState(replicator, "DifficultyDisplayName")
	local v17 = useReplicatedState(replicator, "ChallengeMap")
	local v18 = useReplicatedState(replicator, "StoryChapter")
	local v19 = useReplicatedState(replicator, "StoryMission")
	local v20 = useReplicatedState(replicator, "StoryNextMission")
	local v21 = useReplicatedState(replicator, "MapName")
	local currentTeam = useReplicatedState(playerReplicator, "Team")
	local v22 = useReplicatedState(replicator, "Wave")
	local winningTeam = useReplicatedState(replicator, "WinningTeam")
	local v23 = useGameStateValue("RevivesDisabled")
	local v24 = useGameStateValue("ReviveAllowed", true)
	local stars = useReplicatedState(replicator, "MatchStars")
	local v25 = useIsTutorialMatch()
	local v26 = gameMode == "Halloween2025"
	local v27 = gameMode == "Halloween2026"
	local v28 = gameMode == "Adidas2026"
	local v29 = gameMode == "Christmas2025"
	local v30 = (v26 and (v15 == "Act3" or v15 == "Act3Easy") or v28 and (v15 == "Map3AdidasHard" or v15 == "Map3AdidasEasy"))
		and true
		or v27 and (v15 == "Act4" or v15 == "Act4Easy")
	local v31 = useReplicatedState(replicator, "NextNightReady")

	local v32 = useMemo(function()
		return v21 and NewMaps(v21).DisplayName or v21
	end, { v21 })

	local v41 = useMemo(function()
		if not v18 then
			return nil
		end

		local moduleScript = Content("Gamemodes"):WaitForChild("StoryMode"):WaitForChild("Chapters"):FindFirstChild(`Chapter{v18}`)

		if moduleScript and moduleScript:IsA("ModuleScript") then
			local module = require(moduleScript)

			local v42 = v19 and module.Missions and module.Missions[v19]

			return {
				chapter = module.Title,
				mission = v42 and v42.Title
			}
		end

		return nil
	end, { v18, v19 })

	local hasVIP, v43 = useVIP()
	local v44, v45, v46 = useVote("Restart?")
	local v47 = gameMode == "PVP"
	local v48 = v13 and winningTeam ~= nil
	local v49 = v47 and true or winningTeam == currentTeam
	local v50 = useCheckAdAvailability(Enum.AdFormat.RewardedVideo, v48)
	local v51 = useNewNetworkCall("RobloxAds")
	local state, setState = useState(true)
	local state2, setState2 = useState(false)
	local v52 = useAttribute(LocalPlayer, "IsPartyHost")

	useEffect(function()
		return NewNetwork.Channel("GameManager"):onEvent("Rematch", function(p2: string)
			setState2(false)
			ViewController:notify(p2, 5, Color3.new(1, 0, 0))
		end)
	end, {})
	local v53

	if v15 == "ClassicRoblox" and gameMode == "Event" then
		v53 = v17 == true
	else
		v53 = false
	end

	local state3, setState3 = useState({})
	local v54 = state3.Experience

	if type(v54) == "table" then
		v54 = v54.Value
	end

	v54 = parseRewardAmount(v54) -- inferred equivalent call
	useEffect(function()
		if not playerReplicator then
			return
		end

		local v55 = {}

		local function onStateChange(value: string, p2)
			local match = value:match("^(.+)Reward$")

			if not match then
				return
			end

			local v56 = match:gsub("_", " ")
			v55[v56] = p2
			setState3(table.clone(v55))
		end

		local changedConnection = playerReplicator.Changed:Connect(onStateChange)

		for k, v56 in playerReplicator:GetAllStates() do
			local match = k:match("^(.+)Reward$")

			if not match then
				continue
			end

			v55[match:gsub("_", " ")] = v56
			setState3(table.clone(v55))
		end

		return function()
			table.clear(v55)
			changedConnection:Disconnect()
			setState3({})
		end
	end, { playerReplicator })

	useEffect(function()
		if not isRunning then
			return
		end

		local music = workspace:FindFirstChild("Music")

		if music and string.find(string.lower(music.Value), "intermission") then
			return
		end

		local value = music and music.Value or ""
		local oldValue = music and music:GetAttribute("OldValue") or ""

		if value ~= "Triumph" and value ~= "Lose" and music then
			music:SetAttribute("OldValue", value)
		end

		if music and v13 and v49 ~= nil then
			if v53 and v49 then
				local sound = Instance.new("Sound")
				sound.Ended:Connect(function()
					sound:Destroy()
				end)

				sound.SoundId = "rbxassetid://17582539144"
				sound.Parent = Players.LocalPlayer:FindFirstChild("PlayerGui")
				sound:Play()
			end

			local v55 = v26 or v27
			local v56

			if v53 or v55 or v29 or not v49 then
				if v55 then
					v56 = v49 and "HalloweenTriumph" or "HalloweenLose"
				elseif v29 then
					v56 = v49 and "Triumph" or "2025_Winter_Lose"
				else
					v56 = v53 and "" or "Lose"
				end
			else
				v56 = "Triumph"
			end

			music.Value = v56
		elseif music then
			music.Value = oldValue
		end
	end, { v13, v49 })

	local gameStats = {
		{
			title = "Time Completed:",
			value = getDuration(v14 or 0) or "0 s"
		},
		{ title = "Map:", value = v32 },
		{ title = "Wave:", value = v22 },
		{
			title = "Game Mode:",
			value = v18 and "Story" or v4[gameMode] or gameMode
		}
	}

	if v18 then
		local v57

		if v41 then
			v57 = v41.chapter or v18
		else
			v57 = v18
		end

		table.insert(gameStats, { title = "Chapter:", value = v57 })
		local v59

		if v41 then
			v59 = v41.mission or v19
		else
			v59 = v19
		end

		table.insert(gameStats, { title = "Mission:", value = v59 })
	else
		table.insert(gameStats, {
			title = "Difficulty:",
			value = v16 or v15 and (v3[v15] or v15)
		})
	end

	local v56 = {
		visible = v13 and winningTeam ~= nil,
		towers = not v48 and {} or v7,
		won = v49 == true,
		vipPrice = vipPrice,
		hasVIP = hasVIP,
		previousLevel = experience2,
		newLevel = experience,
		currentXP = currentXP,
		xpEarned = v54 or math.max(0, v10 - current2),
		isPVP = gameMode == "PVP",
		gameMode = gameMode,
		currentTeam = currentTeam,
		winningTeam = winningTeam,
		stars = stars,
		adVisible = v49 and v50 and state,
		adText = "Watch an ad for 50 coins!",
		adClicked = function()
			setState(false)
			v51("RequestShowAd")
		end,
		tryAgain = 0,
		tryAgainText = 0,
		playAgain = 0,
		returnToLobbyClicked = 0,
		canContinue = 0,
		continueClicked = 0,
		playAgainText = 0,
		playAgainClicked = 0,
		tryAgainClicked = 0,
		vipClicked = 0,
		rewards = 0,
		gameStats = 0
	}

	local tryAgain = not v23

	if tryAgain then
		if v24 == false then
			tryAgain = false
		else
			tryAgain = not v25
		end
	end

	v56.tryAgain = tryAgain
	v56.tryAgainText = `Restart Wave {math.max(0, v22 - 1)}`
	v56.playAgain = not v49
		or not v18 and (gameMode == "PVP" or gameMode == "Survival" or (gameMode == "Hardcore" or v27))

	function v56.returnToLobbyClicked()
		local localPlayer = Players.LocalPlayer
		localPlayer:SetAttribute("Teleporting", true)

		local v58 = os.clock() + 45

		while not localPlayer:GetAttribute("ReadyToTeleport") do
			if v58 <= os.clock() then
				localPlayer:SetAttribute("Teleporting", nil)
				ViewController:notify(
					"Your progress is still saving. Please try again in a moment.",
					5,
					Color3.new(1, 0, 0)
				)

				return
			end

			task.wait(0.25)
		end

		task.wait(2)

		NewNetwork.Channel("Teleport"):fireServer("backToLobby")
	end

	local canContinue

	if v49 then
		if v18 then
			canContinue = v20 ~= nil
		elseif v28 or v26 or v27 then
			canContinue = not v30 and v31
		else
			canContinue = false
		end
	else
		canContinue = v49
	end

	v56.canContinue = canContinue

	function v56.continueClicked()
		if v18 then
			local v59, v60 = NewNetwork.Channel("GameManager"):invokeServer("NextMission")

			if not v59 then
				ViewController:notify(v60, 5, Color3.new(1, 0, 0))
			end
		elseif v28 then
			local v59, v60 = NewNetwork.Channel("Adidas2026"):invokeServer("NextNight")

			if not v59 then
				ViewController:notify(v60, 5, Color3.new(1, 0, 0))
			end
		elseif v26 then
			local v59, v60 = NewNetwork.Channel("Halloween2025"):invokeServer("NextNight")

			if not v59 then
				ViewController:notify(v60, 5, Color3.new(1, 0, 0))
			end
		elseif v27 then
			local v59, v60 = NewNetwork.Channel("Halloween2026"):invokeServer("NextNight")

			if not v59 then
				ViewController:notify(v60, 5, Color3.new(1, 0, 0))
			end
		end
	end

	v56.playAgainText = v49 and (state2 and "Matchmaking..." or "Play Again")
		or `Restart Match ({v44.votes}/{v44.maxVotes})`
	function v56.playAgainClicked()
		if v49 and not state2 then
			warn("hello isPartyHost", v52, LocalPlayer:GetAttribute("IsPartyHost"))

			if v52 == false then
				ViewController:notify("Only the party leader can matchmake.", 5, Color3.new(1, 0, 0))

				return
			end

			setState2(true)
			NewNetwork.Channel("GameManager"):fireServer("Rematch")
		else
			if not v44.enabled then
				return
			end

			if v44.voted then
				v46()
			else
				v45()
			end
		end
	end
	function v56.tryAgainClicked()
		ReviveTicketsController.showPrompt()
	end
	function v56.vipClicked()
		v43()
	end

	v56.rewards = getRewards(state3 or {}) -- inferred equivalent call
	v56.gameStats = gameStats
	return createElement(NewRewards, v56)
end

return function(_)
	local playerReplicator = usePlayerReplicator()

	return createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1
		},
		{
			gameOver = createElement(GameOver, {
				Replicator = GameState.State,
				PlayerReplicator = playerReplicator
			})
		}
	)
end