local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local value = workspace:WaitForChild("Type").Value
local Client = ReplicatedStorage:WaitForChild("Client")

local function fn(...)
	if not RunService:IsStudio() then
		print(...)
	end
end

local function fn2(childName: string, item: string)
	local v = Client

	for _, childName2 in string.split(item, "/") do
		v = v:FindFirstChild(childName2)

		if childName2 == "SharedModules" then
			v = ReplicatedStorage.Shared.Modules
		end

		if childName2 == "Controllers" or childName2 == "Services" then
			v = v:FindFirstChild(childName)
		end

		if not v then
			return nil
		end
	end

	return v
end

local function fn3(p: string, items)
	local v = {}
	local v2 = {}
	local modulesByName = {}

	for _, item in items do
		local v3 = fn2(p, item)
		assert(v3, `Could not find module in path "{item}"`)

		v[v3] = item
		table.insert(v2, v3)
	end

	for _, moduleScript in v2 do
		local v3 = v[moduleScript]
		local lastTime = tick()

		local name = moduleScript.Name
		local module = require(moduleScript)
		modulesByName[name] = module

		fn(`✅ [LOADER] Loading service "{v3}" took {tick() - lastTime}s`)
	end

	return modulesByName
end

(function(instance)
	local moduleScripts = {}
	local modulesByName = {}

	for _, moduleScript in instance:GetChildren() do
		if moduleScript:IsA("ModuleScript") then
			table.insert(moduleScripts, moduleScript)
		end
	end

	for _, moduleScript in moduleScripts do
		local name = moduleScript.Name
		local module = require(moduleScript)
		modulesByName[name] = module
	end

	return modulesByName
end)(ReplicatedStorage.Packages);
(function(p)
	fn3("Shared", {
		"SharedModules/Render",
		"SharedModules/Thread",
		"SharedModules/Asset",
		"SharedModules/Network",
		"SharedModules/Raycast",
		"SharedModules/Experience",
		"SharedModules/Rank",
		"SharedModules/GameType",
		"SharedModules/GameData",
		"SharedModules/RotatedRegion3",
		"SharedModules/TagObserver"
	})

	fn3("Shared", {
		"Controllers/AudioLoaderController",
		"Controllers/CmdrController",
		"Controllers/SoundSettingController",
		"Controllers/HiddenModelController",
		"Modules/Time",
		"Modules/Comma",
		"Modules/Cache",
		"Modules/Shaker",
		"Modules/Replicators/StreamingReplicator",
		"Modules/Replicators/ClockReplicator",
		"Controllers/FFlagController",
		"Controllers/MedalClipController",
		"Modules/LegacyInterfaces/Components/Size",
		"Modules/LegacyInterfaces/Components/Hover",
		"Modules/LegacyInterfaces/Components/Slider",
		"Controllers/SettingsController",
		"Modules/LegacyInterfaces/Components/Sound",
		"Modules/LegacyInterfaces/Components/Mobile",
		"Modules/LegacyInterfaces/Components/Scroll",
		"Modules/LegacyInterfaces/Components/DepthOfField",
		"Modules/Universal/Interface/Components/Notification",
		"Modules/LegacyInterfaces/Components/Monetization",
		"Modules/LegacyInterfaces/Components/Preview",
		"Modules/LegacyInterfaces/Components/Buttons",
		"Modules/LegacyInterfaces/Elements/Profiles",
		"Modules/LegacyInterfaces/Elements/Nametag",
		"Modules/LegacyInterfaces/Elements/Prompts",
		"Controllers/CustomPromptController",
		"Controllers/PlayerListController",
		"Controllers/LocalPortalController",
		"Controllers/ParallaxController",
		"Controllers/WindShakeController",
		"Controllers/CutSceneController",
		"Controllers/DialogController",
		"Controllers/MusicController",
		"Controllers/LightingController",
		"Controllers/LiveEventEffectsController",
		"Controllers/TextChatController",
		"Controllers/UnboxingController",
		"Controllers/StickerController",
		"Controllers/ABController",
		"Controllers/SoundCompressor",
		"Controllers/DebugController",
		"Controllers/AnnouncementController",
		"Controllers/JordanController",
		"Controllers/OrbitalStrikeController",
		"Controllers/RockController",
		"Controllers/CogGearController",
		"Controllers/UmbraBowController",
		"Controllers/GlitchSurfaceController"
	})

	local v = nil

	if p == "Lobby" then
		v = fn3("Lobby", {
			"Controllers/LegacyLobbyInterfaceController/Count",
			"Controllers/ElevatorController",
			"Controllers/LeaderboardsController",
			"Controllers/PrivateServerPromptController",
			"Controllers/TowerPetsController",
			"Controllers/DailySpinController",
			"Controllers/SkillTreeController",
			"Controllers/EventDoorController",
			"Controllers/EventSpawnerController",
			"Controllers/DisconnectionPenaltyController",
			"Controllers/QuillController",
			"Controllers/BarriersController",
			"Controllers/CreditsController",
			"Controllers/TutorialController",
			"Controllers/StarterPackController",
			"Controllers/QuestNPCController",
			"Controllers/StatuesController",
			"Controllers/ChallengeController",
			"Controllers/FlyOverController",
			"Controllers/GameServerController",
			"Controllers/EventAreaController",
			"Controllers/AdidasCutsceneBoardController",
			"Controllers/PlaytimeRewardController",
			"Controllers/LiveEventEffectsController",
			"Controllers/MedalLobbyMomentsController",
			"Controllers/LobbyInputController",
			"Controllers/BackroomsController"
		})
	elseif p == "Game" then
		fn3("Shared", { "SharedModules/Projectile", "Controllers/ConsumableController" })

		v = fn3("Game", {
			"Modules/Replicators/ItemPickupReplicator",
			"Modules/Replicators/NPCReplicator",
			"Modules/Replicators/PathReplicator",
			"Modules/Replicators/TowerReplicator",
			"Modules/Replicators/MapItemsReplicator",
			"Modules/Replicators/UnitReplicator",
			"Modules/Replicators/PathArrow",
			"Modules/Replicators/HighlightArea",
			"Modules/Replicators/IntermissionLobbyReplicator",
			"Modules/Replicators/GlobalModifierReplicator",
			"Modules/Replicators/SkillEffectsReplicator",
			"Controllers/NyanCatController",
			"Modules/State",
			"Modules/Laser",
			"Modules/Download",
			"Modules/Indicator",
			"Controllers/LegacyGameInterfaceController/Health",
			"Controllers/LegacyGameInterfaceController/DebugMenu",
			"Controllers/LegacyGameInterfaceController/GamemodeDebugMenu",
			"Controllers/LegacyGameInterfaceController/Upgrade/upgradeHandler",
			"Controllers/CameraController",
			"Controllers/ConsoleController",
			"Controllers/EffectsController",
			"Controllers/ShrineController",
			"Controllers/NewPlacementController",
			"Controllers/PathPlacementCursorController",
			"Controllers/CommunicationController",
			"Controllers/ReviveTicketsController",
			"Controllers/StatEditorController",
			"Controllers/NewGameController",
			"Controllers/DamageController",
			"Controllers/ClientMapController",
			"Controllers/AudioPreloadController",
			"Controllers/LeaderboardDisplayController",
			"Controllers/CameraModeController",
			"Controllers/MedalGameMomentsController",
			"Controllers/GameInputController"
		})
	end

	fn3("Shared", { "Controllers/SharedInputController", "Controllers/PostInitController" })

	return v
end)(value)

local Interfaces = require(Client:WaitForChild("Interfaces"))
Interfaces.Init()

if RunService:IsStudio() then
	local unitTesting = ReplicatedStorage:FindFirstChild("UnitTesting")

	if not unitTesting then
		return
	end

	local Client2 = require(unitTesting.Client)
	Client2:Run()
end