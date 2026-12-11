local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Effects = require(script.Effects)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local Sounds = require(script.Sounds)

local v = {
	HarshSun = { name = "Attack1", priority = Enum.AnimationPriority.Action, optional = true },
	SolarFlare = { name = "Attack2", priority = Enum.AnimationPriority.Action },
	HeatWave = { name = "Attack3", priority = Enum.AnimationPriority.Action },
	HeavenlyReinforcements = {
		name = "Attack4",
		priority = Enum.AnimationPriority.Action,
		optional = true,
		beat = 1.65
	},
	Death = { name = "Death", priority = Enum.AnimationPriority.Action4 }
}

local cframe = CFrame.new(0.13, 4, 0)

local v2 = {
	zone = "EchoOfGuiltZone",
	cast = "EchoOfGuiltCast",
	wave = "EchoOfGuiltWave",
	stuns = "EchoOfGuiltStuns"
}

local Animator = {}
Animator.__index = Animator

local function addEffect(p, p2) -- 6 equivalent calls inferred from this helper
	table.insert(p.effects, p2)
	return p2
end

local function addSound(p, p2, name: string, host, offset: number, p3: number)
	if p3 < offset then
		table.insert(p2.cues, { name = name, host = host, offset = offset })
		return nil
	end

	local v3 = Sounds.play(p._sounds, name, host, p3 - offset)

	if v3.Looping then
		table.insert(p2.loops, v3)
	end

	return v3
end

local function clipTiming(p: string, p2, p3: number, p4: number)
	local beat = v[p] and v[p].beat
	local windupTime = p2.windupTime

	if not (beat and beat < p3 and windupTime > 0 and windupTime < p2.duration) then
		local v3 = p3 / p2.duration
		return v3, p4 * v3
	end

	if p4 < windupTime then
		local v3 = beat / windupTime
		return v3, p4 * v3
	end

	local v3 = (p3 - beat) / (p2.duration - windupTime)
	return v3, beat + (p4 - windupTime) * v3
end

function Animator:_releaseEffect(object)
	self._fading[object] = true
	object:Release(function()
		self._fading[object] = nil
	end)
end

function Animator:_clearPresentation(p: string, immediate: boolean?)
	local v3 = self._presentation[p]

	if v3 then
		self._presentation[p] = nil
		v3.immediate = immediate
		v3.maid:Sweep()
	end
end

function Animator:_startAnimation(state)
	local animation = self._animations[state.snapshot.name]

	if not animation then
		return
	end

	local track = animation:Play(0.1)
	state.animation = animation
	state.track = track
	state.maid:Mark(function()
		animation:Stop(0.1)
	end)
end

function Animator:_receiveSnapshot(p: string, snapshot)
	if not self._presentationAlive then
		return
	end

	if not snapshot then
		self:_clearPresentation(p)
		return
	end

	if self._revisions[p] == snapshot.revision then
		return
	end

	self._revisions[p] = snapshot.revision
	self:_clearPresentation(p)
	local v3 = math.max(0, ServerTicks.getTime() - snapshot.startedAt)
	local v4

	if p == "wave" then
		v4 = snapshot.projectileDuration
	else
		v4 = snapshot.duration
	end

	if v4 and v4 <= v3 then
		return
	end

	local v5 = {
		snapshot = snapshot,
		maid = Maid.new(),
		effects = {},
		loops = {},
		cues = {}
	}

	v5.maid:Mark(function()
		for _, loop in v5.loops do
			Sounds.stop(self._sounds, loop)
		end

		for _, effect in v5.effects do
			if v5.immediate then
				effect:Destroy()
			else
				self:_releaseEffect(effect)
			end
		end
	end)
	self._presentation[p] = v5

	if p == "zone" then
		local v6 = addSound(
			self,
			v5,
			"HarshSunLoop",
			addEffect(v5, Effects.zone(snapshot, v3)).Container.SpotlightFloor, -- inferred equivalent call
			0,
			v3
		)

		if v6 then
			local volume = v6.Volume

			if v3 < 1 then
				v6.Volume = volume * v3 / 1
				v5.maid:Mark(Sounds.fade(v6, volume, 1 - v3, 0))
			end

			if snapshot.duration then
				local v7 = math.min(1, snapshot.duration - v3)
				v5.maid:Mark(Sounds.fade(v6, 0, v7, snapshot.duration - v3 - v7))
			end
		end
	elseif p == "stuns" then
		for _, target in snapshot.targets do
			addEffect(v5, Effects.stun(snapshot, target, v3)) -- inferred equivalent call
		end
	elseif p == "cast" then
		if snapshot.name == "Death" then
			self:_clearPresentation("zone")
			self:_clearPresentation("wave")
			self:_clearPresentation("stuns")
		end

		self:_startAnimation(v5)

		if
			snapshot.targets
			and snapshot.targets[1]
			and (snapshot.name == "SolarFlare" or snapshot.name == "HarshSun")
		then
			self:Face(snapshot.targets[1])

			self._forcePositionChanged = true
		end

		if snapshot.name == "HarshSun" then
			addSound(self, v5, "HarshSunIntro", self.PrimaryPart, 0, v3)
		elseif snapshot.name == "SolarFlare" then
			addSound(self, v5, "SolarFlare", self.PrimaryPart, snapshot.damageDelay, v3)
		elseif snapshot.name == "HeatWave" then
			addSound(self, v5, "HeatWaveSlam", self.PrimaryPart, snapshot.windupTime, v3)
		elseif snapshot.name == "HeavenlyReinforcements" then
			local spawnPositions = {}

			for _, spawnPosition in snapshot.spawnPositions do
				if table.find(spawnPositions, spawnPosition) then
					continue
				end

				table.insert(spawnPositions, spawnPosition)
				addEffect(v5, Effects.portal(snapshot, spawnPosition, v3)) -- inferred equivalent call
			end

			local DEF_Axe = self.Model:FindFirstChild("DEF_Axe", true)

			if DEF_Axe and DEF_Axe:IsA("Bone") then
				addEffect(v5, Effects.glint(snapshot, DEF_Axe, cframe, v3)) -- inferred equivalent call
			end

			local windupTime = snapshot.windupTime
			local v6 = v3 < windupTime and addSound(self, v5, "Reinforcements", self.PrimaryPart, 0, v3)

			if v6 then
				local v7 = math.min(0.35, windupTime - v3)
				Sounds.fade(v6, 0, v7, windupTime - v3 - v7)
			end

			addSound(self, v5, "ReinforcementsTransient", self.PrimaryPart, windupTime, v3)
		end
	end

	self:_stepPresentation()
end

local function beamSource(model)
	local emitter = model:FindFirstChild("EMITTER", true)

	if not (emitter and emitter:IsA("Attachment")) then
		return nil
	end

	local parent = emitter.Parent
	local v3

	if parent and parent:IsA("Bone") then
		v3 = parent.TransformedWorldCFrame * emitter.CFrame
	else
		v3 = emitter.WorldCFrame
	end

	return (v3 * CFrame.new(0, 0, -1)).Position
end

function Animator:_stepPresentation()
	if not self._presentationAlive then
		return
	end

	local time = ServerTicks.getTime()
	local timeScale = GameState.TimeScale

	for k, v3 in self._presentation do
		local snapshot = v3.snapshot
		local v4 = math.max(0, time - snapshot.startedAt)
		local v5

		if k == "wave" then
			v5 = snapshot.projectileDuration
		else
			v5 = snapshot.duration
		end

		if v5 and v5 <= v4 then
			self:_clearPresentation(k)
		else
			if v3.track and v3.track.Length > 0 then
				local name = snapshot.name
				local length = v3.track.Length
				local beat = v[name] and v[name].beat
				local windupTime = snapshot.windupTime
				local clipSpeed, timePosition

				if beat and beat < length and windupTime > 0 and windupTime < snapshot.duration then
					if v4 < windupTime then
						clipSpeed = beat / windupTime
						timePosition = v4 * clipSpeed
					else
						clipSpeed = (length - beat) / (snapshot.duration - windupTime)
						timePosition = beat + (v4 - windupTime) * clipSpeed
					end
				else
					clipSpeed = length / snapshot.duration
					timePosition = v4 * clipSpeed
				end

				if v3.clipSpeed ~= clipSpeed then
					v3.clipSpeed = clipSpeed
					v3.animation:AdjustSpeed(clipSpeed)
					v3.track.TimePosition = timePosition
				end
			end

			if k == "wave" then
				if not v3.wave then
					local path = GameState.Paths[self.PathTeam]

					local v6 = path and (path[tonumber(snapshot.pathName)] or path[snapshot.pathName])

					if v6 then
						v3.wave = addEffect(v3, Effects.wave(snapshot, v6, v4)) -- inferred equivalent call
						addSound(self, v3, "HeatWaveLoop", v3.wave.Container.PrimaryPart, 0, v4)
					end
				end

				if v3.wave then
					v3.wave:MoveWave(v4)
				end
			elseif k == "cast" and snapshot.name == "SolarFlare" and snapshot.damageDelay <= v4 then
				if not v3.beams then
					v3.beams = {}

					for k2, target in snapshot.targets do
						local beams = v3.beams
						table.insert(
							beams,
							addEffect(v3, Effects.beam(snapshot, target, v4 - snapshot.damageDelay, k2 == 1)) -- inferred equivalent call
						)
					end
				end

				local v6 = beamSource(self.Model)

				if v6 then
					for _, beam in v3.beams do
						beam.Place(v6)
					end
				end
			end

			for _, effect in v3.effects do
				effect:Step(time, timeScale)
			end

			for i = #v3.cues, 1, -1 do
				local cue = v3.cues[i]

				if not (cue.offset <= v4) then
					continue
				end

				table.remove(v3.cues, i)
				addSound(self, v3, cue.name, cue.host, cue.offset, v4)
			end
		end
	end
end

function Animator:Initialize()
	self._presentationAlive = true
	self._presentation = {}
	self._fading = {}
	self._revisions = {}
	self._animations = {}
	self._sounds = {}
	self._residentAudio = Sounds.warm(self.Model)

	for k, v3 in v do
		local child = self.Model.Animations:FindFirstChild(v3.name)

		if child then
			local v4 = Animation.new({
				Track = child,
				Target = self.AnimationAnimator,
				Entity = self,
				IgnorePriority = true,
				Preload = true,
				Properties = { Looped = false, Priority = v3.priority }
			})

			self._animations[k] = v4
		elseif not v3.optional then
			error(`Echo of Guilt model is missing animation "{v3.name}"`)
		end
	end

	function self.StepAnimations()
		self:_stepPresentation()
	end
	local function cleanup()
		if not self._presentationAlive then
			return
		end

		self._presentationAlive = false
		self.StepAnimations = nil

		for k in self._sounds do
			Sounds.stop(self._sounds, k)
		end

		for k in self._presentation do
			self:_clearPresentation(k, true)
		end

		for k in self._fading do
			k:Destroy()
		end

		table.clear(self._fading)

		for _, v3 in self._residentAudio do
			v3:Destroy()
		end

		for _, animation in self._animations do
			animation:Stop(0)

			if animation.Controller then
				animation.Controller:Destroy()
			end
		end
	end
	self.Maid:Mark(cleanup)
	self.Maid:Mark(self.OnDestroy:Connect(cleanup))

	for k, v3 in v2 do
		self.Maid:Mark(self.Replicator:GetStateChangedSignal(v3):Connect(function(p)
			self:_receiveSnapshot(k, p)
		end))
	end

	for k, v3 in v2 do
		self:_receiveSnapshot(k, self.Replicator:Get(v3))
	end
end

return Animator