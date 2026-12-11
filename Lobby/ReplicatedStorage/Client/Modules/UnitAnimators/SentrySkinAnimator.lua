local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local SentrySkinAnimator = {}
SentrySkinAnimator.__index = SentrySkinAnimator

local random = Random.new()

local function createSpatialSoundPool(sound, parent, npc, size: number?)
	if sound and sound:IsA("Sound") and parent then
		local spatialSoundPool = SoundPool.new({
			id = sound.SoundId,
			parent = parent,
			volume = sound.Volume,
			size = size,
			audioGroup = "Towers"
		})

		npc.Maid:Mark(spatialSoundPool)

		return spatialSoundPool
	end
end

function SentrySkinAnimator:resolveConfig(childName: string)
	local configuration = self.Model:FindFirstChild("Configuration")
	local objectValue = configuration and configuration:FindFirstChild(childName)

	if objectValue and objectValue:IsA("ObjectValue") then
		return objectValue.Value
	end

	return objectValue
end

function SentrySkinAnimator:resolveAnimation(childName: string)
	local animations = self.Model:FindFirstChild("Animations")
	local folder = animations and animations:FindFirstChild(childName)

	if folder and folder:IsA("Folder") then
		return folder:FindFirstChild("0") or folder:FindFirstChildWhichIsA("Animation")
	end

	return folder
end

function SentrySkinAnimator:_recoilBarrel()
	if not self._barrelRecoilSpring then
		return
	end

	self._barrelRecoilSpring.v = self._barrelRecoilSpring.v + 5
end

function SentrySkinAnimator:_spinBarrel()
	if not self._barrelSpinSpeedSpring then
		return
	end

	self._barrelSpinSpeedSpring.v = self._barrelSpinSpeedSpring.v + 120
end

function SentrySkinAnimator:_fire(vector3: Vector3)
	local startAttachment = self._startAttachment

	if not startAttachment then
		return
	end

	self.NPC:Face(vector3)
	self:_recoilBarrel()
	self:_spinBarrel()

	if self._fireSoundPool then
		self._fireSoundPool:play()
	end

	EmitterManager.manualEmit(startAttachment)

	self.NPC:Bullet({
		["Start"] = startAttachment.WorldPosition,
		End = vector3,
		Spread = 50,
		Speed = 140
	})
end

function SentrySkinAnimator:_projectile(instance, radius)
	if not self._rocketStarts or #self._rocketStarts == 0 then
		return
	end

	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	self._rocketIndex += 1

	if self._rocketIndex > #self._rocketStarts then
		self._rocketIndex = 1
	end

	local rocketStart = self._rocketStarts[self._rocketIndex]
	local position = primaryPart.Position

	self.NPC:Face(position)
	EmitterManager.manualEmit(rocketStart)

	if self._rocketFireSoundPool then
		self._rocketFireSoundPool:play({ playbackSpeed = random:NextNumber(0.9, 1.15) })
	end

	self.NPC:Bullet({
		["Start"] = rocketStart.WorldPosition,
		End = position,
		Spread = 0,
		Speed = 45
	})

	self.NPC:Delay((rocketStart.WorldPosition - position).Magnitude / 45)
	EffectsController.Explosion({ Position = position, Radius = radius, Sound = 4725504496 })
end

function SentrySkinAnimator.Initialize(_, npc)
	local object = setmetatable({}, SentrySkinAnimator)
	object.NPC = npc
	object.Model = npc.Model
	object._barrelBone = object:resolveConfig("Barrel")
	object._startAttachment = object:resolveConfig("Start")
	object._fireSound = object:resolveConfig("Fire")
	object._rocketFireSound = object:resolveConfig("RocketFire")
	object._rocketIndex = 0
	object._rocketStarts = {}
	object._barrelSpinAngle = 0
	object._fireSoundPool = createSpatialSoundPool(object._fireSound, object._startAttachment, npc)

	local configuration = object.Model:FindFirstChild("Configuration")
	local barrelType = configuration and configuration:GetAttribute("BarrelType")
	object._isMinigunBarrel = string.lower((tostring(barrelType))) == "minigun"

	if object._isMinigunBarrel then
		object._barrelSpinSpeedSpring = SpringClass.new(0, 1, 6)
	end

	local config = object:resolveConfig("RocketStart1")
	local config2 = object:resolveConfig("RocketStart2")

	if config then
		table.insert(object._rocketStarts, config)
	end

	if config2 then
		table.insert(object._rocketStarts, config2)
	end

	if #object._rocketStarts > 0 then
		object._rocketFireSoundPool = createSpatialSoundPool(object._rocketFireSound, object.Model.PrimaryPart, npc, 3)
	end

	if object._barrelBone then
		object._barrelBaseTransform = object._barrelBone.Transform
		object._barrelRecoilSpring = SpringClass.new(0, 0.5, 20)

		npc.Maid:Mark(RunService.Stepped:Connect(function(_, dt)
			local v = math.clamp(object._barrelRecoilSpring.p, 0, 1)
			local v2 = CFrame.identity

			if object._isMinigunBarrel then
				local v3 = math.max(object._barrelSpinSpeedSpring.p, 0)

				if v3 > 0.001 then
					object._barrelSpinAngle = (object._barrelSpinAngle + dt * v3) % 6.283185307179586
				end

				v2 = CFrame.Angles(0, object._barrelSpinAngle, 0)
			end

			object._barrelBone.Transform = object._barrelBaseTransform * CFrame.new(0, -v, 0) * v2
		end))
	end

	local build = object.Model.PrimaryPart and object.Model.PrimaryPart:FindFirstChild("Build")

	if build and build:IsA("Sound") then
		build:Play()
	end

	npc.Executables = npc.Executables or {}

	if #object._rocketStarts > 0 then
		function npc.Executables.Projectile(p, p2)
			object:_projectile(p, p2)
		end
	end

	local shield = object.Model:FindFirstChild("Shield")

	if shield then
		local mesh = shield:FindFirstChild("Mesh")
		local decal = shield:FindFirstChild("Decal")
		local scale = mesh and mesh.Scale

		if mesh then
			mesh.Scale = Vector3.new(0, 0, 0)
		end

		if decal then
			decal.Transparency = 1
		elseif shield:IsA("BasePart") then
			shield.Transparency = 1
		end

		function npc.Executables.Shield(p)
			local transparency = p and 0.8 or 1

			if not p then
				local pop = shield:FindFirstChild("Pop")

				if pop and pop:IsA("Sound") then
					pop:Play()
				end

				for _, emitter in shield:GetDescendants() do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					local emitCount = emitter:GetAttribute("EmitCount")

					if emitCount then
						emitter:Emit(emitCount)
					end
				end
			end

			if mesh and scale then
				TweenService:Create(mesh, TweenInfo.new(1.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Scale = p and scale or Vector3.new(0, 0, 0)
				}):Play()
			end

			if decal or shield:IsA("BasePart") then
				TweenService:Create(
					decal or shield,
					TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
					{ Transparency = transparency }
				):Play()
			end
		end
	end

	local animator = object.Model:WaitForChild("AnimationController"):WaitForChild("Animator")
	local animation = object:resolveAnimation("Idle")
	local animation2 = object:resolveAnimation("Intro")
	local v

	if animation then
		v = Animation.new({
			Track = animation,
			Target = animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		})
	end

	if animation2 then
		Animation.new({
			Track = animation2,
			Target = animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		}):Play(0)
	end

	npc:Delay(npc.Stats.Attributes.SendTime)

	if v then
		v:Play(0)
	end

	npc:Thread(function()
		local target = npc:FindTarget()
		local primaryPart = target and target.PrimaryPart

		if primaryPart and npc.Dead == false then
			object:_fire(primaryPart.Position)
			npc:Delay(npc.Cooldown)
		end
	end)
end

return SentrySkinAnimator