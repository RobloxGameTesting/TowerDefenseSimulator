local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)
local CutsceneGizmoInspection = require(ReplicatedStorage.Client.Modules.CutsceneGizmoInspection)
local Moonlite = require(ReplicatedStorage.Client.Modules.Moonlite)
local MoonliteV3 = require(ReplicatedStorage.Client.Modules.MoonliteV3)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Specials = require(ReplicatedStorage.Client.Modules.Moonlite.Specials)
require(script.Parent.Types)

local iris = nil
local channel = NewNetwork.Channel("CutScenes")
local CutsceneDebugger = {}

CutsceneDebugger.Name = "Cutscene Debugger"

local color = Color3.fromRGB(255, 195, 73)
local color2 = Color3.fromRGB(255, 92, 92)
local color3 = Color3.fromRGB(118, 211, 255)
local color4 = Color3.fromRGB(255, 255, 255)
local color5 = Color3.fromRGB(82, 219, 255)
local color6 = Color3.fromRGB(255, 255, 255)
local color7 = Color3.fromRGB(129, 255, 119)
local color8 = Color3.fromRGB(255, 140, 74)
local color9 = Color3.fromRGB(178, 127, 255)

local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })
local object3 = setmetatable({}, { __mode = "k" })

local function getCutScenesFolder() -- 5 equivalent calls inferred from this helper
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	return assets and assets:FindFirstChild("CutScenes") or nil
end

local function getContentCutscenesFolder() -- 1 equivalent call inferred from this helper
	local content = ReplicatedStorage:FindFirstChild("Content")
	return content and content:FindFirstChild("Cutscenes") or nil
end

local function getCutscenePart(item)
	local rawId = item.RawId or ""
	local packageName = item.PackageName
	local v = rawId:match("[Cc]utscene(%d+)$")
		or packageName:match("CUTSCENE(%d+)$")
		or packageName:match("_C(%d+)$")
		or packageName:match("C(%d+)$")

	if rawId:match("[Cc]utscene[Bb]oss$") or packageName:match("CUTSCENEBOSS$") then
		return "Boss"
	end

	if v then
		return `Part {v}`
	end

	return nil
end

local function getCutsceneLabels(items)
	local cutsceneLabels = {}

	for _, item in items do
		local cutscenePart = getCutscenePart(item)
		local v

		if cutscenePart then
			v = `{cutscenePart}: {item.DisplayName}`
		else
			v = item.DisplayName
		end

		table.insert(cutsceneLabels, v)
	end

	return cutsceneLabels
end

local function getCutsceneStateLabel(p): string -- 1 equivalent call inferred from this helper
	return if p.Replicated then "Replicated" else "Requestable"
end

local function getCutsceneEntries()
	local cutsceneEntries = {}
	local v = {}
	local cutScenesFolder = getCutScenesFolder() -- inferred equivalent call

	if cutScenesFolder then
		for _, child in cutScenesFolder:GetChildren() do
			if not child:FindFirstChild("Scene") then
				continue
			end

			local v2 = {
				DisplayName = child.Name,
				PackageName = child.Name,
				RawId = nil,
				Replicated = true
			}

			v[child.Name] = v2
			table.insert(cutsceneEntries, v2)
		end
	end

	local contentCutscenesFolder = getContentCutscenesFolder() -- inferred equivalent call

	if contentCutscenesFolder then
		for _, moduleScript in contentCutscenesFolder:GetChildren() do
			if not moduleScript:IsA("ModuleScript") then
				continue
			end

			local success, result = pcall(require, moduleScript)
			local name

			if success and type(result) == "table" and type(result.Name) == "string" then
				name = result.Name
			else
				name = moduleScript.Name
			end

			local v2 = v[name]

			if v2 then
				v2.DisplayName = moduleScript.Name
				v2.RawId = moduleScript.Name
			else
				local v3 = {
					DisplayName = moduleScript.Name,
					PackageName = name,
					RawId = moduleScript.Name,
					Replicated = cutScenesFolder ~= nil and cutScenesFolder:FindFirstChild(name) ~= nil
				}
				table.insert(cutsceneEntries, v3)
			end
		end
	end

	table.sort(cutsceneEntries, function(a, b): boolean
		return a.DisplayName:lower() < b.DisplayName:lower()
	end)

	return cutsceneEntries
end

local function setCutsceneEntries(p)
	local cutsceneLabels = getCutsceneLabels(p)
	CutsceneDebugger._cutsceneEntries:set(p)
	CutsceneDebugger._cutsceneLabels:set(cutsceneLabels)

	local v = CutsceneDebugger._selectedLabel:get()

	if v == nil or not table.find(cutsceneLabels, v) then
		CutsceneDebugger._selectedLabel:set(cutsceneLabels[1] or "")
	end
end

local function getSelectedEntry() -- 1 equivalent call inferred from this helper
	local v = CutsceneDebugger._cutsceneEntries:get()
	local v2 = CutsceneDebugger._cutsceneLabels:get()
	local index = table.find(v2, CutsceneDebugger._selectedLabel:get())

	return index and v[index] or nil
end

local function getEntryFromLabel(filteredLabel: string) -- 1 equivalent call inferred from this helper
	local v = CutsceneDebugger._cutsceneEntries:get()
	local v2 = CutsceneDebugger._cutsceneLabels:get()
	local index = table.find(v2, filteredLabel)

	return index and v[index] or nil
end

local function getSequenceLabels(items) -- 1 equivalent call inferred from this helper
	local displayNames = {}

	for _, item in items do
		table.insert(displayNames, item.DisplayName)
	end

	return displayNames
end

local function getSequenceItemLabels(p)
	local sequenceItemLabels = {}

	for k, item in p.Items do
		table.insert(sequenceItemLabels, `{k}. {item.Label} [{item.Trigger}]`)
	end

	return sequenceItemLabels
end

local function getSelectedSequence() -- 2 equivalent calls inferred from this helper
	local v = CutsceneDebugger._modeSequences:get()
	local v2 = CutsceneDebugger._modeSequenceLabels:get()
	local index = table.find(v2, CutsceneDebugger._selectedModeSequence:get())

	return index and v[index] or nil
end

local function getSelectedSequenceItem(selectedSequence) -- 1 equivalent call inferred from this helper
	local sequenceItemLabels = getSequenceItemLabels(selectedSequence)
	local index = table.find(sequenceItemLabels, CutsceneDebugger._selectedSequenceItem:get())
	local v

	if index then
		v = selectedSequence.Items[index] or nil
	end

	return v, index
end

local function sequenceItemToEntry(item)
	local cutScenesFolder = getCutScenesFolder() -- inferred equivalent call
	return {
		DisplayName = item.Label,
		PackageName = item.PackageName,
		RawId = item.RawId,
		Replicated = cutScenesFolder ~= nil and cutScenesFolder:FindFirstChild(item.PackageName) ~= nil
	}
end

local function setModeSequences(items)
	local sequenceLabels = getSequenceLabels(items) -- inferred equivalent call
	CutsceneDebugger._modeSequences:set(items)
	CutsceneDebugger._modeSequenceLabels:set(sequenceLabels)

	local v = CutsceneDebugger._selectedModeSequence:get()

	if v == "" or not table.find(sequenceLabels, v) then
		CutsceneDebugger._selectedModeSequence:set(sequenceLabels[1] or "")
	end

	local selectedSequence = getSelectedSequence() -- inferred equivalent call
	local v2 = selectedSequence and getSequenceItemLabels(selectedSequence) or {}
	local v3 = CutsceneDebugger._selectedSequenceItem:get()

	if v3 == "" or not table.find(v2, v3) then
		CutsceneDebugger._selectedSequenceItem:set(v2[1] or "")
	end
end

local function entryMatchesSearch(data, item: string, value: string): boolean
	local match = value:lower():match("^%s*(.-)%s*$")

	if match == "" then
		return true
	end

	if
		item:lower():find(match, 1, true) == nil
		and data.DisplayName:lower():find(match, 1, true) == nil
		and data.PackageName:lower():find(match, 1, true) == nil
	then
		if data.RawId == nil then
			return false
		end

		return data.RawId:lower():find(match, 1, true) ~= nil
	end

	return true
end

local function getFilteredLabels(p, items, p2: string)
	local filteredLabels = {}

	for k, item in items do
		local v = p[k]

		if v and entryMatchesSearch(v, item, p2) then
			table.insert(filteredLabels, item)
		end
	end

	return filteredLabels
end

local function formatPath(list) -- 1 equivalent call inferred from this helper
	if type(list) == "table" then
		return table.concat(list, ".")
	end

	return "<missing path>"
end

local function findRelativeDescendant(instance, items)
	for _, childName in items do
		instance = instance and instance:FindFirstChild(childName)

		if not instance then
			return nil
		end
	end

	return instance
end

local function resolveTarget(instance, item)
	local v = instance:FindFirstChild("Asset")
	local cutScenes = workspace:FindFirstChild("CutScenes")

	if not v and cutScenes then
		v = cutScenes:FindFirstChild(instance.Name)
	end

	local path = item.Path
	local instanceNames

	if type(path) == "table" then
		instanceNames = path.InstanceNames or nil
	end

	if type(instanceNames) ~= "table" then
		return nil
	end

	if instanceNames[1] == "game" and instanceNames[2] == "Workspace" and instanceNames[3] == "CurrentCamera" then
		return workspace.CurrentCamera
	end

	if not v or instanceNames[1] ~= "game" or instanceNames[2] ~= "Workspace" or instanceNames[3] ~= "CutScenes" then
		return nil
	end

	local v2 = {}

	for i = 5, #instanceNames do
		table.insert(v2, instanceNames[i])
	end

	if #v2 == 0 then
		return v
	end

	for _, childName in v2 do
		v = v and v:FindFirstChild(childName)

		if not v then
			return nil
		end
	end

	return v
end

local function readPackedValues(moduleScript)
	local success, result = pcall(require, moduleScript)

	if success and type(result) == "table" then
		return result.Values or {}, result.Count or 0
	end

	return {}, 0
end

local function readLegacyValues(moduleScript)
	local result = {}
	local maxValue = 0
	local values = moduleScript:FindFirstChild("Values")

	if not values then
		return result, maxValue
	end

	for _, valueBase in values:GetChildren() do
		local name = tonumber(valueBase.Name)

		if not (name and valueBase:IsA("ValueBase")) then
			continue
		end

		result[name] = valueBase.Value
		maxValue = math.max(maxValue, name)
	end

	return result, maxValue
end

local function formatValue(p) -- 1 equivalent call inferred from this helper
	local typeName = typeof(p)

	if typeName == "boolean" or typeName == "number" or typeName == "string" then
		return (tostring(p))
	end

	return typeName
end

local function scanPropertyValues(folder)
	local count = 0
	local typeNameSet = {}

	local v = {}
	local count2 = 0
	local count3 = 0
	local count4 = 0

	for _, moduleScript in folder:GetChildren() do
		if not tonumber(moduleScript.Name) then
			continue
		end

		count += 1
		local v2, v3

		if moduleScript:IsA("ModuleScript") then
			v2, v3 = readPackedValues(moduleScript)
		else
			v2, v3 = readLegacyValues(moduleScript)
		end

		for i = 0, v3 do
			local v4 = v2[i]

			if v4 == nil then
				continue
			end

			local typeName = typeof(v4)
			typeNameSet[typeName] = true

			if #v < 5 then
				table.insert(v, formatValue(v4)) -- inferred equivalent call
			end

			if typeName == "number" then
				if v4 > 0 then
					count4 += 1
				end
			elseif typeName == "boolean" then
				if v4 == true then
					count3 += 1
				end
			else
				count2 += 1
			end
		end
	end

	local valueTypes = {}

	for k in typeNameSet do
		table.insert(valueTypes, k)
	end

	table.sort(valueTypes)

	return {
		Keyframes = count,
		PositiveNumbers = count4,
		TrueBooleans = count3,
		UnsupportedEmitValues = count2,
		ValueSummary = table.concat(v, ", "),
		ValueTypes = valueTypes
	}
end

local function addIssue(result, p) -- 8 equivalent calls inferred from this helper
	table.insert(result.Issues, p)
end

local function canReadProperty(target, name: string)
	for className, v in Specials.Index do
		if target:IsA(className) and v[name] then
			return true
		end
	end

	return (pcall(function()
		return target[name]
	end))
end

local function analyzeCutscene(child)
	local result = {
		Name = child.Name,
		Issues = {},
		CFrameTracks = {},
		ParticleTracks = {},
		Items = 0,
		Properties = 0,
		Keyframes = 0
	}

	local scene = child:FindFirstChild("Scene")

	if not (scene and scene:IsA("StringValue")) then
		addIssue(result, { -- inferred equivalent call
			Kind = "MissingScene",
			Message = "Package has no StringValue named Scene."
		})

		return result
	end

	local success, result2 = pcall(function()
		return HttpService:JSONDecode(scene.Value)
	end)

	if success and type(result2) == "table" and type(result2.Items) == "table" then
		result.Items = #result2.Items

		for k, item in result2.Items do
			local child2 = scene:FindFirstChild((tostring(k)))
			local path = item.Path
			local v

			if type(path) == "table" then
				v = path.InstanceNames or nil
			end

			local path2 = formatPath(v) -- inferred equivalent call
			local target = resolveTarget(child, item)

			if child2 then
				if not target then
					addIssue(result, { -- inferred equivalent call
						Kind = "MissingTarget",
						Message = "Scene path could not be resolved against this package Asset.",
						Path = path2
					})
				end

				for _, folder in child2:GetChildren() do
					if not (folder:IsA("Folder") and folder.Name ~= "Rig" and folder.Name ~= "MarkerTrack") then
						continue
					end

					result.Properties += 1
					local v2 = scanPropertyValues(folder)
					local valueTypes = v2.ValueTypes
					result.Keyframes += v2.Keyframes

					local joined = table.concat(valueTypes, ", ")

					if table.find(valueTypes, "CFrame") then
						local v3 = {
							Kind = "CFrameTrack",
							Message = `CFrame track: {path2}.{folder.Name}`,
							Path = path2,
							Property = folder.Name,
							ValueType = joined
						}

						table.insert(result.CFrameTracks, v3)
					end

					local instanceTypes

					if type(path) == "table" then
						instanceTypes = path.InstanceTypes or nil
					end

					local v3

					if type(instanceTypes) == "table" then
						v3 = instanceTypes[#instanceTypes] or nil
					end

					if
						folder.Name == "Emit"
						or folder.Name == "Clear"
						or v3 == "ParticleEmitter"
						or target and target:IsA("ParticleEmitter")
					then
						local v4 = v2.ValueSummary == "" and "" or ` values: {v2.ValueSummary}`

						table.insert(result.ParticleTracks, {
							Kind = "ParticleTrack",
							Message = `{path2}.{folder.Name} ({joined}){v4}`,
							Path = path2,
							Property = folder.Name,
							ValueType = joined
						})
					end

					if folder.Name == "Emit" then
						if v2.UnsupportedEmitValues > 0 then
							addIssue(result, { -- inferred equivalent call
								Kind = "UnsupportedEmitValue",
								Message = "Emit tracks should export positive numbers or true boolean pulses.",
								Path = path2,
								Property = folder.Name,
								ValueType = joined
							})
						elseif v2.PositiveNumbers == 0 and v2.TrueBooleans == 0 then
							addIssue(result, { -- inferred equivalent call
								Kind = "EmitNeverFires",
								Message = "Emit track was found, but no positive number or true boolean values were detected.",
								Path = path2,
								Property = folder.Name,
								ValueType = joined
							})
						end
					end

					if target and not canReadProperty(target, folder.Name) then
						addIssue(result, { -- inferred equivalent call
							Kind = "UnsupportedProperty",
							Message = `Target {target.ClassName} does not expose property/special '{folder.Name}'.`,
							Path = path2,
							Property = folder.Name,
							ValueType = joined
						})
					end

					if not (target and folder.Name == "CFrame") then
						continue
					end

					if target:IsA("BasePart") or target:IsA("Camera") or target:IsA("Model") then
						continue
					end

					addIssue(result, { -- inferred equivalent call
						Kind = "LikelyUnsupportedCFrame",
						Message = `CFrame is only directly assignable on BasePart/Camera-like targets or Moonlite-bound Models, got {target.ClassName}.`,
						Path = path2,
						Property = folder.Name,
						ValueType = joined
					})
				end
			else
				addIssue(result, { -- inferred equivalent call
					Kind = "MissingItemFolder",
					Message = `Scene has item {k}, but Scene.{k} is missing.`,
					Path = path2
				})
			end
		end
	else
		addIssue(result, { -- inferred equivalent call
			Kind = "InvalidSceneJson",
			Message = `Scene JSON could not be decoded: {result2}`
		})
	end

	return result
end

local function renderIssue(data)
	iris.Text({ `[${data.Kind}] {data.Message}` })

	if data.Path then
		iris.Text({ `  path: {data.Path}` })
	end

	if data.Property then
		iris.Text({ `  property: {data.Property} ({data.ValueType or "unknown"})` })
	end
end

local function setAnalysis(p) -- 3 equivalent calls inferred from this helper
	CutsceneDebugger._analysis:set(p)
end

local function analyzeEntry(p) -- 1 equivalent call inferred from this helper
	local cutScenesFolder = getCutScenesFolder() -- inferred equivalent call
	local child = cutScenesFolder and cutScenesFolder:FindFirstChild(p.PackageName)

	if not child then
		CutsceneDebugger._playStatus:set(`{p.DisplayName} must be replicated before it can be analyzed.`)

		return
	end

	setAnalysis(analyzeCutscene(child)) -- inferred equivalent call
end

local function getPackageId(rawId: string?)
	local moduleScript = rawId and Content("Cutscenes"):FindFirstChild(rawId)

	if not (moduleScript and moduleScript:IsA("ModuleScript")) then
		return "unknown"
	end

	local success, result = pcall(require, moduleScript)

	if success and type(result) == "table" and result.PackageId then
		return result.PackageId
	end

	return "unknown"
end

local function warnIfNotPackage(data, child)
	local packageId = getPackageId(data.RawId)
	local cutscenePackageSource = child:GetAttribute("CutscenePackageSource")

	if packageId ~= "unknown" and cutscenePackageSource ~= "Package" then
		local formatted = `{data.DisplayName} is using a {cutscenePackageSource or "place"} copy instead of PackageId {packageId}`
		warn(`[CutsceneDebugger] {formatted}`)
		CutsceneDebugger._playStatus:set(formatted)
	end
end

local function requestDebugCutscene(data)
	print(`[CutsceneDebugger] Loading {data.DisplayName} | PackageId: {getPackageId(data.RawId)}`)

	if not data.RawId then
		return true
	end

	local cutScenesFolder = getCutScenesFolder() -- inferred equivalent call
	local child = cutScenesFolder and cutScenesFolder:FindFirstChild(data.PackageName)

	if child then
		warnIfNotPackage(data, child)
		return true
	end

	local v, v2 = channel:invokeServer("DebugRequestCutscene", data.RawId)

	if not v then
		return false, v2
	end

	local cutScenesFolder2 = getCutScenesFolder() -- inferred equivalent call
	local child2 = cutScenesFolder2 and cutScenesFolder2:WaitForChild(data.PackageName, 3)

	if not child2 then
		return false, `Cutscene "{data.PackageName}" was not replicated.`
	end

	warnIfNotPackage(data, child2)
	return true
end

local function playCutscene(p)
	local playToken = (CutsceneDebugger._playToken or 0) + 1
	CutsceneDebugger._playToken = playToken
	CutSceneController.SkipPlayingCutScenes()
	CutsceneDebugger._playStatus:set(`Playing {p.DisplayName}...`)
	CutsceneDebugger._scrubTime:set(0)

	task.spawn(function()
		local v, v2 = requestDebugCutscene(p)

		if v then
			CutsceneDebugger._activePlaybackName = p.PackageName
			CutsceneDebugger._activePlaybackLabel = p.DisplayName

			CutSceneController.Play(p.PackageName, nil, { requireLoadedAudio = true }):andThen(function()
				if CutsceneDebugger._playToken ~= playToken then
					return
				end

				CutsceneDebugger._playStatus:set(`Finished {p.DisplayName}.`)
			end):catch(function(p2)
				if CutsceneDebugger._playToken ~= playToken then
					return
				end

				CutsceneDebugger._playStatus:set(`Failed {p.DisplayName}: {p2}`)
				warn(p2)
			end)
		else
			if CutsceneDebugger._playToken ~= playToken then
				return
			end

			local formatted = `Failed {p.DisplayName}: {v2}`
			CutsceneDebugger._playStatus:set(formatted)
			warn(formatted)
		end
	end)
end

local function stopCutscene(p)
	CutsceneDebugger._playToken = (CutsceneDebugger._playToken or 0) + 1

	if CutSceneController.Stop(p.PackageName) then
		CutsceneDebugger._playStatus:set(`Stopped {p.DisplayName}.`)
	else
		CutsceneDebugger._playStatus:set(`{p.DisplayName} is not currently playing.`)
	end
end

local function stopAllCutscenes() -- 1 equivalent call inferred from this helper
	CutsceneDebugger._playToken = (CutsceneDebugger._playToken or 0) + 1

	if CutSceneController.SkipPlayingCutScenes() then
		CutsceneDebugger._playStatus:set("Stopped all playing cutscenes.")
	else
		CutsceneDebugger._playStatus:set("No cutscenes are currently playing.")
	end
end

local function loadModeSequences(flag: boolean) -- 2 equivalent calls inferred from this helper
	CutsceneDebugger._sequenceStatus:set("Loading mode cutscene sequences...")

	task.spawn(function()
		local success, result, v = pcall(function()
			return channel:invokeServer("DebugGetCutsceneSequences", flag)
		end)

		if not success then
			CutsceneDebugger._sequenceStatus:set(`Failed to load mode sequences: {result}`)
			return
		end

		if not result then
			CutsceneDebugger._sequenceStatus:set(`Failed to load mode sequences: {v}`)
			return
		end

		if type(v) ~= "table" then
			CutsceneDebugger._sequenceStatus:set("Failed to load mode sequences: invalid response")
			return
		end

		setModeSequences(v)
		CutsceneDebugger._sequenceStatus:set(`Loaded {#v} mode sequence(s).`)
	end)
end

local function playSequenceFrom(selectedSequence, p: number, p2: number?)
	local playToken = (CutsceneDebugger._playToken or 0) + 1
	CutsceneDebugger._playToken = playToken
	CutSceneController.SkipPlayingCutScenes()
	CutsceneDebugger._scrubTime:set(0)

	task.spawn(function()
		local v = math.min(p2 or #selectedSequence.Items, #selectedSequence.Items)

		for i = p, v do
			if CutsceneDebugger._playToken ~= playToken then
				return
			end

			local item = selectedSequence.Items[i]
			local v2 = sequenceItemToEntry(item)
			CutsceneDebugger._sequenceStatus:set(`Playing {i}/{#selectedSequence.Items}: {item.Label}...`)

			local v3, v4 = requestDebugCutscene(v2)

			if v3 then
				if CutsceneDebugger._playToken ~= playToken then
					return
				end

				CutsceneDebugger._activePlaybackName = v2.PackageName
				CutsceneDebugger._activePlaybackLabel = item.Label
				local v5, v6 = CutSceneController.Play(v2.PackageName, nil, {
					requireLoadedAudio = true
				}):await()

				if CutsceneDebugger._playToken ~= playToken then
					return
				end

				if not v5 then
					CutsceneDebugger._sequenceStatus:set(`Failed {item.Label}: {v6}`)
					return
				end
			else
				if CutsceneDebugger._playToken == playToken then
					CutsceneDebugger._sequenceStatus:set(`Failed {item.Label}: {v4 or "unknown error"}`)
				end

				return
			end
		end

		if p == v then
			CutsceneDebugger._sequenceStatus:set(`Finished {selectedSequence.Items[p].Label}.`)
		else
			CutsceneDebugger._sequenceStatus:set(`Finished {selectedSequence.DisplayName}.`)
		end
	end)
end

local function stopSequence() -- 1 equivalent call inferred from this helper
	CutsceneDebugger._playToken = (CutsceneDebugger._playToken or 0) + 1
	CutSceneController.SkipPlayingCutScenes()
	CutsceneDebugger._sequenceStatus:set("Stopped mode sequence playback.")
end

local function getModelBounds(instance)
	local success, result, v = pcall(function()
		return instance:GetBoundingBox()
	end)

	if success then
		return result, v
	end

	return nil, nil
end

local function getGizmoFrame(instance)
	while instance do
		if instance:IsA("Attachment") then
			return instance.WorldCFrame, nil
		end

		if instance:IsA("BasePart") then
			return instance.CFrame, instance.Size
		end

		if instance:IsA("Model") then
			return getModelBounds(instance)
		end

		if instance:IsA("Camera") then
			return instance.CFrame, Vector3.new(1, 1, 1)
		end

		instance = instance.Parent
	end

	return nil, nil
end

local function getDiagnosticColor(p) -- 1 equivalent call inferred from this helper
	if p.Kind == "Action" then
		return color
	end

	return if p.Kind == nil then color3 else color2
end

local function isTrackPlaying(object4) -- 3 equivalent calls inferred from this helper
	local success, result = pcall(function()
		return object4:IsPlaying()
	end)

	return success and result == true
end

local function getTrackPackageRoot(p) -- 1 equivalent call inferred from this helper
	local save = p._save
	return if typeof(save) == "Instance" then save.Parent else nil
end

local function getTrackLiveRoot(p)
	if CutsceneGizmoInspection.IsSupported(p) then
		return CutsceneGizmoInspection.GetRoots(p)[1]
	end

	local trackPackageRoot = getTrackPackageRoot(p) -- inferred equivalent call
	local cutScenes = workspace:FindFirstChild("CutScenes")

	if trackPackageRoot and cutScenes then
		return cutScenes:FindFirstChild(trackPackageRoot.Name)
	end

	return nil
end

local function getTrackStateLabel(debugTrack)
	local v = {}

	if isTrackPlaying(debugTrack) then -- inferred equivalent call
		table.insert(v, "playing")
	end

	if getTrackLiveRoot(debugTrack) then
		table.insert(v, "live")
	end

	if #v == 0 then
		return "stale"
	end

	return table.concat(v, ", ")
end

local function getTrackDebugName(object4)
	if CutsceneGizmoInspection.IsSupported(object4) then
		return `Moonlite v3 / {object4:Inspect().Name}`
	end

	local save = object4._save

	if typeof(save) == "Instance" then
		return save:GetFullName()
	end

	return "<unknown>"
end

local function getDebugTracks()
	local tracks = Moonlite.GetTracks()

	for _, v in MoonliteV3.GetTracks() do
		table.insert(tracks, v)
	end

	table.sort(tracks, function(a, b)
		local trackPlaying = isTrackPlaying(a) -- inferred equivalent call

		if trackPlaying ~= isTrackPlaying(b) then -- inferred equivalent call
			return trackPlaying
		end

		local v = getTrackLiveRoot(a) ~= nil

		if v ~= (getTrackLiveRoot(b) ~= nil) then
			return v
		end

		local v2 = type(a.TimePosition) ~= "number" and 0 or a.TimePosition
		local v3 = type(b.TimePosition) ~= "number" and 0 or b.TimePosition

		if v2 ~= v3 then
			return v3 < v2
		end

		local v4

		if CutsceneGizmoInspection.IsSupported(a) then
			v4 = `Moonlite v3 / {a:Inspect().Name}`
		else
			local save = a._save
			v4 = typeof(save) ~= "Instance" and "<unknown>" or save:GetFullName()
		end

		local v5

		if CutsceneGizmoInspection.IsSupported(b) then
			v5 = `Moonlite v3 / {b:Inspect().Name}`
		else
			local save = b._save
			v5 = typeof(save) ~= "Instance" and "<unknown>" or save:GetFullName()
		end

		return v4 < v5
	end)

	return tracks
end

local function isRenderableInstance(instance) -- 1 equivalent call inferred from this helper
	return instance == workspace.CurrentCamera or instance:IsDescendantOf(workspace)
end

local function getBoundsFromParts(parts)
	if #parts == 0 then
		return nil, nil
	end

	local v = Vector3.new(1e999, 1e999, 1e999)
	local v2 = Vector3.new(-1e999, -1e999, -1e999)

	for _, item in parts do
		local halfSize = item.Size / 2

		for i = -1, 1, 2 do
			for j = -1, 1, 2 do
				for k = -1, 1, 2 do
					local position = (item.CFrame * CFrame.new(halfSize.X * i, halfSize.Y * j, halfSize.Z * k)).Position

					v = Vector3.new(math.min(v.X, position.X), math.min(v.Y, position.Y), (math.min(v.Z, position.Z)))

					v2 = Vector3.new(
						math.max(v2.X, position.X),
						math.max(v2.Y, position.Y),
						(math.max(v2.Z, position.Z))
					)
				end
			end
		end
	end

	local midpoint = (v + v2) / 2
	return CFrame.new(midpoint), v2 - v
end

local function getInstanceBounds(folder)
	if folder:IsA("BasePart") then
		return folder.CFrame, folder.Size
	end

	if folder:IsA("Model") then
		return getModelBounds(folder)
	end

	local parts = {}

	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end

	return getBoundsFromParts(parts)
end

local function getCutsceneBounds(p)
	local v = object2[p]

	if v then
		return v.CFrame, v.Size
	end

	local instanceBounds, size = getInstanceBounds(p)
	object2[p] = { CFrame = instanceBounds, Size = size }

	return instanceBounds, size
end

local function drawCutsceneBounds(data, p, p2)
	local v

	if p2 then
		v = p2.Roots
	else
		v = { getTrackLiveRoot(p) }
	end

	for _, v2 in v do
		local cframe, size

		if p2 then
			cframe, size = getInstanceBounds(v2)
		else
			local v3 = object2[v2]

			if v3 then
				cframe = v3.CFrame
				size = v3.Size
			else
				cframe, size = getInstanceBounds(v2)
				object2[v2] = { CFrame = cframe, Size = size }
			end
		end

		if not (cframe and size) then
			continue
		end

		data.SetStyle(color7, 0.88, false)
		data.VolumeBox:Draw(cframe, size)

		data.SetStyle(color7, 0.2, true)
		data.Box:Draw(cframe, size, false)
	end
end

local function drawParticleMarker(p, _, cframe: CFrame) -- 2 equivalent calls inferred from this helper
	p.SetStyle(color8, 0.05, true)
	p.Sphere:Draw(cframe, 0.18, 8, 360)
end

local function drawSoundMarker(p, _, cframe: CFrame) -- 2 equivalent calls inferred from this helper
	p.SetStyle(color9, 0.05, true)
	p.Sphere:Draw(cframe, 0.22, 8, 360)
end

local function getEffectTargets(folder)
	local v = object3[folder]

	if v then
		return v
	end

	local descendants = {}

	for _, descendant in folder:GetDescendants() do
		if #descendants >= 24 then
			break
		end

		if not (descendant:IsA("ParticleEmitter") or descendant:IsA("Sound") or descendant:IsA("Beam") or descendant:IsA("Trail")) then
			continue
		end

		table.insert(descendants, descendant)
	end

	object3[folder] = descendants
	return descendants
end

local function drawEffectOverlays(p, p2, p3)
	local v

	if p3 then
		v = p3.Roots
	else
		v = { getTrackLiveRoot(p2) }
	end

	local count = 0

	for _, ancestor in v do
		if count >= 24 then
			break
		end

		for _, instance in getEffectTargets(ancestor) do
			if count >= 24 then
				break
			end

			if not instance:IsDescendantOf(ancestor) then
				continue
			end

			if instance:IsA("ParticleEmitter") then
				local gizmoFrame = getGizmoFrame(instance)

				if gizmoFrame then
					drawParticleMarker(p, nil, gizmoFrame) -- inferred equivalent call
					count += 1
				end
			elseif instance:IsA("Sound") then
				local gizmoFrame = getGizmoFrame(instance)

				if gizmoFrame and (instance.SoundId ~= "" or instance.IsPlaying) then
					drawSoundMarker(p, nil, gizmoFrame) -- inferred equivalent call
					count += 1
				end
			elseif instance:IsA("Beam") or instance:IsA("Trail") then
				local attachment0 = instance.Attachment0
				local attachment1 = instance.Attachment1

				if attachment0 and attachment1 then
					local v2 = instance:IsA("Beam") and 0.15 or 0.3
					p.SetStyle(color8, v2, true)
					p.Ray:Draw(attachment0.WorldPosition, attachment1.WorldPosition)
					count += 1
				end
			end
		end
	end
end

local function readCFrameSamples(cframe)
	local cframeSamples = {}

	for _, moduleScript in cframe:GetChildren() do
		local name = tonumber(moduleScript.Name)

		if not name then
			continue
		end

		local v, v2

		if moduleScript:IsA("ModuleScript") then
			v, v2 = readPackedValues(moduleScript)
		else
			v, v2 = readLegacyValues(moduleScript)
		end

		for i = 0, v2 do
			local v3 = v[i]

			if typeof(v3) == "CFrame" then
				table.insert(cframeSamples, {
					Frame = name + i,
					Value = v3
				})
			end
		end
	end

	table.sort(cframeSamples, function(a, b): boolean
		return a.Frame < b.Frame
	end)

	return cframeSamples
end

local function isCameraItem(item): boolean
	local path = type(item) == "table" and item.Path or nil

	if type(path) ~= "table" then
		return false
	end

	local itemType = path.ItemType
	local instanceTypes = path.InstanceTypes

	if itemType == "Camera" or type(instanceTypes) == "table" and instanceTypes[#instanceTypes] == "Camera" then
		return true
	end

	local instanceNames = path.InstanceNames

	if type(instanceNames) ~= "table" then
		return false
	end

	for _, instanceName in instanceNames do
		local lower = instanceName:lower()

		if lower == "currentcamera" or lower:find("camera", 1, true) ~= nil then
			return true
		end
	end

	return false
end

local function getCameraPathSamples(p)
	local v = object[p]

	if v and v.Save == p._save then
		return v.Samples
	end

	local result = {}
	local save = p._save
	local data = p._data

	if typeof(save) ~= "Instance" or type(data) ~= "table" or type(data.Items) ~= "table" then
		object[p] = { Save = save, Samples = result }

		return result
	end

	for k, item in data.Items do
		if not isCameraItem(item) then
			continue
		end

		local child = save:FindFirstChild((tostring(k)))
		local cframe = child and child:FindFirstChild("CFrame")

		if not (cframe and cframe:IsA("Folder")) then
			continue
		end

		for _, v2 in readCFrameSamples(cframe) do
			table.insert(result, v2)
		end
	end

	table.sort(result, function(a, b): boolean
		return a.Frame < b.Frame
	end)

	object[p] = { Save = save, Samples = result }

	return result
end

local function getCurrentCameraSample(p, cameraPathSamples)
	if #cameraPathSamples == 0 then
		return nil
	end

	local v = type(p.FrameRate) ~= "number" and 60 or p.FrameRate
	local v2 = math.floor((type(p.TimePosition) ~= "number" and 0 or p.TimePosition) * v)
	local value = cameraPathSamples[1].Value

	for _, item in cameraPathSamples do
		if v2 < item.Frame then
			break
		end

		value = item.Value
	end

	return value
end

local function drawCameraSamples(data, list, cframe: CFrame?)
	if #list == 0 then
		return
	end

	local v = math.max(math.ceil((#list - 1) / 160), 1)

	data.SetStyle(color5, 0.1, true)
	local v2 = nil
	local count = 0

	for i = 1, #list, v do
		local value = list[i].Value

		if v2 then
			data.Ray:Draw(v2.Position, value.Position)
			count += 1

			if count >= 160 then
				break
			end
		end

		v2 = value
	end

	local v3 = math.max(math.ceil(#list / 12), 1)
	data.SetStyle(color5, 0, true)

	for i = 1, #list, v3 do
		data.Sphere:Draw(list[i].Value, 0.24, 8, 360)
	end

	if cframe then
		local position = cframe.Position
		data.SetStyle(color6, 0, true)
		data.Sphere:Draw(cframe, 0.42, 10, 360)
		data.Ray:Draw(position, position + cframe.LookVector * 3)
		data.Ray:Draw(position, position + cframe.RightVector * 1.25)
		data.Ray:Draw(position, position + cframe.UpVector * 1.25)
	end
end

local function drawCameraPath(p, p2, p3)
	if p3 then
		for _, cameraPath in p3.CameraPaths do
			drawCameraSamples(p, cameraPath.Samples, cameraPath.Current)
		end
	else
		local cameraPathSamples = getCameraPathSamples(p2)
		drawCameraSamples(p, cameraPathSamples, getCurrentCameraSample(p2, cameraPathSamples))
	end
end

local function getTrackDiagnostics(object4) -- 2 equivalent calls inferred from this helper
	if CutsceneGizmoInspection.IsSupported(object4) then
		return (CutsceneGizmoInspection.GetDiagnostics(object4))
	end

	return (object4:GetDiagnostics())
end

local function drawDiagnosticTarget(data, trackDiagnostic, p: number): boolean
	if typeof(trackDiagnostic.Instance) ~= "Instance" then
		return false
	end

	if not isRenderableInstance(trackDiagnostic.Instance) then -- inferred equivalent call
		return false
	end

	local gizmoFrame, v = getGizmoFrame(trackDiagnostic.Instance)

	if not gizmoFrame then
		return false
	end

	local v2 = typeof(trackDiagnostic.Frame) ~= "number" and 0 or trackDiagnostic.Frame
	local v3 = gizmoFrame + Vector3.new(0, p % 8 * 0.08, 0)
	local v4 = math.clamp(v2 % 12, 0, 12) * 0.015 + 0.35

	if trackDiagnostic.Instance:IsA("ParticleEmitter") then
		local _instance = trackDiagnostic.Instance
		drawParticleMarker(data, nil, v3) -- inferred equivalent call
	elseif trackDiagnostic.Instance:IsA("Sound") then
		local _instance = trackDiagnostic.Instance
		drawSoundMarker(data, nil, v3) -- inferred equivalent call
	end

	data.SetStyle(getDiagnosticColor(trackDiagnostic), 0, true) -- inferred equivalent call

	if v then
		local vector3 = Vector3.new(math.max(v.X, 0.25), math.max(v.Y, 0.25), (math.max(v.Z, 0.25)))
		data.Box:Draw(v3, vector3, false)
	else
		data.Sphere:Draw(v3, v4, 12, 360)
	end

	data.SetStyle(color4, 0.25, true)
	local position = v3.Position
	local v5 = math.clamp(v2 % 20, 0, 20) * 0.04 + 1.5
	data.Ray:Draw(position, position + Vector3.new(0, v5, 0))

	return true
end

function CutsceneDebugger.createGizmos(p)
	local count = 0

	for _, v in getDebugTracks() do
		local v2

		if CutsceneGizmoInspection.IsSupported(v) then
			v2 = CutsceneGizmoInspection.Read(v, 161)
		end

		drawCutsceneBounds(p, v, v2)
		drawEffectOverlays(p, v, v2)
		drawCameraPath(p, v, v2)
		local trackDiagnostics = getTrackDiagnostics(v) -- inferred equivalent call
		local count2 = 0

		for i = #trackDiagnostics, 1, -1 do
			if count2 >= 24 or count >= 80 then
				break
			end

			if not drawDiagnosticTarget(p, trackDiagnostics[i], count + 1) then
				continue
			end

			count += 1
			count2 += 1
		end
	end
end

local function formatTime(p: number) -- 1 equivalent call inferred from this helper
	local v = math.floor(p / 60)
	return string.format("%d:%05.2f", v, p - v * 60)
end

local function renderPlaybackControls()
	local activePlaybackName = CutsceneDebugger._activePlaybackName

	if not activePlaybackName then
		return
	end

	local playbackPlayer = CutSceneController.GetPlaybackPlayer(activePlaybackName)

	if not playbackPlayer then
		return
	end

	local timeLength = playbackPlayer:GetTimeLength()
	local v = math.clamp(playbackPlayer.TimePosition, 0, timeLength)
	local isPaused = playbackPlayer:IsPaused()
	local v2 = math.min(math.floor(v * playbackPlayer.FrameRate), playbackPlayer.Frames)

	CutsceneDebugger._playbackProgress:set(not (timeLength > 0) and 0 or v / timeLength)

	iris.Separator()
	iris.Text({ `Active: {CutsceneDebugger._activePlaybackLabel or activePlaybackName}` })
	iris.Text({ `Playback: {isPaused and "Paused" or "Playing"} | Frame {v2}/{playbackPlayer.Frames} @ {playbackPlayer.FrameRate} FPS` })

	local progressBar = iris.ProgressBar
	local v3 = formatTime(v) -- inferred equivalent call
	local v4 = math.floor(timeLength / 60)
	progressBar({ "Progress", `{v3} / {string.format("%d:%05.2f", v4, timeLength - v4 * 60)}` }, {
		progress = CutsceneDebugger._playbackProgress
	})

	iris.SameLine()

	if isPaused then
		if iris.Button({ "Resume" }).clicked() and CutSceneController.Resume(activePlaybackName) then
			CutsceneDebugger._playStatus:set(`Resumed {CutsceneDebugger._activePlaybackLabel or activePlaybackName}.`)
		end
	elseif iris.Button({ "Pause" }).clicked() and CutSceneController.Pause(activePlaybackName) then
		CutsceneDebugger._scrubTime:set(playbackPlayer.TimePosition)
		CutsceneDebugger._playStatus:set(`Paused {CutsceneDebugger._activePlaybackLabel or activePlaybackName}.`)
	end

	iris.End()

	local v5 = 1 / math.max(playbackPlayer.FrameRate, 1)

	if iris.SliderNum({ "Timeline", v5, 0, timeLength, "%.2f s" }, {
		number = CutsceneDebugger._scrubTime
	}).numberChanged() then
		local v6 = CutSceneController.Seek(activePlaybackName, CutsceneDebugger._scrubTime:get())

		if v6 then
			CutsceneDebugger._scrubTime:set(v6)
		end
	elseif not isPaused then
		CutsceneDebugger._scrubTime:set(v)
	end

	iris.SameLine()

	local v6 = iris.Button({ "-1 Frame" }).clicked()
		and CutSceneController.Seek(activePlaybackName, playbackPlayer.TimePosition - v5)

	if v6 then
		CutsceneDebugger._scrubTime:set(v6)
	end

	local v7 = iris.Button({ "+1 Frame" }).clicked()
		and CutSceneController.Seek(activePlaybackName, playbackPlayer.TimePosition + v5)

	if v7 then
		CutsceneDebugger._scrubTime:set(v7)
	end

	iris.End()

	iris.Text({ "Seeking previews continuous properties and intentionally skips marker/action replay." })
end

local function renderModeSequences()
	iris.Separator()
	iris.Text({ "Mode Sequences" })

	local v = CutsceneDebugger._modeSequences:get()
	local v2 = CutsceneDebugger._modeSequenceLabels:get()

	if #v > 0 then
		iris.ComboArray({ `Sequence ({#v})` }, { index = CutsceneDebugger._selectedModeSequence }, v2)
		local selectedSequence = getSelectedSequence() -- inferred equivalent call

		if selectedSequence then
			local sequenceItemLabels = getSequenceItemLabels(selectedSequence)
			local v3 = CutsceneDebugger._selectedSequenceItem:get()

			if not table.find(sequenceItemLabels, v3) then
				CutsceneDebugger._selectedSequenceItem:set(sequenceItemLabels[1] or "")
			end

			if #sequenceItemLabels > 0 then
				iris.ComboArray(
					{ `Start item ({#sequenceItemLabels})` },
					{ index = CutsceneDebugger._selectedSequenceItem },
					sequenceItemLabels
				)
				local selectedSequenceItem, index = getSelectedSequenceItem(selectedSequence) -- inferred equivalent call

				if selectedSequenceItem and index then
					iris.Text({ `Raw Id: {selectedSequenceItem.RawId} | Trigger: {selectedSequenceItem.Trigger}` })

					iris.SameLine()

					if iris.Button({ "Play Item" }).clicked() then
						playSequenceFrom(selectedSequence, index, index)
					end

					if iris.Button({ "Play From Here" }).clicked() then
						playSequenceFrom(selectedSequence, index)
					end

					if iris.Button({ "Stop Sequence" }).clicked() then
						stopSequence() -- inferred equivalent call
					end

					iris.End()
				end
			else
				iris.Text({ "This mode has no playable cutscene items." })
			end
		end
	else
		iris.Text({ "No mode cutscene sequences loaded." })
	end

	if iris.Button({ "Refresh Sequences" }).clicked() then
		loadModeSequences(true) -- inferred equivalent call
	end

	local v3 = CutsceneDebugger._sequenceStatus:get()

	if v3 ~= "" then
		iris.Text({ v3 })
	end
end

function CutsceneDebugger.canRun()
	return RunService:IsStudio()
end

function CutsceneDebugger.createWindows()
	iris.Window({
		[iris.Args.Window.Title] = CutsceneDebugger.Name,
		[iris.Args.Window.NoClose] = true
	}, {
		size = iris.State(Vector2.new(420, 360)),
		position = iris.State(Vector2.new(520, 240))
	})

	local v = CutsceneDebugger._cutsceneEntries:get()
	local v2 = CutsceneDebugger._cutsceneLabels:get()
	local selectedEntry = getSelectedEntry() -- inferred equivalent call
	local filteredLabels = getFilteredLabels(v, v2, CutsceneDebugger._search:get())

	if #v == 0 then
		iris.Text({ "No cutscene packages found in ReplicatedStorage.Assets.CutScenes or Content.Cutscenes." })
	else
		iris.InputText({ "Search" }, { text = CutsceneDebugger._search })

		if #filteredLabels == 0 then
			iris.Text({ "No cutscenes match the current search." })
		else
			local v3 = CutsceneDebugger._selectedLabel:get()

			if not table.find(filteredLabels, v3) then
				local filteredLabel = filteredLabels[1]
				CutsceneDebugger._selectedLabel:set(filteredLabel)
				selectedEntry = getEntryFromLabel(filteredLabel) -- inferred equivalent call
				setAnalysis(nil) -- inferred equivalent call
			end

			iris.ComboArray(
				{ `Package ({#filteredLabels}/{#v2})` },
				{ index = CutsceneDebugger._selectedLabel },
				filteredLabels
			)
		end
	end

	if selectedEntry then
		iris.Text({ `Selected: {CutsceneDebugger._selectedLabel:get()}` })

		iris.Text({ `Package: {selectedEntry.PackageName}` })
		iris.Text({ `Raw Id: {selectedEntry.RawId or "-"} | State: {getCutsceneStateLabel(selectedEntry)}` }) -- inferred equivalent call

		iris.SameLine()

		if iris.Button({ "Play" }).clicked() then
			playCutscene(selectedEntry)
		end

		if iris.Button({ "Analyze" }).clicked() then
			analyzeEntry(selectedEntry) -- inferred equivalent call
		end

		if iris.Button({ "Stop" }).clicked() then
			stopCutscene(selectedEntry)
		end

		if iris.Button({ "Stop All" }).clicked() then
			stopAllCutscenes() -- inferred equivalent call
		end

		if iris.Button({ "Refresh" }).clicked() then
			setCutsceneEntries(getCutsceneEntries())
			setAnalysis(nil) -- inferred equivalent call
		end

		iris.End()
	end

	local v3 = CutsceneDebugger._playStatus:get()

	if v3 and v3 ~= "" then
		iris.Text({ v3 })
	end

	renderPlaybackControls()
	renderModeSequences()

	local v4 = CutsceneDebugger._analysis:get()

	if v4 then
		iris.Separator()
		iris.Text({ `{v4.Name}: {v4.Items} items, {v4.Properties} properties, {v4.Keyframes} keyframes` })

		iris.Text({ `{#v4.CFrameTracks} CFrame track(s), {#v4.ParticleTracks} particle track(s), {#v4.Issues} issue(s)` })

		local state = iris.State(true)
		iris.CollapsingHeader({ "CFrame Tracks" }, { isUncollapsed = state })

		if state:get() then
			for _, cframeTrack in v4.CFrameTracks do
				renderIssue(cframeTrack)
			end

			if #v4.CFrameTracks == 0 then
				iris.Text({ "No CFrame tracks detected." })
			end
		end

		iris.End()

		local state2 = iris.State(true)
		iris.CollapsingHeader({ "Particle Tracks" }, { isUncollapsed = state2 })

		if state2:get() then
			for _, particleTrack in v4.ParticleTracks do
				renderIssue(particleTrack)
			end

			if #v4.ParticleTracks == 0 then
				iris.Text({ "No particle tracks detected." })
			end
		end

		iris.End()

		local state3 = iris.State(true)
		iris.CollapsingHeader({ "Issues" }, { isUncollapsed = state3 })

		if state3:get() then
			for _, issue in v4.Issues do
				renderIssue(issue)
			end

			if #v4.Issues == 0 then
				iris.Text({ "No structural issues detected." })
			end
		end

		iris.End()
	end

	iris.Separator()
	iris.Text({ "Live Moonlite Diagnostics" })
	iris.Text({ "Enable Gizmos > Cutscene Debugger for bounds, camera path, VFX/sound volumes, and recent diagnostics." })

	local debugTracks = getDebugTracks()

	if #debugTracks == 0 then
		iris.Text({ "No Moonlite players created yet." })
	else
		for k, debugTrack in debugTracks do
			local trackDiagnostics = getTrackDiagnostics(debugTrack) -- inferred equivalent call
			local count = 0
			local count2 = 0

			for _, trackDiagnostic in trackDiagnostics do
				if trackDiagnostic.Kind == "Action" then
					count2 += 1
				else
					count += 1
				end
			end

			local state = iris.State(k == 1)
			local collapsingHeader = iris.CollapsingHeader
			local v5

			if CutsceneGizmoInspection.IsSupported(debugTrack) then
				v5 = `Moonlite v3 / {debugTrack:Inspect().Name}`
			else
				local save = debugTrack._save
				v5 = typeof(save) ~= "Instance" and "<unknown>" or save:GetFullName()
			end

			collapsingHeader(
				{ `Track {k}: {v5} [{getTrackStateLabel(debugTrack)}] ({count} failure(s), {count2} action(s))` },
				{ isUncollapsed = state }
			)

			if state:get() then
				if iris.Button({ "Clear Diagnostics" }).clicked() then
					debugTrack:ClearDiagnostics()
				end

				for _, trackDiagnostic in trackDiagnostics do
					local fullName = trackDiagnostic.Instance and trackDiagnostic.Instance:GetFullName() or "<nil>"

					iris.Text({ `[{trackDiagnostic.Kind or "Error"}] frame={trackDiagnostic.Frame or "-"} {fullName}.{trackDiagnostic.Property or "?"} [{trackDiagnostic.ValueType or "unknown"}]: {trackDiagnostic.Message}` })
				end

				if #trackDiagnostics == 0 then
					iris.Text({ "No runtime property failures or particle actions recorded." })
				end
			end

			iris.End()
		end
	end

	iris.End()
end

function CutsceneDebugger.init()
	iris = CutsceneDebugger.Iris

	CutsceneDebugger._cutsceneEntries = iris.State({})
	CutsceneDebugger._cutsceneLabels = iris.State({})
	CutsceneDebugger._selectedLabel = iris.State("")
	CutsceneDebugger._search = iris.State("")
	CutsceneDebugger._analysis = iris.State(nil)
	CutsceneDebugger._playStatus = iris.State("")
	CutsceneDebugger._scrubTime = iris.State(0)
	CutsceneDebugger._playbackProgress = iris.State(0)
	CutsceneDebugger._modeSequences = iris.State({})
	CutsceneDebugger._modeSequenceLabels = iris.State({})
	CutsceneDebugger._selectedModeSequence = iris.State("")
	CutsceneDebugger._selectedSequenceItem = iris.State("")
	CutsceneDebugger._sequenceStatus = iris.State("")
	CutsceneDebugger._activePlaybackName = nil
	CutsceneDebugger._activePlaybackLabel = nil
	CutsceneDebugger._playToken = 0

	task.defer(function()
		setCutsceneEntries(getCutsceneEntries())
		loadModeSequences(false) -- inferred equivalent call
	end)
end

return CutsceneDebugger