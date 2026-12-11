local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

local function emitParticles(folder, x)
	for _, emitter in pairs(folder:GetDescendants()) do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		if x then
			emitter.ZOffset += x
		end

		emitter:Emit(emitter:GetAttribute("EmitCount"))
	end
end

function Animator:Initialize()
	local primaryPart = self.Model.PrimaryPart
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")

	self.currentState = nil
	self.prevState = nil
	self.prevAnimLevel = 0
	self.animations = {}
	local flag = true

	self.Y = primaryPart.Position.Y

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { workspace:WaitForChild("Ground") }

	local jump = animations:FindFirstChild("Jump")

	if jump:IsA("Animation") then
		self._jumpAnimation = Animation.new({
			Target = animationController,
			Track = animations:WaitForChild("Jump"),
			Preload = true,
			IgnorePriority = true,
			IsPersistent = true
		})
	elseif jump:IsA("Folder") and jump:FindFirstChild("Loop") then
		self._jumpIntro = Animation.new({
			Target = animationController,
			Track = jump:WaitForChild("Intro"),
			Preload = true,
			IgnorePriority = true,
			IsPersistent = true
		})

		self._jumpLoop = Animation.new({
			Target = animationController,
			Track = jump:WaitForChild("Loop"),
			Preload = true,
			IgnorePriority = true,
			IsPersistent = true
		})

		self._jumpOutro = Animation.new({
			Target = animationController,
			Track = jump:WaitForChild("Outro"),
			Preload = true,
			IgnorePriority = true,
			IsPersistent = true
		})
	end

	local v = Maid.new()

	local function setAbilityActivationBlocked(blockOtherAbilities: boolean) -- 3 equivalent calls inferred from this helper
		ClientAtoms.cloneTowerAtom(function(p)
			if p.blockOtherAbilities == blockOtherAbilities then
				return p
			end

			local clone = table.clone(p)
			clone.blockOtherAbilities = blockOtherAbilities
			return clone
		end)
	end

	self.Maid:Mark(function()
		setAbilityActivationBlocked(false) -- inferred equivalent call
	end)

	local function fn()
		self:ToggleReposition({ enabled = false, range = 2 })

		if self.crossHair then
			self.crossHair:Destroy()
			self.crossHair = nil
		end

		v:Sweep()
	end

	local function adjustLvl(childName: number) -- 1 equivalent call inferred from this helper
		if self.Model.Animations.Attack:FindFirstChild(childName) then
			return childName
		end

		return if childName >= 1 then 1 else 0
	end

	function self:_loadAnimations(p)
		for _, animation in pairs(self.animations) do
			animation:Stop(0)
		end

		table.clear(self.animations)
		local v2 = 0

		for i = 1, p do
			if animations:WaitForChild("Attack"):FindFirstChild(i) then
				v2 = i
			end
		end

		local v3 = animations:WaitForChild("Attack")[v2]

		for _, child in ipairs(v3:GetChildren()) do
			self.animations[child.Name] = Animation.new({
				Target = animationController,
				Track = child,
				Preload = true,
				IgnorePriority = true,
				IsPersistent = true
			})
		end

		if self.Model.Name == "Jordan" and self:GetLevel() >= 5 then
			self.Model:PivotTo(self.Model:GetPivot() * CFrame.new(0, 0.5, 0))
		end

		if p >= 5 then
			for _, descendant in self.Model:GetDescendants() do
				if descendant:GetAttribute("EFFECT") then
					descendant.Enabled = true
				end
			end
		end
	end

	function self:_face(p)
		local cframe = CFrame.new()

		if self.Model.Name == "Jordan" and self:GetLevel() >= 5 then
			cframe = CFrame.new(0, 0.5, 0)
		end

		return CFrame.new(
			Vector3.new(primaryPart.CFrame.Position.X, self.Y, primaryPart.CFrame.Position.Z),
			(Vector3.new(p.X, self.Y, p.Z))
		) * cframe
	end

	function self:_attackTarget(instance, p: number)
		local v2 = self.Stats.Attributes.KnockbackForce and true or false
		local v3 = self.Stats.Attributes.FinalHitDmg and true or false
		local v4 = p == self.Stats.Attributes.MaxCombo
		local finalHitCD = v4 and self.Stats.Attributes.FinalHitCD or self.Stats.Cooldown

		if v3 and v4 and v2 then
			local brawlerKnockback = primaryPart:FindFirstChild("Brawler Knockback")

			if brawlerKnockback and brawlerKnockback:IsA("Sound") then
				EasySound.Play({
					id = brawlerKnockback.SoundId,
					parent = primaryPart,
					audioGroup = "Towers",
					playbackSpeed = 1 + Random.new():NextNumber(-0.1, 0.1),
					destroyOnEnd = true,
					timeScaled = true
				})
			end
		end

		if instance and instance.PrimaryPart then
			primaryPart.CFrame = self:_face(instance.PrimaryPart.Position)
		end

		local brawlerHit = primaryPart:FindFirstChild("BrawlerHit")

		if brawlerHit and brawlerHit:IsA("Sound") then
			EasySound.Play({
				id = brawlerHit.SoundId,
				parent = primaryPart,
				audioGroup = "Towers",
				playbackSpeed = 1 + Random.new():NextNumber(-0.1, 0.1),
				destroyOnEnd = true,
				timeScaled = true
			})
		end

		local name = self.Model.Name

		if instance and instance.Parent ~= nil then
			local part

			if self.FBXModel then
				local v5 = self.Model.HitEffects:FindFirstChild(self.Upgrade)
					or self.Model.HitEffects:FindFirstChild("0")

				part = v5 and v5:Clone()
			else
				part = self.Model["Right Arm"].Hit

				if (name == "Jordan" or name == "Lovestriker") and self:GetLevel() >= 5 then
					part = self.Model["Right Arm"].Hit2
				end
			end

			if part:IsA("BasePart") then
				part.Position = instance.PrimaryPart.Position
				part.Parent = workspace.Terrain

				local child = part:FindFirstChild(`Attack_{p}`)

				if child then
					EmitterManager.manualEmit(child)
				else
					EmitterManager.manualEmit(part)
				end

				TimescaleUtilities.CleanUp(part, 1)
			else
				local clone = part:Clone()
				local x = instance:GetExtentsSize().X
				local v5 = x / 4
				local vector3 = Vector3.new(
					Random.new():NextNumber(-v5, v5),
					Random.new():NextNumber(-v5, v5),
					Random.new():NextNumber(-v5, v5)
				)

				clone.Parent = workspace.Terrain
				clone.WorldPosition = instance.PrimaryPart.Position + vector3
				emitParticles(clone, x)
				TimescaleUtilities.CleanUp(clone, 1)
			end
		end

		if self._previousAnimation then
			self._previousAnimation:Stop(0)
		end

		local sound = primaryPart:FindFirstChild(`BrawlerSwing{p}`) or primaryPart:FindFirstChild("BrawlerSwing")

		if sound and sound:IsA("Sound") then
			EasySound.Play({
				id = sound.SoundId,
				parent = primaryPart,
				audioGroup = "Towers",
				playbackSpeed = 1 + Random.new():NextNumber(-0.1, 0.1),
				destroyOnEnd = true,
				timeScaled = true
			})
		end

		local animations2 = self.animations

		if self:GetLevel() < 2 then
			p = math.random(1, 2)
		end

		local previousAnimation = animations2[`Attack{p}`] or self.animations.Attack1

		previousAnimation:Play(0.02)

		self._previousAnimation = previousAnimation

		self:Delay(finalHitCD)
	end

	self.states = {
		attack = { onEnter = self._attackTarget }
	}

	function self:_changeState(currentState: string, ...)
		local v2 = { ... }

		local state = self.states[self.prevState]

		local onLeave = state and state.onLeave

		if onLeave then
			onLeave()
		end

		local state2 = self.states[currentState]

		if state2 then
			local onEnter = state2.onEnter

			self.currentState = currentState

			if onEnter then
				onEnter(self, table.unpack(v2))
			end
		end
	end

	self.Executables = {
		RepositionEffect = function(position)
			primaryPart.CFrame = CFrame.new(
				primaryPart.Position,
				(Vector3.new(position.X, primaryPart.Position.Y, position.Z))
			)

			if primaryPart:FindFirstChild("JumpSoundReplacement") and primaryPart.JumpSoundReplacement:IsA("Sound") then
				EasySound.Play({
					id = primaryPart.JumpSoundReplacement.SoundId,
					parent = primaryPart,
					audioGroup = "Towers",
					playbackSpeed = primaryPart.JumpSoundReplacement.PlaybackSpeed,
					destroyOnEnd = true,
					timeScaled = true
				})
			end

			local rotation = primaryPart.CFrame.Rotation

			local brawlerJumpUp = primaryPart:FindFirstChild("Brawler Jump Up")

			if brawlerJumpUp and brawlerJumpUp:IsA("Sound") then
				EasySound.Play({
					id = brawlerJumpUp.SoundId,
					parent = primaryPart,
					audioGroup = "Towers",
					playbackSpeed = 1,
					destroyOnEnd = true,
					timeScaled = true
				})
			end

			if self._jumpAnimation then
				self._jumpAnimation:Play(0.1)
			elseif self._jumpIntro and self._jumpLoop then
				self._jumpIntro:Play()
				self._jumpLoop:Play()
			else
				self:Animate("Jump", nil, { 0.1 })
			end

			self:Delay(0.25)

			local position2 = self.Model:GetPivot().Position

			local v2 = ItemDrop.GetTimeToDestinationWithGV(position2, position, -3, 6) / 6

			TimescaleUtilities.Delay(v2 - 0.15, function()
				local brawlerJumpDown = primaryPart:FindFirstChild("Brawler Jump Down")

				if brawlerJumpDown and brawlerJumpDown:IsA("Sound") then
					EasySound.Play({
						id = brawlerJumpDown.SoundId,
						parent = primaryPart,
						audioGroup = "Towers",
						playbackSpeed = 1,
						destroyOnEnd = true,
						timeScaled = true
					})
				end
			end)

			local trail = self.Model:FindFirstChild("Trail", true)

			if trail and trail:IsA("Attachment") then
				for _, trail2 in trail:GetDescendants() do
					if trail2:IsA("Trail") then
						trail2.Enabled = true
					end
				end
			end

			ItemDrop.Drop(position2, position, self.Model, 6, -3, 6, function(_, p, p2)
				return CFrame.new(p2, p).Rotation
			end):andThen(function()
				self.Model:PivotTo(CFrame.new(position) * rotation)
				self.Y = primaryPart.Position.Y

				if self.Model.PrimaryPart:FindFirstChild("GroundSmash") then
					self.Model.PrimaryPart.GroundSmash.CFrame = CFrame.new(position)
					EmitterManager.manualEmit(self.Model.PrimaryPart.GroundSmash)
				end

				if self.Model:FindFirstChild("LandEffect") then
					local clone = self.Model.LandEffect:Clone()
					clone:PivotTo(CFrame.new(position))
					clone.Parent = workspace.Terrain
					EmitterManager.manualEmit(clone.Attachment)
					TimescaleUtilities.CleanUp(clone, 6)
				elseif self.Model.Name == "Jordan" then
					local clone = ReplicatedStorage.Assets.Effects.Particles["32GroundSmash"]:Clone()
					clone:PivotTo(CFrame.new(position))
					EmitterManager.manualEmit(clone.Attachment)

					if Random.new():NextNumber() <= 0.05 then
						EmitterManager.manualEmit(clone.Warning)
					end

					clone.Parent = workspace
					TimescaleUtilities.CleanUp(clone, 3)
				elseif self.Model.Name == "Lovestriker" then
					EmitterManager.Emit("LovestrikerCrashdown", CFrame.new(position))

					self._jumpIntro:Stop()
					self._jumpLoop:Stop()
					self._jumpOutro:Play()
				else
					EffectsController.GroundSmash(
						CFrame.new(primaryPart.HeightOffset.WorldPosition) * CFrame.new(0, 0.1, 0),
						25
					)
				end

				if trail and trail:IsA("Attachment") then
					for _, trail2 in trail:GetDescendants() do
						if trail2:IsA("Trail") then
							trail2.Enabled = false
						end
					end
				end

				Shaker:Shake({ 8, 30, 0.1, 1 }, 0.1, 0.5)

				if self.Model.Name == "Jordan" and self:GetLevel() >= 5 then
					task.defer(function()
						self.Model:PivotTo(self.Model:GetPivot() * CFrame.new(0, 0.5, 0))
					end)
				end
			end)
		end,
		Attack = function(p, p2: number)
			self:_changeState("attack", p, p2)
		end
	}

	self.AbilityCallbacks = {
		Reposition = function()
			setAbilityActivationBlocked(true) -- inferred equivalent call
			local success, result = pcall(function()
				flag = false

				task.defer(function()
					flag = true
				end)

				fn()

				self.crossHair = ReplicatedStorage.Assets.Effects.Client.Reposition_Crosshair:Clone()
				self.crossHair.Parent = workspace.Terrain
				self.crossHair.OuterRing.OuterTarget.Size = Vector3.new(4, 0.022, 4)

				local currentPosition = nil

				local outerTarget = self.crossHair.OuterRing.OuterTarget
				local fillColor = self.crossHair.Highlight.FillColor

				v:Mark(RunService.Heartbeat:Connect(function(dt)
					currentPosition = PathPlacementCursorController.CurrentPosition

					self.crossHair.OuterRing.Cross.CFrame *= CFrame.Angles(0, math.rad(90 * dt), 0)

					local raycastResult = workspace:Raycast(
						currentPosition + Vector3.new(0, 100, 0),
						Vector3.new(0, -1000, 0),
						raycastParams
					)
					local cframe

					if raycastResult then
						cframe = CFrame.new(raycastResult.Position)
					else
						cframe = CFrame.new(currentPosition)
					end

					outerTarget.CFrame = cframe

					self.crossHair:PivotTo(CFrame.new(currentPosition) * CFrame.new(0, 0.025, 0))

					local highlight = self.crossHair.Highlight
					local fillColor2

					if PathPlacementCursorController.CantPlace then
						fillColor2 = Color3.fromRGB(255, 0, 0)
					else
						fillColor2 = fillColor
					end

					highlight.FillColor = fillColor2
				end))

				self:ToggleReposition({ enabled = true, range = 2 })

				local v2 = SharedControllerFunctions.getPlacement():await()

				if flag then
					fn()
				end

				if v2 then
					return { position = currentPosition }
				end

				return false
			end)
			setAbilityActivationBlocked(false) -- inferred equivalent call

			if success then
				return result
			end

			warn("[Brawler.Animator] Reposition selection failed", result)
			return false
		end
	}

	self:_loadAnimations(self:GetLevel())
	self.Replicator:GetStateChangedSignal("Upgrade"):Connect(function(childName)
		local prevAnimLevel = adjustLvl(childName) -- inferred equivalent call

		if self.prevAnimLevel == prevAnimLevel then
			return
		end

		self:_loadAnimations(prevAnimLevel)
		self.prevAnimLevel = prevAnimLevel
	end)
end

return Animator