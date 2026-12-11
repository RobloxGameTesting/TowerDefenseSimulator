local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local SpatialAudio = require(ReplicatedStorage.Shared.Modules.SpatialAudio)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)

local isClient = RunService:IsClient()

local AudioUtil = {}

local v = SpatialAudio.speaker()

local v2 = {
	voice = function()
		return SpatialAudio.voice()
	end,
	speaker = function()
		return SpatialAudio.speaker()
	end,
	ambient = function()
		return SpatialAudio.ambient()
	end,
	music = function()
		return SpatialAudio.music()
	end,
	close = function()
		local voice = SpatialAudio.voice(5, 55)
		return {
			distanceAttenuation = voice.distanceAttenuation,
			angleAttenuation = voice.angleAttenuation
		}
	end,
	closeDirectional = function()
		return {
			distanceAttenuation = SpatialAudio.voice(5, 55).distanceAttenuation,
			angleAttenuation = SpatialAudio.cone(80, 1, 0.35)
		}
	end
}

function AudioUtil.setDefaultSpatialProfile(p)
	assert(type(p) == "table", "Profile must be a table")
	v = p
end

local v3 = {}
local v4 = {}
local instances = {}
local v5 = {}
local v6 = Signal.new()
local v7 = {}
local v8 = {}

local function resetAudioPlayer(instance)
	if instance.IsPlaying then
		instance:Stop()
	end

	instance.Volume = 1
	instance.PlaybackSpeed = 1
	instance.Looping = false
	instance.LoopRegion = NumberRange.new(0, 60000)
	instance.PlaybackRegion = NumberRange.new(0, 60000)
	instance.TimePosition = 0
	instance.Asset = ""
	instance:SetAttribute("TimeScaleEnabled", nil)
	v8[instance] = nil
end

local function createOrGetEffect(parent, className: string)
	local firstChildOfClass = parent:FindFirstChildOfClass(className)

	if firstChildOfClass then
		return firstChildOfClass
	end

	local instance = Instance.new(className)
	instance.Parent = parent

	local audioPlayerWire = parent:FindFirstChild("AudioPlayerWire")
	local targetInstance

	if audioPlayerWire and audioPlayerWire:IsA("Wire") then
		targetInstance = audioPlayerWire.TargetInstance
		audioPlayerWire.TargetInstance = instance
	end

	if not targetInstance then
		return instance
	end

	local wire = Instance.new("Wire")
	wire.Name = className .. "_OutWire"
	wire.SourceInstance = instance
	wire.TargetInstance = targetInstance
	wire.Parent = instance

	return instance
end

local v9 = nil
local v10 = false

local function soundAnchor(sound)
	if sound:IsA("Sound") then
		return sound.Parent
	end

	for _, wire in sound:GetChildren() do
		if not wire:IsA("Wire") then
			continue
		end

		local targetInstance = wire.TargetInstance

		if targetInstance and targetInstance:IsA("AudioEmitter") then
			return targetInstance.Parent
		end
	end

	return nil
end

local function refreshFieldScale(instance)
	local v11

	if instance.Parent == nil then
		v11 = false
	else
		v11 = instance:GetAttribute("TimeScaleEnabled") == true
	end

	if not v11 and v8[instance] == nil then
		return
	end

	local v12 = not v11 and 1 or TimeField.scaleFor(soundAnchor(instance))

	if v12 == 1 then
		v12 = nil
	end

	if v12 == v8[instance] then
		return
	end

	v8[instance] = v12

	if v11 then
		local playbackSpeed = (instance:GetAttribute("PlaybackSpeed") or v7[instance]) * (v9.TimeScale or 1)

		if v12 then
			playbackSpeed *= v12
		end

		instance.PlaybackSpeed = playbackSpeed
	end
end

local function refreshFieldScales()
	for k in v7 do
		refreshFieldScale(k)
	end
end

function AudioUtil:bindTimeScale(p: number?)
	if self:HasTag("TimeScaled") then
		if v7[self] then
			v8[self] = nil

			if TimeField.hasFields() then
				refreshFieldScale(self)
			end
		end
	else
		local success, result = pcall(function()
			local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
			return require(ReplicatedStorage2.Shared.Modules.GameState)
		end)

		if not (success and result and result.Replicator and result.Replicator.GetStateChangedSignal) then
			return
		end

		local timeScale = result.TimeScale or 1

		if not p then
			local playbackSpeed = self.PlaybackSpeed
			local v11

			if timeScale == 0 then
				v11 = 1
			else
				v11 = timeScale or 1
			end

			p = playbackSpeed / v11
		end

		local function checkIfBound(instance): boolean -- 2 equivalent calls inferred from this helper
			return instance:GetAttribute("TimeScaleEnabled") == true
		end

		local connection = result.Replicator:GetStateChangedSignal("TimeScale"):Connect(function(value)
			if self.Parent and checkIfBound(self) then -- inferred equivalent call
				local playbackSpeed = (self:GetAttribute("PlaybackSpeed") or p) * (value or 1)
				local v11 = v8[self]

				if v11 then
					playbackSpeed *= v11
				end

				self.PlaybackSpeed = playbackSpeed
			end
		end)

		local playbackSpeedChangedConnection = self:GetAttributeChangedSignal("PlaybackSpeed"):Connect(function()
			if self.Parent and checkIfBound(self) then -- inferred equivalent call
				local timeScale2 = result.TimeScale or 1
				local playbackSpeed = self:GetAttribute("PlaybackSpeed") or p
				local v11 = v8[self]
				local playbackSpeed2

				if v11 then
					playbackSpeed2 = playbackSpeed * timeScale2 * v11
				else
					playbackSpeed2 = playbackSpeed * timeScale2
				end

				self.PlaybackSpeed = playbackSpeed2
			end
		end)

		self.Destroying:Once(function()
			if connection.Connected then
				connection:Disconnect()
			end

			if playbackSpeedChangedConnection.Connected then
				playbackSpeedChangedConnection:Disconnect()
			end

			v7[self] = nil
			v8[self] = nil
		end)

		self:AddTag("TimeScaled")

		if isClient then
			v7[self] = p
			v9 = result

			if not v10 then
				v10 = true
				TimeField.onRefresh(refreshFieldScales)
			end

			if TimeField.hasFields() then
				refreshFieldScale(self)
			end
		end
	end
end

local function getMaxCurveDistance(distanceAttenuation)
	if not distanceAttenuation then
		return nil
	end

	local v11 = nil

	for k, _ in distanceAttenuation do
		if type(k) == "number" and (not v11 or v11 < k) then
			v11 = k
		end
	end

	return v11
end

local function ensureSoundGroup(name: string)
	local soundGroup = AudioUtil.getSoundGroup(name)

	if soundGroup then
		return soundGroup
	end

	local audioDeviceOutput = AudioUtil.createAudioDeviceOutput()
	local audioFader = Instance.new("AudioFader")
	audioFader.Name = name
	audioFader.Volume = name == "master" and 1 or 0
	audioFader.Bypass = false
	audioFader.Parent = SoundService
	v3[name] = audioFader

	if not AudioUtil.getAudioListener(name) then
		local audioListener = Instance.new("AudioListener")
		audioListener.Name = name .. "AudioListener"
		audioListener.AudioInteractionGroup = name == "master" and "" or name
		audioListener.Parent = workspace.CurrentCamera

		local wire = Instance.new("Wire")
		wire.Name = name .. "_ListenerWire"
		wire.SourceInstance = audioListener
		wire.TargetInstance = audioFader
		wire.Parent = audioListener

		v5[name] = audioListener
	end

	local wire = Instance.new("Wire")
	wire.Name = name .. "_RouteWire"
	wire.SourceInstance = audioFader
	wire.TargetInstance = audioDeviceOutput
	wire.Parent = audioFader

	return audioFader
end

local function cleanupAudioPlayer(instance)
	if table.find(instances, instance) then
		return
	end

	for _, wire in instance:GetChildren() do
		if wire:IsA("Wire") and wire.TargetInstance and wire.TargetInstance:IsA("AudioEmitter") then
			local parent = wire.TargetInstance.Parent

			if parent and parent.Name == "TempSoundAnchor" then
				pcall(function()
					parent:Destroy()
				end)
			end

			wire.TargetInstance = nil
		end

		wire:Destroy()
	end

	local index = table.find(v4, instance)

	if index then
		table.remove(v4, index)
	end

	if not table.find(instances, instance) and #instances + #v4 < 128 and instance.Parent ~= nil then
		resetAudioPlayer(instance)
		instance.Asset = ""

		if pcall(function()
			instance.Parent = SoundService
		end) then
			table.insert(instances, instance)
			return
		end
	end

	if instance.Parent ~= nil then
		pcall(function()
			instance:Destroy()
		end)
	end
end
AudioUtil.cleanupAudioPlayer = cleanupAudioPlayer

function AudioUtil.createAudioDeviceOutput()
	assert(RunService:IsClient(), "createAudioDeviceOutput can only be called on the client")

	local audioDeviceOutput = SoundService:FindFirstChildOfClass("AudioDeviceOutput")
		or Instance.new("AudioDeviceOutput")

	audioDeviceOutput.Player = Players.LocalPlayer
	audioDeviceOutput.Parent = SoundService

	return audioDeviceOutput
end

function AudioUtil.getSoundGroup(childName: string)
	local soundGroup = v3[childName]

	if not soundGroup then
		local audioFader = SoundService:FindFirstChild(childName, true)

		if audioFader and audioFader:IsA("AudioFader") then
			soundGroup = audioFader
		end
	end

	if not v3[childName] and soundGroup then
		v3[childName] = soundGroup
	end

	return soundGroup
end

function AudioUtil.getAudioListener(childName: string)
	assert(RunService:IsClient(), "getAudioListener can only be called on the client")

	local audioListener = v5[childName] or workspace.CurrentCamera:FindFirstChild(childName, true)

	if not v5[childName] and audioListener then
		v5[childName] = audioListener
	end

	return audioListener
end

function AudioUtil.createSoundGroupLink(parent, name: string, p)
	local v11 = AudioUtil.getSoundGroup(name)

	if not v11 then
		v11 = Instance.new("AudioFader")
		v11.Name = name
		v11.Volume = 1
		v11.Bypass = false
		v11.Parent = p or SoundService

		v3[name] = v11
	end

	local v12 = AudioUtil.getAudioListener(name)

	if not v12 then
		v12 = Instance.new("AudioListener")
		v12.Name = name .. "AudioListener"
		v12.AudioInteractionGroup = name == "master" and "" or name

		v12.Parent = workspace.CurrentCamera

		local wire = Instance.new("Wire")
		wire.Name = name
		wire.SourceInstance = v12
		wire.TargetInstance = v11
		wire.Parent = v12

		v5[name] = v12
	end

	local wire = Instance.new("Wire")
	wire.Name = name
	wire.SourceInstance = v11
	wire.TargetInstance = p or parent

	wire.Parent = parent

	return v11, v12
end

local function getOrCreateAudioPlayerWire(instance, targetInstance, value: string?)
	for _, wire in instance:GetChildren() do
		if wire:IsA("Wire") and wire.TargetInstance == targetInstance then
			return wire
		end
	end

	local wire = Instance.new("Wire")
	wire.Name = value or "AudioPlayerWire"
	wire.SourceInstance = instance
	wire.TargetInstance = targetInstance

	if targetInstance.Parent then
		local ancestryChangedConnection = nil
		ancestryChangedConnection = targetInstance.AncestryChanged:Connect(function(_, parent)
			if not parent then
				ancestryChangedConnection:Disconnect()

				if wire.Parent == instance then
					cleanupAudioPlayer(instance)
				end
			end
		end)
		wire.Destroying:Once(function()
			ancestryChangedConnection:Disconnect()
		end)
	end

	wire.Parent = instance

	return wire
end

local function acquirePlayer(p: number)
	if #instances > 0 then
		local v11 = table.remove(instances)

		if v11 and v11.Parent ~= nil then
			resetAudioPlayer(v11)
			v11.Asset = `rbxassetid://{p}`
			return v11
		end
	end

	local audioPlayer = Instance.new("AudioPlayer")
	audioPlayer.Asset = `rbxassetid://{p}`
	audioPlayer.Parent = SoundService
	audioPlayer.Destroying:Once(function()
		local index = table.find(v4, audioPlayer)

		if index then
			table.remove(v4, index)
		end
	end)
	return audioPlayer
end

function AudioUtil.createSound(p: number, value: string?)
	local soundGroup = ensureSoundGroup(value or "master")
	local sound = acquirePlayer(p)
	table.insert(v4, sound)
	getOrCreateAudioPlayerWire(sound, soundGroup, "AudioPlayerWire")
	return sound
end

local function applySpatialParams(object, parent, value: string?, p)
	local v11 = not p and value == "sfx" and { preset = "close" } or p

	if v11 then
		if v11.preset and v2[v11.preset] then
			local v12 = v2[v11.preset]()

			if not v11.angleAttenuation and v12.angleAttenuation then
				object:SetAngleAttenuation(v12.angleAttenuation)
			end

			if not v11.distanceAttenuation and v12.distanceAttenuation then
				object:SetDistanceAttenuation(v12.distanceAttenuation)
				local maxCurveDistance = getMaxCurveDistance(v12.distanceAttenuation)

				if maxCurveDistance then
					parent:SetAttribute("AudioMaxDistance", maxCurveDistance)
				end
			end
		end

		if v11.angleAttenuation then
			object:SetAngleAttenuation(v11.angleAttenuation)
		end

		if v11.distanceAttenuation then
			object:SetDistanceAttenuation(v11.distanceAttenuation)
			local maxCurveDistance = getMaxCurveDistance(v11.distanceAttenuation)

			if maxCurveDistance then
				parent:SetAttribute("AudioMaxDistance", maxCurveDistance)
			end
		end
	else
		if v.angleAttenuation then
			object:SetAngleAttenuation(v.angleAttenuation)
		end

		if v.distanceAttenuation then
			object:SetDistanceAttenuation(v.distanceAttenuation)
			local maxCurveDistance = getMaxCurveDistance(v.distanceAttenuation)

			if maxCurveDistance then
				parent:SetAttribute("AudioMaxDistance", maxCurveDistance)
			end
		end
	end
end

function AudioUtil.createSpatialSound(p: number, parent, value: string?, p2)
	local spatialSound

	if p2 and p2.audioPlayer then
		spatialSound = p2.audioPlayer

		if not table.find(v4, spatialSound) then
			table.insert(v4, spatialSound)
		end

		spatialSound.Asset = `rbxassetid://{p}`
	else
		spatialSound = acquirePlayer(p)
		table.insert(v4, spatialSound)
	end

	spatialSound:SetAttribute("_createdAt", os.clock())

	local formatted = `AudioEmitter_{value or "master"}`
	local v11 = parent:FindFirstChild(formatted)

	if not v11 then
		v11 = Instance.new("AudioEmitter")
		v11.Name = formatted
		v11.AudioInteractionGroup = value == "master" and "" or value or ""

		v11.Parent = parent
	end

	applySpatialParams(v11, parent, value, p2)

	getOrCreateAudioPlayerWire(spatialSound, v11, "Wire_" .. (parent.Name or "Emitter") .. "_" .. tostring(v11))

	return spatialSound
end

function AudioUtil.addSpatialEmitter(p, parent, value: string?, p2)
	local formatted = `AudioEmitter_{value or "master"}`
	local v11 = parent:FindFirstChild(formatted)

	if not v11 then
		v11 = Instance.new("AudioEmitter")
		v11.Name = formatted
		v11.AudioInteractionGroup = value == "master" and "" or value or ""

		v11.Parent = parent
	end

	applySpatialParams(v11, parent, value, p2)

	getOrCreateAudioPlayerWire(p, v11, "SpatialWire_" .. tostring(v11):sub(-8))

	return v11
end

function AudioUtil:playSound(options)
	local v11 = options or {}

	if v11.volume ~= nil then
		self.Volume = v11.volume
	end

	if v11.playbackSpeed then
		self.PlaybackSpeed = v11.playbackSpeed
	end

	if v11.looped ~= nil then
		self.Looping = v11.looped
	end

	if v11.loopRegion then
		self.LoopRegion = NumberRange.new(v11.loopRegion.start or 0, v11.loopRegion.finish or 60000)
	end

	if v11.playbackRegion then
		self.PlaybackRegion = NumberRange.new(v11.playbackRegion.start or 0, v11.playbackRegion.finish or 60000)

		self.TimePosition = v11.playbackRegion.start or 0
	end

	if v11.echo then
		AudioUtil.addEchoEffect(self, v11.echo)
	end

	if v11.reverb then
		AudioUtil.addReverbEffect(self, v11.reverb)
	end

	if v11.equalizer then
		AudioUtil.addEqualizerEffect(self, v11.equalizer)
	end

	if v11.distortion then
		AudioUtil.addDistortionEffect(self, v11.distortion)
	end

	if v11.pitchShift then
		AudioUtil.addPitchShiftEffect(self, v11.pitchShift)
	end

	if v11.tremolo then
		AudioUtil.addTremoloEffect(self, v11.tremolo)
	end

	if v11.compressor then
		AudioUtil.addCompressorEffect(self, v11.compressor)
	end

	if v11.chorus then
		AudioUtil.addChorusEffect(self, v11.chorus)
	end

	if v11.flange then
		AudioUtil.addFlangeEffect(self, v11.flange)
	end

	self:Play()
end

function AudioUtil.connect(callback)
	local connection = v6:Connect(callback)

	return function()
		if connection.Connected then
			connection:Disconnect()
		end
	end
end

function AudioUtil.playSoundOneShot(p: number, p2: string?, p3)
	local sound = AudioUtil.createSound(p, p2)
	AudioUtil.playSound(sound, p3)

	sound.Ended:Once(function()
		cleanupAudioPlayer(sound)
	end)
	return sound
end

function AudioUtil.playSpatialSoundOneShot(p: number, position, p2: string?, p3)
	local tempSoundAnchor

	if typeof(position) == "Vector3" then
		tempSoundAnchor = Instance.new("Attachment")
		tempSoundAnchor.Name = "TempSoundAnchor"
		tempSoundAnchor.WorldCFrame = CFrame.new(position)
		tempSoundAnchor.Parent = workspace.Terrain
	else
		tempSoundAnchor = position
	end

	local spatial = p3 and p3.spatial

	local v11 = p2 == "sfx" and not spatial and { preset = "close" } or spatial

	local spatialSound = AudioUtil.createSpatialSound(p, tempSoundAnchor, p2, v11)

	AudioUtil.playSound(spatialSound, p3)

	spatialSound.Ended:Once(function()
		cleanupAudioPlayer(spatialSound)

		if typeof(position) == "Vector3" then
			tempSoundAnchor:Destroy()
		end
	end)

	return spatialSound
end

function AudioUtil.addEchoEffect(parent, options)
	local v11 = options or {}

	local v12 = createOrGetEffect(parent, "EchoSoundEffect")

	v12.Delay = v11.delay or 0.5
	v12.Feedback = v11.feedback or 0.5
	v12.WetLevel = v11.wetLevel or 0.5

	return v12
end

function AudioUtil.addReverbEffect(parent, options)
	local v11 = options or {}

	local v12 = createOrGetEffect(parent, "ReverbSoundEffect")

	v12.DecayTime = v11.decay or 1.5
	v12.Density = v11.density or 1
	v12.Diffusion = v11.diffusion or 1
	v12.WetLevel = v11.wetLevel or 0.5

	return v12
end

function AudioUtil.addEqualizerEffect(parent, options)
	local v11 = options or {}

	local v12 = createOrGetEffect(parent, "EqualizerSoundEffect")

	v12.HighGain = v11.highGain or 0
	v12.MidGain = v11.midGain or 0
	v12.LowGain = v11.lowGain or 0

	return v12
end

function AudioUtil.addDistortionEffect(parent, options)
	local v11 = createOrGetEffect(parent, "DistortionSoundEffect")
	v11.Level = (options or {}).level or 0.5

	return v11
end

function AudioUtil.addPitchShiftEffect(parent, options)
	local v11 = createOrGetEffect(parent, "PitchShiftSoundEffect")
	v11.Octave = (options or {}).octave or 1

	return v11
end

function AudioUtil.addTremoloEffect(parent, options)
	local v11 = options or {}

	local v12 = createOrGetEffect(parent, "TremoloSoundEffect")

	v12.Depth = v11.depth or 1
	v12.Frequency = v11.frequency or 5
	v12.Duty = v11.duty or 0.5

	return v12
end

function AudioUtil.addCompressorEffect(parent, options)
	local v11 = options or {}

	local v12 = createOrGetEffect(parent, "CompressorSoundEffect")

	v12.Threshold = v11.threshold or -20
	v12.Ratio = v11.ratio or 4
	v12.Attack = v11.attack or 0.1
	v12.Release = v11.release or 0.3

	return v12
end

function AudioUtil.addChorusEffect(parent, options)
	local v11 = options or {}

	local v12 = createOrGetEffect(parent, "ChorusSoundEffect")

	v12.Depth = v11.depth or 0.15
	v12.Mix = v11.mix or 0.5
	v12.Rate = v11.rate or 0.5

	return v12
end

function AudioUtil.addFlangeEffect(parent, options)
	local v11 = options or {}

	local v12 = createOrGetEffect(parent, "FlangeSoundEffect")

	v12.Depth = v11.depth or 0.45
	v12.Mix = v11.mix or 0.5
	v12.Rate = v11.rate or 0.5

	return v12
end

AudioUtil.cleanupAudioPlayer = cleanupAudioPlayer

return AudioUtil