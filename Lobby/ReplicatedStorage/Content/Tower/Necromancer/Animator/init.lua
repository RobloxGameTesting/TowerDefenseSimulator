local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GraveStoneAnimator = require(script.GraveStoneAnimator)

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local SharedNecromancerFunctions = require(script.Parent.SharedNecromancerFunctions)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local Animator = {}
Animator.__index = Animator

function Animator:CreateGravestone(vector3: Vector3, p: number, p2: string)
	local v = self.Stats.Attributes.BuildTime - self.Stats.Attributes.BuildDelay
	return GraveStoneAnimator.new(vector3, p, p2, v, self)
end

function Animator:HookGraveReplicator()
	local function onStateChanged(p: string, list)
		local item = list[1]

		if item == "Create" then
			local grave = self.graves[p]
			local _, v, v2, v3 = unpack(list)

			if not grave then
				self.graves[p] = self:CreateGravestone(v2, v3, v)
			end
		elseif item == "Destroy" then
			if self.graves[p] then
				self.graves[p]:Destroy()
				self.graves[p] = nil
			end
		elseif self.graves[p] then
			self.graves[p]:ReplicateAction(unpack(list))
		end
	end

	self.graveReplicator.Changed:Connect(onStateChanged)

	for k, v in self.graveReplicator:GetAllStates() do
		task.spawn(onStateChanged, k, v)
	end
end

function Animator:SetStanceAnimation(p, currentStance, p2)
	local v = p2 * GameState.TimeScale
	local currentAnimation = self.animationStances[p][currentStance]
	local timePosition = 0

	if currentAnimation then
		if self.currentAnimation == currentAnimation then
			return
		end

		currentAnimation:Play()

		if v then
			if currentAnimation.Looped then
				v = math.clamp(v - 0.1, 0, 1e999)
			end

			currentAnimation:AdjustSpeed(v)
		end
	end

	for _, animationStance in pairs(self.animationStances) do
		for k, v2 in pairs(animationStance) do
			if v2.IsPlaying and k == currentStance then
				local v3 = v2.TimePosition / v2.Length * GameState.TimeScale

				timePosition = currentAnimation.Length * v3
			end

			if v2 ~= currentAnimation then
				v2:Stop()
			end
		end
	end

	if currentAnimation then
		currentAnimation.TimePosition = timePosition
		self.currentAnimation = currentAnimation
	end

	self.currentStance = currentStance
end

function Animator:StopAllAninmations()
	for _, animationStance in pairs(self.animationStances) do
		for _, v in pairs(animationStance) do
			v:Stop()
		end
	end
end

function Animator:CheckDist(p): boolean
	return (self.Model.PrimaryPart.Position - p).Magnitude <= self:GetRange()
end

function Animator:UpdateEnemyBeams()
	local enabled = self.summoning == false and self.raising == false and self.firing == true

	for k, model in pairs(self.beams) do
		if model:IsA("Model") then
			local primaryPart = k.PrimaryPart

			if
				primaryPart == nil
				or model.Parent == nil
				or k.Parent == nil
				or primaryPart and self:CheckDist(primaryPart.Position) == false
			then
				model:Destroy()
				self.beams[k] = nil
			else
				for _, effect in model:GetDescendants() do
					if not (effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail")) then
						continue
					end

					effect.Enabled = enabled
				end
			end
		else
			local primaryPart = k.PrimaryPart

			if
				primaryPart == nil
				or model.Attachment1 == nil
				or k.Parent == nil
				or primaryPart and self:CheckDist(primaryPart.Position) == false
			then
				model:Destroy()
				self.beams[k] = nil
			else
				model.Enabled = enabled
			end
		end
	end
end

function Animator:CreateEnemyBeams()
	for _, target in self.targets do
		if self.beams[target] ~= nil then
			continue
		end

		if self.Model.Name == "Duck" or SharedNecromancerFunctions.isConfigured(self.Model) then
			local clone = self.Model.Beam:Clone()

			local childrenByPart = {}

			for _, part in clone:GetChildren() do
				if not (part:IsA("BasePart") and part.Name:sub(1, 5) == "Start") then
					continue
				end

				local child = self.Model:FindFirstChild("Beam" .. part.Name)

				if not child then
					continue
				end

				part.CFrame = child.CFrame
				childrenByPart[part] = child
			end

			for _, effect in clone:GetDescendants() do
				if not (effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail")) then
					continue
				end

				effect.Enabled = true
			end

			local torso = target:FindFirstChild("Torso") or target:FindFirstChild("Upper Torso") or target.PrimaryPart

			if torso then
				if not torso:FindFirstChild("Center") then
					local center = Instance.new("Attachment")
					center.Name = "Center"
					center.Parent = torso
				end

				clone.End.Position = torso.Center.WorldPosition

				clone.End.Anchored = false

				Create("WeldConstraint", { Part0 = clone.End, Part1 = torso, Parent = clone.End })

				for k, part in childrenByPart do
					k.Anchored = false
					Create("WeldConstraint", { Part0 = k, Part1 = part, Parent = k })
				end

				clone.Parent = workspace.Trash
			end

			self.beams[target] = clone
		elseif self.Upgrade == 4 then
			local tome = self.Model.Weapon:FindFirstChild("Tome")

			if tome then
				local beamClone = self.Model.PrimaryPart:WaitForChild("Beam"):Clone()
				beamClone.Name = "BeamClone"
				beamClone.Parent = self.Model.PrimaryPart
				beamClone.Attachment0 = tome.Book.Start

				local torso = target:FindFirstChild("Torso")
					or target:FindFirstChild("Upper Torso")
					or target.PrimaryPart

				if torso then
					if not torso:FindFirstChild("Center") then
						local center = Instance.new("Attachment")
						center.Name = "Center"
						center.Parent = torso
					end

					beamClone.Attachment1 = torso.Center
					beamClone.Enabled = true
					beamClone.CurveSize0 = Random.new():NextNumber(-2, 2)
					beamClone.CurveSize1 = Random.new():NextNumber(-2, 2)
				end

				self.beams[target] = beamClone
			end
		end
	end
end

function Animator:EnableBook(enabled: boolean)
	local tome = self.Model.Weapon:FindFirstChild("Tome")

	if tome then
		local v

		if self.Model:FindFirstChild("ProjectileStart") then
			v = tome.Book.Start:GetDescendants()
		else
			v = tome.Book.Start:GetChildren()
		end

		for _, emitter in pairs(v) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = enabled
			end
		end
	end
end

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")

	self.units = {}
	self.graves = {}
	self.targets = {}
	self.beams = {}

	self.summoning = false
	self.firing = false
	self.raising = false

	self.FBXModel = self.Model.PrimaryPart:FindFirstChildOfClass("Bone")
	self.right = false
	self.currentStance = ""
	self.currentAnimation = nil
	self.animationStances = {}

	for _, child in pairs(self.Model.Animations:WaitForChild("Fire"):GetChildren()) do
		local name = tonumber(child.Name)
		self.animationStances[name] = {}

		for _, animation in pairs(child:GetChildren()) do
			self.animationStances[name][animation.Name] = animationController:LoadAnimation(animation)
		end
	end

	if self.Model:FindFirstChild("Torso") then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso["Left Shoulder"],
			self.Model.Torso["Right Shoulder"]
		})
	end

	self.graveReplicator = TagReplicator.getReplicatorEntityFromFolder(self.Replicator.Folder:WaitForChild("GraveStone"))

	self:HookGraveReplicator()

	self.Maid:Mark(self.graveReplicator)
	self.Maid:Mark(function()
		for k, grave in self.graves do
			self.graves[k] = nil
			task.spawn(grave.Destroy, grave)
		end

		table.clear(self.graves)

		for k, beam in self.beams do
			beam:Destroy()
			self.beams[k] = nil
		end
	end)

	self.lastAimed = ServerTicks.getTime()
	self.lastTargeted = ServerTicks.getTime()
	self.aiming = false

	self.Maid:Mark(RunService.Heartbeat:Connect(function()
		self:UpdateEnemyBeams()
	end))

	self._soundLoopMaid = Maid.new()

	self:Thread(function()
		local target = self:FindTarget()

		if self.raising or self.summoning then
			if self:GetLevel() >= 4 and self.Model.PrimaryPart:FindFirstChild("Loop") then
				self._soundLoopMaid:Sweep()
				self.Model.PrimaryPart.Loop:Stop()
				self.Model.PrimaryPart.Intro:Stop()
			end

			self.aiming = false
			self.firing = false
			self:EnableBook(false)
		elseif target and self:GetLevel() >= 4 then
			local primaryPart = target.PrimaryPart

			if not self.aiming then
				self.aiming = true
				self.lastAimed = ServerTicks.getTime()

				if self.Model.PrimaryPart:FindFirstChild("Intro") then
					self.Model.PrimaryPart.Intro:Play()
					self._soundLoopMaid:Mark(self.Model.PrimaryPart.Intro.Ended:Once(function()
						self.Model.PrimaryPart.Loop:Play()
					end))
				end

				local length = self.animationStances[4].BookIntro.Length or 1
				self:SetStanceAnimation(4, "BookIntro", 1 / (self.Stats.Attributes.BookAim / length))
				self:EnableBook(true)
			end

			if self.aiming and ServerTicks.getTime() - self.lastAimed >= self.Stats.Attributes.BookAim then
				self.firing = true
				self:SetStanceAnimation(4, "BookLoop", 1)
			end

			if primaryPart then
				self:Face(primaryPart.Position)
			end

			self:Delay(self:GetCooldown())
			self.lastTargeted = ServerTicks.getTime()
		elseif self.aiming and ServerTicks.getTime() - self.lastTargeted >= self.Stats.Attributes.SlowTime then
			if self.Model.PrimaryPart:FindFirstChild("Loop") then
				self._soundLoopMaid:Sweep()
				self.Model.PrimaryPart.Loop:Stop()
				self.Model.PrimaryPart.Intro:Stop()

				if self.Model.PrimaryPart:FindFirstChild("Outro") then
					self.Model.PrimaryPart.Outro:Play()
				end
			end

			self.aiming = false
			self.firing = false
			self:SetStanceAnimation(4, "BookOutro", 1)
			self:EnableBook(false)
		end
	end)

	self.Executables = {
		Summon = function()
			self.summoning = true
			local summon_Debounce = self.Stats.Attributes.Summon_Debounce

			local v = not self.Model.Animations.Fire:FindFirstChild(self:GetLevel()) and 0 or self:GetLevel()

			if self.Model.PrimaryPart:FindFirstChild("Summon") then
				local sound

				if v == 4 and self.Model.PrimaryPart:FindFirstChild("SummonMax") then
					sound = self.Model.PrimaryPart.SummonMax
				else
					sound = self.Model.PrimaryPart.Summon
				end

				if sound and sound:IsA("Sound") then
					EasySound.Play({
						id = sound.SoundId,
						parent = self.Model.PrimaryPart,
						audioGroup = "Towers",
						playbackSpeed = Random.new():NextNumber(sound.PlaybackSpeed * 0.9, sound.PlaybackSpeed * 1.2),
						destroyOnEnd = true,
						timeScaled = true
					})
				end
			end

			if self.Model:FindFirstChild("AbilityUseVFX") then
				EmitterManager.manualEmit(self.Model.AbilityUseVFX)
			end

			self:StopAllAninmations()
			self:SetStanceAnimation(v, "Summon", 1)

			self:Delay(self.Stats.Attributes.Summon_Delay)

			local spawnEffect = self.Model.PrimaryPart.SpawnEffect

			if self.Model:FindFirstChild("ProjectileStart") then
				EmitterManager.manualEmit(spawnEffect)
			else
				for _, emitter in pairs(spawnEffect:GetChildren()) do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					local emitCount = emitter:GetAttribute("EmitCount")

					if emitCount then
						emitter:Emit(emitCount)
					end
				end
			end

			local head = self.Model:FindFirstChild("Head") and self.Model.Head or self.Model.PrimaryPart

			if head:IsA("Sound") then
				EasySound.Play({
					id = head.SoundId,
					parent = self.Model.Head,
					audioGroup = "Towers",
					playbackSpeed = Random.new():NextNumber(head.PlaybackSpeed * 0.9, head.PlaybackSpeed * 1.2),
					destroyOnEnd = true,
					timeScaled = true
				})
			end

			self:Delay(summon_Debounce)
			self.summoning = false
		end,
		CreateGrave = function()
			self.raising = true
			local buildTime = self.Stats.Attributes.BuildTime

			local v = not self.Model.Animations.Fire:FindFirstChild(self:GetLevel()) and 0 or self:GetLevel()

			self:StopAllAninmations()
			self:SetStanceAnimation(v, "Spawn", 1)

			self:Delay(self.Stats.Attributes.BuildDelay)

			local parent = nil
			local raise = nil

			if
				(self.Model.Name == "Duck" or SharedNecromancerFunctions.isConfigured(self.Model))
				and self.Model.PrimaryPart:FindFirstChild("Raise")
			then
				parent = self.Model.PrimaryPart
				raise = self.Model.PrimaryPart.Raise
			elseif self.Model:FindFirstChild("Head") and self.Model.Head:FindFirstChild("Raise") then
				parent = self.Model.Head
				raise = self.Model.Head.Raise
			end

			if parent and raise and raise:IsA("Sound") then
				EasySound.Play({
					id = raise.SoundId,
					parent = parent,
					audioGroup = "Towers",
					playbackSpeed = Random.new():NextNumber(raise.PlaybackSpeed * 0.9, raise.PlaybackSpeed * 1.2),
					destroyOnEnd = true,
					timeScaled = true
				})
			end

			self:Delay(buildTime - self.Stats.Attributes.BuildDelay)
			self.raising = false
		end,
		UpdateTargets = function(targets)
			self.targets = targets

			local targetSet = {}

			for _, target in targets do
				targetSet[target] = true
			end

			for k, beam in self.beams do
				if targetSet[k] then
					continue
				end

				beam:Destroy()
				self.beams[k] = nil
			end

			self:CreateEnemyBeams()
		end,
		Projectile = function(p, p2, p3)
			local spell = self.Model:WaitForChild("Spell")
			p.Projectile = spell
			p.Decay = 0.75

			local v = self.right and 1 or 2
			self.right = not self.right

			local v2 = "Fire" .. v
			local length = self.animationStances[0][v2].Length or 1

			local v3 = not length and 1 or 1 / (self.State.Cooldown / length)

			local v4 = not self.Model.Animations.Fire:FindFirstChild(self:GetLevel()) and 0 or self:GetLevel()

			self:SetStanceAnimation(v4, "Fire" .. v, v3)

			self:Face(p.End)

			if self.Stats.Attributes.MustAim then
				self:Delay((math.clamp(p2 - (workspace:GetServerTimeNow() - p3), 0, 1e999)))
			end

			local v5 = v4 >= 3 and self.Model.Name == "Duck" and "2" or ""

			if not self.Model.PrimaryPart then
				return
			end

			local configured = SharedNecromancerFunctions.isConfigured(self.Model)
			local parent

			if configured then
				parent = SharedNecromancerFunctions.getStart(self.Model)
			else
				parent = self.Model["Right Arm" .. v5]:FindFirstChild("Start")
			end

			if
				v == 2
				and not configured
				and self.Model:FindFirstChild("Left Arm" .. v5)
				and self.Model["Left Arm" .. v5]:FindFirstChild("Start")
			then
				parent = self.Model["Left Arm" .. v5]:FindFirstChild("Start")
			end

			if parent then
				if parent:FindFirstChild("Fire") and parent.Fire:IsA("Sound") then
					local fire = parent.Fire
					EasySound.Play({
						id = fire.SoundId,
						parent = parent,
						audioGroup = "Towers",
						playbackSpeed = Random.new():NextNumber(fire.PlaybackSpeed * 0.9, fire.PlaybackSpeed * 1.2),
						destroyOnEnd = true,
						timeScaled = true
					})
				end

				for _, emitter in pairs(parent:GetChildren()) do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					local emitCount = emitter:GetAttribute("EmitCount") or 1

					if emitCount then
						emitter:Emit(emitCount)
					end
				end

				spell.Position = parent.WorldPosition
				p.Start = parent.WorldPosition
			end

			Projectile:Pierce(p, function(instance, position)
				local primaryPart = instance.PrimaryPart

				if primaryPart then
					position = primaryPart.Position
				end

				if not position then
					return
				end

				if
					primaryPart
					and self.Model.PrimaryPart
					and self.Model.PrimaryPart:FindFirstChild("ProjectileHit")
				then
					local projectileHit = self.Model.PrimaryPart.ProjectileHit

					if projectileHit:IsA("Sound") then
						EasySound.Play({
							id = projectileHit.SoundId,
							parent = primaryPart,
							audioGroup = "Towers",
							playbackSpeed = Random.new():NextNumber(
								projectileHit.PlaybackSpeed * 0.9,
								projectileHit.PlaybackSpeed * 1.2
							) * GameState.TimeScale,
							destroyOnEnd = true,
							timeScaled = true
						})
					end
				end

				if self.Model.Name == "Duck" then
					EmitterManager.Emit("DuckSplash", CFrame.new(position))
				else
					EmitterManager.Emit("MagicHit", CFrame.new(position))
				end
			end)
		end
	}
end

return Animator