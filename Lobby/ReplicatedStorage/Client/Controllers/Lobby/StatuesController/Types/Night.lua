local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local Nights = LocalPlayer:WaitForChild("Nights")
local Level = LocalPlayer:WaitForChild("Level")

local Cache = require(ReplicatedStorage.Client.Modules.Cache)
local Events = require(ReplicatedStorage.Shared.Data.Events)
local Nights2 = require(ReplicatedStorage.Shared.Data.Nights)
local ReplayCutscenes = require(ReplicatedStorage.Shared.Data.ReplayCutscenes)

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

local v = {}
local v2 = {}
local Night = {}
Night.__index = Night

local v3 = {}

local function waitUntilInDistance(primaryPart, p: number, level: number?) -- 1 equivalent call inferred from this helper
	local v4 = level or 0

	return Promise.new(function(callback, _, callback2)
		local heartbeatConnection = nil

		local v5 = LocalPlayer.Character
		local v6 = Level.Value < v4

		local changedConnection = Level.Changed:Connect(function(p2)
			v6 = p2 < v4
		end)

		local characterAddedConnection = LocalPlayer.CharacterAdded:Connect(function(character)
			v5 = character
		end)

		heartbeatConnection = RunService.Heartbeat:Connect(function()
			if not v5 or not v5.PrimaryPart or v6 then
				return
			end

			if (v5.PrimaryPart.Position - primaryPart.Position).Magnitude <= p then
				characterAddedConnection:Disconnect()
				heartbeatConnection:Disconnect()
				changedConnection:Disconnect()

				callback()
			end
		end)

		callback2(function()
			changedConnection:Disconnect()
			characterAddedConnection:Disconnect()
			heartbeatConnection:Disconnect()
		end)
	end)
end

local function warmFirstVisitCutscene(k) -- 1 equivalent call inferred from this helper
	local v4 = ReplayCutscenes.findForNight(k.Event, k.Night)

	if v4 then
		return Promise.new(function(callback, _, callback2)
			local flag = false
			callback2(function()
				flag = true
			end)
			local v5, v6 = Cache("Flags.ReplayCutscenesSeen"):Get():await()

			if flag then
				return
			end

			if not v5 or ReplayCutscenes.isSeen(v6, v4) then
				callback()
				return
			end

			local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)
			local cutscene = ReplayCutscenes.get(v4).cutscene
			CutSceneController.PreloadReplayVideos(cutscene)
			CutSceneController.WarmReplay(cutscene)
			callback()
		end)
	end

	return Promise.resolve()
end

local function playFirstVisitCutscene(p)
	local v4 = ReplayCutscenes.findForNight(p.Event, p.Night)

	if v4 then
		return Promise.new(function(callback, _, callback2)
			local v5 = nil
			local flag = false
			callback2(function()
				flag = true

				if v5 then
					v5:cancel()
				end
			end)
			local v6, v7 = Cache("Flags.ReplayCutscenesSeen"):Get():await()

			if flag then
				return
			end

			if not v6 or ReplayCutscenes.isSeen(v7, v4) then
				callback()
				return
			end

			local CutSceneController = require(ReplicatedStorage.Client.Controllers.Shared.CutSceneController)

			if flag then
				return
			end

			local cutscene = ReplayCutscenes.get(v4).cutscene

			if not CutSceneController.AwaitWarmReplay(cutscene, 45, function()
				return flag
			end) then
				warn(`[Night] Cutscene {cutscene} was not warm before playback; loading on demand`)
			end

			if flag then
				return
			end

			v5 = CutSceneController.PlayReplayLocal(v4)
			local warn = warn
			v5:catch(warn):await()
			callback()
		end)
	end

	return Promise.resolve()
end

function Night.new(instance)
	local event = instance:GetAttribute("Event") or ""
	local mode = instance:GetAttribute("Mode") or ""
	local night = instance:GetAttribute("Night") or 1
	local noCharacter = instance:GetAttribute("NoCharacter") or false

	local level = v3[mode] or 0

	local object = setmetatable({
		Maid = Maid.new(),
		Model = instance,
		Level = level,
		Character = not noCharacter and instance:WaitForChild("Character"),
		Enabled = false,
		Event = event,
		Night = night
	}, Night)

	if object:init() then
		v2[object] = instance
	end

	return object
end

function Night:init()
	local night = Nights2.Nights[self.Event]
	local v4 = night and night.nights[self.Night]

	if not v4 then
		warn(`"{self.Event}", Night "{self.Night}" does not exist `)
		return
	end

	local boundary = self.Character and self.Model:WaitForChild("Boundary")
	local interaction = boundary and boundary:WaitForChild("Interaction")

	self.Interaction = interaction
	self.Starts = v4.startsAt
	self.Ends = v4.endsAt

	if interaction then
		interaction.Enabled = false
		self.Maid:Mark(interaction:GetPropertyChangedSignal("Enabled"):Connect(function()
			if interaction.Enabled ~= self.Enabled then
				interaction.Enabled = self.Enabled
			end
		end))
	end

	if night.init then
		night.init(self)
	end

	return self
end

function Night:Destroy()
	v2[self] = nil
	v[self] = nil

	self.Maid:Destroy()
end

task.spawn(function()
	local set = {}

	while true do
		for k in v2 do
			if v[k] then
				continue
			end

			local night = Nights2.Nights[k.Event]
			local v4 = night and night.nights[k.Night]

			if not v4 then
				continue
			end

			local startsAt = v4.startsAt or night.startsAt

			if not startsAt then
				continue
			end

			night.ended = not Events.isActive(k.Event)

			local v5 = startsAt.UnixTimestamp - workspace:GetServerTimeNow()

			if night.countDown then
				night.countDown(k, (math.max(0, v5)))
			end

			if v5 > 0 then
				continue
			end

			if not set[k] then
				set[k] = true

				if night.hideCountDown then
					night.hideCountDown(k)
				end
			end

			local event = k.Event

			if
				not (not Events.getEvent(event) or Events.isActive(k.Event))
				or (Nights:GetAttribute(event) or 1) < k.Night
			then
				continue
			end

			v[k] = true
			local v6 = k
			local v7 = k
			local v8 = waitUntilInDistance(k.Model.PrimaryPart, 25, k.Level):andThen(function() -- inferred equivalent call
				return playFirstVisitCutscene(v6)
			end):andThen(function()
				if night.intro then
					night.intro(v7)
				end

				if night.unlock then
					night.unlock(v7)
				end

				v7.Enabled = true

				if v7.Character then
					v7.Interaction.Enabled = true
				end
			end)
			local v9 = warmFirstVisitCutscene(k) -- inferred equivalent call
			k.Maid:Mark(function()
				v8:cancel()
				v9:cancel()
			end)
		end

		RunService.Heartbeat:Wait()
	end
end)

return Night