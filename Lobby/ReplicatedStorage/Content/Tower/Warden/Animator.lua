local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local effects = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects")

local Animator = {}
Animator.__index = Animator

local function runTweenChain(part, items)
	local tweens = {}
	local v = false

	for _, item in items do
		local tween = TweenService:Create(part, item.TweenInfo, item.Properties)
		local v2 = tweens[#tweens]

		if v2 then
			v2.Completed:Connect(function()
				if not v then
					tween:Play()
				end
			end)
		elseif not v then
			tween:Play()
		end

		table.insert(tweens, tween)
	end

	return function()
		v = true

		for _, v2 in tweens do
			if v2.PlaybackState == Enum.PlaybackState.Playing then
				v2:Cancel()
			end
		end
	end
end

local function runHandFade(object)
	local v = {
		{
			TweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			Properties = { Transparency = 1 }
		},
		{
			TweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			Properties = { Transparency = 0 }
		},
		{
			TweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			Properties = { Transparency = 1 }
		}
	}

	local partSet = {}
	local v2 = {}

	for _, part in object.Model.Weapon:GetChildren() do
		if not (part:IsA("BasePart") and part.Name:find("Hand")) then
			continue
		end

		part.Transparency = 0
		partSet[part] = true

		table.insert(v2, runTweenChain(part, v))
	end

	return function()
		for _, v3 in v2 do
			v3()
		end

		for k in partSet do
			k.Transparency = 0
		end

		table.clear(v2)
		table.clear(partSet)
	end
end

local function AdjustLevel(p: number): number -- 1 equivalent call inferred from this helper
	return if p < 4 then 0 else 4
end

local function getSwingSounds(children)
	local sounds = {}

	for _, sound in children do
		if sound:IsA("Sound") then
			table.insert(sounds, sound)
		end
	end

	return sounds
end

function Animator:Initialize()
	self.lastFade = nil
	self.handFade = false
	self.canSound = true
	self.lastAnimLevel = -1
	self._soundPools = {}

	self.root = self.Model.PrimaryPart
	local swingSounds

	if self.root:FindFirstChild("Swings") then
		swingSounds = getSwingSounds(self.root.Swings:GetChildren())
	else
		swingSounds = { self.Model.Head.Swing1, self.Model.Head.Swing2, self.Model.Head.Swing3 }
	end

	self.swingSounds = swingSounds

	function self:updateAttackAnims(p: number)
		local lastAnimLevel = AdjustLevel(p) -- inferred equivalent call

		if self.lastAnimLevel == lastAnimLevel then
			return
		end

		self.lastAnimLevel = lastAnimLevel

		local animationController = self.Model:WaitForChild("AnimationController")
		local animations = self.Model:WaitForChild("Animations")

		for _, swingAnimation in ipairs(self.swingAnimations) do
			if swingAnimation then
				swingAnimation:Stop()
			end
		end

		table.clear(self.swingAnimations)

		for i, child in ipairs(animations.Fire[lastAnimLevel]:GetChildren()) do
			self.swingAnimations[i] = Animation.new({
				Track = child,
				Target = animationController,
				Preload = true
			})
		end
	end

	self.swingAnimations = {}
	self:updateAttackAnims(self:GetLevel())
	self.Replicator:GetStateChangedSignal("Upgrade"):Connect(function(p: number)
		self:updateAttackAnims(p)
	end)

	self.Model.AnimationController.AnimationPlayed:Connect(function(object)
		if not object or object.Looped == true then
			return
		end

		self.canSound = true

		local connection = nil

		pcall(function()
			connection = object:GetMarkerReachedSignal("Swing"):Connect(function(p)
				local trail

				if self.BoneVFX then
					trail = self.BoneVFX:FindFirstChild("Trail", true) or self.Model.Handle.Value.Trail
				elseif self.FBXModel then
					trail = self.Model.Handle.Value.Trail
				else
					trail = self.Model.Weapon:FindFirstChild("Baton") and self.Model.Weapon.Baton.Handle.Trail
				end

				if p == "true" then
					local swingSound = self.swingSounds[math.random(1, #self.swingSounds)]
					local v = self._soundPools[swingSound]

					if not v then
						v = SoundPool.new({
							id = swingSound.SoundId,
							parent = swingSound.Parent,
							size = 5,
							audioGroup = "Towers",
							timeScaled = true
						})

						self._soundPools[swingSound] = v
					end

					v:play({
						playbackSpeed = Random.new():NextNumber(0.8, 1.2),
						volume = 0.25
					})

					if self.Model.Name == "Patriotic" then
						for _, child in self.Model.Trail.BladeBase:GetChildren() do
							child.Enabled = true
						end
					end

					if trail then
						trail.Enabled = true
					end

					if self.Model.Name == "Masquerade" then
						if self.lastFade then
							self.lastFade()
							self.lastFade = nil
						end

						self.lastFade = runHandFade(self)

						object.Stopped:Once(function()
							if self.lastFade then
								self.lastFade()
								self.lastFade = nil
							end
						end)
					end
				else
					if self.Model.Name == "Patriotic" then
						for _, child in self.Model.Trail.BladeBase:GetChildren() do
							child.Enabled = false
						end
					end

					if trail then
						trail.Enabled = false
					end

					if self.lastFade then
						self.lastFade()
						self.lastFade = nil
					end

					connection:Disconnect()
				end
			end)
		end)
	end)

	self.Executables = {
		Attack = function(p: number)
			for _, swingAnimation in ipairs(self.swingAnimations) do
				swingAnimation:Stop()
			end

			local count = #self.swingAnimations

			if count == 0 then
				return
			end

			local v = (p - 1) % count + 1
			local swingAnimation = self.swingAnimations[v]

			local length = swingAnimation:Play().Length or 1

			local v2 = not length and 1 or 1 / (self.Stats.Cooldown * 0.75 / length) * GameState.TimeScale

			if self.Model.Name == "Patriotic" then
				v2 /= 1.8
			end

			swingAnimation:AdjustSpeed(v2)
		end,
		Hurt = function(p, p2, p3)
			if self.canSound then
				self.canSound = false

				for _, child in self.Model:GetChildren() do
					local hit = child:FindFirstChild("Hit", true)

					if not (hit and hit:IsA("Sound")) then
						continue
					end

					local v = self._soundPools[hit]

					if not v then
						v = SoundPool.new({
							id = hit.SoundId,
							parent = hit.Parent,
							size = 6,
							audioGroup = "Towers",
							timeScaled = true
						})

						self._soundPools[hit] = v
					end

					v:play({
						playbackSpeed = Random.new():NextNumber(0.8, 1.2),
						volume = 0.25
					})
				end

				if p3 then
					local v

					if self.FBXModel then
						v = self.Model.PrimaryPart
					else
						v = self.Model.Head
					end

					local crit = v.Crit
					local v2 = self._soundPools[crit]

					if not v2 then
						v2 = SoundPool.new({
							id = crit.SoundId,
							parent = crit.Parent,
							size = 3,
							audioGroup = "Towers",
							timeScaled = true
						})

						self._soundPools[crit] = v2
					end

					v2:play({
						playbackSpeed = Random.new():NextNumber(0.8, 1.2),
						volume = 0.25
					})
				end
			end

			local x = p2.X
			local v = x / 4
			local vector3 = Vector3.new(
				Random.new():NextNumber(-v, v),
				Random.new():NextNumber(-v, v),
				Random.new():NextNumber(-v, v)
			)

			if self.Model:FindFirstChild("HitVFX") then
				local clone = self.Model.HitVFX:Clone()
				clone.Position = p + vector3
				clone.Parent = workspace.Terrain

				for _, emitter in pairs(clone:GetDescendants()) do
					if emitter:IsA("ParticleEmitter") then
						emitter.ZOffset = x + emitter.ZOffset
					end
				end

				EmitterManager.manualEmit(clone)

				TimescaleUtilities.Delay(1, function()
					clone:Destroy()
				end)
			else
				local objectValue = self.Model.Handle

				if objectValue:IsA("ObjectValue") then
					objectValue = objectValue.Value
				end

				local hit = objectValue:FindFirstChild("Hit")

				if not hit then
					warn(string.format("[Warden] Missing Hit effect on %s", objectValue.Name))
					return
				end

				local clone = hit:Clone()
				clone.Parent = workspace.Terrain
				clone.WorldPosition = p + vector3

				for _, emitter in pairs(clone:GetChildren()) do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					emitter.ZOffset = x + emitter.ZOffset
					local emitCount = emitter:GetAttribute("EmitCount")

					if emitCount then
						emitter:Emit(emitCount)
					end
				end

				TimescaleUtilities.Delay(1, function()
					clone:Destroy()
				end)
			end
		end,
		Stun = function(parent, p)
			local primaryPart = parent.PrimaryPart
			local extentsSize = parent:GetExtentsSize()

			local stun = parent:WaitForChild("Animations"):FindFirstChild("Stun")
			local v

			if stun then
				v = Animation.new({ Track = stun, Target = parent.AnimationController })
				local v2 = 4.3 / extentsSize.Y * 1.5 * GameState.TimeScale

				v:Play()
				v.Controller:AdjustSpeed(v2)
			else
				v = nil
			end

			local clone = effects:WaitForChild("Particles"):WaitForChild("Dizzy"):Clone()
			clone.Parent = parent
			clone.Anchored = false
			clone.Rotate.Part1 = primaryPart

			for _, child in pairs(clone.Particles:GetChildren()) do
				child.Enabled = true
			end

			clone.Trail1.Enabled = true
			clone.Trail2.Enabled = true

			TimescaleUtilities.Delay(p, function()
				clone:Destroy()
			end)

			if v then
				TimescaleUtilities.Delay(p * 0.65, function()
					v:Stop(0.5)
				end)
			end
		end,
		Block = function()
			Animation.new({
				Track = self.Model.Animations.Block,
				Target = self.Model.AnimationController
			}):Play()

			if self.Model.PrimaryPart:FindFirstChild("ParrySound") then
				self.Model.PrimaryPart.ParrySound:Play()
			end

			local parry = self.Model.PrimaryPart.Parry
			EmitterManager.manualEmit(parry)
		end
	}
end

return Animator