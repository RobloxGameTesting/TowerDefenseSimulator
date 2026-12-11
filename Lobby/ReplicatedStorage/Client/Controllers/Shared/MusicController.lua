local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local AudioPreloader = require(ReplicatedStorage.Shared.Modules.AudioPreloader)
local MusicPlayback = require(ReplicatedStorage.Client.Modules.MusicPlayback)
local MusicTracks = require(ReplicatedStorage.Shared.Data.MusicTracks)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Game = SettingsController.Game
local v = workspace:WaitForChild("Type").Value == "Game"

local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Linear)

local v2 = { Stopped = 0, PlayingIntro = 1, PlayingBackground = 2 }

local v3 = {}
local v4 = nil
local v5 = 0
local MusicController = { Disabled = false }

MusicController.Tracks = MusicTracks
MusicController.dJVolume = 0
MusicController.__index = MusicController

local function canInteractWithController(p): boolean
	for _, v6 in v3 do
		if v6 == p then
			return true
		end

		if v6._playing > 0 then
			return false
		end
	end

	return false
end

local function toggleNextPlayer(p, flag: boolean?)
	local index = table.find(v3, p)

	if not index then
		return
	end

	local v6 = nil

	for i = index + 1, #v3 do
		v6 = v3[i]

		if v6 and not (v6._playing < 1) then
			if flag then
				v6:Pause()
			elseif v6 then
				break
			end
		else
			v6 = nil
		end
	end

	if v6 and not flag then
		v6:Resume(true)
	end
end

function MusicController.init()
	MusicController.Global = MusicController.CreateController("Global", nil, "Music")

	local music = workspace:WaitForChild("Music")

	CollectionService:GetInstanceAddedSignal("AmbienceSound"):Connect(function(p)
		p.SoundGroup = SoundService:WaitForChild("Ambience")
	end)

	CollectionService:GetInstanceAddedSignal("Dialog"):Connect(function(p)
		p.SoundGroup = SoundService:WaitForChild("Yapping")
	end)

	task.spawn(function()
		for _, v6 in CollectionService:GetTagged("AmbienceSound") do
			v6.SoundGroup = SoundService:WaitForChild("Ambience")
		end

		for _, v6 in CollectionService:GetTagged("Dialog") do
			v6.SoundGroup = SoundService:WaitForChild("Yapping")
		end
	end)

	if v then
		local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
		v4 = GameRules

		v4.GetRuleChangedEvent("MusicEnabled"):Connect(function(p)
			if v5 > 0 then
				return
			end

			if p then
				MusicController.Global:Play(music.Value)
			else
				MusicController.Global:Stop()
			end
		end)
	end

	music.Changed:Connect(function()
		if v5 > 0 then
			return
		end

		MusicController.Global:Play(music.Value)
	end)

	task.spawn(function()
		MusicController.Global:Play(music.Value)
	end)

	MusicController.GroupAudios = {}

	for k, v6 in {
		Music = SoundService:WaitForChild("Music"),
		Towers = SoundService:WaitForChild("Towers"),
		Emotes = SoundService:WaitForChild("Emotes"),
		Ambience = SoundService:WaitForChild("Ambience"),
		Communication = SoundService:WaitForChild("Communication"),
		DJ = SoundService:WaitForChild("DJ"),
		Stickers = SoundService:WaitForChild("Stickers"),
		Cutscene = SoundService:WaitForChild("Cutscene"),
		Enemies = SoundService:WaitForChild("Enemies"),
		Yapping = SoundService:WaitForChild("Yapping")
	} do
		v6.Volume = Game:Get(k) or 1

		MusicController.GroupAudios[v6] = v6.Volume

		Game:On(k, function(value)
			v6.Volume = value or 1
			MusicController.GroupAudios[v6] = value or 1
		end)
	end
end

function MusicController.CreateController(name: string, value: number?, childName: string?)
	local priority = value or 1

	for _, v6 in v3 do
		if v6.Name == name then
			return v6
		end
	end

	local child

	if childName then
		child = SoundService:WaitForChild(childName)
	end

	local object = setmetatable({
		Name = name,
		Priority = priority,
		Track = "",
		Paused = false,
		_playing = 0,
		_introSound = Sound(`Controller {name} Intro`, {
			Properties = { Volume = 0.6, Looped = false, SoundGroup = child }
		}).Sound,
		_backgroundSound = Sound(`Controller {name} Background`, {
			Properties = { Volume = 0.6, Looped = true, SoundGroup = child }
		}).Sound
	}, MusicController)

	object._introSound.Ended:Connect(function()
		if not object.Paused then
			object._backgroundSound:Play()
		end
	end)

	table.insert(v3, priority, object)
	return object
end

function MusicController:IsPlaying(): boolean
	return self._playing > 0
end

function MusicController:Pause()
	self.Paused = true

	if self._currentTween then
		self._currentTween:Cancel()
		self._currentTween = nil
	end

	local tween = TweenService:Create(self._introSound, tweenInfo, { Volume = 0 })

	self._currentTween = TweenService:Create(self._backgroundSound, tweenInfo, { Volume = 0 })

	self._currentTween:Play()

	tween:Play()
	task.spawn(function()
		tween.Completed:Wait()

		if not self.Paused then
			return
		end

		self._introSound:Pause()
		self._backgroundSound:Pause()
	end)
end

function MusicController:Resume(flag: boolean?)
	self.Paused = false

	if self._currentTween then
		self._currentTween:Cancel()
		self._currentTween = nil
	end

	if flag and self._fadeInDuration then
		self._backgroundSound.Volume = 0
	end

	if flag then
		self._introSound.TimePosition = 0
		self._backgroundSound.TimePosition = self._startPosition or 0

		if self._hasIntro then
			self._introSound:Play()
		else
			self._backgroundSound:Play()
		end
	elseif self._playing == 1 then
		self._introSound:Resume()
	else
		self._backgroundSound:Resume()
	end

	TweenService:Create(self._introSound, tweenInfo, { Volume = 0.6 }):Play()

	if flag and self._fadeInDuration then
		self._currentTween = MusicPlayback.fadeIn(self._backgroundSound, self._fadeInDuration)
		return
	end

	self._currentTween = TweenService:Create(self._backgroundSound, tweenInfo, { Volume = 0.6 })

	self._currentTween:Play()
end

function MusicController:Play(music, p: number?, flag: boolean?, p2: number?)
	if v4 and not v4.Has("MusicEnabled") or MusicController.Disabled then
		return
	end

	if self._currentThread then
		task.cancel(self._currentThread)
		self._currentThread = nil
	end

	local v6 = p and tick() + p or 0

	self._currentThread = task.spawn(function()
		local v7 = self._playing ~= 0
		self:Stop(false)

		if music == "" then
			return
		end

		if not flag and v7 then
			TimescaleUtilities.Wait(0.5)
		end

		if self._currentTween then
			self._currentTween:Cancel()
			self._currentTween = nil
		end

		local v8 = typeof(music) == "number" and { Music = music } or MusicController.Tracks[music]

		if not v8 then
			warn(`Track "{music or "nil"}" is not valid`)
			return
		end

		if not v8.Music then
			warn(`Track "{music}" must have main music loop`)
			return
		end

		self.Track = typeof(music) == "string" and music or ""
		self._hasIntro = v8.Intro ~= nil
		self._startPosition = v8.StartPosition or 0
		self._fadeInDuration = v8.FadeIn

		if v8.Intro then
			self._introSound.SoundId = `rbxassetid://{v8.Intro}`
			self._hasIntro = true
		end

		self._backgroundSound.SoundId = `rbxassetid://{v8.Music}`
		self._playing = v8.Intro and 1 or 2

		if v8.FadeIn or (v8.LoopPoint or v8.StartPosition) and not v8.LoopEnd then
			while not self._backgroundSound.IsLoaded do
				task.wait()
			end
		elseif v8.Intro then
			local total = 0

			while not self._backgroundSound.IsLoaded and total < 5 do
				total += task.wait()
			end
		end

		MusicPlayback.configure(self._backgroundSound, v8)

		if not flag then
			self._backgroundSound.Volume = 0
		end

		local flag2 = true
		local flag3

		for _, v9 in v3 do
			if v9 == self then
				flag3 = true
				flag2 = false
				break
			elseif v9._playing > v2.Stopped then
				flag3 = false
				flag2 = false
				break
			end
		end

		if flag2 then
			flag3 = false
		end

		if flag3 then
			toggleNextPlayer(self, true)

			local timePosition = v6 > 0 and tick() - v6 or 0

			if v8.Intro then
				self._introSound:Play()
				self._introSound.TimePosition = timePosition
			else
				self._backgroundSound.TimePosition = self._startPosition + timePosition
				self._backgroundSound:Play()
			end

			if not flag then
				self._currentTween = MusicPlayback.fadeIn(self._backgroundSound, p2 or v8.FadeIn or 0.5)
			end
		end
	end)
end

function MusicController:Stop(flag: boolean?, p: number?)
	if self._playing == 0 then
		return
	end

	if self._currentThread then
		task.cancel(self._currentThread)
		self._currentThread = nil
	end

	self._playing = 0

	if self._hasIntro then
		self._introSound:Stop()
	end

	if self._currentTween then
		self._currentTween:Cancel()
		self._currentTween = nil
	end

	local currentTween

	if p then
		currentTween = MusicPlayback.fadeOut(self._backgroundSound, p)
	else
		currentTween = TweenService:Create(self._backgroundSound, TweenInfo.new(0.5), { Volume = 0 })
		currentTween:Play()
	end

	self._currentTween = currentTween

	currentTween.Completed:Connect(function()
		if self._currentTween ~= currentTween then
			return
		end

		self._backgroundSound:Stop()
	end)

	if flag ~= false then
		local flag2 = true
		local flag3

		for _, v6 in v3 do
			if v6 == self then
				flag3 = true
				flag2 = false
				break
			elseif v6._playing > v2.Stopped then
				flag3 = false
				flag2 = false
				break
			end
		end

		if flag2 then
			flag3 = false
		end

		if flag3 then
			toggleNextPlayer(self, false)
		end
	end
end

function MusicController.holdGlobal(p: number?)
	v5 += 1

	if v5 == 1 then
		local global = MusicController.Global

		if global._currentThread then
			task.cancel(global._currentThread)
			global._currentThread = nil
		end

		global:Stop(false, p)
	end

	local flag = false
	return function(p2: number?)
		if flag then
			return
		end

		flag = true
		v5 -= 1

		if v5 == 0 then
			MusicController.Global:Play(workspace.Music.Value, nil, nil, p2)
		end
	end
end

function MusicController.preloadTrack(p: string)
	local musicTrack = MusicTracks[p]

	if not musicTrack then
		return
	end

	AudioPreloader:queue({ musicTrack.Intro or musicTrack.Music, musicTrack.Music })
end

MusicController.init()
return MusicController