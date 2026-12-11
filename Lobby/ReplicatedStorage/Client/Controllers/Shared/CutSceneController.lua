local ContentProvider = game:GetService("ContentProvider")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local CutsceneChunkCache = require(ReplicatedStorage.Client.Modules.CutsceneChunkCache)
local CutsceneConfig = require(ReplicatedStorage.Shared.Data.CutsceneConfig)
local CutscenePlaybackGate = require(ReplicatedStorage.Client.Modules.CutscenePlaybackGate)

local CutscenePlayerAppearanceUtil = require(ReplicatedStorage.Client.Modules.CutscenePlayerAppearanceUtil)
local Precision = require(ReplicatedStorage.Client.Modules.MoonliteV3.Precision)
local CutscenePreload = require(ReplicatedStorage.Client.Modules.CutscenePreload)
local CutsceneVideoEvents = require(ReplicatedStorage.Client.Modules.CutsceneVideoEvents)
local CutsceneVisualAssets = require(ReplicatedStorage.Client.Modules.CutsceneVisualAssets)
local Moonlite = require(ReplicatedStorage.Client.Modules.Moonlite)
local Container = require(ReplicatedStorage.Client.Modules.MoonliteV3.Container)
local Media = require(ReplicatedStorage.Client.Modules.MoonliteV3.Media)
local Paths = require(ReplicatedStorage.Client.Modules.MoonliteV3.Paths)
local Reader = require(ReplicatedStorage.Client.Modules.MoonliteV3.Reader)
local MusicController = require(ReplicatedStorage.Client.Controllers.Shared.MusicController)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local controller = MusicController.CreateController("CutScene", 1)
local CutsceneStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.CutsceneStore)
local DialogController = require(ReplicatedStorage.Client.Controllers.Shared.DialogController)
local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local LightingController = require(ReplicatedStorage.Client.Controllers.Shared.LightingController)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local SubtitleStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SubtitleStore)
local CutsceneSubtitleTimeline = require(ReplicatedStorage.Shared.Modules.CutsceneSubtitleTimeline)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local ViewStateStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ViewStateStore)

local cutScenes = nil
local function getAllCutScenes() -- 21 equivalent calls inferred from this helper
	if not cutScenes then
		cutScenes = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("CutScenes")
	end

	return cutScenes
end

local content = Content("Cutscenes")
local clone = table.clone(GameState.Replicator:Get("CutScenePlayed") or {})

local channel = NewNetwork.Channel("CutScenes")

local v = {}
local v2 = {}
local v3 = {}
local v4 = {}
local flag = false

local v5 = CutscenePlaybackGate.new()
local v6 = 0
local v7 = {}
local v8 = {}
local CutSceneController = {}
CutSceneController.PlayingCutScenes = {}
CutSceneController.PlaybackPlayers = {}
CutSceneController.CutSceneFinished = Signal.new()

local function applyDebugPlaybackSpeed(object, p: number, value: number?)
	local timePosition = object.TimePosition
	local v9 = math.max(value or 0, 1 / 30)
	local v10 = p

	for _, v11 in v4[object] or {} do
		local v12 = v11.StartFrame / object.FrameRate
		local v13 = v11.EndFrame / object.FrameRate

		if v12 <= timePosition and timePosition < v13 or timePosition < v12 and v12 <= timePosition + p * v9 then
			v10 = 1
			break
		end
	end

	if object:GetSetting("PlaybackSpeed") == v10 then
		return true, v10
	end

	local success, result = pcall(object.SetSetting, object, "PlaybackSpeed", v10)

	if success then
		return success, v10
	end

	return success, result
end

local function updateDebugSpeedBinding()
	if next(v3) then
		if flag then
			return
		end

		flag = true

		RunService:BindToRenderStep(
			"CutSceneController.DebugPlaybackSpeed",
			Enum.RenderPriority.Camera.Value - 2,
			function(p)
				for k, v9 in v3 do
					if not k:IsPlaying() then
						continue
					end

					local v10, v11 = applyDebugPlaybackSpeed(k, v9, p)

					if v10 then
						continue
					end

					v3[k] = nil
					warn(`[CutSceneController] Could not change test speed: {v11}`)
				end

				if not next(v3) then
					RunService:UnbindFromRenderStep("CutSceneController.DebugPlaybackSpeed")
					flag = false
				end
			end
		)
	elseif flag then
		RunService:UnbindFromRenderStep("CutSceneController.DebugPlaybackSpeed")
		flag = false
	end
end

local enabled = nil
local function setPromptsSuppressed(flag2: boolean) -- 2 equivalent calls inferred from this helper
	if flag2 then
		if enabled == nil then
			enabled = ProximityPromptService.Enabled
		end

		ProximityPromptService.Enabled = false
	elseif enabled ~= nil then
		ProximityPromptService.Enabled = enabled
		enabled = nil
	end
end

local function isCutsceneEnabled() -- 1 equivalent call inferred from this helper
	return CutsceneStore.getState().enabled
end

if isCutsceneEnabled() then -- inferred equivalent call
	setPromptsSuppressed(true) -- inferred equivalent call
else
	setPromptsSuppressed(false) -- inferred equivalent call
end

Charm.subscribe(isCutsceneEnabled, setPromptsSuppressed)

local cutScenes2 = Instance.new("Folder")
cutScenes2.Name = "CutScenes"
cutScenes2.Parent = workspace

local v9 = FFlagController.get("game.hide-story", false)

local function isCachedCutSceneCurrent(data): boolean
	if not (data.Root.Parent == getAllCutScenes() and data.Root:FindFirstChild("Scene") == data.Scene) then -- inferred equivalent call
		return false
	end

	if data.Root:FindFirstChild("Asset") ~= data.Asset then
		return false
	end

	if data.Scene:IsA("StringValue") and data.Scene.Value == data.SourceRevision then
		return true
	end

	return false
end

local function now() -- 6 equivalent calls inferred from this helper
	return workspace:GetServerTimeNow()
end

local function logCutsceneIssue(name: string, p: string, p2: string, p3: number?) -- 3 equivalent calls inferred from this helper
	local v10 = not p3 and "" or ` after {string.format("%.1f", p3)}s`
	warn(`[CutSceneController] {name} | {p}{v10}: {p2}`)
end

local function parsePlayerStandInIndex(value: string) -- 2 equivalent calls inferred from this helper
	local v10 = tonumber(string.match(string.lower(value), "^player(%d+)$"))
	return if v10 and v10 >= 1 and v10 <= 8 then v10 else nil
end

local function getPlayerStandInTagIndex(instance)
	local playerStandInTagIndex = nil

	for _, v10 in instance:GetTags() do
		local playerStandInIndex = parsePlayerStandInIndex(v10) -- inferred equivalent call

		if playerStandInIndex and (not playerStandInTagIndex or playerStandInIndex < playerStandInTagIndex) then
			playerStandInTagIndex = playerStandInIndex
		end
	end

	return playerStandInTagIndex
end

local function getPlayerStandIns(model)
	local v10 = {}

	local function addTaggedStandIn(model2) -- 2 equivalent calls inferred from this helper
		local playerStandInTagIndex = getPlayerStandInTagIndex(model2)

		if not playerStandInTagIndex or v10[playerStandInTagIndex] then
			return
		end

		v10[playerStandInTagIndex] = { Index = playerStandInTagIndex, Model = model2 }
	end

	if model:IsA("Model") then
		addTaggedStandIn(model) -- inferred equivalent call
	end

	for _, model2 in model:GetDescendants() do
		if model2:IsA("Model") then
			addTaggedStandIn(model2) -- inferred equivalent call
		end
	end

	for _, model2 in model:GetChildren() do
		if not model2:IsA("Model") or getPlayerStandInTagIndex(model2) then
			continue
		end

		local playerStandInIndex = parsePlayerStandInIndex(model2.Name) -- inferred equivalent call

		if not playerStandInIndex or v10[playerStandInIndex] then
			continue
		end

		v10[playerStandInIndex] = { Index = playerStandInIndex, Model = model2 }
	end

	local playerStandIns = {}

	for i = 1, 8 do
		local v11 = v10[i]

		if v11 then
			table.insert(playerStandIns, v11)
		end
	end

	return playerStandIns
end

local function applyPlayerAppearances(preparedAsset)
	local playerStandIns = getPlayerStandIns(preparedAsset)
	local players = {}

	if #playerStandIns == 0 then
		return players
	end

	local v10 = {}
	local localPlayer = Players.LocalPlayer
	table.insert(v10, localPlayer)

	for _, v11 in Players:GetPlayers() do
		if v11 ~= localPlayer then
			table.insert(v10, v11)
		end
	end

	for _, playerStandIn in playerStandIns do
		local model = playerStandIn.Model

		if not model.Parent then
			continue
		end

		local v11 = v10[playerStandIn.Index]

		if v11 then
			local player, v12 = CutscenePlayerAppearanceUtil.ClonePlayer(v11)

			if player then
				local _, _, v13 = CutscenePlayerAppearanceUtil.BindToRig(model, player)

				if v13 then
					player:Destroy()
					warn(`[CutSceneController] Could not bind player appearance for {model.Name}: {v13}; retained authored visuals`)
				else
					table.insert(players, player)
				end
			else
				warn(`[CutSceneController] Could not clone player appearance for {model.Name}: {v12}; retained authored visuals`)
			end
		else
			model:Destroy()
		end
	end

	return players
end

local v10 = {}

local function readCutSceneContentData(moduleScript)
	if not moduleScript:IsA("ModuleScript") then
		return nil
	end

	local success, result = pcall(require, moduleScript)

	if not success or type(result) ~= "table" then
		return nil
	end

	v10[moduleScript.Name] = result

	if type(result.Name) == "string" then
		v10[result.Name] = result
	end

	return result
end

local function getCutSceneContentData(childName: string)
	local v11 = v10[childName]

	if v11 ~= nil then
		return v11
	end

	local child = content:FindFirstChild(childName)

	if child then
		return readCutSceneContentData(child)
	end

	for _, child2 in content:GetChildren() do
		local v12 = readCutSceneContentData(child2)

		if v12 and type(v12.Name) == "string" and v12.Name == childName then
			return v12
		end
	end

	v10[childName] = false
	return nil
end

local function normalizeSoundId(value) -- 8 equivalent calls inferred from this helper
	if type(value) == "number" then
		return `rbxassetid://{value}`
	end

	if type(value) ~= "string" or value == "" then
		return nil
	end

	if value:match("^%d+$") then
		return `rbxassetid://{value}`
	end

	return value
end

local function getConfigMusicId(cutSceneContentData) -- 1 equivalent call inferred from this helper
	if type(cutSceneContentData) ~= "table" then
		return nil
	end

	return normalizeSoundId(cutSceneContentData.MusicId or cutSceneContentData.MusicID or cutSceneContentData.musicId or cutSceneContentData.musicID) -- inferred equivalent call
end

local function getConfigSubtitles(cutSceneContentData) -- 1 equivalent call inferred from this helper
	if type(cutSceneContentData) == "table" and type(cutSceneContentData.Subtitles) == "table" then
		return cutSceneContentData.Subtitles
	end

	return nil
end

local function getConfigTitleCards(cutSceneContentData)
	if type(cutSceneContentData) ~= "table" or type(cutSceneContentData.TitleCards) ~= "table" then
		return nil
	end

	local titleCards = {}

	for _, titleCard in cutSceneContentData.TitleCards do
		if not (type(titleCard) == "table" and type(titleCard.time) == "number" and type(titleCard.duration) == "number") then
			continue
		end

		if type(titleCard.title) ~= "string" then
			continue
		end

		table.insert(titleCards, titleCard)
	end

	return if #titleCards > 0 then titleCards else nil
end

local function getConfigWorldOffset(cutSceneContentData) -- 1 equivalent call inferred from this helper
	if type(cutSceneContentData) == "table" and typeof(cutSceneContentData.WorldOffset) == "Vector3" then
		return cutSceneContentData.WorldOffset
	end

	return nil
end

local function getMusicTrackSoundId(p)
	if not p or p.Value == "" then
		return nil
	end

	local track = MusicController.Tracks[p.Value]

	if not track then
		warn(`[CutSceneController] Missing music track "{p.Value}"`)
		return nil
	end

	return normalizeSoundId(track.Music) -- inferred equivalent call
end

local function getCutsceneSoundId(p) -- 3 equivalent calls inferred from this helper
	local v11 = p.MusicId

	if v11 then
		return v11
	end

	local music = p.Music

	if not music or music.Value == "" then
		return nil
	end

	local track = MusicController.Tracks[music.Value]

	if not track then
		warn(`[CutSceneController] Missing music track "{music.Value}"`)
		return nil
	end

	v11 = track.Music

	if type(v11) == "number" then
		return `rbxassetid://{v11}`
	end

	if type(v11) ~= "string" or v11 == "" then
		return nil
	end

	if v11:match("^%d+$") then
		return `rbxassetid://{v11}`
	end

	return v11
end

local v11 = { Image = true, Texture = true, TextureID = true, TextureId = true }

local function preloadVerified(p)
	local v12 = {}
	local count = 0
	local count2 = 0
	ContentProvider:PreloadAsync(p, function(p2, p3)
		count2 += 1

		if p3 ~= Enum.AssetFetchStatus.Success then
			count += 1

			if #v12 < 3 then
				table.insert(v12, `{p2} ({p3.Name})`)
			end
		end
	end)
	return count2, count, v12
end

local function createCutsceneAudioSources(p)
	local cutsceneAudioSources = {}
	local soundIdSet = {}
	local function add(soundId) -- 1 equivalent call inferred from this helper
		soundId = normalizeSoundId(soundId) -- inferred equivalent call

		if not soundId or soundId == "rbxassetid://0" or soundIdSet[soundId] then
			return
		end

		soundIdSet[soundId] = true
		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		sound.Parent = SoundService
		table.insert(cutsceneAudioSources, sound)
	end

	add(getCutsceneSoundId(p)) -- inferred equivalent call

	for _, v12 in p.Dialog do
		local soundId = normalizeSoundId(v12.Voice) -- inferred equivalent call

		if not soundId or soundId == "rbxassetid://0" or soundIdSet[soundId] then
			continue
		end

		soundIdSet[soundId] = true
		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		sound.Parent = SoundService
		table.insert(cutsceneAudioSources, sound)
	end

	return cutsceneAudioSources
end

local function preloadCutsceneAudio(list, name: string)
	if #list == 0 then
		return { Seconds = 0, Requested = 0, Failed = 0 }
	end

	local lastTime = os.clock()
	local v12 = {}
	local count = 0
	local count2 = 0
	ContentProvider:PreloadAsync(list, function(p, p2)
		count2 += 1

		if p2 ~= Enum.AssetFetchStatus.Success then
			count += 1

			if #v12 < 3 then
				table.insert(v12, `{p} ({p2.Name})`)
			end
		end
	end)
	local requested = count2
	local failed = count

	if failed > 0 then
		local formatted = `{failed}/{requested} requests failed: {table.concat(v12, ", ")}`
		local v13 = os.clock() - lastTime
		local v14 = not v13 and "" or ` after {string.format("%.1f", v13)}s`
		warn(`[CutSceneController] {name} | Audio preload{v14}: {formatted}`)
	end

	return {
		Seconds = os.clock() - lastTime,
		Requested = requested,
		Failed = failed
	}
end

local function preloadVideoIds(list, name: string)
	if #list == 0 then
		return { Seconds = 0, Requested = 0, Failed = 0 }
	end

	local lastTime = os.clock()
	local v12 = {}

	for _, item in list do
		local videoFrame = Instance.new("VideoFrame")
		videoFrame.Video = item
		table.insert(v12, videoFrame)
	end

	local success, result, failed, v13 = pcall(preloadVerified, v12)

	for _, v14 in v12 do
		v14:Destroy()
	end

	if not success then
		local v14 = tostring(result)
		local v15 = os.clock() - lastTime
		local v16 = not v15 and "" or ` after {string.format("%.1f", v15)}s`
		warn(`[CutSceneController] {name} | Video preload{v16}: {v14}`)

		error(result, 0)
	end

	if failed > 0 then
		local formatted = `{failed}/{result} requests failed: {table.concat(v13, ", ")}`
		local v14 = os.clock() - lastTime
		local v15 = not v14 and "" or ` after {string.format("%.1f", v14)}s`
		warn(`[CutSceneController] {name} | Video preload{v15}: {formatted}`)
	end

	return {
		Seconds = os.clock() - lastTime,
		Requested = result,
		Failed = failed
	}
end

local function preloadCutsceneVideos(data) -- 4 equivalent calls inferred from this helper
	return preloadVideoIds(CutsceneVideoEvents.AssetIds(data.CompiledClip, data.VideoFrames), data.Name)
end

local function preloadSceneAssets(p, name: string)
	local lastTime = os.clock()
	local v12, v13 = CutsceneVisualAssets.Collect(p)

	if #v12 > 0 then
		local v14 = {}
		local count = 0
		local count2 = 0
		ContentProvider:PreloadAsync(v12, function(p2, p3)
			count2 += 1

			if p3 ~= Enum.AssetFetchStatus.Success then
				count += 1

				if #v14 < 3 then
					table.insert(v14, `{p2} ({p3.Name})`)
				end
			end
		end)
		local fetched = count2
		local failed = count

		v13.Fetched = fetched
		v13.Failed = failed

		if failed > 0 then
			local formatted = `{failed}/{fetched} requests failed: {table.concat(v14, ", ")}`
			local v15 = os.clock() - lastTime
			local v16 = not v15 and "" or ` after {string.format("%.1f", v15)}s`
			warn(`[CutSceneController] {name} | Scene asset preload{v16}: {formatted}`)
		end
	else
		v13.Fetched = 0
		v13.Failed = 0
	end

	v13.Seconds = os.clock() - lastTime
	return v13
end

local function sceneVisualRoots(p, p2)
	local lightings = { p2 }
	local lighting = p.Root:FindFirstChild("Lighting")

	if lighting then
		table.insert(lightings, lighting)
	end

	return lightings
end

local function waitForCompletePackage(folder, p: number)
	local v12 = os.clock() + p

	while true do
		local cutscenePackageDescendantCount = folder:GetAttribute("CutscenePackageDescendantCount")

		if
			type(cutscenePackageDescendantCount) == "number"
			and cutscenePackageDescendantCount <= #folder:GetDescendants()
		then
			break
		end

		local v13 = false

		if folder.Parent == getAllCutScenes() then -- inferred equivalent call
			v13 = os.clock() < v12
		end

		assert(v13, `Cutscene {folder.Name} package did not finish replicating.`)

		task.wait(0.25)
	end
end

local function addPreloadItem(list, p, instance)
	if typeof(instance) == "Instance" then
		if p[instance] then
			return
		end
	else
		instance = normalizeSoundId(instance) -- inferred equivalent call

		if not instance or instance == "rbxassetid://0" or p[instance] then
			return
		end
	end

	p[instance] = true
	table.insert(list, instance)
end

local function resolveSceneItemTarget(instance, item)
	local path

	if type(item) == "table" then
		path = item.Path or nil
	end

	local instanceNames

	if type(path) == "table" then
		instanceNames = path.InstanceNames or nil
	end

	if
		type(instanceNames) ~= "table"
		or (instanceNames[1] ~= "game" or instanceNames[2] ~= "Workspace" or instanceNames[3] ~= "CutScenes")
	then
		return nil
	end

	for i = 5, #instanceNames do
		instance = instance and instance:FindFirstChild(instanceNames[i])

		if not instance then
			return nil
		end
	end

	return instance
end

local function readPackedKeyframeValues(moduleScript)
	local success, result = pcall(require, moduleScript)

	if success and type(result) == "table" then
		return
			type(result.Values) ~= "table" and {} or result.Values,
			type(result.Count) ~= "number" and 0 or result.Count
	end

	return {}, 0
end

local function readLegacyKeyframeValues(moduleScript)
	local result = {}
	local maxValue = 0
	local values = moduleScript:FindFirstChild("Values")

	if not values then
		return result, maxValue
	end

	for _, valueBase in values:GetChildren() do
		local name = tonumber(valueBase.Name)

		if not name then
			continue
		end

		local value

		if valueBase:IsA("ValueBase") then
			value = valueBase.Value
		else
			value = valueBase:GetAttribute("Value")
		end

		if value == nil then
			continue
		end

		result[name] = value
		maxValue = math.max(maxValue, name)
	end

	return result, maxValue
end

local function collectKeyframedFaceContentIds(list, set, stringValue, p)
	local success, result = pcall(function()
		return HttpService:JSONDecode(stringValue.Value)
	end)

	if not success or type(result) ~= "table" or type(result.Items) ~= "table" then
		return
	end

	for k, item in result.Items do
		if not resolveSceneItemTarget(p, item) then
			continue
		end

		local child = stringValue:FindFirstChild((tostring(k)))

		if not child then
			continue
		end

		for _, folder in child:GetChildren() do
			if not (folder:IsA("Folder") and v11[folder.Name]) then
				continue
			end

			for _, moduleScript in folder:GetChildren() do
				if not tonumber(moduleScript.Name) then
					continue
				end

				local v12, v13

				if moduleScript:IsA("ModuleScript") then
					v12, v13 = readPackedKeyframeValues(moduleScript)
				else
					v12, v13 = readLegacyKeyframeValues(moduleScript)
				end

				for i = 0, v13 do
					local v14 = v12[i]

					if typeof(v14) == "Instance" then
						if not set[v14] then
							set[v14] = true
							table.insert(list, v14)
						end
					else
						v14 = normalizeSoundId(v14) -- inferred equivalent call

						if v14 and v14 ~= "rbxassetid://0" and not set[v14] then
							set[v14] = true
							table.insert(list, v14)
						end
					end
				end
			end
		end
	end
end

local function preloadCutsceneImages(objectRoot, stringValue, p, p2: number?, name: string)
	if not (objectRoot and stringValue:IsA("StringValue")) then
		return true
	end

	local v12 = {}
	local set = {}

	if p then
		local targetsById = {}

		for _, target in p.Targets do
			targetsById[target.Id] = target
		end

		for _, track in p.Tracks do
			if not v11[track.Property] then
				continue
			end

			local v13 = targetsById[track.TargetId]
			local v14

			if v13 then
				v14 = Paths.Target(v13, { ObjectRoot = objectRoot })
			end

			if not v14 then
				continue
			end

			local default = track.Default

			if typeof(default) == "Instance" then
				if not set[default] then
					set[default] = true
					table.insert(v12, default)
				end
			else
				default = normalizeSoundId(default) -- inferred equivalent call

				if default and default ~= "rbxassetid://0" and not set[default] then
					set[default] = true
					table.insert(v12, default)
				end
			end

			for _, key in track.Keys do
				if not (not p2 or key.Frame < p2) then
					continue
				end

				local value = key.Value

				if typeof(value) == "Instance" then
					if not set[value] then
						set[value] = true
						table.insert(v12, value)
					end
				else
					value = normalizeSoundId(value) -- inferred equivalent call

					if value and value ~= "rbxassetid://0" and not set[value] then
						set[value] = true
						table.insert(v12, value)
					end
				end
			end
		end
	else
		collectKeyframedFaceContentIds(v12, set, stringValue, objectRoot)
	end

	if #v12 == 0 then
		return true
	end

	local v13 = {}

	for k, texture in v12 do
		if type(texture) ~= "string" then
			continue
		end

		local decal = Instance.new("Decal")
		decal.Texture = texture
		v12[k] = decal
		table.insert(v13, decal)
	end

	local lastTime = os.clock()
	local success, result = pcall(function()
		local v14 = {}
		local count = 0
		local count2 = 0
		ContentProvider:PreloadAsync(v12, function(p3, p4)
			count2 += 1

			if p4 ~= Enum.AssetFetchStatus.Success then
				count += 1

				if #v14 < 3 then
					table.insert(v14, `{p3} ({p4.Name})`)
				end
			end
		end)
		local v15 = count2
		local v16 = count

		if v16 > 0 then
			local formatted = `{v16}/{v15} requests failed: {table.concat(v14, ", ")}`
			local v17 = os.clock() - lastTime
			local v18 = not v17 and "" or ` after {string.format("%.1f", v17)}s`
			warn(`[CutSceneController] {name} | Face image preload{v18}: {formatted}`)
		end
	end)

	for _, v14 in v13 do
		v14:Destroy()
	end

	if success then
		return success
	end

	local v14 = tostring(result)
	local v15 = os.clock() - lastTime
	local v16 = not v15 and "" or ` after {string.format("%.1f", v15)}s`
	warn(`[CutSceneController] {name} | Face image preload{v16}: {v14}`)

	return success
end

local function streamVisualRoots(p, instance, p2, p3: number, flag2: boolean?)
	local targetsById = {}
	local set = {}
	local result = {}

	for _, target in p2.Targets do
		targetsById[target.Id] = target
	end

	for _, track in p2.Tracks do
		if track.Kind == "Action" then
			continue
		end

		local flag3 = false

		for _, key in track.Keys do
			if key.Frame < p3 then
				flag3 = true
				break
			end
		end

		if not flag3 then
			continue
		end

		local v12 = targetsById[track.TargetId]
		local v13

		if v12 then
			v13 = Paths.Target(v12, { ObjectRoot = instance })
		end

		while v13 and v13.Parent ~= instance and v13 ~= instance do
			v13 = v13.Parent
		end

		if not v13 or v13 == instance or set[v13] then
			continue
		end

		set[v13] = true
		table.insert(result, v13)
	end

	if flag2 then
		local targetIdSet = {}
		local set2 = {}

		for _, track in p2.Tracks do
			if #track.Keys > 0 then
				targetIdSet[track.TargetId] = true
			end
		end

		for _, target in p2.Targets do
			local v12 = Paths.Target(target, { ObjectRoot = instance })

			while v12 and v12.Parent ~= instance and v12 ~= instance do
				v12 = v12.Parent
			end

			if not (v12 and v12 ~= instance) then
				continue
			end

			set2[v12] = true

			if targetIdSet[target.Id] or set[v12] then
				continue
			end

			set[v12] = true
			table.insert(result, v12)
		end

		for _, child in instance:GetChildren() do
			if set2[child] or set[child] then
				continue
			end

			set[child] = true
			table.insert(result, child)
		end
	end

	local lighting = p.Root:FindFirstChild("Lighting")

	if lighting then
		table.insert(result, lighting)
	end

	return result
end

local function getStreamCache(state)
	if not (state.ChunkStreaming and state.CompiledClip) then
		return nil
	end

	local streamCache = state.StreamCache
	local moonliteStreamId = state.Root:GetAttribute("MoonliteStreamId")

	if streamCache and not streamCache.Destroyed and streamCache.StreamId == moonliteStreamId then
		return streamCache
	end

	if streamCache then
		streamCache:Destroy()
	end

	local streamCache2 = CutsceneChunkCache.new(channel, state.Root, state.CompiledClip)
	state.StreamCache = streamCache2
	return streamCache2
end

local function getCutScene(childName: string)
	local v12 = v[childName]

	if v12 then
		if isCachedCutSceneCurrent(v12) then
			return v12
		end

		v[childName] = nil

		if v12.PreparedAsset then
			v12.PreparedAsset:Destroy()
			v12.PreparedAsset = nil
		end

		if v12.StreamCache then
			v12.StreamCache:Destroy()
			v12.StreamCache = nil
		end
	end

	local root = getAllCutScenes():FindFirstChild(childName) or getAllCutScenes():WaitForChild(childName, 3) -- inferred equivalent call

	if not root then
		return
	end

	waitForCompletePackage(root, 30)

	local scene = root:FindFirstChild("Scene") or root:WaitForChild("Scene", 3)
	local asset = root:FindFirstChild("Asset")
	local music = root:FindFirstChild("Music")
	local aspectRatio = root:GetAttribute("AspectRatio")
	local cutSceneContentData = getCutSceneContentData(childName)
	local packageId

	if type(cutSceneContentData) == "table" then
		packageId = cutSceneContentData.PackageId
	end

	local cutscenePackageSource = root:GetAttribute("CutscenePackageSource")

	if packageId and cutscenePackageSource ~= "Package" then
		warn(`[CutSceneController] {childName} is playing a {cutscenePackageSource or "place"} copy instead of PackageId {packageId}`)
	else
		print(`[CutSceneController] {childName} | PackageId: {packageId or "unknown"}`)
	end

	if
		type(cutSceneContentData) == "table"
		and cutSceneContentData.ChunkStreaming
		and RunService:IsRunning()
		and scene
		and Container.IsContainer(scene)
		and type(root:GetAttribute("MoonliteStreamWindowSeconds")) == "number"
	then
		local v13 = os.clock() + 5

		while type(root:GetAttribute("MoonliteStreamId")) ~= "string" and os.clock() < v13 do
			task.wait(0.05)
		end

		assert(
			type(root:GetAttribute("MoonliteStreamId")) == "string",
			`Cutscene {childName} stream manifest did not arrive`
		)
	end

	if not scene then
		warn(`Cutscene "{root.Name}" does not have cutscene animation!`)
		return
	end

	local describe, v13 = Reader.Describe(scene, {
		Profile = type(cutSceneContentData) == "table" and cutSceneContentData.RigPlayback == "Moon" and "Moon34000" or "Moonlite2"
	})

	if describe then
		local Lighting

		if root:FindFirstChild("Lighting") then
			Lighting = require(root.Lighting)
			Lighting.Custom = root.Lighting:GetChildren()
		end

		local subtitles = getConfigSubtitles(cutSceneContentData) -- inferred equivalent call

		if subtitles == nil and root:FindFirstChild("Subtitles") then
			local Subtitles = require(root.Subtitles)

			if type(Subtitles) == "table" and next(Subtitles) ~= nil then
				subtitles = Subtitles
			end
		end

		local dialog = {}

		if root:FindFirstChild("Dialog") then
			for _, child in root.Dialog:GetChildren() do
				local name = tonumber(child.Name)

				if not name then
					continue
				end

				local voice = child:GetAttribute("Voice")

				if typeof(voice) == "number" then
					voice = "rbxassetid://" .. voice
				end

				local hidden = child:GetAttribute("Hidden")
				local v14 = {
					Speaker = child:GetAttribute("Speaker"),
					Emotion = child:GetAttribute("Emotion"),
					Hidden = 0,
					Text = 0,
					Flip = 0,
					Voice = 0
				}
				local hidden2

				if hidden ~= nil then
					hidden2 = hidden == true
				end

				v14.Hidden = hidden2
				v14.Text = child:GetAttribute("Text")
				v14.Flip = child:GetAttribute("Flip")
				v14.Voice = voice
				dialog[name] = v14
			end
		end

		local v14 = {
			Name = childName,
			Root = root,
			Time = describe.Duration,
			FPS = describe.FrameRate,
			Format = describe.Format,
			Profile = describe.Profile,
			SourceRevision = describe.Revision,
			Scene = scene,
			Asset = asset,
			Music = music,
			MusicId = getConfigMusicId(cutSceneContentData), -- inferred equivalent call
			Lighting = Lighting,
			Dialog = dialog,
			Subtitles = subtitles,
			TitleCards = getConfigTitleCards(cutSceneContentData),
			VideoFrames = 0,
			AspectRatio = 0,
			Skippable = 0,
			WorldOffset = 0,
			RigPlayback = 0,
			ChunkStreaming = 0,
			VisualFrameRate = 0
		}
		local videoFrames

		if type(cutSceneContentData) == "table" and type(cutSceneContentData.VideoFrames) == "table" then
			videoFrames = cutSceneContentData.VideoFrames
		end

		v14.VideoFrames = videoFrames

		v14.AspectRatio = aspectRatio
		v14.Skippable = type(cutSceneContentData) ~= "table" or cutSceneContentData.Skippable ~= false
		v14.WorldOffset = getConfigWorldOffset(cutSceneContentData) -- inferred equivalent call
		v14.RigPlayback = type(cutSceneContentData) == "table"
			and cutSceneContentData.RigPlayback == "Moon"
			and "Moon"
			or nil

		v14.ChunkStreaming = type(cutSceneContentData) == "table"
			and (cutSceneContentData.ChunkStreaming == true or type(cutSceneContentData.ChunkStreaming) == "number")
			and type(root:GetAttribute("MoonliteStreamId")) == "string"
		local visualFrameRate

		if type(cutSceneContentData) == "table" and type(cutSceneContentData.VisualFrameRate) == "number" then
			visualFrameRate = cutSceneContentData.VisualFrameRate
		end

		v14.VisualFrameRate = visualFrameRate

		v[childName] = v14
		root.Destroying:Once(function()
			if v14.PreparedAsset then
				v14.PreparedAsset:Destroy()
				v14.PreparedAsset = nil
			end

			if v14.StreamCache then
				v14.StreamCache:Destroy()
				v14.StreamCache = nil
			end

			if v[childName] == v14 then
				v[childName] = nil
			end
		end)

		return v14
	else
		local v14 = v13[1]
		warn(`Cutscene "{root.Name}" is invalid: {not v14 and "Missing timing" or v14.Message}`)
	end
end

local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })
local object3 = setmetatable({}, { __mode = "k" })
local function prepareStagedPackage(instance, flag2: boolean?)
	if (workspace.Type.Value == "Game" or flag2) and instance.Parent == getAllCutScenes() then -- inferred equivalent call
		local v12 = flag2 and 0 or instance:GetAttribute("CutscenePreloadToken")

		if type(v12) == "number" then
			if object[instance] == v12 then
				return
			end

			object[instance] = v12

			task.spawn(function()
				local clone2 = nil
				local v13 = nil
				local v14 = nil
				local v15 = nil
				local lastTime = os.clock()
				local success, result = pcall(function()
					assert(instance:WaitForChild("Scene", 30), "Staged cutscene Scene did not replicate")
					assert(instance:WaitForChild("Asset", 30), "Staged cutscene Asset did not replicate")
					local v16 = os.clock() + 30

					while not Precision.IsReady(instance) do
						local v17 = false

						if instance.Parent == getAllCutScenes() then -- inferred equivalent call
							v17 = os.clock() < v16
						end

						assert(v17, "Staged cutscene did not prepare")

						task.wait(0.1)
					end

					local cutScene = getCutScene(instance.Name)
					assert(cutScene and cutScene.Root == instance, "Staged cutscene was replaced")
					local v17 = os.clock() - lastTime

					local lastTime2 = os.clock()

					if cutScene.Asset then
						clone2 = cutScene.Asset:Clone()
					end

					local v18 = os.clock() - lastTime2

					v13 = createCutsceneAudioSources(cutScene)
					local partiallyStaged = false
					local v19 = flag2 and 30 or 12

					local function tolerate(p: string, object4, p2) -- 3 equivalent calls inferred from this helper
						return object4:catch(function(p3)
							partiallyStaged = true

							logCutsceneIssue(cutScene.Name, `Staged {p} preload`, tostring(p3), os.clock() - lastTime) -- inferred equivalent call

							return p2
						end)
					end

					v14 = tolerate("audio", CutscenePreload(function() -- inferred equivalent call
						return preloadCutsceneAudio(v13, cutScene.Name)
					end, v19), { Seconds = 0, Requested = 0, Failed = 1 })

					local lastTime3 = os.clock()
					local success, result = pcall(function()
						if cutScene.Format == "MoonliteV3" and not cutScene.CompiledClip then
							local MoonliteV3 = require(ReplicatedStorage.Client.Modules.MoonliteV3)
							cutScene.CompiledClip = MoonliteV3.Import(cutScene.Scene)
						end
					end)
					local v20 = os.clock() - lastTime3

					if not success then
						error(result)
					end

					local streamCache = getStreamCache(cutScene)
					v15 = CutscenePreload(function()
						return preloadCutsceneVideos(cutScene) -- inferred equivalent call
					end, v19):catch(function(p)
						local name = cutScene.Name
						local v21 = tostring(p)
						warn(`[CutSceneController] {name} | Staged video preload: {v21}`)

						return { Seconds = 0, Requested = 0, Failed = 1 }
					end)
					local v21

					if streamCache then
						v21 = streamCache:Await(1, 30)
					else
						v21 = nil
					end

					if streamCache then
						streamCache.PreloadAsset = clone2
						function streamCache.OnWindow(p, p2)
							local preloadAsset = streamCache.PreloadAsset

							if p == 1 or not preloadAsset or streamCache.Destroyed then
								return
							end

							local success2, result2 = pcall(function()
								local v22 = p * streamCache.WindowFrames
								preloadSceneAssets(streamVisualRoots(cutScene, preloadAsset, p2, v22), cutScene.Name)

								preloadCutsceneImages(preloadAsset, cutScene.Scene, p2, v22, cutScene.Name)
							end)

							if not success2 then
								local name = cutScene.Name
								local formatted = `Window {p} preload`
								local v22 = tostring(result2)
								warn(`[CutSceneController] {name} | {formatted}: {v22}`)
							end
						end
						streamCache:Request(2)
					end

					local v22 = tolerate("visual", CutscenePreload(function() -- inferred equivalent call
						if not clone2 then
							return nil
						end

						local lightings

						if v21 then
							lightings = streamVisualRoots(cutScene, clone2, v21, streamCache.WindowFrames, true)
						else
							lightings = { clone2 }
							local lighting = cutScene.Root:FindFirstChild("Lighting")

							if lighting then
								table.insert(lightings, lighting)
							end
						end

						return preloadSceneAssets(lightings, cutScene.Name)
					end, v19), nil)

					local v23 = tolerate("image", CutscenePreload(function() -- inferred equivalent call
						local lastTime4 = os.clock()

						if clone2 then
							local objectRoot = clone2
							local scene = cutScene.Scene
							local v23 = v21 or cutScene.CompiledClip
							local v24

							if streamCache then
								v24 = streamCache.WindowFrames
							end

							assert(
								preloadCutsceneImages(objectRoot, scene, v23, v24, cutScene.Name),
								"Staged cutscene images did not preload"
							)
						end

						return os.clock() - lastTime4
					end, v19), 0)

					local v24, v25 = Promise.all({ v22, v14, v23, v15 }):await()

					for _, v26 in v13 do
						v26:Destroy()
					end

					v13 = nil
					v14 = nil
					v15 = nil
					assert(v24, (tostring(v25)))

					assert(
						isCachedCutSceneCurrent(cutScene) and (flag2 or instance:GetAttribute("CutscenePreloadToken") == v12),
						"Staged cutscene changed while preloading"
					)

					if cutScene.PreparedAsset then
						cutScene.PreparedAsset:Destroy()
					end

					cutScene.PreparedAsset = clone2
					cutScene.PartiallyStaged = partiallyStaged
					clone2 = nil

					if RunService:IsStudio() then
						local v26 = v25[1]
						print(`[CutSceneController] Staged {instance.Name} in {os.clock() - lastTime}s ` .. `(replication {v17}s, clone {v18}s, import {v20}s, ` .. `visual fetch {not v26 and 0 or v26.Seconds}s, ` .. `face fetch {v25[3]}s, audio fetch {v25[2].Seconds}s ({v25[2].Requested} requests), ` .. `video fetch {v25[4].Seconds}s ({v25[4].Requested} requests, {v25[4].Failed} failed); ` .. `{not v26 and 0 or v26.Mesh} mesh instances, ` .. `{not v26 and 0 or v26.Fetched} content requests, ` .. `{not v26 and 0 or v26.Failed} failed, ` .. `{not v26 and 0 or v26.UnsupportedPbr} PBR packs cannot be preloaded)`)
					else
						print(`[CutSceneController] {instance.Name} | Warmup {partiallyStaged and "partially ready" or "ready"} in {string.format("%.1f", os.clock() - lastTime)}s`)
					end

					if not flag2 then
						channel:fireServer("CutscenePrepared", instance.Name, v12)
					end
				end)

				if clone2 then
					clone2:Destroy()
				end

				if v14 then
					v14:cancel()
				end

				if v15 then
					v15:cancel()
				end

				if v13 then
					for _, v16 in v13 do
						v16:Destroy()
					end
				end

				if not success then
					local name = instance.Name
					local v16 = tostring(result)
					local v17 = os.clock() - lastTime
					local v18 = not v17 and "" or ` after {string.format("%.1f", v17)}s`
					warn(`[CutSceneController] {name} | Stage{v18}: {v16}`)

					if object2[instance] ~= v12 then
						object2[instance] = v12
						object[instance] = nil
						task.delay(2, function()
							prepareStagedPackage(instance, flag2)
						end)
					end
				end
			end)
		else
			local v13 = v[instance.Name]

			if v13 and v13.Root == instance and v13.PreparedAsset then
				v13.PreparedAsset:Destroy()
				v13.PreparedAsset = nil
			end

			object[instance] = nil
		end
	end
end

local function observeStagedPackage(child)
	if object3[child] then
		return
	end

	local cutscenePreloadTokenChangedConnection = child:GetAttributeChangedSignal("CutscenePreloadToken"):Connect(function()
		prepareStagedPackage(child)
	end)
	object3[child] = cutscenePreloadTokenChangedConnection
	child.Destroying:Once(function()
		cutscenePreloadTokenChangedConnection:Disconnect()
		object3[child] = nil
	end)
	prepareStagedPackage(child)
end

task.spawn(function()
	local allCutScenes = getAllCutScenes() -- inferred equivalent call
	allCutScenes.ChildAdded:Connect(observeStagedPackage)

	for _, child in allCutScenes:GetChildren() do
		observeStagedPackage(child)
	end
end)

function CutSceneController.PreloadReplayVideos(p: string)
	local cutSceneContentData = getCutSceneContentData(p)

	if type(cutSceneContentData) ~= "table" or type(cutSceneContentData.VideoFrames) ~= "table" then
		return
	end

	for _, v12 in CutsceneVideoEvents.AssetIds(nil, cutSceneContentData.VideoFrames) do
		if v7[v12] then
			continue
		end

		v7[v12] = true
		task.spawn(function()
			local success, result = pcall(preloadVideoIds, { v12 }, p)

			if not success or result.Failed > 0 then
				v7[v12] = nil

				if not success then
					local v13 = tostring(result)
					warn(`[CutSceneController] {p} | Early video preload: {v13}`)
				end
			end
		end)
	end
end

function CutSceneController.WarmReplay(p: string)
	local cutSceneContentData = getCutSceneContentData(p)
	local name

	if type(cutSceneContentData) == "table" then
		name = cutSceneContentData.Name
	else
		name = nil
	end

	if type(name) ~= "string" then
		return
	end

	task.spawn(function()
		local v12 = getAllCutScenes():FindFirstChild(name) or getAllCutScenes():WaitForChild(name, 60) -- inferred equivalent call

		if v12 then
			local _ = workspace.Type.Value == "Game"

			if not (v12.Parent == getAllCutScenes() and object[v12] ~= 0) then -- inferred equivalent call
				return
			end

			object[v12] = 0

			local v13 = true
			local v14 = 0
			task.spawn(function()
				local clone2 = nil
				local v15 = nil
				local v16 = nil
				local v17 = nil
				local lastTime = os.clock()
				local success, result = pcall(function()
					assert(v12:WaitForChild("Scene", 30), "Staged cutscene Scene did not replicate")
					assert(v12:WaitForChild("Asset", 30), "Staged cutscene Asset did not replicate")
					local v18 = os.clock() + 30

					while not Precision.IsReady(v12) do
						local v19 = false

						if v12.Parent == getAllCutScenes() then -- inferred equivalent call
							v19 = os.clock() < v18
						end

						assert(v19, "Staged cutscene did not prepare")

						task.wait(0.1)
					end

					local cutScene = getCutScene(v12.Name)
					assert(cutScene and cutScene.Root == v12, "Staged cutscene was replaced")
					local v19 = os.clock() - lastTime

					local lastTime2 = os.clock()

					if cutScene.Asset then
						clone2 = cutScene.Asset:Clone()
					end

					local v20 = os.clock() - lastTime2

					v15 = createCutsceneAudioSources(cutScene)
					local partiallyStaged = false
					local v21 = v13 and 30 or 12

					local function tolerate(p2: string, object4, p3) -- 3 equivalent calls inferred from this helper
						return object4:catch(function(p4)
							partiallyStaged = true

							logCutsceneIssue(cutScene.Name, `Staged {p2} preload`, tostring(p4), os.clock() - lastTime) -- inferred equivalent call

							return p3
						end)
					end

					v16 = tolerate("audio", CutscenePreload(function() -- inferred equivalent call
						return preloadCutsceneAudio(v15, cutScene.Name)
					end, v21), { Seconds = 0, Requested = 0, Failed = 1 })

					local lastTime3 = os.clock()
					local success, result = pcall(function()
						if cutScene.Format == "MoonliteV3" and not cutScene.CompiledClip then
							local MoonliteV3 = require(ReplicatedStorage.Client.Modules.MoonliteV3)
							cutScene.CompiledClip = MoonliteV3.Import(cutScene.Scene)
						end
					end)
					local v22 = os.clock() - lastTime3

					if not success then
						error(result)
					end

					local streamCache = getStreamCache(cutScene)
					v17 = CutscenePreload(function()
						return preloadCutsceneVideos(cutScene) -- inferred equivalent call
					end, v21):catch(function(p2)
						local name2 = cutScene.Name
						local v23 = tostring(p2)
						warn(`[CutSceneController] {name2} | Staged video preload: {v23}`)

						return { Seconds = 0, Requested = 0, Failed = 1 }
					end)
					local v23

					if streamCache then
						v23 = streamCache:Await(1, 30)
					else
						v23 = nil
					end

					if streamCache then
						streamCache.PreloadAsset = clone2
						function streamCache.OnWindow(p2, p3)
							local preloadAsset = streamCache.PreloadAsset

							if p2 == 1 or not preloadAsset or streamCache.Destroyed then
								return
							end

							local success2, result2 = pcall(function()
								local v24 = p2 * streamCache.WindowFrames
								preloadSceneAssets(streamVisualRoots(cutScene, preloadAsset, p3, v24), cutScene.Name)

								preloadCutsceneImages(preloadAsset, cutScene.Scene, p3, v24, cutScene.Name)
							end)

							if not success2 then
								local name2 = cutScene.Name
								local formatted = `Window {p2} preload`
								local v24 = tostring(result2)
								warn(`[CutSceneController] {name2} | {formatted}: {v24}`)
							end
						end
						streamCache:Request(2)
					end

					local v24 = tolerate("visual", CutscenePreload(function() -- inferred equivalent call
						if not clone2 then
							return nil
						end

						local lightings

						if v23 then
							lightings = streamVisualRoots(cutScene, clone2, v23, streamCache.WindowFrames, true)
						else
							lightings = { clone2 }
							local lighting = cutScene.Root:FindFirstChild("Lighting")

							if lighting then
								table.insert(lightings, lighting)
							end
						end

						return preloadSceneAssets(lightings, cutScene.Name)
					end, v21), nil)

					local v25 = tolerate("image", CutscenePreload(function() -- inferred equivalent call
						local lastTime4 = os.clock()

						if clone2 then
							local objectRoot = clone2
							local scene = cutScene.Scene
							local v25 = v23 or cutScene.CompiledClip
							local v26

							if streamCache then
								v26 = streamCache.WindowFrames
							end

							assert(
								preloadCutsceneImages(objectRoot, scene, v25, v26, cutScene.Name),
								"Staged cutscene images did not preload"
							)
						end

						return os.clock() - lastTime4
					end, v21), 0)

					local v26, v27 = Promise.all({ v24, v16, v25, v17 }):await()

					for _, v28 in v15 do
						v28:Destroy()
					end

					v15 = nil
					v16 = nil
					v17 = nil
					assert(v26, (tostring(v27)))

					assert(
						isCachedCutSceneCurrent(cutScene) and (v13 or v12:GetAttribute("CutscenePreloadToken") == v14),
						"Staged cutscene changed while preloading"
					)

					if cutScene.PreparedAsset then
						cutScene.PreparedAsset:Destroy()
					end

					cutScene.PreparedAsset = clone2
					cutScene.PartiallyStaged = partiallyStaged
					clone2 = nil

					if RunService:IsStudio() then
						local v28 = v27[1]
						print(`[CutSceneController] Staged {v12.Name} in {os.clock() - lastTime}s ` .. `(replication {v19}s, clone {v20}s, import {v22}s, ` .. `visual fetch {not v28 and 0 or v28.Seconds}s, ` .. `face fetch {v27[3]}s, audio fetch {v27[2].Seconds}s ({v27[2].Requested} requests), ` .. `video fetch {v27[4].Seconds}s ({v27[4].Requested} requests, {v27[4].Failed} failed); ` .. `{not v28 and 0 or v28.Mesh} mesh instances, ` .. `{not v28 and 0 or v28.Fetched} content requests, ` .. `{not v28 and 0 or v28.Failed} failed, ` .. `{not v28 and 0 or v28.UnsupportedPbr} PBR packs cannot be preloaded)`)
					else
						print(`[CutSceneController] {v12.Name} | Warmup {partiallyStaged and "partially ready" or "ready"} in {string.format("%.1f", os.clock() - lastTime)}s`)
					end

					if not v13 then
						channel:fireServer("CutscenePrepared", v12.Name, v14)
					end
				end)

				if clone2 then
					clone2:Destroy()
				end

				if v16 then
					v16:cancel()
				end

				if v17 then
					v17:cancel()
				end

				if v15 then
					for _, v18 in v15 do
						v18:Destroy()
					end
				end

				if not success then
					local name2 = v12.Name
					local v18 = tostring(result)
					local v19 = os.clock() - lastTime
					local v20 = not v19 and "" or ` after {string.format("%.1f", v19)}s`
					warn(`[CutSceneController] {name2} | Stage{v20}: {v18}`)

					if object2[v12] ~= v14 then
						object2[v12] = v14
						object[v12] = nil
						task.delay(2, function()
							prepareStagedPackage(v12, v13)
						end)
					end
				end
			end)
		end
	end)
end

function CutSceneController.AwaitWarmReplay(p: string, p2: number, callback)
	local cutSceneContentData = getCutSceneContentData(p)
	local name

	if type(cutSceneContentData) == "table" then
		name = cutSceneContentData.Name
	end

	if type(name) ~= "string" then
		warn(`[CutSceneController] {p} | Warmup: cutscene has no package name`)

		return false
	end

	local lastTime = os.clock()
	local v12 = lastTime + p2
	print(`[CutSceneController] {name} | Waiting for first-visit warmup`)
	local v13 = getAllCutScenes():FindFirstChild(name) or getAllCutScenes():WaitForChild(name, p2) -- inferred equivalent call

	if callback and callback() then
		return false
	end

	if v13 then
		local _ = workspace.Type.Value == "Game"

		if v13.Parent == getAllCutScenes() and object[v13] ~= 0 then -- inferred equivalent call
			object[v13] = 0

			local v14 = true
			local v15 = 0
			task.spawn(function()
				local clone2 = nil
				local v16 = nil
				local v17 = nil
				local v18 = nil
				local lastTime2 = os.clock()
				local success, result = pcall(function()
					assert(v13:WaitForChild("Scene", 30), "Staged cutscene Scene did not replicate")
					assert(v13:WaitForChild("Asset", 30), "Staged cutscene Asset did not replicate")
					local v19 = os.clock() + 30

					while not Precision.IsReady(v13) do
						local v20 = false

						if v13.Parent == getAllCutScenes() then -- inferred equivalent call
							v20 = os.clock() < v19
						end

						assert(v20, "Staged cutscene did not prepare")

						task.wait(0.1)
					end

					local cutScene = getCutScene(v13.Name)
					assert(cutScene and cutScene.Root == v13, "Staged cutscene was replaced")
					local v20 = os.clock() - lastTime2

					local lastTime3 = os.clock()

					if cutScene.Asset then
						clone2 = cutScene.Asset:Clone()
					end

					local v21 = os.clock() - lastTime3

					v16 = createCutsceneAudioSources(cutScene)
					local partiallyStaged = false
					local v22 = v14 and 30 or 12

					local function tolerate(p3: string, object4, p4) -- 3 equivalent calls inferred from this helper
						return object4:catch(function(p5)
							partiallyStaged = true

							logCutsceneIssue(cutScene.Name, `Staged {p3} preload`, tostring(p5), os.clock() - lastTime2) -- inferred equivalent call

							return p4
						end)
					end

					v17 = tolerate("audio", CutscenePreload(function() -- inferred equivalent call
						return preloadCutsceneAudio(v16, cutScene.Name)
					end, v22), { Seconds = 0, Requested = 0, Failed = 1 })

					local lastTime4 = os.clock()
					local success, result = pcall(function()
						if cutScene.Format == "MoonliteV3" and not cutScene.CompiledClip then
							local MoonliteV3 = require(ReplicatedStorage.Client.Modules.MoonliteV3)
							cutScene.CompiledClip = MoonliteV3.Import(cutScene.Scene)
						end
					end)
					local v23 = os.clock() - lastTime4

					if not success then
						error(result)
					end

					local streamCache = getStreamCache(cutScene)
					v18 = CutscenePreload(function()
						return preloadCutsceneVideos(cutScene) -- inferred equivalent call
					end, v22):catch(function(p3)
						local name2 = cutScene.Name
						local v24 = tostring(p3)
						warn(`[CutSceneController] {name2} | Staged video preload: {v24}`)

						return { Seconds = 0, Requested = 0, Failed = 1 }
					end)
					local v24

					if streamCache then
						v24 = streamCache:Await(1, 30)
					else
						v24 = nil
					end

					if streamCache then
						streamCache.PreloadAsset = clone2
						function streamCache.OnWindow(p3, p4)
							local preloadAsset = streamCache.PreloadAsset

							if p3 == 1 or not preloadAsset or streamCache.Destroyed then
								return
							end

							local success2, result2 = pcall(function()
								local v25 = p3 * streamCache.WindowFrames
								preloadSceneAssets(streamVisualRoots(cutScene, preloadAsset, p4, v25), cutScene.Name)

								preloadCutsceneImages(preloadAsset, cutScene.Scene, p4, v25, cutScene.Name)
							end)

							if not success2 then
								local name2 = cutScene.Name
								local formatted = `Window {p3} preload`
								local v25 = tostring(result2)
								warn(`[CutSceneController] {name2} | {formatted}: {v25}`)
							end
						end
						streamCache:Request(2)
					end

					local v25 = tolerate("visual", CutscenePreload(function() -- inferred equivalent call
						if not clone2 then
							return nil
						end

						local lightings

						if v24 then
							lightings = streamVisualRoots(cutScene, clone2, v24, streamCache.WindowFrames, true)
						else
							lightings = { clone2 }
							local lighting = cutScene.Root:FindFirstChild("Lighting")

							if lighting then
								table.insert(lightings, lighting)
							end
						end

						return preloadSceneAssets(lightings, cutScene.Name)
					end, v22), nil)

					local v26 = tolerate("image", CutscenePreload(function() -- inferred equivalent call
						local lastTime5 = os.clock()

						if clone2 then
							local objectRoot = clone2
							local scene = cutScene.Scene
							local v26 = v24 or cutScene.CompiledClip
							local v27

							if streamCache then
								v27 = streamCache.WindowFrames
							end

							assert(
								preloadCutsceneImages(objectRoot, scene, v26, v27, cutScene.Name),
								"Staged cutscene images did not preload"
							)
						end

						return os.clock() - lastTime5
					end, v22), 0)

					local v27, v28 = Promise.all({ v25, v17, v26, v18 }):await()

					for _, v29 in v16 do
						v29:Destroy()
					end

					v16 = nil
					v17 = nil
					v18 = nil
					assert(v27, (tostring(v28)))

					assert(
						isCachedCutSceneCurrent(cutScene) and (v14 or v13:GetAttribute("CutscenePreloadToken") == v15),
						"Staged cutscene changed while preloading"
					)

					if cutScene.PreparedAsset then
						cutScene.PreparedAsset:Destroy()
					end

					cutScene.PreparedAsset = clone2
					cutScene.PartiallyStaged = partiallyStaged
					clone2 = nil

					if RunService:IsStudio() then
						local v29 = v28[1]
						print(`[CutSceneController] Staged {v13.Name} in {os.clock() - lastTime2}s ` .. `(replication {v20}s, clone {v21}s, import {v23}s, ` .. `visual fetch {not v29 and 0 or v29.Seconds}s, ` .. `face fetch {v28[3]}s, audio fetch {v28[2].Seconds}s ({v28[2].Requested} requests), ` .. `video fetch {v28[4].Seconds}s ({v28[4].Requested} requests, {v28[4].Failed} failed); ` .. `{not v29 and 0 or v29.Mesh} mesh instances, ` .. `{not v29 and 0 or v29.Fetched} content requests, ` .. `{not v29 and 0 or v29.Failed} failed, ` .. `{not v29 and 0 or v29.UnsupportedPbr} PBR packs cannot be preloaded)`)
					else
						print(`[CutSceneController] {v13.Name} | Warmup {partiallyStaged and "partially ready" or "ready"} in {string.format("%.1f", os.clock() - lastTime2)}s`)
					end

					if not v14 then
						channel:fireServer("CutscenePrepared", v13.Name, v15)
					end
				end)

				if clone2 then
					clone2:Destroy()
				end

				if v17 then
					v17:cancel()
				end

				if v18 then
					v18:cancel()
				end

				if v16 then
					for _, v19 in v16 do
						v19:Destroy()
					end
				end

				if not success then
					local name2 = v13.Name
					local v19 = tostring(result)
					local v20 = os.clock() - lastTime2
					local v21 = not v20 and "" or ` after {string.format("%.1f", v20)}s`
					warn(`[CutSceneController] {name2} | Stage{v21}: {v19}`)

					if object2[v13] ~= v15 then
						object2[v13] = v15
						object[v13] = nil
						task.delay(2, function()
							prepareStagedPackage(v13, v14)
						end)
					end
				end
			end)
		end

		while true do
			if v13.Parent == getAllCutScenes() and os.clock() < v12 then -- inferred equivalent call
				if callback and callback() then
					return false
				end

				local v14 = v[name]

				if v14 and v14.Root == v13 and v14.PreparedAsset then
					print(`[CutSceneController] {name} | First-visit warmup ready after {string.format("%.1f", os.clock() - lastTime)}s`)

					return true
				end

				task.wait(0.1)
			else
				local v14 = v13.Parent == getAllCutScenes() and "scene preparation timed out" or "package was removed" -- inferred equivalent call

				local v15 = os.clock() - lastTime
				local v16 = not v15 and "" or ` after {string.format("%.1f", v15)}s`
				warn(`[CutSceneController] {name} | Warmup{v16}: {v14}`)

				return false
			end
		end
	else
		local v14 = os.clock() - lastTime
		local v15 = not v14 and "" or ` after {string.format("%.1f", v14)}s`
		warn(`[CutSceneController] {name} | Warmup{v15}: package did not replicate`)

		return false
	end
end

local function toggleUserInterfaces()
	local v12 = {
		"Cmdr",
		"FadeInOut",
		"ReactOverridesVote",
		"ReactUniversalQAWatermark",
		"ReactUniversalCutsceneSubtitle",
		"ReactUniversalCutsceneTitleCard",
		"ReactUniversalCutsceneLetterbox",
		"ReactUniversalCutsceneDirector",
		"ReactLobbyCutsceneSkipButton"
	}
	local screenGuiSet = {}

	for _, screenGui in Players.LocalPlayer:WaitForChild("PlayerGui"):GetChildren() do
		if table.find(v12, screenGui.Name) or not screenGui:IsA("ScreenGui") or not screenGui.Enabled then
			continue
		end

		screenGuiSet[screenGui] = true
		screenGui.Enabled = false
	end

	return function()
		for k in screenGuiSet do
			k.Enabled = true
		end

		table.clear(screenGuiSet)
	end
end

local function updateCutScenesPlayed(p: string)
	local cutScenePlayed = GameState.Replicator:Get("CutScenePlayed") or {}
	cutScenePlayed[p] = true

	GameState.Replicator:Set("CutScenePlayed", cutScenePlayed)
end

local function transformSceneAsset(preparedAsset, cframe: CFrame)
	if preparedAsset:IsA("Model") then
		preparedAsset:PivotTo(cframe * preparedAsset:GetPivot())
		return
	end

	if preparedAsset:IsA("BasePart") then
		preparedAsset.CFrame = cframe * preparedAsset.CFrame
		return
	end

	for _, child in preparedAsset:GetChildren() do
		transformSceneAsset(child, cframe)
	end
end

local v12 = nil

local function clearScreenFade() -- 3 equivalent calls inferred from this helper
	if v12 then
		v12()
		v12 = nil
	end
end

local function fadeInOut(flag2: boolean?)
	local v13 = true
	local parent = Create("ScreenGui", {
		Name = "FadeInOut",
		DisplayOrder = 9999,
		IgnoreGuiInset = true,
		Parent = Players.LocalPlayer.PlayerGui
	})

	local create = Create("Frame", {
		Name = "Fade",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = parent
	})

	TweenService:Create(create, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
		BackgroundTransparency = 0
	}):Play()

	if not flag2 then
		task.wait(0.5)
	end

	return function()
		if not v13 then
			return
		end

		v13 = false
		local success, result = pcall(function()
			TweenService:Create(create, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
				BackgroundTransparency = 1
			}):Play()
		end)

		if success then
			task.delay(0.5, function()
				parent:Destroy()
			end)
			return
		end

		parent:Destroy()
		warn(`[CutSceneController] Could not release screen fade: {result}`)
	end
end

local function findCutscenePath(instance, childName: string)
	for childName2 in childName:gmatch("[^/]+") do
		if not instance then
			return nil
		end

		instance = instance:FindFirstChild(childName2)
	end

	return instance
end

local function findCutsceneVfxTarget(instance, childName: string, p)
	if childName == "" then
		return p
	end

	local v13 = childName:find("/", 1, true) and findCutscenePath(instance, childName)

	if v13 then
		return v13
	end

	return instance:FindFirstChild(childName, true)
end

local function startCutsceneSubtitles(cutScene, result, fn, fn2)
	if not cutScene.Subtitles then
		return nil
	end

	local fps = cutScene.FPS or 60
	local compile = CutsceneSubtitleTimeline.Compile(cutScene.Subtitles, fps)

	local v13 = nil
	local v14 = 1
	local count = #compile
	local function resolveSpeaker(speaker, speakerColor: Color3?)
		local v15 = CutsceneConfig.DefaultSpeakerColor

		if type(speaker) == "table" and speaker.Name == nil and speaker[1] ~= nil then
			local v16 = {}

			for _, item in speaker do
				local v17, v18 = resolveSpeaker(item)
				table.insert(v16, `<font color="#{v18:ToHex()}">{v17}</font>`)
			end

			return table.concat(v16, ", "), CutsceneConfig.DefaultSpeakerColor
		else
			local v16

			if type(speaker) == "string" then
				local v17 = CutsceneConfig.Speaker[speaker] or CutsceneConfig.SpeakerByName[speaker]

				if v17 and v17.Color then
					v15 = v17.Color
				else
					v15 = CutsceneConfig.DefaultSpeakerColor
				end

				if speakerColor and speakerColor ~= CutsceneConfig.DefaultSpeakerColor then
					return speaker, speakerColor
				end

				v16 = speaker
				return v16, v15
			end

			if speaker.Name then
				v16 = speaker.Name
			else
				v16 = tostring(speaker)
			end

			if speaker.Color then
				v15 = speaker.Color
			end

			if speakerColor then
				v15 = speakerColor
			end

			return v16, v15
		end
	end

	local function applySubtitle(p) -- 2 equivalent calls inferred from this helper
		if p then
			local speaker, v15 = resolveSpeaker(p.subTitle.speaker, p.subTitle.speakerColor)
			SubtitleStore.setSpeaker(speaker)
			SubtitleStore.setText(p.subTitle.text)
			SubtitleStore.setSpeakerColor(v15)
			SubtitleStore.setVisible(true)

			v13 = p
		else
			SubtitleStore.setVisible(false)
			v13 = nil
		end
	end

	if result.TimePosition > 0 then
		local timePosition = result.TimePosition
		local v15 = count
		local v16 = 1

		while v16 <= v15 do
			local v17 = math.floor((v16 + v15) / 2)
			local v18 = compile[v17]

			if timePosition < v18.startTime then
				v15 = v17 - 1
			elseif v18.endTime < timePosition then
				v16 = v17 + 1
			else
				v14 = v17
				break
			end
		end
	end

	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function()
		if fn2() then
			applySubtitle(nil) -- inferred equivalent call
			heartbeatConnection:Disconnect()
		else
			local v15 = fn()
			local v16

			if v15 and v15.IsLoaded and v15.IsPlaying then
				v16 = v15.TimePosition
			else
				v16 = result.TimePosition
			end

			local v17 = math.floor(v16 * fps + 0.5)

			while v14 > 1 and (count < v14 or v17 < compile[v14].startFrame) do
				v14 -= 1
			end

			while v14 <= count and compile[v14].endFrameExclusive <= v17 do
				if v13 == compile[v14] then
					applySubtitle(nil) -- inferred equivalent call
				end

				v14 += 1
			end

			if count < v14 then
				if v13 then
					SubtitleStore.setVisible(false)
					v13 = nil
				end
			else
				local v18 = compile[v14]

				if v18 and v18.startFrame <= v17 and v17 < v18.endFrameExclusive then
					if v18 ~= v13 then
						applySubtitle(v18)
					end
				elseif v13 then
					SubtitleStore.setVisible(false)
					v13 = nil
				end
			end
		end
	end)

	return heartbeatConnection
end

local function startCutsceneTitleCards(p, p2, fn, fn2) -- 1 equivalent call inferred from this helper
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function()
		if fn2() then
			CutsceneStore.setTitleCard(nil)
			heartbeatConnection:Disconnect()
		else
			local v13 = fn()
			local timePosition

			if v13 and v13.IsLoaded and v13.IsPlaying then
				timePosition = v13.TimePosition
			else
				timePosition = p2.TimePosition
			end

			local v14 = nil

			for _, v15 in p.TitleCards or {} do
				if v15.time <= timePosition and timePosition < v15.time + v15.duration then
					v14 = v15
					break
				end
			end

			CutsceneStore.setTitleCard(v14)
		end
	end)

	return heartbeatConnection
end

function CutSceneController:Setup(callback, callback2, p: string?, flag2: boolean?)
	local scene = self.Scene
	local v13 = self.Format == "MoonliteV3"

	local v14 = nil
	local compiledClip, v15

	if v13 then
		assert(isCachedCutSceneCurrent(self), "Cutscene changed before setup; load it again.")
		assert(Precision.IsReady(self.Root), "Encoded cutscene is not prepared yet.")

		if not self.CompiledClip then
			local MoonliteV3 = require(ReplicatedStorage.Client.Modules.MoonliteV3)
			self.CompiledClip = MoonliteV3.Import(scene)
		end

		compiledClip = self.CompiledClip
		v15 = getStreamCache(self)

		if v15 then
			v14 = v15:Await(1, 30)
			v15:Request(2)
		end
	else
		v15 = nil
		compiledClip = nil
	end

	local preparedAsset = nil

	local v16 = nil
	local v17 = nil
	local v18 = nil
	local connection = nil
	local v19 = nil
	local videoHost = nil
	local v20 = nil
	local renderSteppedConnection = nil
	local flag3 = false
	local function releaseResource(p2: string, callback3)
		local success, result = pcall(callback3)

		if not success then
			warn(`[CutSceneController] Could not release {p2} for {self.Name}: {result}`)
		end
	end

	local function cleanup()
		if flag3 then
			return
		end

		flag3 = true

		if callback2 then
			local success, result = pcall(callback2)

			if not success then
				warn(`[CutSceneController] Could not release transition for {self.Name}: {result}`)
			end
		end

		if connection then
			local success, result = pcall(function()
				connection:Disconnect()
			end)

			if not success then
				warn(`[CutSceneController] Could not release VFX events for {self.Name}: {result}`)
			end
		end

		if renderSteppedConnection then
			local success, result = pcall(function()
				renderSteppedConnection:Disconnect()
			end)

			if not success then
				warn(`[CutSceneController] Could not release video events for {self.Name}: {result}`)
			end
		end

		if v20 then
			local success, result = pcall(function()
				v20:Destroy()
			end)

			if not success then
				warn(`[CutSceneController] Could not release video media for {self.Name}: {result}`)
			end
		end

		if videoHost then
			local success, result = pcall(function()
				videoHost:Destroy()
			end)

			if not success then
				warn(`[CutSceneController] Could not release video host for {self.Name}: {result}`)
			end

			videoHost = nil
		end

		if v15 then
			local success, result = pcall(function()
				v15:Destroy()
			end)

			if not success then
				warn(`[CutSceneController] Could not release stream cache for {self.Name}: {result}`)
			end

			if self.StreamCache == v15 then
				self.StreamCache = nil
			end
		end

		if preparedAsset then
			local success, result = pcall(function()
				preparedAsset:Destroy()
			end)

			if not success then
				warn(`[CutSceneController] Could not release scene asset for {self.Name}: {result}`)
			end
		end

		if v17 then
			local success, result = pcall(v17)

			if not success then
				warn(`[CutSceneController] Could not release materials for {self.Name}: {result}`)
			end
		end

		if v16 then
			local success, result = pcall(v16)

			if not success then
				warn(`[CutSceneController] Could not release lighting for {self.Name}: {result}`)
			end
		end

		if v19 then
			local success, result = pcall(function()
				v19:Enable()
			end)

			if not success then
				warn(`[CutSceneController] Could not release placement for {self.Name}: {result}`)
			end
		end
	end

	if callback then
		local flag4 = false
		callback(function(flag5: boolean?)
			if flag4 then
				return
			end

			flag4 = true

			if v18 then
				v3[v18] = nil
				updateDebugSpeedBinding()
				v4[v18] = nil

				if flag5 ~= false then
					local success, result = pcall(function()
						v18:Stop()
					end)

					if not success then
						warn(`[CutSceneController] Could not release player stop for {self.Name}: {result}`)
					end
				end

				local success, result = pcall(function()
					v18:Destroy()
				end)

				if not success then
					warn(`[CutSceneController] Could not release player for {self.Name}: {result}`)
				end
			end

			cleanup()
		end)
	end

	if self.Asset then
		local CutsceneMaterialCleaner = require(ReplicatedStorage.Client.Modules.CutsceneMaterialCleaner)
		v17 = CutsceneMaterialCleaner.Mount(self.Root)
		local v21

		if self.PreparedAsset == nil then
			v21 = false
		else
			v21 = not self.PartiallyStaged
		end

		self.PartiallyStaged = nil
		preparedAsset = self.PreparedAsset or self.Asset:Clone()
		self.PreparedAsset = nil
		preparedAsset.Name = self.Name

		if self.WorldOffset then
			local cframe = CFrame.new(self.WorldOffset)
			transformSceneAsset(preparedAsset, cframe)
		end

		preparedAsset.Parent = cutScenes2

		if v15 then
			v15.PreloadAsset = preparedAsset
			function v15.OnWindow(p2, p3)
				if p2 == 1 or v15.Destroyed then
					return
				end

				local success, result = pcall(function()
					local v22 = p2 * v15.WindowFrames
					preloadSceneAssets(streamVisualRoots(self, preparedAsset, p3, v22), self.Name)

					preloadCutsceneImages(preparedAsset, scene, p3, v22, self.Name)
				end)

				if not success then
					local name = self.Name
					local formatted = `Window {p2} preload`
					local v22 = tostring(result)
					warn(`[CutSceneController] {name} | {formatted}: {v22}`)
				end
			end
		end

		local lightings = applyPlayerAppearances(preparedAsset)
		local v22 = #lightings > 0

		if v15 and v14 and not v21 then
			local objectRoot = preparedAsset
			lightings = streamVisualRoots(self, objectRoot, v14, v15.WindowFrames, true)
		elseif not v21 then
			lightings = { preparedAsset }
			local lighting = self.Root:FindFirstChild("Lighting")

			if lighting then
				table.insert(lightings, lighting)
			end
		end

		if not v21 or v22 then
			local v23 = (callback2 or flag2) and 30 or 8
			local v24 = { CutscenePreload(function()
					preloadSceneAssets(lightings, self.Name)
				end, v23) }
			local v25

			if v21 then
				v25 = {}
			else
				table.insert(v24, CutscenePreload(function()
					local objectRoot = preparedAsset
					local v26

					if v15 then
						v26 = v15.WindowFrames
					end

					assert(
						preloadCutsceneImages(objectRoot, scene, v14 or compiledClip, v26, self.Name),
						"Cutscene images did not preload"
					)
				end, v23))

				v25 = createCutsceneAudioSources(self)
				table.insert(v24, CutscenePreload(function()
					preloadCutsceneAudio(v25, self.Name)
				end, v23))

				table.insert(v24, CutscenePreload(function()
					preloadCutsceneVideos(self) -- inferred equivalent call
				end, (math.min(v23, 20))):catch(function(p2)
					local name = self.Name
					local v26 = tostring(p2)
					warn(`[CutSceneController] {name} | Video preload: {v26}`)
				end))
			end

			local v26, v27 = Promise.all(v24):await()

			for _, v28 in v25 do
				v28:Destroy()
			end

			if callback2 then
				assert(v26, (tostring(v27)))
			elseif not v26 then
				local name = self.Name
				local v28 = tostring(v27)
				warn(`[CutSceneController] {name} | Asset preload: {v28}`)
			end
		end
	end

	if v13 then
		assert(isCachedCutSceneCurrent(self), "Cutscene changed while preloading; load it again.")

		assert(Precision.IsReady(self.Root), "Cutscene preparation changed while preloading.")
	end

	if self.Lighting then
		if workspace.Type.Value == "Game" and LightingController.CurrentProfile == "Default" then
			LightingController.UpdateDefaultProfile()
		end

		v16 = LightingController.Apply("CutScene", self.Lighting, true)
	end

	local function getVideoHost()
		if not videoHost then
			local MoonliteV3VideoHost = require(ReplicatedStorage.Client.Modules.MoonliteV3VideoHost)
			videoHost = MoonliteV3VideoHost.New(Players.LocalPlayer:WaitForChild("PlayerGui"), {
				DisplayOrder = 100
			})
		end

		return videoHost
	end

	local function bindVideo(data, p2)
		if data.Kind == "Video" and (data.Fullscreen or data.Fit ~= nil) then
			return getVideoHost():BindMedia(data, p2)
		end

		return nil
	end

	local cframe

	if self.WorldOffset then
		cframe = CFrame.new(self.WorldOffset)
	end

	if v13 or p == "MoonliteV3" then
		local MoonliteV3 = require(ReplicatedStorage.Client.Modules.MoonliteV3)
		local v21 = self.RigPlayback

		if v13 then
			v21 = self.Profile == "Moon34000" and "Moon" or "Transform"
		elseif not v21 then
			local moonlitePlaybackProfile = self.Root:GetAttribute("MoonlitePlaybackProfile")

			if moonlitePlaybackProfile == nil then
				moonlitePlaybackProfile = scene:GetAttribute("MoonlitePlaybackProfile")
			end

			assert(
				moonlitePlaybackProfile == nil or moonlitePlaybackProfile == "Moon34000" or moonlitePlaybackProfile == "Moonlite2",
				"Invalid MoonlitePlaybackProfile metadata; expected Moon34000 or Moonlite2"
			)

			v21 = moonlitePlaybackProfile == "Moon34000" and "Moon" or "Transform"
		end

		local v22 = {
			ObjectRoot = preparedAsset,
			WorldTransform = cframe,
			VisualFrameRate = self.VisualFrameRate,
			FinalizeCamera = true,
			ReadData = require,
			BindMedia = bindVideo,
			GetStreamWindow = v15 and function(p2)
				return v15:Resolve(p2)
			end or nil,
			GetStreamSampleWindow = v15 and function(p2)
				return v15:Peek(p2)
			end or nil
		}

		if compiledClip then
			v18 = MoonliteV3.NewTrack(compiledClip, v22)
		else
			v18 = MoonliteV3.CreatePlayer(scene, nil, cframe, v22, v21)
		end
	else
		local createPlayer = Moonlite.CreatePlayer
		local v21 = preparedAsset
		v18 = createPlayer(scene, nil, cframe, v21, self.RigPlayback)
	end

	local compile, v21 = CutsceneVideoEvents.Compile(v18:GetAnimationEvents(), v18.Frames, self.VideoFrames)

	v4[v18] = compile

	for _, v22 in v21 do
		warn(`[CutSceneController] {self.Name}: {v22}`)
	end

	if #compile > 0 then
		local v22 = compile[1]
		local v23 = v22.StartFrame / v18.FrameRate

		if v22.Fullscreen and v23 <= 30 then
			local prewarm = getVideoHost():Prewarm(v22)

			if v23 <= 1 then
				local v24 = os.clock() + 8

				while not prewarm.IsLoaded() and os.clock() < v24 do
					task.wait()
				end

				if not prewarm.IsLoaded() then
					local name = self.Name

					local formatted = `{v22.Id} ({v22.AssetId}) was not ready before playback`
					warn(`[CutSceneController] {name} | Video decode: {formatted}`)
				end
			end
		end

		local v24 = {}
		v20 = Media.New({ FrameRate = v18.FrameRate, Media = compile }, { BindMedia = bindVideo }, v24)

		v20:Acquire()
		local v25 = 0
		local idSet = {}
		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if not v18:IsPlaying() then
				return
			end

			v20:Update(v18.TimePosition, not v18:IsPaused())

			for i = v25 + 1, #v24 do
				local name = self.Name

				local formatted = `{v24[i].Code}: {v24[i].Message}`
				local timePosition = v18.TimePosition
				local v26 = not timePosition and "" or ` after {string.format("%.1f", timePosition)}s`
				warn(`[CutSceneController] {name} | Video playback{v26}: {formatted}`)
			end

			v25 = #v24

			for _, entry in v20.Entries do
				local descriptor = entry.Descriptor

				if
					descriptor.Kind ~= "Video"
					or entry.State ~= "Loading"
					or idSet[descriptor.Id]
					or not (v18.TimePosition >= descriptor.StartFrame / v18.FrameRate + 2)
				then
					continue
				end

				idSet[descriptor.Id] = true

				local name = self.Name

				local formatted = `{descriptor.Id} ({descriptor.AssetId}) still loading two seconds after its cue`
				local timePosition = v18.TimePosition
				local v26 = not timePosition and "" or ` after {string.format("%.1f", timePosition)}s`
				warn(`[CutSceneController] {name} | Video decode{v26}: {formatted}`)
			end
		end)
	end

	connection = v18:GetAnimationEventSignal("VFX"):Connect(function(childName: string, instance)
		if not preparedAsset then
			return
		end

		local v22 = preparedAsset

		if childName ~= "" then
			instance = childName:find("/", 1, true) and findCutscenePath(v22, childName)
				or v22:FindFirstChild(childName, true)
		end

		if instance and (instance == preparedAsset or instance:IsDescendantOf(preparedAsset)) then
			Moonlite.EmitVFX(instance)
		else
			warn(`[CutSceneController] Could not find cutscene VFX "{childName}"`)
		end
	end)

	if workspace.Type.Value ~= "Lobby" then
		local NewPlacementController = require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)
		v19 = NewPlacementController
		v19:Disable()
	end

	v18.Completed:Connect(function(p2)
		if p2 == Enum.PlaybackState.Playing then
			return
		end

		cleanup()
	end)

	if next(self.Dialog) then
		local v22 = 1
		v18:GetMarkerReachedSignal("Dialog"):Connect(function()
			local v23 = self.Dialog[v22]

			if not v23 then
				return
			end

			DialogController.Queue(v23)
			v22 += 1
		end)
	end

	v18:GetMarkerReachedSignal("ScreenFade"):Connect(function(flag4: boolean)
		if flag4 then
			clearScreenFade() -- inferred equivalent call
			v12 = fadeInOut(true)
		else
			clearScreenFade() -- inferred equivalent call
		end
	end)

	v18:GetMarkerReachedSignal("MusicFade"):Connect(function(flag4: boolean)
		if flag4 then
			if self.Music and self.Music.Value ~= "" then
				controller:Play(self.Music.Value)
			end
		elseif controller:IsPlaying() then
			controller:Stop()
		end
	end)

	return v18
end

local function lockCutsceneMovement()
	v6 += 1
	local localPlayer = Players.LocalPlayer
	localPlayer:SetAttribute("CutsceneMovementLocked", true)
	local character = localPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
		humanoid.Jump = false
	end

	local flag2 = false
	return function()
		if flag2 then
			return
		end

		flag2 = true
		v6 -= 1

		if v6 == 0 then
			localPlayer:SetAttribute("CutsceneMovementLocked", false)
		end
	end
end

local function playCutScene(p: string, p2: number?, data, callback)
	local v13

	if data == nil then
		v13 = false
	else
		v13 = data.preview == true
	end

	local v14

	if v13 then
		v14 = data.engine
	end

	assert(v14 == nil or v14 == "Moonlite2" or v14 == "MoonliteV3", "Unknown cutscene preview engine")
	local transition

	if v13 then
		transition = data.transition
	else
		transition = nil
	end

	local v15 = p2 ~= nil
	local v16 = p2 or now() -- inferred equivalent call

	local cutScene = getCutScene(p)

	if cutScene and cutScene.Format == "MoonliteV3" then
		local v17 = os.clock() + 30

		while not Precision.IsReady(cutScene.Root) do
			if callback and callback() then
				return Promise.resolve()
			end

			assert(
				isCachedCutSceneCurrent(cutScene) and os.clock() < v17,
				"Encoded cutscene changed or preparation did not arrive before playback."
			)

			task.wait()
		end

		assert(isCachedCutSceneCurrent(cutScene), "Cutscene changed while preparing; load it again.")
		v14 = "MoonliteV3"
	end

	local v17 = now() - v16 -- inferred equivalent call

	if callback and callback() or (not cutScene or v15 and now() - v16 > cutScene.Time) then -- inferred equivalent call
		return Promise.resolve()
	end

	local cutsceneSoundId = getCutsceneSoundId(cutScene) -- inferred equivalent call
	local v18

	if transition == nil and (data == nil or data.requireLoadedAudio ~= true) then
		if cutScene.Format == "MoonliteV3" then
			v18 = cutsceneSoundId ~= nil
		else
			v18 = false
		end
	else
		v18 = true
	end

	local playingCutScene = CutSceneController.PlayingCutScenes[p]

	if playingCutScene then
		playingCutScene:cancel()

		if CutSceneController.PlayingCutScenes[p] == playingCutScene then
			CutSceneController.PlayingCutScenes[p] = nil
		end
	end

	local v19 = lockCutsceneMovement()

	local volume = SoundService.Music.Volume
	local holdGlobal = MusicController.holdGlobal(1.5)
	local thread = task.delay(1.5, function()
		muteMusic = nil
		SoundService.Music.Volume = 0
	end)
	local function restoreMusicVolume(p3: number?) -- 5 equivalent calls inferred from this helper
		if thread then
			task.cancel(thread)
			thread = nil
		end

		SoundService.Music.Volume = volume
		holdGlobal(p3)
	end

	if ViewStateStore.getCurrentView() == "Settings" then
		ViewStateStore.setView("Hotbar")
	end

	local fn = transition and function() end or fadeInOut()

	if not transition then
		local v20 = fn
		local thread2 = nil
		fn = function()
			if thread2 and coroutine.status(thread2) == "suspended" then
				task.cancel(thread2)
			end

			thread2 = nil
			v20()
		end
		thread2 = task.delay(15, function()
			thread2 = nil
			local formatted = ` after {string.format("%.1f", 15)}s`
			warn(`[CutSceneController] {p} | Start cover{formatted}: released before playback was ready`)

			v20()
		end)
	end

	local v20 = toggleUserInterfaces()
	local suppressBlur = ViewStateStore.suppressBlur()
	local function restorePlaybackView()
		for _, callback2 in { fn, v20, suppressBlur } do
			local success, result = pcall(callback2)

			if not success then
				warn(`[CutSceneController] Could not restore cutscene view: {result}`)
			end
		end
	end
	local flag2 = false

	local v21 = nil
	local lastTime = os.clock()
	print(`[CutSceneController] {p} | Scene setup started`)
	local setup = CutSceneController.Setup
	local function fn2(p3)
		v21 = p3
	end

	local v22

	if transition then
		v22 = transition.cover
	end

	local success, result = pcall(setup, cutScene, fn2, v22, v14, v13)

	if success and not (callback and callback()) then
		print(`[CutSceneController] {p} | Scene setup ready after {string.format("%.1f", os.clock() - lastTime)}s`)

		result.Looped = false
		CutSceneController.PlaybackPlayers[p] = result
		local flag3 = false
		local v23 = nil
		local v24 = v15 and (v17 >= 0.5 or now() - v16 > 1.5) -- inferred equivalent call

		local v25 = nil
		v25 = Promise.new(function(callback2, callback3, callback4)
			local completedConnection = nil
			local thread2 = nil
			local v26 = nil
			local thread3 = nil
			local thread4 = nil
			local function cancelStartup()
				for _, v27 in { thread3, thread4 } do
					if not (v27 ~= coroutine.running() and coroutine.status(v27) ~= "dead") then
						continue
					end

					task.cancel(v27)
				end

				thread3 = nil
				thread4 = nil
			end

			callback4(function()
				flag3 = true
				v19()
				restorePlaybackView()
				cancelStartup()

				if completedConnection then
					completedConnection:Disconnect()
					completedConnection = nil
				end

				if thread2 then
					task.cancel(thread2)

					if v26 then
						task.cancel(v26)
						v26 = nil
					end

					thread2 = nil
				end

				if v23 then
					v23()
					v23 = nil
				end

				if controller:IsPlaying() then
					controller:Stop()
				end

				clearScreenFade() -- inferred equivalent call
				restoreMusicVolume(3) -- inferred equivalent call

				if v21 then
					local success2, result2 = pcall(v21)

					if not success2 then
						warn(`[CutSceneController] Could not clean up cancelled cutscene {p}: {result2}`)
					end
				end

				CutsceneStore.setEnabled(false)
				CutsceneStore.setSkipEnabled(false)
			end)

			completedConnection = result.Completed:Connect(function(p3)
				if flag3 or p3 == Enum.PlaybackState.Playing then
					return
				end

				flag3 = true
				print(`[CutSceneController] {p} | Playback ended ({p3.Name}) at {string.format("%.1f", result.TimePosition)}/{string.format("%.1f", result:GetTimeLength())}s`)

				cancelStartup()
				v19()
				local success2, result2 = pcall(clearScreenFade)

				if not success2 then
					warn(`[CutSceneController] Could not clear scene fade: {result2}`)
				end

				restorePlaybackView()

				if controller:IsPlaying() then
					local success3, result3 = pcall(controller.Stop, controller)

					if not success3 then
						warn(`[CutSceneController] Could not stop scene music: {result3}`)
					end
				end

				if p3 == Enum.PlaybackState.Completed and not v13 then
					local success3, result3 = pcall(updateCutScenesPlayed, p)

					if not success3 then
						warn(`[CutSceneController] Could not mark {p} played: {result3}`)
					end
				end

				if p3 == Enum.PlaybackState.Completed then
					callback2()
					return
				end

				local formatted = `player stopped unexpectedly ({p3.Name})`
				local timePosition = result.TimePosition
				local v27 = not timePosition and "" or ` after {string.format("%.1f", timePosition)}s`
				warn(`[CutSceneController] {p} | Playback{v27}: {formatted}`)

				callback3(`Cutscene {p} stopped before completion ({p3.Name}).`)
			end)

			if workspace.Type.Value == "Game" then
				local NewPlacementController = require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)
				NewPlacementController:Stop()
			end

			if v13 then
				thread2 = nil
			else
				thread2 = task.spawn(function()
					local v27 = result:GetTimeLength() - 0.5 - 0.1

					while not flag2 and result.TimePosition < v27 do
						RunService.Heartbeat:Wait()
					end

					if flag2 then
						return
					end

					CutsceneStore.setEnabled(false)
					flag2 = true

					v23 = fadeInOut(true)
					thread2 = nil
					task.delay(5, function()
						if flag3 or not v25 then
							return
						end

						local timePosition = result.TimePosition
						local v28 = not timePosition and "" or ` after {string.format("%.1f", timePosition)}s`
						warn(`[CutSceneController] {p} | Playback{v28}: did not complete after its final frame`)

						v25:cancel()
					end)
				end)
			end

			local v27 = now() - v16 -- inferred equivalent call

			result.TimePosition = not v24 and 0 or v27
			CutsceneStore.setAspectRatio(cutScene.AspectRatio)

			CutsceneStore.setLetterboxEnabled(cutScene.AspectRatio ~= nil)

			CutsceneStore.setSkipEnabled(false)
			CutsceneStore.setEnabled(true)

			local function enableSkip() -- 2 equivalent calls inferred from this helper
				task.delay(0.5, function()
					if not (flag3 or flag2) then
						CutsceneStore.setSkipEnabled(cutScene.Skippable)
					end
				end)
			end
			local function revealPlayback()
				fn()
				enableSkip() -- inferred equivalent call
			end

			local sound

			if cutsceneSoundId then
				sound = Instance.new("Sound")
				sound.SoundId = cutsceneSoundId

				task.defer(function()
					sound.SoundGroup = SoundService:WaitForChild("Cutscene")
				end)

				sound.Volume = 1
				sound.Parent = workspace
				v2[result] = sound
			else
				sound = nil
			end

			local connection = startCutsceneSubtitles(cutScene, result, function()
				return sound
			end, function()
				return flag3
			end)

			local function fn3()
				return sound
			end
			local function fn4()
				return flag3
			end

			local connection2 = startCutsceneTitleCards(cutScene, result, fn3, fn4) -- inferred equivalent call
			local completedConnection2 = nil
			completedConnection2 = result.Completed:Connect(function(p3)
				if p3 == Enum.PlaybackState.Playing then
					return
				end

				cancelStartup()
				completedConnection2:Disconnect()
				v2[result] = nil

				if connection then
					connection:Disconnect()
				end

				connection2:Disconnect()
				CutsceneStore.setTitleCard(nil)

				if sound then
					sound:Destroy()
				end

				SubtitleStore.setVisible(false)
			end)

			local function failStartup(p3)
				if flag3 then
					return
				end

				flag3 = true
				v19()
				cancelStartup()

				if completedConnection then
					completedConnection:Disconnect()
					completedConnection = nil
				end

				if v21 then
					local success2, result2 = pcall(v21)

					if not success2 then
						warn(`[CutSceneController] Could not clean up failed cutscene {p}: {result2}`)
					end
				end

				restoreMusicVolume(nil) -- inferred equivalent call
				restorePlaybackView()

				local formatted = `{p3} soundtrack={cutsceneSoundId or "none"}`
				local v28 = os.clock() - lastTime
				local v29 = not v28 and "" or ` after {string.format("%.1f", v28)}s`
				warn(`[CutSceneController] {p} | Audio startup{v29}: {formatted}`)

				callback3(p3)
			end

			if v18 then
				thread4 = task.delay(20, function()
					failStartup(transition and "Queued scene audio did not load within 20 seconds. Retry or remove this scene." or "Cutscene audio did not load within 20 seconds. Retry this scene.")
				end)
			end

			thread3 = task.spawn(function()
				local success2, result2 = pcall(function()
					if v18 and sound then
						print(`[CutSceneController] {p} | Waiting for soundtrack {cutsceneSoundId}`)
						ContentProvider:PreloadAsync({ sound })

						if flag3 then
							return
						end

						assert(sound.IsLoaded, "Cutscene soundtrack is unavailable.")
					end

					if flag3 then
						return
					end

					if cutScene.Format == "MoonliteV3" and not v13 and sound and v24 then
						local timePosition = now() - v16 -- inferred equivalent call

						if result:GetTimeLength() <= timePosition then
							failStartup("Cutscene ended before its soundtrack was ready.")
							return
						end

						result.TimePosition = timePosition
					end

					result:Play(sound)
					print(`[CutSceneController] {p} | Playback started after {string.format("%.1f", os.clock() - lastTime)}s`)

					if transition then
						RunService.RenderStepped:Wait()
						RunService.RenderStepped:Wait()

						if not flag3 then
							transition.ready()
							enableSkip() -- inferred equivalent call
						end
					elseif v18 then
						RunService.RenderStepped:Wait()

						if not flag3 then
							task.delay(0.2, revealPlayback)
						end
					end
				end)

				if thread4 and coroutine.status(thread4) ~= "dead" then
					task.cancel(thread4)
					thread4 = nil
				end

				if not success2 then
					failStartup(tostring(result2))
				end
			end)

			if not v18 then
				task.delay(0.2, revealPlayback)
			end
		end)

		CutSceneController.PlayingCutScenes[p] = v25
		local function fadeSkip(): boolean
			if flag3 then
				return false
			end

			if flag2 then
				return true
			end

			CutsceneStore.setEnabled(false)
			flag2 = true
			v23 = fadeInOut(true)
			task.delay(0.5, function()
				if CutSceneController.PlayingCutScenes[p] == v25 then
					CutSceneController.Stop(p)
				end
			end)
			return true
		end

		if not v13 then
			v8[p] = fadeSkip
		end

		v25:finally(function(p3)
			if v8[p] == fadeSkip then
				v8[p] = nil
			end

			v19()
			v2[result] = nil
			local success2, result2 = pcall(clearScreenFade)

			if not success2 then
				warn(`[CutSceneController] Could not clear scene fade: {result2}`)
			end

			restorePlaybackView()

			if v21 then
				flag3 = true

				task.defer(function()
					local success3, result3 = pcall(v21, p3 ~= Promise.Status.Resolved)

					if not success3 then
						warn(`[CutSceneController] Scene cleanup failed: {result3}`)
					end
				end)
			end

			CutsceneStore.setSkipEnabled(false)

			if CutSceneController.PlaybackPlayers[p] == result then
				CutSceneController.PlaybackPlayers[p] = nil
			end

			if CutSceneController.PlayingCutScenes[p] == v25 then
				CutSceneController.PlayingCutScenes[p] = nil
			end

			CutsceneStore.setEnabled(false)
			local function revealGameplay() -- 3 equivalent calls inferred from this helper
				if v23 then
					v23()
					v23 = nil
				end

				restoreMusicVolume(3) -- inferred equivalent call
			end

			if transition or v13 and p3 == Promise.Status.Cancelled then
				revealGameplay() -- inferred equivalent call
			elseif p3 == Promise.Status.Rejected or p3 == Promise.Status.Cancelled and flag2 then
				revealGameplay() -- inferred equivalent call
			else
				if not flag2 then
					flag2 = true
					v23 = fadeInOut(true)
				end

				task.wait(0.5000000000000001)
				restoreMusicVolume(3) -- inferred equivalent call
				task.wait(0.6)
				revealGameplay() -- inferred equivalent call
				print(`[CutSceneController] {p} | End fade released`)
			end
		end)

		return v25
	end

	v19()

	if v21 then
		local success2, result2 = pcall(v21)

		if not success2 then
			warn(`[CutSceneController] Setup cleanup failed: {result2}`)
		end
	end

	restoreMusicVolume(nil) -- inferred equivalent call
	restorePlaybackView()

	if not success then
		local v23 = tostring(result)
		local v24 = os.clock() - lastTime
		local v25 = not v24 and "" or ` after {string.format("%.1f", v24)}s`
		warn(`[CutSceneController] {p} | Setup{v25}: {v23}`)

		error(result, 0)
	end

	return Promise.resolve()
end

function CutSceneController.RegisterPreviewInterrupt(callback)
	return v5:RegisterInterrupt(callback)
end

function CutSceneController.Play(p: string, p2: number?, p3)
	if p3 and p3.preview then
		return playCutScene(p, p2, p3)
	end

	return v5:Run(p, function(p4)
		return playCutScene(p, p2, p3, p4)
	end) or Promise.resolve()
end

function CutSceneController.PlayLocal(childName: string, p: string)
	return Promise.new(function(callback, callback2, callback3)
		local v13 = nil
		local flag2 = false

		callback3(function()
			flag2 = true

			if v13 then
				v13:cancel()
			end
		end)

		local v14 = getAllCutScenes():FindFirstChild(childName) -- inferred equivalent call

		if not v14 then
			local v15, v16 = channel:invokeServer("RequestCutscene", p)

			if not v15 then
				callback2(v16)
				return
			end

			v14 = getAllCutScenes():WaitForChild(childName, 3) -- inferred equivalent call
		end

		if flag2 then
			return
		end

		if not v14 then
			callback2(`Cutscene "{childName}" was not replicated`)
			return
		end

		if not getCutScene(childName) then
			callback2(`Cutscene "{childName}" did not finish loading`)
			return
		end

		if flag2 then
			return
		end

		v13 = CutSceneController.Play(childName)
		v13:andThen(callback):catch(callback2)
		v13:finally(function(p2)
			if p2 == Promise.Status.Cancelled then
				callback()
			end
		end)
	end)
end

local function playServerApprovedCutscene(p: string, ...)
	local v13 = table.pack(...)

	return Promise.new(function(callback, callback2, callback3)
		local v14 = nil
		local flag2 = false
		local lastTime = os.clock()

		callback3(function()
			flag2 = true

			if v14 then
				v14:cancel()
			end
		end)

		print(`[CutSceneController] {p} ({tostring(v13[1])}) | Requesting cutscene`)

		local success, result, v15 = pcall(function()
			return channel:invokeServer(p, table.unpack(v13, 1, v13.n))
		end)

		if flag2 then
			return
		end

		if success then
			if result then
				local v16 = getAllCutScenes():FindFirstChild(v15) or getAllCutScenes():WaitForChild(v15, 30) -- inferred equivalent call

				if flag2 then
					return
				end

				if v16 then
					local success2, result2 = pcall(getCutScene, v15)

					if flag2 then
						return
					end

					if success2 and result2 then
						local success3, result3 = pcall(CutSceneController.Play, v15)

						if success3 then
							v14 = result3
							v14:andThen(callback):catch(function(p2)
								local v17 = tostring(p2)
								local v18 = os.clock() - lastTime
								local v19 = not v18 and "" or ` after {string.format("%.1f", v18)}s`
								warn(`[CutSceneController] {v15} | Playback{v19}: {v17}`)

								callback2(p2)
							end)
							v14:finally(function(p2)
								if p2 == Promise.Status.Cancelled then
									callback()
								end
							end)
						else
							local v17 = tostring(result3)
							local v18 = os.clock() - lastTime
							local v19 = not v18 and "" or ` after {string.format("%.1f", v18)}s`
							warn(`[CutSceneController] {v15} | Playback start{v19}: {v17}`)

							callback2(result3)
						end
					else
						local v17 = success2 and "scene did not finish loading" or tostring(result2)
						local v18 = os.clock() - lastTime
						local v19 = not v18 and "" or ` after {string.format("%.1f", v18)}s`
						warn(`[CutSceneController] {v15} | Package validation{v19}: {v17}`)

						if success2 then
							result2 = `Cutscene "{v15}" did not finish loading`
						end

						callback2(result2)
					end
				else
					local v17 = os.clock() - lastTime
					local v18 = not v17 and "" or ` after {string.format("%.1f", v17)}s`
					warn(`[CutSceneController] {v15} | Package replication{v18}: package missing after request`)

					callback2(`Cutscene "{v15}" was not replicated`)
				end
			else
				local v16 = tostring(v13[1])

				local v17 = tostring(v15)
				local v18 = os.clock() - lastTime
				local v19 = not v18 and "" or ` after {string.format("%.1f", v18)}s`
				warn(`[CutSceneController] {v16} | Package request{v19}: {v17}`)

				callback2(v15)
			end
		else
			local v16 = tostring(v13[1])

			local v17 = tostring(result)
			local v18 = os.clock() - lastTime
			local v19 = not v18 and "" or ` after {string.format("%.1f", v18)}s`
			warn(`[CutSceneController] {v16} | Package request{v19}: {v17}`)

			callback2(result)
		end
	end)
end

function CutSceneController.PlayStoryLocal(p: number, p2: number)
	return playServerApprovedCutscene("RequestStoryCutscene", p, p2)
end

function CutSceneController.PlayReplayLocal(p: string)
	return playServerApprovedCutscene("RequestReplayCutscene", p)
end

function CutSceneController.WaitForCutScene(p: string)
	return TypedPromise.new(function(callback, _, callback2)
		if v9() then
			callback()
			return
		end

		local connection = nil

		callback2(function()
			if connection then
				connection:Disconnect()
			end
		end)

		local function checkHasPlayed()
			if not (GameState.Replicator:Get("CutScenePlayed") or {})[p] then
				return
			end

			connection:Disconnect()
			connection = nil

			callback()
		end

		connection = GameState.Replicator:GetStateChangedSignal("CutScenePlayed"):Connect(checkHasPlayed)
		checkHasPlayed()
	end)
end

function CutSceneController.Stop(p: string)
	local v13 = v5:Cancel(p)

	if not CutSceneController.PlayingCutScenes[p] then
		return v13
	end

	CutSceneController.PlayingCutScenes[p]:cancel()
	CutSceneController.PlayingCutScenes[p] = nil
	return true
end

function CutSceneController.GetPlaybackPlayer(p: string)
	return CutSceneController.PlaybackPlayers[p]
end

function CutSceneController.GetPlaybackPresentation(p: string, p2)
	if not p2 or CutSceneController.PlaybackPlayers[p] ~= p2 then
		return nil
	end

	local v13 = v[p]

	if not v13 then
		return nil
	end

	return {
		sound = v2[p2],
		soundId = getCutsceneSoundId(v13), -- inferred equivalent call
		customMaterials = v13.Root:FindFirstChild("CustomMaterials"),
		videoFrames = v13.VideoFrames,
		subtitles = CutsceneSubtitleTimeline.Compile(v13.Subtitles, v13.FPS or 60),
		subtitleFrameRate = v13.FPS or 60,
		titleCards = v13.TitleCards
	}
end

function CutSceneController.SetTitleCards(p: string, p2, titleCards): boolean
	if not p2 or CutSceneController.PlaybackPlayers[p] ~= p2 then
		return false
	end

	local v13 = v[p]

	if not v13 then
		return false
	end

	v13.TitleCards = titleCards
	return true
end

function CutSceneController:Pause()
	local playbackPlayer = CutSceneController.GetPlaybackPlayer(self)
	return playbackPlayer ~= nil and playbackPlayer:Pause() or false
end

function CutSceneController:Resume()
	local playbackPlayer = CutSceneController.GetPlaybackPlayer(self)
	return playbackPlayer ~= nil and playbackPlayer:Resume() or false
end

function CutSceneController:Seek(p: number)
	local playbackPlayer = CutSceneController.GetPlaybackPlayer(self)
	return playbackPlayer and playbackPlayer:Seek(p) or nil
end

function CutSceneController.SkipPlayingCutScenes()
	local v13 = v5:Cancel()

	for k in CutSceneController.PlayingCutScenes do
		if CutSceneController.Stop(k) then
			v13 = true
		end
	end

	return v13
end

local function fadeStop(p: string) -- 2 equivalent calls inferred from this helper
	local v13 = v8[p]

	if v13 and v13() then
		return true
	end

	return CutSceneController.Stop(p)
end

function CutSceneController.FadeSkipPlayingCutScenes()
	local v13 = v5:Cancel()

	for k in CutSceneController.PlayingCutScenes do
		if fadeStop(k) then -- inferred equivalent call
			v13 = true
		end
	end

	return v13
end

function CutSceneController.IsPlaying(): boolean
	if v5:IsPending() or next(CutSceneController.PlayingCutScenes) then
		return true
	end

	return false
end

GameState.Replicator:GetStateChangedSignal("CutScenePlayed"):Connect(function(options)
	local v13 = clone
	clone = table.clone(options or {})

	for k, _ in clone do
		if not v13[k] then
			CutSceneController.CutSceneFinished:Fire(k)
		end
	end
end)

TagReplicator.hook("CutSceneManager", function(_, object4)
	local function onStateChange(k: string, p: number?) -- 1 equivalent call inferred from this helper
		if p and p > 0 then
			CutSceneController.Play(k, p)
			return
		end

		fadeStop(k) -- inferred equivalent call
	end

	object4.Changed:Connect(onStateChange)

	for k, v13 in object4:GetAllStates() do
		onStateChange(k, v13) -- inferred equivalent call
	end
end)

channel:onEvent("SkipCutscenes", function()
	CutSceneController.SkipPlayingCutScenes()
end)

channel:onEvent("PlayLocalCutscene", function(p: string, p2: string)
	CutSceneController.PlayLocal(p, p2):catch(function(p3)
		warn(`[CutSceneController] Failed to play local cutscene {p2}: {tostring(p3)}`)
	end)
end)

local function getSingleActivePlayback()
	local v13 = nil
	local v14 = nil

	for k, playbackPlayer in CutSceneController.PlaybackPlayers do
		if not playbackPlayer:IsPlaying() then
			continue
		end

		if v13 then
			return nil, nil, "More than one cutscene is active; stop the debugger preview first."
		end

		v14 = k
		v13 = playbackPlayer
	end

	if v13 then
		return v14, v13, nil
	end

	return nil, nil, "No cutscene is currently playing."
end

channel:onEvent("DebugSetPlaybackSpeed", function(p: number)
	local singleActivePlayback, v13, v14 = getSingleActivePlayback()

	if not v13 then
		warn(`[CutSceneController] {v14}`)
		return
	end

	local v15 = v[singleActivePlayback]

	if not v15 or v15.Format ~= "MoonliteV3" then
		warn("[CutSceneController] Playback speed is supported only for Moonlite v3 scenes. Use cutscene-seek -10 instead.")

		return
	end

	local v16, v17 = applyDebugPlaybackSpeed(v13, p)

	if not v16 then
		warn(`[CutSceneController] Cannot change {singleActivePlayback} speed: {v17}. Use cutscene-seek -10 if this scene contains video media.`)

		return
	end

	local v18

	if p ~= 1 then
		v18 = p
	end

	v3[v13] = v18
	updateDebugSpeedBinding()
	print(`[CutSceneController] {singleActivePlayback} test speed requested at {p}x; current rate {v17}x during VideoFrame playback.`)
end)

channel:onEvent("DebugSeekPlayback", function(value: number)
	local singleActivePlayback, v13, v14 = getSingleActivePlayback()

	if not v13 then
		warn(`[CutSceneController] {v14}`)
		return
	end

	local player = v13.Player
	local clip = player and player.Clip
	local v15

	if clip and clip.PlaybackEndFrame and clip.FrameRate then
		v15 = clip.PlaybackEndFrame / clip.FrameRate
	else
		v15 = v13:GetTimeLength()
	end

	if value < 0 then
		value = v15 + value
	end

	local v16 = math.clamp(value, 0, (math.max(0, v15 - 1)))
	local success, result = pcall(v13.Seek, v13, v16)

	if success and result ~= nil then
		print(`[CutSceneController] {singleActivePlayback} seeking to {string.format("%.1f", result)} / {string.format("%.1f", v15)}s`)
	else
		warn(`[CutSceneController] Could not seek {singleActivePlayback}: {success and "player is not running" or tostring(result)}`)
	end
end)

return CutSceneController