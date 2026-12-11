local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Modules = ReplicatedStorage.Client.Modules
local modules = ReplicatedStorage.Shared.Modules
local Packages = ReplicatedStorage.Packages

local Enum2 = require(modules.Enum)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmissiveFill = require(Modules.VisualEffects.EmissiveFill)
local EmitterManager = require(modules.EmitterManager)
local FractalitySpring = require(Packages.FractalitySpring)
local GameState = require(modules.GameState)
local Maid = require(modules.Maid)
local Shaker = require(Modules.Shaker)
local Sounds = require(script.Sounds)
local TweenService = require(Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local StarCannonPhases = Enum2.StarCannonPhases

Animator.MaxDownwardPitchByLevel = {
	[0] = 25,
	[1] = 25,
	[2] = 15,
	[3] = 15,
	[4] = 15
}

local v = {
	[0] = { part = "CannonBase0", top = 0.475, bottom = 0.56 },
	[2] = { part = "Cannon2", top = 0.3581505, bottom = 0.6387522 },
	[3] = { part = "Cannon3", top = 0.3581505, bottom = 0.6387522 },
	[4] = { part = "Cannon4", top = 0.3459595, bottom = 0.6512004 }
}

local function resolveSoundId(p: string, name: string) -- 2 equivalent calls inferred from this helper
	local sound = Sounds[p]
	return sound and (sound[name] or sound.Default)
end

function Animator:_playSound(p: string, position: Vector3?, value: number?)
	local soundId = resolveSoundId(p, self.Model.Name) -- inferred equivalent call
	local primaryPart

	if position then
		primaryPart = nil
	else
		primaryPart = self.PrimaryPart
	end

	if self._audioDestroyed or not (soundId and (position or primaryPart)) then
		return
	end

	pcall(function()
		EasySound.Play({
			id = soundId,
			parent = primaryPart,
			position = position,
			startTime = value or 0,
			volume = 0.8,
			audioGroup = "Towers",
			timeScaled = true,
			destroyOnEnd = true
		})
	end)
end

function Animator:_createTowerSound(p: string, looped: boolean)
	local soundId = resolveSoundId(p, self.Model.Name) -- inferred equivalent call

	if self._audioDestroyed or not (self.PrimaryPart and soundId) then
		return nil
	end

	local success, result = pcall(function()
		return EasySound.Create({
			id = soundId,
			parent = self.PrimaryPart,
			volume = looped and 0.35 or 0.8,
			audioGroup = "Towers",
			looped = looped,
			timeScaled = true
		})
	end)
	return if success then result else nil
end

function Animator:_startHum()
	if not self._humSound then
		self._humSound = self:_createTowerSound("HumLoop", true)

		if self._humSound then
			self._humSound:Play()
		end
	end
end

function Animator:_stopHum()
	if self._humSound then
		EasySound.Destroy(self._humSound)
		self._humSound = nil
	end
end

function Animator:_stopRechargeSound()
	if self._rechargeEndedConnection then
		self._rechargeEndedConnection:Disconnect()
		self._rechargeEndedConnection = nil
	end

	if self._rechargeSound then
		EasySound.Destroy(self._rechargeSound)
		self._rechargeSound = nil
	end
end

function Animator:_updatePhaseSounds(p: number, p2: number?)
	self:_stopRechargeSound()

	if p == StarCannonPhases.Charging or p == StarCannonPhases.Primed then
		self:_startHum()

		if p2 == StarCannonPhases.Rebooting then
			self:_playSound("TurnOn")
		end
	else
		self:_stopHum()

		if p == StarCannonPhases.Rebooting then
			local towerSound = self:_createTowerSound("Recharge", false)
			self._rechargeSound = towerSound

			if towerSound then
				self._rechargeEndedConnection = towerSound.Ended:Once(function()
					if self._rechargeSound ~= towerSound then
						return
					end

					self._rechargeSound = nil
					self._rechargeEndedConnection = nil
					EasySound.Destroy(towerSound)

					if not self._audioDestroyed and self._phase == StarCannonPhases.Rebooting then
						self:_startHum()
					end
				end)
				towerSound:Play()
			else
				self:_startHum()
			end
		end
	end
end

function Animator:_updateChargeFill()
	if self._chargeFill then
		local maxAmmo = self.Replicator:Get("MaxAmmo") or 0
		local ammo = self.Replicator:Get("Ammo") or 0
		self._chargeFill:setCharge(not (maxAmmo > 0) and 0 or math.clamp(ammo / maxAmmo, 0, 1))
	end
end

function Animator:_refreshChargeFill()
	local upgrades = self.Model:FindFirstChild("Upgrades")
	self._chargeFill = nil

	for i = self.Upgrade, 0, -1 do
		local v2 = v[i]
		local child = upgrades and upgrades:FindFirstChild((tostring(i)))
		local child2 = v2 and child and child:FindFirstChild(v2.part)

		if child2 and child2:FindFirstChildWhichIsA("SurfaceAppearance") then
			self._chargeFill = self._chargeFills[child2]
			break
		end
	end

	self:_updateChargeFill()
end

local function getCannonParentCFrame(p) -- 2 equivalent calls inferred from this helper
	local parent = p.Parent

	if parent and parent:IsA("Bone") then
		return parent.TransformedWorldCFrame
	end

	if parent and parent:IsA("BasePart") then
		return parent.CFrame
	end

	return nil
end

local function aimRotation(vector3: Vector3) -- 1 equivalent call inferred from this helper
	local v2 = math.abs((vector3.Unit:Dot(Vector3.new(0, 1, 0)))) > 0.9999 and Vector3.new(0, 0, 1)
		or Vector3.new(0, 1, 0)

	return CFrame.lookAlong(Vector3.new(0, 0, 0), vector3, v2)
end

function Animator:_getCannonBone(p: number?)
	local v2 = p or self.Upgrade

	local rootPart = self.Model:FindFirstChild("RootPart")
	local platform = rootPart and rootPart:FindFirstChild("Platform")
	local controller = platform and platform:FindFirstChild("Controller")
	local bone

	if controller then
		if v2 >= 4 then
			local cannonPlatformL4 = controller:FindFirstChild("CannonPlatformL4")
			bone = cannonPlatformL4 and cannonPlatformL4:FindFirstChild("CannonL4")
		elseif v2 >= 2 then
			bone = controller:FindFirstChild("CannonL2-3")
		else
			bone = controller:FindFirstChild("CannonL0-1")
		end
	end

	return if bone and bone:IsA("Bone") then bone else nil
end

function Animator:_resetCannonAim()
	if self._aimBone and self._aimBone.Parent then
		self._aimBone.CFrame = self._aimBoneRestCFrame
	end

	self._aimBone = nil
	self._aimBoneRestCFrame = nil
	self._aimSpring = nil
end

function Animator:_resetCannonPitch()
	local aimSpring = self._aimSpring

	if not aimSpring then
		return
	end

	local lookVector = aimSpring:getGoal().LookVector
	local v2 = Vector3.new(lookVector.X, 0, lookVector.Z)

	if v2.Magnitude < 0.00001 then
		local lookVector2 = aimSpring:getPosition().LookVector
		v2 = Vector3.new(lookVector2.X, 0, lookVector2.Z)

		if v2.Magnitude < 0.00001 then
			local lookVector3 = self.Model.PrimaryPart.CFrame.LookVector
			local vector3 = Vector3.new(lookVector3.X, 0, lookVector3.Z)
			v2 = vector3.Magnitude < 0.00001 and -Vector3.new(0, 0, 1) or vector3
		end
	end

	aimSpring:setGoal(aimRotation(v2))
end

function Animator:_limitCannonAimDirection(vector3: Vector3)
	local v2 = math.rad((math.clamp(self.MaxDownwardPitchByLevel[self.Upgrade] or 15, 0, 90)))
	local v3 = Vector3.new(vector3.X, 0, vector3.Z)

	if math.atan2(vector3.Y, v3.Magnitude) >= -v2 then
		return vector3
	end

	if v3.Magnitude < 0.00001 then
		local lookVector

		if self._aimSpring then
			lookVector = self._aimSpring:getPosition().LookVector
		else
			lookVector = self.Model.PrimaryPart.CFrame.LookVector
		end

		local vector3_2 = Vector3.new(lookVector.X, 0, lookVector.Z)
		v3 = vector3_2.Magnitude < 0.00001 and -Vector3.new(0, 0, 1) or vector3_2
	end

	return v3.Unit * math.cos(v2) - Vector3.new(0, 1, 0) * math.sin(v2)
end

function Animator:_aimCannonAt(vector3: Vector3)
	local cannonBone = self:_getCannonBone()

	if cannonBone ~= self._aimBone then
		self:_resetCannonAim()
		self._aimBone = cannonBone
		local aimBoneRestCFrame

		if cannonBone then
			aimBoneRestCFrame = cannonBone.CFrame
		end

		self._aimBoneRestCFrame = aimBoneRestCFrame
	end

	if not cannonBone then
		return
	end

	local cannonParentCFrame = getCannonParentCFrame(cannonBone) -- inferred equivalent call

	if not cannonParentCFrame then
		return
	end

	local v2 = vector3 - cannonParentCFrame:PointToWorldSpace(cannonBone.CFrame.Position)

	if v2.Magnitude < 0.00001 then
		return
	end

	if not self._aimSpring then
		local rotation = (cannonParentCFrame * cannonBone.CFrame).Rotation
		self._aimSpring = FractalitySpring.new(1, 3, rotation, rotation)
	end

	self._aimSpring:setGoal(aimRotation(self:_limitCannonAimDirection(v2)))
end

function Animator:_updateCannonAim(p: number)
	local aimBone = self._aimBone
	local aimSpring = self._aimSpring

	if not (aimBone and aimBone.Parent and aimSpring) then
		return
	end

	local cannonParentCFrame = getCannonParentCFrame(aimBone) -- inferred equivalent call

	if not cannonParentCFrame then
		return
	end

	local v2 = aimSpring:step(p)
	local limitCannonAimDirection = self:_limitCannonAimDirection(v2.LookVector)

	if limitCannonAimDirection ~= v2.LookVector then
		v2 = aimRotation(limitCannonAimDirection) -- inferred equivalent call
	end

	aimBone.CFrame = CFrame.new(self._aimBoneRestCFrame.Position) * cannonParentCFrame.Rotation:Inverse() * v2
end

function Animator:_retargetCannonVFX(p: number?): boolean
	local cannonBone = self:_getCannonBone(p)
	local fireAtt = cannonBone and cannonBone:FindFirstChild("FireAtt")
	local cannonVFX = self.Model:FindFirstChild("CannonVFX", true)
	local rigidConstraint = cannonVFX and cannonVFX:FindFirstChildWhichIsA("RigidConstraint", true)

	if fireAtt and fireAtt:IsA("Attachment") and rigidConstraint then
		rigidConstraint.Attachment1 = fireAtt
		return true
	end

	warn("Star Cannon: missing FireAtt or CannonVFX RigidConstraint", p or self.Upgrade)
	return false
end

function Animator:_stopPhaseAnimation()
	if self._phaseAnimationConnection then
		self._phaseAnimationConnection:Disconnect()
		self._phaseAnimationConnection = nil
	end

	if self._phaseTrack then
		self._phaseTrack:Stop()
		self._phaseTrack = nil
	end
end

function Animator:_playPhaseAnimation(p: string)
	self:_stopPhaseAnimation()
	local v2

	if p == "ChargeIntro" then
		v2 = "ChargeLoop"
	elseif p == "ChargeOutro" then
		v2 = "Reload"
	else
		v2 = if p == "Reload" then "Idle" else nil
	end

	local phaseTrack = self:Animate(p)

	if not phaseTrack then
		return
	end

	phaseTrack.Priority = Enum.AnimationPriority.Action
	phaseTrack.Looped = p == "ChargeLoop" or p == "Idle"
	self._phaseTrack = phaseTrack

	if v2 then
		self._phaseAnimationConnection = phaseTrack.Stopped:Once(function()
			self._phaseAnimationConnection = nil

			if self._phaseTrack ~= phaseTrack then
				return
			end

			local starCannonPhase = self.Replicator:Get("StarCannonPhase")

			if
				p == "ChargeIntro"
				and starCannonPhase ~= StarCannonPhases.Charging
				and starCannonPhase ~= StarCannonPhases.Primed
				or p ~= "ChargeIntro" and starCannonPhase ~= StarCannonPhases.Rebooting
			then
				return
			end

			self:_playPhaseAnimation(v2)
		end)
	end
end

function Animator:_toggleWindupVFX(flag: boolean)
	local cannonVFX = self.Model:FindFirstChild("CannonVFX")

	if not cannonVFX then
		warn("Star Cannon: missing CannonVFX for charge VFX")
		return
	end

	local charge = cannonVFX:FindFirstChild("Charge")

	if charge then
		EmitterManager.toggle(charge, flag, "ParticleEmitter")
	end
end

function Animator:_toggleSmokeVFX(flag: boolean)
	local cannonVFX = self.Model:FindFirstChild("CannonVFX")

	if not cannonVFX then
		warn("Star Cannon: missing CannonVFX for smoke VFX")
		return
	end

	local smoke = cannonVFX:FindFirstChild("Smoke")

	if smoke then
		EmitterManager.toggle(smoke, flag, "ParticleEmitter")
	end
end

function Animator:_onPhaseChanged(phase: number)
	if self._phase == phase then
		return
	end

	local _phase = self._phase
	self._phase = phase
	self:_updatePhaseSounds(phase, _phase)

	if phase ~= StarCannonPhases.Rebooting then
		self:_toggleSmokeVFX(false)
	end

	if phase ~= StarCannonPhases.Windup then
		self:_toggleWindupVFX(false)
	end

	if phase == StarCannonPhases.Primed or phase == StarCannonPhases.Charging then
		self._cannonPitchReset = false

		self:_playPhaseAnimation("Idle")
	elseif phase == StarCannonPhases.Windup then
		self:_playSound("WindUp")
		self:_playPhaseAnimation("ChargeIntro")
		self:_toggleWindupVFX(true)
	elseif phase == StarCannonPhases.Rebooting then
		self:_playPhaseAnimation("Reload")
		self:_toggleSmokeVFX(true)
	end
end

function Animator:_fire(worldPosition: Vector3, p: number, p2: number)
	self:_playSound("Fire", nil, 0.73)
	self:_playSound("Hit", worldPosition)
	self._cannonPitchReset = true
	self:_resetCannonPitch()
	self:_playPhaseAnimation("ChargeOutro")
	self:_toggleWindupVFX(false)

	EmitterManager.Emit("BigExplosion", CFrame.new(worldPosition), p, nil, false)

	local cannonVFX = self.Model:FindFirstChild("CannonVFX")

	if not cannonVFX then
		warn("Star Cannon fire root not found")
		return
	end

	local fire = cannonVFX:FindFirstChild("Fire")

	if fire then
		EmitterManager.manualEmit(fire, "ParticleEmitter")
	end

	if not cannonVFX:FindFirstChild("BeamEnd") then
		warn("Star Cannon beam end attachment not found")
		return
	end

	local beamStart_Fire = cannonVFX:FindFirstChild("BeamStart_Fire")
	local wideGlow = cannonVFX:FindFirstChild("WideGlow")
	local visualBeam = self._visualBeam

	if not (visualBeam and wideGlow) then
		warn("Star Cannon beams not found", beamStart_Fire, visualBeam, wideGlow)
		return
	end

	local maxAmmo = self.Replicator:Get("MaxAmmo") or 0
	local v2 = not (maxAmmo > 0) and 0 or math.clamp(p2 / maxAmmo, 0, 1)

	local width = v2 * 10 + 5

	Shaker:Shake({ v2, 15, 0 }, 0, 0.5)

	local starCannon_BeamStartAtt = Instance.new("Attachment")
	local starCannon_BeamEndAtt = Instance.new("Attachment")
	starCannon_BeamStartAtt.Parent = workspace.Trash
	starCannon_BeamStartAtt.Name = "StarCannon_BeamStartAtt"
	starCannon_BeamEndAtt.Parent = workspace.Trash
	starCannon_BeamEndAtt.Name = "StarCannon_BeamEndAtt"
	starCannon_BeamStartAtt.WorldCFrame = beamStart_Fire.WorldCFrame
	starCannon_BeamEndAtt.WorldPosition = worldPosition

	self.Maid:Mark(starCannon_BeamStartAtt)
	self.Maid:Mark(starCannon_BeamEndAtt)

	visualBeam.Attachment0 = starCannon_BeamStartAtt
	visualBeam.Attachment1 = starCannon_BeamEndAtt
	visualBeam.Width0 = 0
	visualBeam.Width1 = 0
	visualBeam.Brightness = 0
	visualBeam.Enabled = true

	wideGlow.Brightness = 0
	wideGlow.Enabled = false
	EmitterManager.toggle(visualBeam, true, "Beam")

	local tween = TweenService:Create(
		visualBeam,
		TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ Width0 = 0, Width1 = 0, Brightness = 0 }
	)
	local tween2 = TweenService:Create(
		wideGlow,
		TweenInfo.new(0.75, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ Brightness = 0 }
	)

	visualBeam.Width0 = width
	visualBeam.Width1 = width
	visualBeam.Brightness = 2
	wideGlow.Brightness = 1

	self:Wait(0.025)

	tween:Play()
	tween2:Play()

	self:Wait(0.65)

	visualBeam.Enabled = false
	self.Maid:Unmark(starCannon_BeamStartAtt)
	self.Maid:Unmark(starCannon_BeamEndAtt)
	starCannon_BeamStartAtt:Destroy()
	starCannon_BeamEndAtt:Destroy()
end

function Animator:_initializeBeamVFX()
	local cannonVFX = self.Model:FindFirstChild("CannonVFX")

	if not cannonVFX then
		warn("Star Cannon cannonVFX not found")
		return
	end

	if not cannonVFX:FindFirstChild("BeamEnd") then
		warn("Star Cannon beam end attachment not found")
		return
	end

	local beamStart_Fire = cannonVFX:FindFirstChild("BeamStart_Fire")
	local laser = cannonVFX:FindFirstChild("Laser")

	if not laser then
		warn("Star Cannon laser beam not found", beamStart_Fire, laser)
		return
	end

	local clone = laser:Clone()
	clone.Enabled = false
	clone.Parent = workspace.Trash
	self._visualBeam = clone

	self.Maid:Mark(clone)
end

function Animator:Initialize()
	self._fireMaid = Maid.new()
	self._audioDestroyed = false
	self.Maid:Mark(function()
		self._audioDestroyed = true
		self:_stopRechargeSound()
		self:_stopHum()
	end)
	self._chargeFillDestroyed = false
	self._chargeFillOriginalStrengths = {}
	self._chargeFills = {}
	self._chargeFillCache = EmissiveFill.newCache()

	local upgrades = self.Model:FindFirstChild("Upgrades")
	local v2 = {}

	for k, bounds in v do
		local child = upgrades and upgrades:FindFirstChild((tostring(k)))
		local child2 = child and child:FindFirstChild(bounds.part)
		local surfaceAppearance = child2 and child2:FindFirstChildWhichIsA("SurfaceAppearance")

		if not surfaceAppearance then
			continue
		end

		self._chargeFillOriginalStrengths[surfaceAppearance] = surfaceAppearance.EmissiveStrength
		surfaceAppearance.EmissiveStrength = 0
		local v3 = {
			source = surfaceAppearance,
			parent = child2,
			bounds = bounds,
			strength = self._chargeFillOriginalStrengths[surfaceAppearance],
			priority = 0
		}
		local priority

		if k <= self.Upgrade then
			priority = self.Upgrade - k
		else
			priority = k - self.Upgrade + 0.5
		end

		v3.priority = priority
		table.insert(v2, v3)
	end

	self.Maid:Mark(function()
		self._chargeFillDestroyed = true

		for k, chargeFillOriginalStrength in self._chargeFillOriginalStrengths do
			if k.Parent then
				k.EmissiveStrength = chargeFillOriginalStrength
			end
		end

		for _, chargeFill in self._chargeFills do
			chargeFill:destroy()
		end

		self._chargeFill = nil
		self._chargeFills = {}
		EmissiveFill.destroyCache(self._chargeFillCache)
		self._chargeFillOriginalStrengths = {}
	end)

	for _, v3 in { "Ammo", "MaxAmmo" } do
		self.Maid:Mark(self.Replicator:GetStateChangedSignal(v3):Connect(function()
			self:_updateChargeFill()
		end))
	end

	self:_refreshChargeFill()
	table.sort(v2, function(a, b): boolean
		return a.priority < b.priority
	end)

	task.spawn(function()
		for _, v3 in v2 do
			local function current() -- 1 equivalent call inferred from this helper
				return not self._chargeFillDestroyed and v3.parent:IsDescendantOf(self.Model)
			end

			if self._chargeFillDestroyed then
				break
			end

			local v4 = EmissiveFill.create(v3.source, v3.bounds, current, v3.strength, self._chargeFillCache)

			if not v4 then
				continue
			end

			if current() then -- inferred equivalent call
				self._chargeFills[v3.parent] = v4
				self:_refreshChargeFill()
			else
				v4:destroy()
			end
		end
	end)

	self:_initializeBeamVFX()
	self:_retargetCannonVFX()

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("StarCannonPhase"):Connect(function(p)
		self:_onPhaseChanged(p)
	end))
	self.Maid:Mark(self.OnUpgrade:Connect(function()
		self:_refreshChargeFill()

		if self._aimBone ~= self:_getCannonBone() then
			self:_resetCannonAim()
		end

		self:_retargetCannonVFX()
	end))
	self.Maid:Mark(function()
		self:_stopPhaseAnimation()
		self:_resetCannonAim()
	end)
	self:_onPhaseChanged(self.Replicator:Get("StarCannonPhase"))
	self.Maid:Mark(function()
		self._fireMaid:Sweep()
	end)

	self:Thread(function()
		local target = self:FindTarget()
		local primaryPart = target and target.PrimaryPart

		if
			primaryPart
			and not self._cannonPitchReset
			and self.Replicator:Get("StarCannonPhase") ~= StarCannonPhases.Rebooting
		then
			self:_aimCannonAt(primaryPart.Position)
		else
			self:_resetCannonPitch()
		end
	end)

	self.Maid:Mark(RunService.PreRender:Connect(function(dt)
		self:_updateCannonAim(dt * GameState.TimeScale)
	end))

	self.Executables = {
		Fire = function(data)
			self:_aimCannonAt(data.position)
			self:_fire(data.position, data.radius, data.charge)
		end
	}
end

return Animator