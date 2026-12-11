local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)

local Animator = {}
Animator.__index = Animator

local function resolveWeaponConfig(instance) -- 1 equivalent call inferred from this helper
	local weapon = instance:FindFirstChild("Weapon")

	if not weapon then
		return
	end

	local gun = weapon:FindFirstChild("Gun")

	if gun then
		return gun:FindFirstChildOfClass("Configuration")
	end
end

local function resolveAttachment(model, childName: string) -- 1 equivalent call inferred from this helper
	local weaponConfig = resolveWeaponConfig(model) -- inferred equivalent call

	if not weaponConfig then
		return
	end

	local attachments = weaponConfig:FindFirstChild("Attachments")

	if not attachments then
		return
	end

	local child = attachments:FindFirstChild(childName)

	if child then
		return child.Value
	end
end

local function playUnitSound(model, id: number) -- 1 equivalent call inferred from this helper
	EasySound.Play({
		id = id,
		parent = model.PrimaryPart,
		position = model:GetPivot().Position,
		destroyOnEnd = true,
		audioGroup = "Towers",
		timeScaled = true
	})
end

function Animator:Initialize()
	self._animations = {}
	self:_setupAnimations()

	self:_playTrack("Walk", Enum.AnimationPriority.Core)

	task.spawn(function()
		self:_setStandby((self.Replicator:WaitForState("Standby")))
	end)

	self:_setAimStart(self.Replicator:Get("AimStart"))

	self.Replicator:GetStateChangedSignal("Standby"):Connect(function(flag: boolean)
		self:_setStandby(flag)
	end)

	self.Replicator:GetStateChangedSignal("AimStart"):Connect(function(p: number?)
		self:_setAimStart(p)
	end)

	self.Maid:Mark(RunService.RenderStepped:Connect(function(dt)
		if not self:IsAlive() then
			return
		end

		self:_trackAimTarget(dt)
		self:_updateAimReverse()
	end))

	self:Thread(function()
		if not self:IsAlive() then
			return
		end

		local target = self:FindTarget()
		self:_setAimStart((self.Replicator:Get("AimStart")))

		if target and self:_canFire() then
			self:_fireAt(target)
		end
	end)

	self.Executables = {
		Death = function()
			self:_setStandby(false)
			self:_playTrack("Death", Enum.AnimationPriority.Action2)
		end
	}
end

function Animator:_canFire(): boolean
	if not self:IsAlive() then
		return false
	end

	local aimStart = self.Replicator:Get("AimStart")
	local weaponDrawTime = self.Stats.Attributes.WeaponDrawTime
	local time = ServerTicks.getTime()

	if self.Replicator:Get("Standby") == true and aimStart and weaponDrawTime then
		return weaponDrawTime <= time - aimStart
	end

	return false
end

function Animator:_trackAimTarget(p: number)
	if not self:IsAlive() or self.Replicator:Get("AimStart") == nil then
		return
	end

	local target = self:FindTarget()

	if not (target and target.Parent) then
		return
	end

	local primaryPart = self.Model.PrimaryPart

	if not primaryPart then
		return
	end

	local position = primaryPart.Position
	local position2 = target:GetPivot().Position
	local vector3 = Vector3.new(position2.X, position.Y, position2.Z)

	if (vector3 - position).Magnitude <= 0.001 then
		return
	end

	local cframe = CFrame.lookAt(position, vector3)
	local v = 1 - math.exp(p * -12)
	local lerped = primaryPart.CFrame:Lerp(cframe, v)

	self:Face(lerped.Position + lerped.LookVector)
end

function Animator:_setupAnimations()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	for _, animation in animations:GetChildren() do
		if animation:IsA("Animation") then
			self._animations[animation.Name] = Animation.new({
				Track = animation,
				Target = animationController,
				IsPersistent = true,
				Entity = { TimeScaled = true }
			})
		end
	end
end

function Animator:_playTrack(p: string, priority)
	local animation = self._animations[p]

	if not animation then
		return nil
	end

	local v = animation:Play()

	if priority then
		v.Priority = priority
	end

	return v
end

function Animator:_stopTrack(p: string, p2: number?)
	local animation = self._animations[p]

	if animation then
		animation:Stop(p2)
	end
end

function Animator:_stopAimTrack()
	self:_stopTrack("Aim")
	self._aimTrack = nil
	self._reversingAim = false
end

function Animator:_setAimStart(aimStart: number?)
	if aimStart then
		if self._aimStart == aimStart then
			return
		end

		self._aimStart = aimStart
		self._reversingAim = false

		local aimTrack = self:_playTrack("Aim", Enum.AnimationPriority.Action)

		if not aimTrack then
			return
		end

		self._aimTrack = aimTrack

		local v = math.max(ServerTicks.getTime() - aimStart, 0)

		aimTrack:AdjustSpeed(1)

		if aimTrack.Length > 0 then
			aimTrack.TimePosition = math.min(v, aimTrack.Length)
		end
	else
		self._aimStart = nil

		if self.Replicator:Get("Standby") == true then
			self:_reverseAimTrack()
		else
			self:_stopAimTrack()
		end
	end
end

function Animator:_reverseAimTrack()
	local aimTrack = self._aimTrack

	if not aimTrack then
		self:_stopAimTrack()
		return
	end

	local timePosition = aimTrack.TimePosition

	if not aimTrack.IsPlaying and aimTrack.Length > 0 and timePosition <= 0 then
		timePosition = aimTrack.Length
	end

	if timePosition <= 0 then
		self:_stopAimTrack()
		return
	end

	if not aimTrack.IsPlaying then
		aimTrack:Play()
		aimTrack.TimePosition = timePosition
	end

	self._reversingAim = true
	aimTrack:AdjustSpeed(-1)
end

function Animator:_updateAimReverse()
	if not self._reversingAim then
		return
	end

	local aimTrack = self._aimTrack

	if not aimTrack or aimTrack.TimePosition <= 0 then
		self:_stopAimTrack()
	end
end

function Animator:_setStandby(flag: boolean)
	if flag then
		self:_playTrack("Idle", Enum.AnimationPriority.Idle)
		return
	end

	self:_stopTrack("Idle")
	self:_stopTrack("Fire")
	self:_stopAimTrack()
end

function Animator:_fireAt(instance)
	if not self:IsAlive() then
		return
	end

	local position = instance:GetPivot().Position

	self:_stopTrack("Fire", 0)
	self:_playTrack("Fire", Enum.AnimationPriority.Action2)
	playUnitSound(self.Model, 5079650495) -- inferred equivalent call

	local attachment = resolveAttachment(self.Model, "Start") -- inferred equivalent call

	if attachment then
		self:Bullet({
			Start = attachment.WorldPosition,
			End = position,
			Spread = 0,
			Speed = 140,
			Color = self.Model:GetAttribute("BulletColor")
		})

		EmitterManager.manualEmit(attachment)
	end

	self:Wait(self.Replicator:Get("Cooldown") or self.Stats.Cooldown)
end

return Animator