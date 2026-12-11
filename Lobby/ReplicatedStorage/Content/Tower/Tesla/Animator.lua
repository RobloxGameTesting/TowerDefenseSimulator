local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local LightningBolt = require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local random = Random.new()
local Animator = {}
Animator.__index = Animator

local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local tweenInfo3 = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local tweenInfo4 = TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.In)

local color = Color3.fromRGB(0, 170, 255)

function Animator:_hit(model)
	if not (model and model:IsA("Model") and model.Parent and model.PrimaryPart) then
		return
	end

	local configuration = self.Model.Weapon.Tower:FindFirstChild("Configuration")
	local hitVFX = configuration and configuration:FindFirstChild("HitVFX")

	if not hitVFX then
		return
	end

	local value = hitVFX.Value

	if not value then
		return
	end

	local clone = value:Clone()
	clone.CFrame = CFrame.identity
	local maxValue = 1

	for _, emitter in clone:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		emitter.Enabled = false
		maxValue = math.max(
			maxValue,
			(emitter:GetAttribute("EmitDelay") or 0) + (emitter:GetAttribute("EmitDuration") or 0) + emitter.Lifetime.Max
		)
	end

	clone.Parent = model.PrimaryPart
	EmitterManager.manualEmit(clone)
	TimescaleUtilities.CleanUp(clone, maxValue)
end

function Animator:_createBeam(position: Vector3, position2: Vector3, attachment)
	if not (position and position2) then
		return
	end

	if self._currentSound then
		EasySound.Play({
			id = self._currentSound.SoundId,
			parent = self.Model.PrimaryPart,
			volume = self._currentSound.Volume,
			destroyOnEnd = true,
			audioGroup = "Towers"
		})
	end

	if self._currentBeam and self._currentBeam:IsA("Attachment") then
		local shootTime = self._currentBeam:GetAttribute("ShootTime") or 0.1
		local customTeslaBeam = Instance.new("Folder")
		customTeslaBeam.Parent = workspace.Trash
		customTeslaBeam.Name = "CustomTeslaBeam"
		self.Maid:Mark(customTeslaBeam)
		local part = Instance.new("Part")
		part.Parent = customTeslaBeam
		part.Size = Vector3.new(1, 1, 1)
		part.Position = position
		part.Anchored = true
		part.CanCollide = false
		part.Transparency = 1
		local clone = self._currentBeam:Clone()
		clone.Parent = part

		if attachment then
			local rigidConstraint = Instance.new("RigidConstraint")
			rigidConstraint.Parent = part
			rigidConstraint.Attachment0 = attachment
			rigidConstraint.Attachment1 = clone
			part.Anchored = false
		end

		local part2 = Instance.new("Part")
		part2.Parent = customTeslaBeam
		part2.Size = Vector3.new(1, 1, 1)
		part2.Anchored = true
		part2.CanCollide = false
		part2.Transparency = 1
		part2.Position = position2
		local beamEnd = Instance.new("Attachment")
		beamEnd.Name = "BeamEnd"
		beamEnd.Parent = part2
		local beams = {}

		for _, beam in clone:GetChildren() do
			if not beam:IsA("Beam") then
				continue
			end

			beam.Attachment0 = clone
			beam.Attachment1 = beamEnd
			local width0 = beam.Width0
			local width1 = beam.Width1
			beam.Width0 = 0
			beam.Width1 = 0
			beam.Enabled = true
			table.insert(beams, beam)
			TweenService:Create(beam, TweenInfo.new(0.1), { Width0 = width0, Width1 = width1 }):Play()
		end

		TimescaleUtilities.Delay(shootTime, function()
			for _, instance in beams do
				TweenService:Create(instance, TweenInfo.new(0.25), { Width0 = 0, Width1 = 0 }):Play()
			end

			self:Wait(0.25)
			customTeslaBeam:Destroy()
		end)
	else
		Laser:Lightning({
			Color = color,
			Start = position,
			End = position2,
			Lifetime = 0.18,
			Offset = random:NextNumber(0.25, 0.5),
			minWidth = 0.1,
			maxWidth = 0.2,
			Bursts = 1
		})
	end
end

function Animator:_pulse()
	if self._pulseParts then
		for _, pulsePart in ipairs(self._pulseParts) do
			if pulsePart.CurrentTween then
				pulsePart.CurrentTween:Cancel()
			end

			local tween = TweenService:Create(pulsePart.Part, tweenInfo3, {
				Transparency = math.max(0, pulsePart.OriginalTransparency - 0.5)
			})

			pulsePart.CurrentTween = tween
			tween:Play()

			tween.Completed:Once(function(p)
				if p == Enum.PlaybackState.Completed then
					local tween2 = TweenService:Create(pulsePart.Part, tweenInfo4, {
						Transparency = pulsePart.OriginalTransparency
					})

					pulsePart.CurrentTween = tween2
					tween2:Play()
				end
			end)
		end
	end

	if self._shootPulseParts then
		for _, shootPulsePart in ipairs(self._shootPulseParts) do
			if shootPulsePart.CurrentTween then
				shootPulsePart.CurrentTween:Cancel()
			end

			local tween = TweenService:Create(shootPulsePart.SurfaceAppearance, tweenInfo, {
				EmissiveStrength = 10
			})

			shootPulsePart.CurrentTween = tween
			tween:Play()

			tween.Completed:Once(function(p)
				if p == Enum.PlaybackState.Completed then
					local tween2 = TweenService:Create(shootPulsePart.SurfaceAppearance, tweenInfo2, {
						EmissiveStrength = shootPulsePart.OriginalStrength
					})

					shootPulsePart.CurrentTween = tween2
					tween2:Play()
				end
			end)
		end
	end
end

function Animator:_face(vector3: Vector3)
	local function checkFakeRoot(childName: string, p)
		local instance = p or self.Model:FindFirstChild(childName, true)

		if instance and instance:IsA("BasePart") then
			local position = instance.Position
			instance.CFrame = CFrame.lookAt(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))
		elseif instance and instance:IsA("Attachment") then
			local worldPosition = instance.WorldPosition
			instance.WorldCFrame = CFrame.lookAt(worldPosition, (Vector3.new(vector3.X, worldPosition.Y, vector3.Z)))
		end
	end

	if self._doFace then
		checkFakeRoot("NPCRootPart", self._operatorAttachment)

		if self._secondOperator then
			checkFakeRoot("NPC2RootPart")
		end

		if self._rotationBone and self._rotationBone:IsA("Bone") then
			self._rotationBone.WorldCFrame = CFrame.lookAt(self._rotationBone.WorldPosition, vector3)
		else
			self:Face(vector3)
		end
	end
end

function Animator:_fire(vector3: Vector3)
	if not vector3 then
		return
	end

	local configuration = self.Model.Weapon:FindFirstChild("Tower"):FindFirstChild("Configuration")

	if self:GetLevel() >= 3 or self.Model.Animations.Fire:FindFirstChild("0") then
		local v

		if configuration then
			if configuration:GetAttribute("BlendIdleAndFire") == true then
				v = self:GetAnimation("TeslaIdle")
			else
				v = false
			end
		else
			v = configuration
		end

		local controller = v and v.Controller

		if controller then
			self:Animate("Fire", nil, { function(p)
					p.Priority = controller.Priority
				end })
		else
			self:Animate("Fire")
		end
	end

	self:Animate("OperatorFire")

	if self._secondOperator and self._operator2Animations then
		self._operator2Animations.Fire:Play()
	end

	self:_face(vector3)
	self:_pulse()

	if configuration then
		local value = configuration.Start.Value

		local fireDelay = configuration.Start:GetAttribute("FireDelay")

		if fireDelay then
			TimescaleUtilities.Wait(fireDelay)
		end

		self:_createBeam(value.WorldPosition, vector3, value)
		EmitterManager.manualEmit(value)

		self:Delay(0.35, function()
			local steamEffect = configuration:FindFirstChild("SteamEffect")

			if steamEffect and steamEffect.Value ~= nil then
				EmitterManager.manualEmit(steamEffect.Value)
			end
		end)
	end
end

local numberRange = NumberRange.new(35, 50)
local numberRange2 = NumberRange.new(5, 10)
function Animator:_smite(worldPosition: Vector3, _: number)
	local v = {}
	local v2 = {}
	v.WorldPosition = worldPosition + Vector3.new(
		random:NextNumber(numberRange2.Min, numberRange2.Max),
		random:NextNumber(numberRange.Min, numberRange.Max),
		random:NextNumber(numberRange2.Min, numberRange2.Max)
	)
	v.WorldAxis = Vector3.new(0, 0, 1)

	v2.WorldPosition = worldPosition
	v2.WorldAxis = Vector3.new(0, 0, 1)

	local configuration = self.Model.Weapon:FindFirstChild("Tower"):FindFirstChild("Configuration")

	local color2 = color
	local v3 = "ImpactExplosion"

	if configuration then
		local smiteColor = configuration:FindFirstChild("SmiteColor")

		if smiteColor and smiteColor:IsA("Color3Value") then
			color2 = smiteColor.Value
		end

		local smiteExplosion = configuration:FindFirstChild("SmiteExplosion")

		if smiteExplosion and smiteExplosion:IsA("StringValue") then
			v3 = smiteExplosion.Value
		end
	end

	local v4 = LightningBolt.new(v, v2, 14)
	v4.Color = color2
	v4.PulseSpeed = 20
	v4.Frequency = 2
	v4.AnimationSpeed = 20
	v4.Thickness = 0.35

	TimescaleUtilities.Wait(0.1)
	v4:DestroyDissipate()

	EmitterManager.Emit(
		v3,
		CFrame.new(worldPosition),
		self.Stats.Attributes.SmiteRadius * self:GetExplosionRadiusMultiplier()
	)

	Shaker:Shake({ 1, 10, 0.1, 1 }, 0.2, 0.5, { position = worldPosition, radius = 25 })
end

function Animator:Initialize()
	self.lastShot = tick() - self.State.Cooldown + self.State.Cooldown / 3
	self.currentTarget = nil
	self._baseRange = self:GetRange()
	self._currentSound = self.Model.PrimaryPart.Sounds["0"]
	self.onCooldown = true

	self._originalTransparency = self._originalTransparency or {}
	self._originalEmissive = self._originalEmissive or {}
	self._currentBobOffset = CFrame.identity
	self:Animate("TeslaIdle")

	local npcRootAttachment = self.Model.PrimaryPart:FindFirstChild("NPCRootAttachment", true)
	self._operatorAttachment = npcRootAttachment

	local function checkLevel(level)
		local tower = self.Model.Weapon:FindFirstChild("Tower")
		local configuration = tower:FindFirstChild("Configuration")

		if configuration then
			local constantEffect = configuration:FindFirstChild("ConstantEffect")
			local operatorPosition = configuration:FindFirstChild("OperatorPosition")

			if constantEffect then
				if self._currentEffect then
					EmitterManager.toggle(self._currentEffect, false)
				end

				self._currentEffect = constantEffect.Value
				EmitterManager.toggle(self._currentEffect, true)
			end

			if operatorPosition and operatorPosition:IsA("CFrameValue") and npcRootAttachment then
				npcRootAttachment.CFrame = operatorPosition.Value
			end

			local function getDoFace()
				local doFace = configuration:GetAttribute("DoFace")

				if doFace ~= nil then
					return doFace
				end

				local doFace2 = configuration:FindFirstChild("DoFace")

				if doFace2 and doFace2:IsA("BoolValue") then
					return doFace2.Value
				end

				local doFace3 = tower:GetAttribute("DoFace")

				if doFace3 ~= nil then
					return doFace3
				end

				local doFace4 = tower:FindFirstChild("DoFace")

				if doFace4 and doFace4:IsA("BoolValue") then
					return doFace4.Value
				end

				return false
			end

			self._doFace = getDoFace()

			local rotationBone = configuration:FindFirstChild("RotationBone")

			if
				rotationBone
				and rotationBone:IsA("ObjectValue")
				and rotationBone.Value
				and rotationBone.Value:IsA("Bone")
			then
				self._rotationBone = rotationBone.Value
			end
		end

		self._currentSound = self.Model.PrimaryPart.Sounds[tostring(level)]

		local effects = self.Model:FindFirstChild("Effects")
		local child = effects and effects:FindFirstChild(`Beam{level}`)

		if child then
			self._currentBeam = child
		end

		local secondOperator = self.Model.Upgrades[level]:FindFirstChild("SecondOperator")

		if level == 4 and secondOperator and not self._secondOperator then
			self._secondOperator = true
			secondOperator.Parent = self.Model
			local operator2Animations = {
				Fire = Animation.new({
					Track = secondOperator.Animations.Fire,
					Preload = true,
					Target = secondOperator.AnimationController.Animator
				}),
				Idle = Animation.new({
					Track = secondOperator.Animations.Idle,
					Preload = true,
					Target = secondOperator.AnimationController.Animator
				})
			}

			self._operator2Animations = operator2Animations
			operator2Animations.Idle:Play()
		end

		self._pulseParts = {}
		self._shootPulseParts = {}
		self._bobParts = {}
		self._originalTransparency = self._originalTransparency or {}
		self._originalEmissive = self._originalEmissive or {}

		for _, part in ipairs(self.Model:GetDescendants()) do
			if not part:IsA("BasePart") then
				continue
			end

			if part:GetAttribute("Pulse") then
				if self._originalTransparency[part] == nil then
					self._originalTransparency[part] = part.Transparency
				end

				table.insert(self._pulseParts, {
					Part = part,
					OriginalTransparency = self._originalTransparency[part]
				})
			end

			if not part:GetAttribute("PulseOnShoot") then
				continue
			end

			local surfaceAppearance = part:FindFirstChildOfClass("SurfaceAppearance")

			if not surfaceAppearance then
				continue
			end

			if self._originalEmissive[surfaceAppearance] == nil then
				self._originalEmissive[surfaceAppearance] = math.min(1, surfaceAppearance.EmissiveStrength)
			end

			table.insert(self._shootPulseParts, {
				SurfaceAppearance = surfaceAppearance,
				OriginalStrength = self._originalEmissive[surfaceAppearance]
			})
		end

		for _, objectValue in ipairs(self.Model:GetChildren()) do
			if not (objectValue:IsA("ObjectValue") and objectValue.Name == "SineWaveBob" and objectValue.Value) then
				continue
			end

			local object = objectValue.Value

			if object:IsA("BasePart") then
				local offset = self.Model.PrimaryPart.CFrame:ToObjectSpace(object.CFrame) * self._currentBobOffset:Inverse()
				table.insert(self._bobParts, { Object = object, Offset = offset, IsBone = false })
			elseif object:IsA("Bone") then
				local offset = object.CFrame * self._currentBobOffset:Inverse()
				table.insert(self._bobParts, { Object = object, Offset = offset, IsBone = true })
			end
		end
	end
	self.OnUpgrade:Connect(checkLevel)
	checkLevel(self:GetLevel())

	self.Executables = {
		Bolt = function(list)
			local positions = {}

			for _, item in list do
				if item and item.PrimaryPart then
					table.insert(positions, item.PrimaryPart.Position)
				end
			end

			if #list <= 0 then
				return
			end

			local v = nil

			for k, item in list do
				local v2 = positions[k]

				if k == 1 then
					self:_fire(v2)
				elseif v then
					self:_createBeam(v, v2)
				end

				self:_hit(item)

				TimescaleUtilities.Wait(0.025)
				v = v2
			end
		end,
		Smite = function(vector3: Vector3, p: number)
			self:_smite(vector3, p)
		end
	}

	self:Thread(function()
		while self.Model and self.Model.Parent do
			for _, bobPart in ipairs(self._bobParts) do
				local v = tick() * 2.5
				local v2 = math.cos(v) * 0.02
				local v3 = math.sin(v) * 0.05
				local v4 = math.sin(v) * 0.15
				self._currentBobOffset = CFrame.new(v2, v3, v4)

				if bobPart.IsBone then
					bobPart.Object.CFrame = bobPart.Offset * self._currentBobOffset
				else
					bobPart.Object.CFrame = self.Model.PrimaryPart.CFrame * bobPart.Offset * self._currentBobOffset
				end
			end

			self:Wait()
		end
	end)
end

return Animator