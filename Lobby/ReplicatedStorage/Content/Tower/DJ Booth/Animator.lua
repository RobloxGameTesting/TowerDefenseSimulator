local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local AudioUtil = require(ReplicatedStorage.Shared.Modules.AudioUtil)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local MusicController = require(ReplicatedStorage.Client.Controllers.Shared.MusicController)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimeField = require(ReplicatedStorage.Shared.Modules.TimeField)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)

local v = { "rbxassetid://121261216766724", "rbxassetid://106357720266978" }

local v2 = {
	["Purple"] = Color3.fromRGB(216, 154, 255),
	Red = Color3.fromRGB(255, 96, 96),
	Green = Color3.fromRGB(105, 255, 88)
}

local Animator = {}
Animator.__index = Animator

local function emitParticles(folder)
	for _, emitter in ipairs(folder:GetDescendants()) do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local emitCount = emitter:GetAttribute("EmitCount") or 1
		local emitDelay = emitter:GetAttribute("EmitDelay") or 0
		local timeScale = emitter:GetAttribute("TimeScale")

		if not timeScale then
			emitter:SetAttribute("TimeScale", emitter.TimeScale)
			timeScale = emitter.TimeScale
		end

		TimescaleUtilities.Delay(emitDelay, function()
			emitter.TimeScale = timeScale * GameState.TimeScale
			emitter:Emit(emitCount)
		end)
	end
end

local function toggleParticles(folder, enabled: boolean)
	for _, emitter in ipairs(folder:GetDescendants()) do
		local timeScale = GameState.TimeScale

		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local timeScale2 = emitter:GetAttribute("TimeScale")

		if not timeScale2 then
			emitter:SetAttribute("TimeScale", emitter.TimeScale)
			timeScale2 = emitter.TimeScale
		end

		emitter.TimeScale = timeScale2 * timeScale
		emitter.Enabled = enabled
	end
end

local function getMappedBins(audioAnalyzer, _, p: number)
	local spectrum = audioAnalyzer:GetSpectrum()

	if spectrum and #spectrum ~= 0 then
		local result = {}

		for i = 1, p do
			local pow = Math.pow(#spectrum, i / p)
			local max = Math.max(1, Math.floor(pow))
			local min = Math.min(#spectrum, Math.ceil(pow))
			local v3 = pow - Math.floor(pow)
			local lerped = Math.lerp(spectrum[max], spectrum[min], v3)
			local v4 = Math.sqrt(lerped) * 2
			local clamped = Math.clamp(v4, 0, 10)

			result[i] = Math.pow(clamped, 2 / 3)
		end

		return result
	else
		local result = {}

		for _ = 1, p do
			table.insert(result, 0)
		end

		return result
	end
end

function Animator:_handleAudio()
	self.Maid:Mark(RunService.Heartbeat:Connect(function()
		local magnitude = (workspace.CurrentCamera.CFrame.Position - self.Model.PrimaryPart.Position).Magnitude

		if magnitude < self:_getRange() + 5 then
			MusicController.dJVolume = Math.clamp(
				Math.map(magnitude, self:_getRange() / 4, self:_getRange(), 1, 0),
				0,
				1
			) * SoundService.DJ.Volume
		end

		self._audioPlayer.Volume = Math.clamp((1 + self._extraVolume) * SoundService.DJ.Volume, 0, 1.2)
	end))
end

function Animator:_getRange()
	return self.Replicator:Get("Range")
end

function Animator:_updateSoundRange()
	self._audioEmitter:SetDistanceAttenuation({
		[self:_getRange()] = 1,
		[self:_getRange() + 10] = 0.1,
		[self:_getRange() + 30] = 0
	})
end

function Animator:Initialize()
	self._extraVolume = 0

	self._audioPlayer = self.Model.PrimaryPart:WaitForChild("AudioPlayer", 1)

	self._audioListener = Instance.new("AudioListener")
	self._audioListener.Parent = workspace.CurrentCamera

	self._deviceOutput = Instance.new("AudioDeviceOutput")
	self._deviceOutput.Parent = self._audioListener

	self._audioEmitter = Instance.new("AudioEmitter")
	self._audioEmitter.Parent = self.Model.PrimaryPart

	self._audioEmitterWire = Instance.new("Wire")
	self._audioEmitterWire.Name = "AudioEmitterWire"
	self._audioEmitterWire.SourceInstance = self._audioListener
	self._audioEmitterWire.TargetInstance = self._deviceOutput
	self._audioEmitterWire.Parent = self._audioEmitter

	self._audioAnalyzer = Instance.new("AudioAnalyzer")
	self._audioAnalyzer.Parent = self._audioPlayer

	self.Maid:Mark(self._audioListener)

	self.Maid:Mark(self.OnDestroy:Connect(function()
		MusicController.dJVolume = 0
	end))

	self.Replicator:GetStateChangedSignal("Track"):Connect(function()
		self._extraVolume = -1
		Create("Sound", {
			SoundId = v[Math.random(1, #v)],
			Volume = 0.6 * SoundService.DJ.Volume,
			SoundGroup = SoundService.Towers,
			Parent = self.Model.PrimaryPart
		}):Play()
		TimescaleUtilities.Delay(1 / TimeField.scaleFor(self.Model), function()
			self._extraVolume = 0
		end)
	end)

	local analyzeWire = Instance.new("Wire")
	analyzeWire.Name = "AnalyzeWire"
	analyzeWire.Parent = self._audioPlayer
	analyzeWire.SourceInstance = self._audioPlayer
	analyzeWire.TargetInstance = self._audioAnalyzer

	local wire = Instance.new("Wire")
	wire.SourceInstance = self._audioPlayer
	wire.TargetInstance = self._audioEmitter
	wire.Parent = self._audioPlayer
	self._audioPlayer:SetAttribute("TimeScaleEnabled", true)
	self._audioPlayer:SetAttribute("PlaybackSpeed", 1)
	self._audioPlayer.PlaybackSpeed = GameState.TimeScale
	AudioUtil.bindTimeScale(self._audioPlayer, 1)

	local function bindSound(sound)
		if not sound:IsA("Sound") or sound:HasTag("TimeScaled") then
			return
		end

		local playbackSpeed = sound.PlaybackSpeed
		sound:SetAttribute("TimeScaleEnabled", true)
		sound:SetAttribute("PlaybackSpeed", playbackSpeed)
		sound.PlaybackSpeed = playbackSpeed * GameState.TimeScale
		AudioUtil.bindTimeScale(sound, playbackSpeed)
	end
	self.Maid:Mark(self.Model.PrimaryPart.ChildAdded:Connect(bindSound))

	for _, child in self.Model.PrimaryPart:GetChildren() do
		bindSound(child)
	end

	self._visualizers = {}
	self._binsCache = {}
	self._lastEmit = tick()

	local function getCurrentTrack() -- 1 equivalent call inferred from this helper
		return self.Replicator:Get("Track")
	end

	local function visualizerAdded(instance)
		local visualizerType = instance:GetAttribute("VisualizerType")

		if visualizerType then
			self._visualizers[instance] = { Type = visualizerType, Ref = instance }

			instance.Destroying:Connect(function()
				self._visualizers[instance] = nil
			end)

			if visualizerType == "Bars" then
				local bars = instance:FindFirstChild("Bars")

				if bars then
					for _, child in ipairs(bars:GetChildren()) do
						child:SetAttribute("Height", child.Size.Y)
						child.Color = v2.Purple
					end
				end
			end
		end

		for _, child in ipairs(instance:GetChildren()) do
			if not (child:IsA("Model") or child:IsA("BasePart") or child:IsA("Attachment")) then
				continue
			end

			visualizerAdded(child)
		end
	end

	local function updateBars(ref, p: number)
		local bars = ref:FindFirstChild("Bars")
		local primaryPart = ref.PrimaryPart

		if not bars then
			return
		end

		local v3 = (ref:GetAttribute("Sensitivity") or 0.5) * 10
		local children = bars:GetChildren()
		local v4 = self._binsCache[#children + 1]

		if not v4 then
			v4 = getMappedBins(self._audioAnalyzer, self._audioPlayer, #children + 1)
			self._binsCache[#children] = v4
		end

		local color = ref:GetAttribute("Color") or v2[getCurrentTrack()] -- inferred equivalent call
		local lerped = color:lerp(Color3.fromRGB(), 0.7)
		local lerped2 = color:lerp(Color3.new(1, 1, 1), 0.25)

		for _, child in ipairs(children) do
			local height = child:GetAttribute("Height")
			local clamped = Math.clamp(v4[tonumber(child.Name)] * 2, 0, 1)
			local v5 = height * clamped
			local lerped3 = Math.lerp(child.Size.Y, v5, p * v3)
			local child2 = primaryPart and primaryPart:FindFirstChild(child.Name)

			if child2 then
				child2.Transform = CFrame.new(0, -(height - lerped3) / 2, 0)
				child2:SetAttribute("Transform", child2.Transform)
			end

			child.Size = Vector3.new(child.Size.X, lerped3, child.Size.Z)

			local lerped4 = lerped:lerp(lerped2, Math.clamp(clamped, 0, 1))
			child.Color = child.Color:Lerp(lerped4, p * v3)
		end
	end

	local function updateParticles(ref, _: number)
		local peakLevel = self._audioAnalyzer.PeakLevel
		local activationLevel = ref:GetAttribute("ActivationLevel") or 0.5
		local lastUpdated = self._visualizers[ref].LastUpdated
		local cooldown = ref:GetAttribute("Cooldown")
		local level = ref:GetAttribute("Level") or 0

		if level and self:GetLevel() < level then
			return
		end

		if activationLevel <= peakLevel then
			if cooldown then
				if not lastUpdated or cooldown <= tick() - lastUpdated then
					emitParticles(ref)
					self._visualizers[ref].LastUpdated = tick()
				end
			else
				toggleParticles(ref, true)
				self._visualizers[ref].Enabled = true
			end
		elseif self._visualizers[ref].Enabled then
			toggleParticles(ref, false)
			self._visualizers[ref].Enabled = false
		end
	end

	local function handleVisualizers(p: number)
		for k, _ in pairs(self._binsCache) do
			self._binsCache[k] = getMappedBins(self._audioAnalyzer, self._audioPlayer, k)
		end

		for _, visualizer in pairs(self._visualizers) do
			if visualizer.Type == "Bars" then
				updateBars(visualizer.Ref, p)
			elseif visualizer.Type == "Particles" then
				updateParticles(visualizer.Ref, p)
			end
		end
	end

	self.Executables = {
		Voice = function(soundId: string, _: boolean)
			local create = Create("Sound", {
				Parent = self.Model.PrimaryPart,
				SoundId = soundId,
				Volume = 0.6,
				SoundGroup = SoundService.Towers
			})

			bindSound(create)
			create.Ended:Once(function()
				create:Destroy()
			end)
			create:Play()
		end,
		Cash = function(items, p: number)
			local playerByUserId = Players:GetPlayerByUserId(self.Model.Owner.Value)

			local humanoidRootPart = playerByUserId
				and playerByUserId.Character
				and playerByUserId.Character:FindFirstChild("HumanoidRootPart")

			if playerByUserId and humanoidRootPart and p > 0 then
				for _, item in items do
					local parent = Create("Attachment", {
						Position = item,
						Parent = workspace.Terrain
					})

					local create = Create("Sound", {
						SoundId = "rbxassetid://330274138",
						Volume = 1,
						PlaybackSpeed = Random.new():NextNumber(0.8, 1.2),
						Parent = parent
					})

					create:Play()
					TimescaleUtilities.CleanUp(parent, create.TimeLength)

					local v3 = humanoidRootPart.Position + Vector3.new(
						humanoidRootPart.Size.X / 2 * Random.new():NextNumber(-1, 1),
						humanoidRootPart.Size.Y / 2 * Random.new():NextNumber(-1, 1),
						humanoidRootPart.Size.Z / 2 * Random.new():NextNumber(-1, 1)
					)

					EffectsController.Cash(item, v3)
				end
			end
		end,
		CreateWave = function(position: Vector3, color: Color3, p: number, p2: number)
			local dropTheBeat = ReplicatedStorage.Assets.Effects.Misc.DropTheBeat

			if not dropTheBeat then
				return
			end

			local clone = dropTheBeat:Clone()
			clone.Parent = workspace.CurrentCamera
			position += Vector3.new(0, 1.5, 0)
			clone:PivotTo(CFrame.new(position))

			clone.Top.Top.Color = color
			clone.Top.TopEdge.Color = color
			clone.Bottom.Bottom.Color = color
			clone.Bottom.BottomEdge.Color = color
			clone.Particles.Notes.Color = ColorSequence.new(color)

			local create = Create("Sound", {
				SoundId = "rbxassetid://115831870084183",
				Volume = 1,
				Parent = self.Model.PrimaryPart,
				SoundGroup = SoundService.Towers
			})

			create:Play()

			create.Ended:Connect(function()
				create:Destroy()
			end)

			Shaker:Shake({ 0.75, 10, 0, 1.5 }, 0.5, 0.5, { position = position, radius = 100 })

			local v3 = clone.Top.TopEdge.Size.Y / clone.Top.Top.Size.Y

			local y = clone.Root.CFrame:ToObjectSpace(clone.Top.TopEdge.CFrame).Y
			local size = clone.Top.TopEdge.Size

			local v4 = 0
			local total = 0

			local steppedConnection = nil
			steppedConnection = RunService.Stepped:Connect(function(_, dt)
				local v5 = dt * (GameState.TimeScale * TimeField.scaleFor(self.Model))
				v4 = Math.clamp(v4 + p2 * v5, 0, p)
				total += v5 * p2 / 3
				local v6 = 1.5 * (1 - Math.pow(v4, 2) / Math.pow(p, 2))
				local v7 = v6 * v3

				local vector3 = Vector3.new(v4 * 2, v6, v4 * 2)
				local vector3_2 = Vector3.new(vector3.X, v7, vector3.Z)

				local rad = Math.rad(total * 5)

				clone.Top.Top.Size = vector3
				clone.Top.Top.CFrame = clone:GetPivot() * CFrame.new(0, vector3.Y / 2, 0) * CFrame.Angles(0, rad, 0)
				clone.Top.TopEdge.Size = vector3_2
				clone.Top.TopEdge.CFrame = clone:GetPivot() * CFrame.new(0, y * (vector3_2.Y / size.Y), 0) * CFrame.Angles(0, rad, 0)
				clone.Bottom.Bottom.Size = vector3
				clone.Bottom.Bottom.CFrame = clone:GetPivot() * CFrame.new(0, -vector3.Y / 2, 0) * CFrame.Angles(Math.pi, 0, 0) * CFrame.Angles(0, rad, 0)
				clone.Bottom.BottomEdge.Size = vector3_2
				clone.Bottom.BottomEdge.CFrame = clone:GetPivot() * CFrame.new(0, -y * (vector3_2.Y / size.Y), 0) * CFrame.Angles(Math.pi, 0, 0) * CFrame.Angles(0, rad, 0)

				clone.Particles.Size = Vector3.new(vector3.Y, vector3.X, vector3.Z)

				if p <= v4 then
					steppedConnection:Disconnect()
					clone.Bottom:Destroy()
					clone.Top:Destroy()
					TimescaleUtilities.CleanUp(clone, 2)
				end
			end)
		end,
		ApplyBuff = function(instance)
			local makoAura = self.Model.Name == "Mako"
				and ReplicatedStorage.Assets.Effects.Misc:FindFirstChild("MakoAura")

			if makoAura then
				local v3 = self._makoAuras and self._makoAuras[instance]

				if v3 then
					if v3.aura.Parent then
						v3.aura:Destroy()
					end

					v3.destroyConn:Disconnect()
					self._makoAuras[instance] = nil
				end

				local clone = makoAura:Clone()
				clone.Parent = workspace.Trash
				clone:PivotTo(instance:GetPivot())
				self.Maid:Mark(clone)

				local destroyingConnection = instance.Destroying:Once(function()
					if clone.Parent then
						clone:Destroy()
					end

					if self._makoAuras then
						self._makoAuras[instance] = nil
					end
				end)
				self.Maid:Mark(destroyingConnection)

				if not self._makoAuras then
					self._makoAuras = {}
					self.Maid:Mark(function()
						if self._makoAuras then
							for _, makoAura2 in pairs(self._makoAuras) do
								if makoAura2.aura.Parent then
									makoAura2.aura:Destroy()
								end

								makoAura2.destroyConn:Disconnect()
							end

							self._makoAuras = nil
						end
					end)
				end

				self._makoAuras[instance] = { aura = clone, destroyConn = destroyingConnection }
			end
		end,
		RemoveBuff = function(p)
			local v3 = self.Model.Name == "Mako" and self._makoAuras and self._makoAuras[p]

			if v3 then
				if v3.aura.Parent then
					v3.aura:Destroy()
				end

				v3.destroyConn:Disconnect()
				self._makoAuras[p] = nil
			end
		end
	}

	self._lastUpdate = tick()
	self._visualizerConn = RunService.Stepped:Connect(function()
		local v3 = tick() - self._lastUpdate

		if v3 >= 0.002 then
			handleVisualizers(v3)
			self._lastUpdate = tick()
		end
	end)
	self.Maid:Mark(self._visualizerConn)

	self.Model.Weapon.ChildAdded:Connect(visualizerAdded)
	self.Replicator:GetStateChangedSignal("Upgrade"):Connect(function(childName)
		local child = self.Model.Upgrades:FindFirstChild(childName)

		if child then
			for _, model in ipairs(child:GetChildren()) do
				if model:IsA("Model") then
					visualizerAdded(model)
				end
			end
		end
	end)
	visualizerAdded(self.Model.Upgrades["0"])
	visualizerAdded(self.Model.Weapon)

	self.OnUpgrade:Connect(function(p: number)
		RunService.RenderStepped:Wait()
		self:_updateSoundRange()

		if self.Model.Name == "Mako" then
			if p == 4 then
				local _4 = self.Model.Upgrades["4"]
				local v3 = { _4.Sticks1, _4.Sticks2, _4.Sticks3 }

				for _, v4 in ipairs(v3) do
					for _, child in ipairs(v4:GetChildren()) do
						if child.Name == "LightstickNeonLeft" or child.Name == "LightstickNeonRight" then
							child.Trail.Enabled = true
						end
					end
				end
			elseif p == 5 then
				local holo = self.Model.Upgrades["5"]:WaitForChild("Holo")
				local v3 = Animation.new({
					Target = holo.AnimationController,
					Track = holo.Animation,
					Preload = true
				})

				local controller = self._idleAnimation.Controller
				v3.Controller.TimePosition = controller.TimePosition / controller.Length * v3.Controller.Length

				v3:Play()
			end
		end
	end)

	self:_updateSoundRange()
	self:_handleAudio()
end

return Animator