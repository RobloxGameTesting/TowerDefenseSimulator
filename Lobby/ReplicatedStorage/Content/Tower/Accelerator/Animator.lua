local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local LightningBolt = require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local rootPart = self.FBXModel
		and (self.Model:FindFirstChild("RootPart") or self.Model:FindFirstChild("HumanoidRootPart"))
	local wind

	if self.FBXModel then
		wind = rootPart:FindFirstChild("Wind")
	else
		wind = self.Model.Head:FindFirstChild("Wind")
	end

	local laser

	if self.FBXModel then
		laser = rootPart:FindFirstChild("Laser")
	else
		laser = self.Model.Head:FindFirstChild("Laser")
	end

	self._windPlayer = nil
	self._laserPlayer = nil
	self.Maid:Mark(function()
		if self._windPlayer then
			EasySound.Destroy(self._windPlayer)
			self._windPlayer = nil
		end

		if self._laserPlayer then
			EasySound.Destroy(self._laserPlayer)
			self._laserPlayer = nil
		end
	end)

	local function extractId(p) -- 4 equivalent calls inferred from this helper
		if not p then
			return nil
		end

		local soundId = p.SoundId or ""
		local v = string.match(soundId, "%d+")
		return v and tonumber(v) or nil
	end

	local now = tick()
	local now2 = tick()
	local flag = true
	local v = false

	local lastTime = tick()

	self.lightningGoal = { WorldPosition = Vector3.new(), WorldAxis = Vector3.new(0, 0, 1) }
	self.beamColor = self.Model:GetAttribute("BeamColor") or Color3.new(141 / 255, 211 / 255, 1)

	self._prevLevel = self:GetLevel()
	self._weaponHandles = {}
	self._beams = {}
	self._pulseSAs = {}
	self._bobParts = {}
	self._fadeParts = {}
	self._currentBobOffset = CFrame.identity
	self.Maid:Mark(function()
		for _, beam in ipairs(self._beams) do
			beam:Destroy()
		end

		table.clear(self._beams)
	end)

	local function updateWeaponHandles()
		table.clear(self._weaponHandles)
		table.clear(self._pulseSAs)
		table.clear(self._bobParts)
		local folder

		if self.FBXModel then
			folder = rootPart
		else
			folder = self.Model:WaitForChild("Weapon")
		end

		for _, value in ipairs(folder:GetDescendants()) do
			if not (value:IsA("BasePart") or value:IsA("Attachment") or value:IsA("ObjectValue")) then
				continue
			end

			if not string.match(value.Name, "^Handle") then
				continue
			end

			if value:IsA("ObjectValue") then
				value = value.Value
			end

			if value then
				table.insert(self._weaponHandles, value)
			end
		end

		for _, part in ipairs(self.Model:GetDescendants()) do
			if not (part:IsA("BasePart") and part:GetAttribute("Pulse")) then
				continue
			end

			local surfaceAppearance = part:FindFirstChildOfClass("SurfaceAppearance")

			if surfaceAppearance then
				table.insert(self._pulseSAs, surfaceAppearance)
			end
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

		self._impactVFX = self.Model:FindFirstChild("TargetImpactVFX")

		table.clear(self._fadeParts)

		for _, part in ipairs(self.Model:GetDescendants()) do
			if not (part:IsA("BasePart") and part:GetAttribute("FadeOnAttack")) then
				continue
			end

			table.insert(self._fadeParts, { Part = part, OriginalTransparency = part.Transparency })

			part.Transparency = 1
		end
	end

	updateWeaponHandles()

	local v2 = Animation.new({
		Track = self.Model.Animations.Fire["0"].Charge,
		Target = self.Model.AnimationController
	})

	local v3 = Animation.new({
		Track = self.Model.Animations.Fire["0"].Firing,
		Target = self.Model.AnimationController
	})

	local v4 = Animation.new({
		Track = self.Model.Animations.Fire["0"].Cooldown,
		Target = self.Model.AnimationController
	})
	local v5

	if self.Model.Animations.Fire["0"]:FindFirstChild("Recoil") then
		v5 = Animation.new({
			Track = self.Model.Animations.Fire["0"].Recoil,
			Target = self.Model.AnimationController
		})
	else
		v5 = nil
	end

	if not self.FBXModel then
		local v6 = self.Model.Torso:FindFirstChild("Left Shoulder")
		local v7 = self.Model.Torso:FindFirstChild("Right Shoulder")

		if self.Model.Name == "Speaker Titan" or self.Model.Name == "Senator" or self.Model.Name == "Dank" then
			v6 = self.Model.Handle:FindFirstChild("Left Arm")
			v7 = self.Model.Handle:FindFirstChild("Right Arm")
		end

		if v6 and v7 then
			local handles = { v6, v7 }

			local handle = self.Model.HumanoidRootPart:FindFirstChild("Handle")

			if handle then
				table.insert(handles, handle)
			end

			SharedControllerFunctions.RegisterJoints(self, handles)
		end
	end

	local function fn(instance, enabled)
		if not instance then
			return
		end

		for _, emitter in pairs(instance:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = enabled
			end
		end
	end

	local function getStart(weaponHandle)
		if not weaponHandle then
			return nil
		end

		local start = weaponHandle:FindFirstChild("Start", true)

		if start and not start:IsA("Sound") then
			return start
		end

		for _, descendant in ipairs(self.Model:GetDescendants()) do
			if descendant.Name == "Start" and (descendant:IsA("Attachment") or descendant:IsA("BasePart")) then
				return descendant
			end
		end

		return nil
	end

	local function fn2(enabled)
		local start

		if self.FBXModel then
			start = rootPart:FindFirstChild("Start")
		else
			start = self.Model.Head:FindFirstChild("Start")
		end

		local v6

		if self.FBXModel then
			v6 = rootPart:FindFirstChild("End")
		else
			v6 = self.Model.Head:FindFirstChild("End")
		end

		if enabled then
			for _, weaponHandle in ipairs(self._weaponHandles) do
				local turning = weaponHandle:FindFirstChild("Turning")

				if turning and turning:IsA("Motor6D") then
					TweenService:Create(
						turning,
						TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
						{ MaxVelocity = 0.15 }
					):Play()

					if self.Model.Name == "Mage" or self.Model.Name == "Elite" then
						TweenService:Create(
							self.Model.Weapon.Turning,
							TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
							{ Transparency = 0.25 }
						):Play()
					end

					fn(turning, true)
				end

				if self.Model.Name == "Champion" then
					local level = self:GetLevel()
					local _turningStart = weaponHandle.TurningStart
					local trailStart = weaponHandle:FindFirstChild("TrailStart")

					if trailStart then
						EmitterManager.toggle(trailStart, true)
					end

					if level == 5 then
						self.Model.Weapon:FindFirstChild("Lance_Top", true)
						self.Model.Weapon:FindFirstChild("Lance_Bottom", true)
					end
				else
					fn(getStart(weaponHandle), enabled)
				end
			end

			for _, fadePart in ipairs(self._fadeParts) do
				TweenService:Create(fadePart.Part, TweenInfo.new(1, Enum.EasingStyle.Sine), {
					Transparency = fadePart.OriginalTransparency
				}):Play()
			end

			if start then
				local id = extractId(start) -- inferred equivalent call

				if id then
					EasySound.Play({
						id = id,
						parent = start.Parent,
						volume = start.Volume,
						soundGroupName = "Towers",
						destroyOnEnd = true
					})
				end
			end

			if wind and not self._windPlayer then
				local id = extractId(wind) -- inferred equivalent call

				if id then
					self._windPlayer = EasySound.Play({
						id = id,
						parent = wind.Parent,
						looped = true,
						volume = 0,
						soundGroupName = "Towers"
					})

					TweenService:Create(
						self._windPlayer,
						TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
						{ Volume = wind.Volume }
					):Play()
				end
			end

			if not self.Model.Animations.Fire["0"].Charge:GetAttribute("Oneshot") then
				v2:Play(0.5)
				return
			end

			v2:Play()

			local length = v2.Controller.Length

			if length and length > 0.1 then
				local v7 = length / self.Stats.Attributes.ChargeTime * GameState.TimeScale
				v2:AdjustSpeed(v7)
			end

			v2.Controller:GetMarkerReachedSignal("Pause"):Connect(function()
				v2.Controller:AdjustSpeed(0)
			end)
		else
			for _, weaponHandle in ipairs(self._weaponHandles) do
				local turning = weaponHandle:FindFirstChild("Turning")

				if turning and turning:IsA("Motor6D") then
					TweenService:Create(
						weaponHandle.Turning,
						TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
						{ MaxVelocity = 0 }
					):Play()

					if self.Model.Name == "Mage" or self.Model.Name == "Elite" then
						TweenService:Create(
							self.Model.Weapon.Turning,
							TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
							{ Transparency = 1 }
						):Play()
					end

					fn(turning, false)
				end

				if self.Model.Name == "Champion" then
					local start2 = getStart(weaponHandle)
					local firstChild = weaponHandle:FindFirstChild("End")

					local trailStart = weaponHandle:FindFirstChild("TrailStart")

					if trailStart then
						EmitterManager.toggle(trailStart, true)
					end

					for _, emitter in start2:GetChildren() do
						if emitter:IsA("ParticleEmitter") then
							emitter:Clear()
						end
					end

					for _, emitter in firstChild:GetChildren() do
						if emitter:IsA("ParticleEmitter") then
							emitter:Clear()
						end
					end
				else
					fn(getStart(weaponHandle), enabled)
				end
			end

			for _, fadePart in ipairs(self._fadeParts) do
				TweenService:Create(fadePart.Part, TweenInfo.new(1.5, Enum.EasingStyle.Sine), {
					Transparency = 1
				}):Play()
			end

			local shootStart

			if self.FBXModel then
				shootStart = rootPart:FindFirstChild("ShootStart")
			else
				shootStart = self.Model.Head:FindFirstChild("ShootStart")
			end

			if shootStart then
				shootStart:Stop()
			end

			if v6 then
				local id = extractId(v6) -- inferred equivalent call

				if id then
					EasySound.Play({
						id = id,
						parent = v6.Parent,
						volume = v6.Volume,
						soundGroupName = "Towers",
						destroyOnEnd = true
					})
				end
			end

			if self._windPlayer then
				TweenService:Create(
					self._windPlayer,
					TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ Volume = 0 }
				):Play()

				task.delay(0.45, function()
					EasySound.Destroy(self._windPlayer)
					self._windPlayer = nil
				end)
			end

			if self._laserPlayer then
				self._laserPlayer:Stop()
				EasySound.Destroy(self._laserPlayer)
				self._laserPlayer = nil
			end
		end
	end

	local function fn3()
		v3:Play()
		v2:Stop()
		local shootStart

		if self.FBXModel then
			shootStart = rootPart:FindFirstChild("ShootStart")
		else
			shootStart = self.Model.Head:FindFirstChild("ShootStart")
		end

		if shootStart then
			shootStart:Play()
		end

		if laser and not self._laserPlayer then
			local id = extractId(laser) -- inferred equivalent call

			if id then
				self._laserPlayer = EasySound.Play({
					id = id,
					parent = laser.Parent,
					looped = laser.Looped,
					volume = laser.Volume,
					soundGroupName = "Towers"
				})
			end
		end

		if v5 then
			v5:Play()
		end
	end

	local function fn4(p)
		if p then
			local weapon = self.Model:FindFirstChild("Weapon")
			local beamConfig = weapon and weapon:FindFirstChild("BeamConfig") or self.Model:FindFirstChild("BeamConfig")

			if
				beamConfig
				and beamConfig:IsA("ObjectValue")
				and beamConfig.Value
				and beamConfig.Value:IsA("Attachment")
			then
				local attachment = Instance.new("Attachment")
				attachment.Parent = workspace.Terrain
				local renderSteppedConnection = RunService.RenderStepped:Connect(function()
					if self.Model and self.Model.Parent then
						attachment.WorldPosition = self.lightningGoal.WorldPosition
					else
						attachment:Destroy()
					end
				end)

				for _, weaponHandle in ipairs(self._weaponHandles) do
					local start = getStart(weaponHandle)

					if not start then
						continue
					end

					for _, beam in ipairs(beamConfig.Value:GetChildren()) do
						if not beam:IsA("Beam") then
							continue
						end

						local clone = beam:Clone()
						local model = self.Model
						clone.Attachment0 = start
						clone.Attachment1 = attachment
						clone.Parent = model
						table.insert(self._beams, function()
							clone:Destroy()
						end)
					end
				end

				return table.insert(self._beams, function()
					renderSteppedConnection:Disconnect()
					attachment:Destroy()
				end)
			elseif self.Model.Name == "Disco" then
				local discoBeam = self.Model:FindFirstChild("DiscoBeam")
					or ReplicatedStorage.Assets.Effects.Client.DiscoBeam:Clone()

				discoBeam.Parent = self.Model

				local v6 = 0

				discoBeam.Color = self.beamColor

				local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
					v6 = math.clamp(v6 + dt * 5 * GameState.TimeScale, 0, 1)

					if not (self.Model and (self.Model:FindFirstChild("Weapon") and self.Model.Weapon:FindFirstChild("Handle"))) then
						return
					end

					local position = self.Model.Weapon.Handle.Position
					local lerped = position:Lerp(self.lightningGoal.WorldPosition, v6)

					local magnitude = (position - lerped).Magnitude

					discoBeam.CFrame = CFrame.new(position, lerped) * CFrame.Angles(0, -1.5707963267948966, 0) * CFrame.new(-magnitude / 2, 0, 0)
					discoBeam.Size = Vector3.new(magnitude, 0.173, 0.397)

					discoBeam["1"].WorldPosition = position
					discoBeam["2"].WorldPosition = lerped
				end)

				table.insert(self._beams, function()
					renderSteppedConnection:Disconnect()
					discoBeam:Destroy()
				end)
			elseif self.Model.Name == "Beach" then
				for _, weaponHandle in ipairs(self._weaponHandles) do
					local clone = beamConfig and beamConfig.Value and beamConfig.Value:Clone()

					if not clone then
						return
					end

					clone.Parent = self.Model
					self.Maid:Mark(clone)
					EmitterManager.toggle(clone, true)

					local v6 = 0
					local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
						v6 = math.clamp(v6 + dt * 5 * GameState.TimeScale, 0, 1)

						if not self.Model then
							return
						end

						local start = getStart(weaponHandle)

						if not start then
							return
						end

						local worldPosition = start.WorldPosition
						local lerped = worldPosition:Lerp(self.lightningGoal.WorldPosition, v6)

						local magnitude = (worldPosition - lerped).Magnitude

						clone.CFrame = CFrame.new(worldPosition, lerped) * CFrame.Angles(0, -1.5707963267948966, 0) * CFrame.new(-magnitude / 2, 0, 0)
						clone.Size = Vector3.new(magnitude, 0.173, 0.397)

						if start:IsA("Attachment") then
							clone["1"].WorldPosition = worldPosition
						end

						clone["2"].WorldPosition = lerped
					end)

					table.insert(self._beams, function()
						renderSteppedConnection:Disconnect()
						clone:Destroy()
					end)
				end
			elseif self.Model.Name == "Octopus" then
				for i, weaponHandle in ipairs(self._weaponHandles) do
					local v6 = self:GetLevel() <= 4 and "OctopusBeam" or "OctopusBeam5"
					local v7 = self.Model:FindFirstChild(v6 .. i)

					if not v7 then
						local child = ReplicatedStorage.Assets.Effects.Client:FindFirstChild(v6)

						if not child then
							return
						end

						v7 = child:Clone()
						v7.Name = v6 .. i
					end

					v7.Parent = self.Model

					local v8 = 0
					local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
						v8 = math.clamp(v8 + dt * 5 * GameState.TimeScale, 0, 1)

						if not self.Model then
							return
						end

						local start = getStart(weaponHandle)

						if not start then
							return
						end

						local worldPosition = start.WorldPosition
						local lerped = worldPosition:Lerp(self.lightningGoal.WorldPosition, v8)

						local magnitude = (worldPosition - lerped).Magnitude

						v7.CFrame = CFrame.new(worldPosition, lerped) * CFrame.Angles(0, -1.5707963267948966, 0) * CFrame.new(-magnitude / 2, 0, 0)
						v7.Size = Vector3.new(magnitude, 0.173, 0.397)

						if start:IsA("Attachment") then
							v7.Start.WorldPosition = worldPosition
						end

						v7.End.WorldPosition = lerped
					end)

					table.insert(self._beams, function()
						renderSteppedConnection:Disconnect()
						v7:Destroy()
					end)
				end
			elseif self.Model.Name == "Champion" then
				for _, weaponHandle in ipairs(self._weaponHandles) do
					local start = weaponHandle:FindFirstChild("Start")
					local firstChild = weaponHandle:FindFirstChild("End")
					local trailStart = weaponHandle:FindFirstChild("TrailStart")

					EmitterManager.toggle(start, true)

					if trailStart then
						EmitterManager.toggle(trailStart, false)
					end

					local v6 = 0
					local v7 = false

					local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
						v6 = math.min(v6 + dt * 5 * GameState.TimeScale, 1)

						if v6 == 1 and not v7 then
							v7 = true
							EmitterManager.toggle(firstChild, true)
						end

						if not (self.Model and weaponHandle:FindFirstChild("Start")) then
							return
						end

						local start2 = getStart(weaponHandle)

						if not start2 then
							return
						end

						local worldPosition = start2.WorldPosition

						local lerped = worldPosition:Lerp(self.lightningGoal.WorldPosition, v6)

						if start2:IsA("Attachment") then
							start2.WorldPosition = worldPosition
						end

						firstChild.WorldPosition = lerped
					end)

					table.insert(self._beams, function()
						renderSteppedConnection:Disconnect()
						EmitterManager.toggle(start, false)
						EmitterManager.toggle(firstChild, false)

						firstChild.WorldPosition = start.WorldPosition
					end)
				end
			else
				for _, beam in ipairs(self._beams) do
					beam:Destroy()
				end

				table.clear(self._beams)

				for _, weaponHandle in ipairs(self._weaponHandles) do
					local start = getStart(weaponHandle)

					if start == nil then
						continue
					end

					local v6 = LightningBolt.new(start, self.lightningGoal, 14)
					v6.Thickness = 0.25
					v6.Color = self.beamColor
					v6.MaxRadius = 1
					self.PulseSpeed = 0.25

					table.insert(self._beams, v6)
				end
			end
		else
			for _, beam in ipairs(self._beams) do
				if typeof(beam) == "function" then
					beam()
				else
					beam:DestroyDissipate()
				end
			end

			return table.clear(self._beams)
		end
	end

	local function fn5()
		v = false
		v4:Play()
		v2:Stop(1)
		v3:Stop(1)

		if v5 then
			v5:Stop()
		end

		fn2(false)

		for _, instance in ipairs(self._pulseSAs) do
			TweenService:Create(instance, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				EmissiveStrength = 0
			}):Play()
		end

		coroutine.wrap(function(object)
			if object.Model.Name == "Champion" then
				for _, weaponHandle in ipairs(object._weaponHandles) do
					local trailStart = weaponHandle:FindFirstChild("TrailStart")

					if trailStart then
						EmitterManager.toggle(trailStart, true)
					end
				end
			else
				for _, weaponHandle in ipairs(object._weaponHandles) do
					local start = getStart(weaponHandle)

					if start then
						fn(start, true)
					end
				end

				object:Delay(object.Stats.Attributes.LaserCooldown / 2)
				local empty

				if object.FBXModel then
					empty = rootPart:FindFirstChild("Empty")
				else
					empty = object.Model.Head:FindFirstChild("Empty")
				end

				if empty then
					empty:Play()
				end

				object:Delay(object.Stats.Attributes.LaserCooldown / 2)

				for _, weaponHandle in ipairs(object._weaponHandles) do
					local start = getStart(weaponHandle)

					if start then
						fn(start, false)
					end
				end

				local recharge

				if object.FBXModel then
					recharge = rootPart:FindFirstChild("Recharge")
				else
					recharge = object.Model.Head:FindFirstChild("Recharge")
				end

				if recharge then
					recharge:Play()
				end
			end
		end)(self)
	end

	self:Thread(function()
		local target = self:FindTarget()
		local now3 = tick()

		local v6 = (tick() - lastTime) * GameState.TimeScale
		lastTime = tick()

		if self._prevLevel ~= self:GetLevel() then
			updateWeaponHandles()
			self._prevLevel = self:GetLevel()
		end

		for _, bobPart in ipairs(self._bobParts) do
			local v7 = tick() * 2.5
			local v8 = math.cos(v7) * 0.02
			local v9 = math.sin(v7) * 0.05
			local v10 = math.sin(v7) * 0.15
			self._currentBobOffset = CFrame.new(v8, v9, v10)

			if bobPart.IsBone then
				bobPart.Object.CFrame = bobPart.Offset * self._currentBobOffset
			else
				bobPart.Object.CFrame = self.Model.PrimaryPart.CFrame * bobPart.Offset * self._currentBobOffset
			end
		end

		if target then
			local primaryPart = target.PrimaryPart

			if not primaryPart then
				return
			end

			local head = target:FindFirstChild("Head")
			local torso = target:FindFirstChild("Torso") or target:FindFirstChild("Upper Torso")
			local position = torso and torso.Position or primaryPart.Position
			local v7

			if head then
				v7 = head.Position or position
			else
				v7 = position
			end

			self.lightningGoal.WorldPosition = position

			if flag then
				flag = false
				now2 = tick()
				fn2(true)
			end

			if flag == false then
				if (now3 - now2) * GameState.TimeScale >= self.Stats.Attributes.ChargeTime and v == false then
					v = true
					fn4(true)
					fn3()
				end

				local v8

				if self.FBXModel then
					v8 = rootPart
				else
					v8 = self.Model.HumanoidRootPart
				end

				local face = self:Face(primaryPart.Position, nil, false)
				self:UpdateCFrame((v8.CFrame:Lerp(face, v6 * 4)))

				local unit = (position - v8.Position).Unit
				local v9 = math.acos((math.clamp(v8.CFrame.LookVector:Dot(unit), -1, 1)))

				if not self.FBXModel and v9 > 0.008726646259971648 then
					SharedControllerFunctions.AimArmsAt(self, position)
					SharedControllerFunctions.AimHeadAt(self, v7)
				end

				local v10 = math.clamp((now3 - now2) * GameState.TimeScale / self.Stats.Attributes.ChargeTime, 0, 1)

				local emissiveStrength = v and 15 or v10 * 15

				for _, pulseSA in ipairs(self._pulseSAs) do
					pulseSA.EmissiveStrength = emissiveStrength
				end

				if v and self._impactVFX and self._impactVFX.Value then
					local value = self._impactVFX.Value

					if value:IsA("Attachment") then
						value.WorldPosition = self.lightningGoal.WorldPosition
						EmitterManager.manualEmit(value)
					end
				end
			end

			now = tick()
		elseif flag == false and (now3 - now) * GameState.TimeScale >= 0.05 and not self:FindTarget(true) then
			flag = true

			for _, beam in ipairs(self._beams) do
				if typeof(beam) == "function" then
					beam()
				else
					beam:DestroyDissipate()
				end
			end

			table.clear(self._beams)

			fn5()
		end
	end)

	self.OnUpgrade:Connect(function(childName)
		if self.Model.Name == "Champion" then
			local turningStart = self.Model.Weapon:FindFirstChild("TurningStart", true)
			local lance_Top = self.Model.Weapon:FindFirstChild("Lance_Top", true)
			local lance_Bottom = self.Model.Weapon:FindFirstChild("Lance_Bottom", true)

			EmitterManager.toggle(lance_Top, true)
			EmitterManager.toggle(lance_Bottom, true)

			if turningStart then
				EmitterManager.toggle(turningStart, true)
			end
		end

		local function _transitionAnimation(object, track)
			if not track then
				return
			end

			if not object then
				return Animation.new({ Track = track, Target = self.Model.AnimationController })
			end

			local v6, timePosition, v7

			if object.Controller then
				v6 = object.Controller.IsPlaying
				timePosition = object.Controller.TimePosition
				v7 = object.Controller.Speed
			else
				v6 = false
				timePosition = 0
				v7 = 1
			end

			object:Stop(0)
			local v8 = Animation.new({ Track = track, Target = self.Model.AnimationController })

			if v6 then
				v8:Play()
				v8.Controller.TimePosition = timePosition
				v8.Controller:AdjustSpeed(v7)
			end

			return v8
		end

		local child = self.Model.Animations.Fire:FindFirstChild(childName)

		if child then
			local charge = child:FindFirstChild("Charge")
			local firing = child:FindFirstChild("Firing")
			local cooldown = child:FindFirstChild("Cooldown")
			local recoil = child:FindFirstChild("Recoil")

			v2 = _transitionAnimation(v2, charge)
			v3 = _transitionAnimation(v3, firing)
			v4 = _transitionAnimation(v4, cooldown)
			v5 = _transitionAnimation(v5, recoil)
		end
	end)
end

return Animator