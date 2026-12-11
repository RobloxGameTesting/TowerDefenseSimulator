local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterUtil = require(ReplicatedStorage.Shared.Modules.EmitterUtil)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local PyromancerSkinConfigs = require(script.PyromancerSkinConfigs)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Animator = {}
Animator.__index = Animator

local function setEmitterDistance(p, p2: number, p3: number)
	local max = p.Speed.Max
	local v = p3 / p2 * 50

	if max ~= 0 then
		p.Lifetime = NumberRange.new(p2 / max)
	end

	p.SpreadAngle = Vector2.new(v, v)
end

function Animator:resolveWeaponConfig(childName: string)
	local weapon = self.Model:FindFirstChild("Weapon")

	if not weapon then
		return
	end

	local handle = weapon:FindFirstChild("Handle")

	local configuration = handle and handle:FindFirstChild("Configuration") or weapon:FindFirstChild("Configuration")

	if not configuration then
		return
	end

	local objectValue = configuration:FindFirstChild(childName)

	if not objectValue then
		local attachments = configuration:FindFirstChild("Attachments")
		objectValue = attachments and attachments:FindFirstChild(childName)
	end

	if not objectValue then
		local sounds = configuration:FindFirstChild("Sounds")
		objectValue = sounds and sounds:FindFirstChild(childName)
	end

	if objectValue and objectValue:IsA("ObjectValue") then
		return objectValue.Value
	end

	return objectValue
end

function Animator:resolveAttachment(childName: string)
	local weaponConfig = self:resolveWeaponConfig(childName)

	if weaponConfig then
		return weaponConfig
	end

	local weapon = self.Model:FindFirstChild("Weapon")
	local handle = weapon and weapon:FindFirstChild("Handle")
	return handle and handle:FindFirstChild(childName)
end

function Animator:resolveSound(childName: string)
	local weaponConfig = self:resolveWeaponConfig(childName)

	if weaponConfig then
		return weaponConfig
	end

	local primaryPart = self.Model.PrimaryPart
	return primaryPart and primaryPart:FindFirstChild(childName)
end

function Animator:AppearFlames(playing: boolean)
	local fireSound = self._fireSound
	EmitterUtil.toggleEmitter(self._flameEmitters, playing)

	fireSound.Playing = playing
end

function Animator:ScaleFlamesToDistance(p)
	local setEmitterDistance2 = self.skinConfig and self.skinConfig.setEmitterDistance or setEmitterDistance

	for _, flameEmitter in self._flameEmitters do
		setEmitterDistance2(flameEmitter, p, self.Width)
	end
end

function Animator:AimAtPosition(vector3: Vector3, vector3_2: Vector3?)
	local primaryPart = self.Model.PrimaryPart
	local v = not vector3_2 and 0 or (vector3_2 - vector3).Magnitude

	if self.FBXModel then
		self.PivotLerp = self.PivotLerp:Lerp(vector3, self.dt * self.TurningSpeed)
		local face = self:Face(vector3, nil, false)
		primaryPart.CFrame = primaryPart.CFrame:Lerp(face, self.dt * self.TurningSpeed)
	else
		self.PivotLerp = self.PivotLerp:Lerp(vector3, self.dt * self.TurningSpeed)

		local face = self:Face(vector3, nil, false)

		primaryPart.CFrame = primaryPart.CFrame:Lerp(face, self.dt * self.TurningSpeed)
		SharedControllerFunctions.AimArmsAt(self, self.PivotLerp)
		SharedControllerFunctions.AimHeadAt(self, self.PivotLerp + Vector3.new(0, v, 0))
	end
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local torso = instance:FindFirstChild("Torso") or instance:FindFirstChild("UpperTorso")
	local head = instance:FindFirstChild("Head")
	local position = torso and torso.Position or primaryPart.Position
	local position2 = head and head.Position or primaryPart.Position

	self:AimAtPosition(position, position2)

	if self.skinConfig and self.skinConfig.onFire then
		self.skinConfig.onFire(self, position, position2, instance)
	end
end

function Animator:FireAtPosition(vector3: Vector3)
	self:AimAtPosition(vector3, vector3)

	if self.skinConfig and self.skinConfig.onFire then
		self.skinConfig.onFire(self, vector3, vector3)
	end
end

function Animator:Initialize()
	local v = tick()
	local flag = false

	self.skinConfig = PyromancerSkinConfigs[self.Model.Name]
	self.dt = 0
	self.Width = 1
	self.TurningSpeed = 4
	self.PivotLerp = (self.Model.PrimaryPart.CFrame * CFrame.new(0, 0, -2)).Position
	self._forcedFlameUntil = 0
	self._forcedFlamePosition = nil
	self._forcedFlameDistance = nil
	self._flameStart = nil
	self._flameEmitters = {}
	self._fireSound = nil

	self.firingWeightSpr = SpringClass.new(0)
	self.firingWeightSpr.d = 1
	self.firingWeightSpr.s = 10
	self.firingWeightSprLastUpdated = tick()

	local fireAnim = self:Animate("Fire")
	self.FireAnim = fireAnim

	local function setupFlame()
		local attachment = self:resolveAttachment("Start")
		self._flameStart = attachment
		self._fireSound = self:resolveSound("Fire")

		if attachment then
			for _, attachment2 in attachment.Parent:GetChildren() do
				if attachment2:IsA("Attachment") and attachment2 ~= attachment then
					EmitterUtil.toggleEmitter(attachment2, false)
				end
			end
		end

		local flame = (not self.FBXModel and attachment and true or false) and attachment:FindFirstChild("Flame")

		if flame then
			local flameAtt = Instance.new("Attachment")
			flameAtt.Name = "FlameAtt"
			flameAtt.Parent = attachment.Parent
			flameAtt.CFrame = attachment.CFrame
			flame.Parent = flameAtt
		end

		self._flameEmitters = {}

		if attachment then
			local idleEmitters = self.skinConfig and self.skinConfig.idleEmitters or {}
			local function collectEmitters(folder)
				for _, emitter in folder:GetDescendants() do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					if idleEmitters[emitter.Name] then
						emitter.Enabled = true
					else
						table.insert(self._flameEmitters, emitter)
					end
				end
			end

			collectEmitters(attachment)

			local flameAtt = attachment.Parent and attachment.Parent:FindFirstChild("FlameAtt")

			if flameAtt then
				collectEmitters(flameAtt)
			end
		end
	end

	local function onUpgrade() -- 1 equivalent call inferred from this helper
		local v2 = fireAnim
		fireAnim = self:Animate("Fire")
		self.FireAnim = fireAnim

		if fireAnim ~= v2 and v2 then
			v2:Stop()
		end

		setupFlame()
	end

	onUpgrade() -- inferred equivalent call
	local v2 = tick()

	self.Maid:Mark(function()
		if self._loopFirePlayer then
			self._loopFirePlayer:Stop()
			EasySound.Destroy(self._loopFirePlayer)
			self._loopFirePlayer = nil
		end
	end)

	if not self.FBXModel then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso["Left Shoulder"],
			self.Model.Torso["Right Shoulder"]
		})
	end

	self.OnUpgrade:Connect(onUpgrade)

	local function startFiring()
		if flag then
			return
		end

		flag = true
		self.firingWeightSpr.t = 1

		local pointLight = self.Model:FindFirstChild("PointLight", true)

		if pointLight then
			local brightness = pointLight.Brightness

			NewTween(pointLight, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), function(p)
				pointLight.Brightness = math.lerp(brightness, 9, p)
			end)
		end
	end

	local function stopFiring()
		if not flag then
			return
		end

		flag = false
		self.firingWeightSpr.t = 0

		if self.skinConfig and self.skinConfig.onFiringStopped then
			self.skinConfig.onFiringStopped(self)
		end

		local pointLight = self.Model:FindFirstChild("PointLight", true)

		if pointLight then
			local brightness = pointLight.Brightness

			NewTween(pointLight, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), function(p)
				pointLight.Brightness = math.lerp(brightness, 0, p)
			end)
		end
	end

	self:Thread(function()
		local now = tick()
		self.dt = (now - v) * GameState.TimeScale
		v = now

		if not self._flameStart and now - v2 >= 1 then
			v2 = now
			setupFlame()
		end

		local target = self:FindTarget()
		local v3 = self._forcedFlamePosition and now <= self._forcedFlameUntil

		if target then
			startFiring()
			self:ScaleFlamesToDistance(self.Range)
			self:Fire(target)
		elseif v3 then
			startFiring()
			self:ScaleFlamesToDistance(self._forcedFlameDistance or self.Range)
			self:FireAtPosition(self._forcedFlamePosition)
		else
			stopFiring()
		end

		if (now - self.firingWeightSprLastUpdated) * GameState.TimeScale >= 1 / 24 then
			self.firingWeightSprLastUpdated = now
			local v4 = math.max(self.firingWeightSpr.p, 0.01)

			if fireAnim then
				fireAnim:AdjustWeight(v4)
			end
		end

		self:AppearFlames(flag)
	end)

	self.Executables = {
		FlameVisual = function(forcedFlamePosition: Vector3, forcedFlameDistance: number?, p: number?)
			self._forcedFlamePosition = forcedFlamePosition
			self._forcedFlameDistance = forcedFlameDistance
			local v3 = math.max((p or self.State.Cooldown or self.Cooldown or 0) + 0.2, 0.2)

			self._forcedFlameUntil = tick() + v3 / math.max(GameState.TimeScale, 0.001)
		end
	}

	if self.skinConfig and self.skinConfig.onInit then
		self.skinConfig.onInit(self)
	end
end

return Animator