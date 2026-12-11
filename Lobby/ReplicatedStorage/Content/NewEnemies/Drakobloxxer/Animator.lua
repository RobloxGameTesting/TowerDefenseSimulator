local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local VignetteStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.VignetteStore)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Drakobloxxer = ReplicatedStorage.Assets.Effects.Mob.Drakobloxxer
local Death2 = ReplicatedStorage.Assets.Effects.Mob.FallenKing.Death2

local Animator = {}
Animator.__index = Animator

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

function Animator:_setUp()
	for _, child in self.Model.Animations:GetChildren() do
		if not string.find(child.Name, "Walk") then
			self._animations[child.Name] = Animation.new({
				Track = child,
				Target = self.Model.AnimationController.Animator,
				Animation = child,
				IgnorePriority = true,
				IsPersistent = true,
				Preload = true
			})
		end
	end
end

function Animator:_teleportExplosion()
	local clone = Drakobloxxer.TeleportExplosion:Clone()
	clone:PivotTo(self.Model.HumanoidRootPart.CFrame)
	clone.Parent = workspace.Trash

	for _, emitter in clone:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local emitDelay = emitter:GetAttribute("EmitDelay") or 0

		TimescaleUtilities.Delay(emitDelay, function()
			emitter:Emit(emitter:GetAttribute("EmitCount"))
		end)
	end

	TimescaleUtilities.CleanUp(clone, 5)
end

function Animator:_flash()
	local exposureCompensation = Lighting.ExposureCompensation

	TweenService:Create(Lighting, TweenInfo.new(0.06), { ExposureCompensation = 2 }):Play()
	TimescaleUtilities.Delay(0.06, function()
		TweenService:Create(Lighting, TweenInfo.new(6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			ExposureCompensation = exposureCompensation
		}):Play()
	end)
end

function Animator:_createBeam(p, p2)
	local clone = Death2:Clone()
	clone.Cylinder.Size = Vector3.new(p2, 400, p2)
	clone.Cylinder.Transparency = 0.5
	clone.flip.Transparency = 0.8
	clone.flip.Size = Vector3.new(p2 + 5, 400, p2 + 5)

	clone:PivotTo(p * clone:GetPivot().Rotation)

	return clone
end

function Animator:_animateVignette(data)
	VignetteStore.setAnimationData({
		transparency = data.transparency,
		tweenInfo = data.tweenInfo,
		color = data.color
	})
end

function Animator:_changeSkin()
	self._savedTexture = {}

	for _, part in self.Model:GetDescendants() do
		if not (part:IsA("BasePart") and part:GetAttribute("Phase2")) then
			continue
		end

		self._savedTexture[part] = part.TextureID
		part.TextureID = part:GetAttribute("Phase2")
	end
end

function Animator:_stopSound(childName: string)
	if self.Model.HumanoidRootPart:FindFirstChild(childName) then
		self.Model.HumanoidRootPart[childName]:Stop()
	else
		warn(`sound {childName} not found`)
	end
end

function Animator:_playSound(childName: string)
	if self.Model.HumanoidRootPart:FindFirstChild(childName) then
		self.Model.HumanoidRootPart[childName]:Play()
	else
		warn(`sound {childName} not found`)
	end
end

function Animator:_updateWalkSound()
	self.__currentWalkSound = self.WalkTrack:GetMarkerReachedSignal("Stomp"):Connect(function()
		self.Model.HumanoidRootPart.FootStep.PlaybackSpeed = Random.new():NextNumber(0.4, 0.6)
		self.Model.HumanoidRootPart.FootStep:Play()
		Shaker:Shake({ 0.1, 12, 0.1, 1 }, 0.2, 1)
	end)
end

function Animator:Initialize()
	self._stateManager = StateManager.new()
	self._attackFunctions = {}
	self._animations = {}

	if self.Replicator:Get("Phase") == 2 then
		self:_changeSkin()
	end

	self._currentWalkSound = nil

	task.defer(function()
		self:_updateWalkSound()
	end)

	self.Model.HumanoidRootPart:WaitForChild("RoarLoop"):Play()

	for _, sound in self.Model.HumanoidRootPart:GetChildren() do
		if not sound:IsA("Sound") then
			continue
		end

		sound.Volume *= 0.8
		sound.SoundGroup = SoundService.Enemies
	end

	self._stateManager:addStates({
		{
			name = "Idle",
			onEnter = function()
				if self._currentAttackModule then
					self._currentAttackModule:Clean()
					self._currentAttackModule = nil
				end
			end
		},
		{
			name = "Death",
			onEnter = function()
				if self._savedTexture then
					for _, part in self.Model:GetDescendants() do
						if not (part:IsA("BasePart") and part:GetAttribute("Phase2") and self._savedTexture[part]) then
							continue
						end

						part.TextureID = self._savedTexture[part]
					end
				end

				self.Model.HumanoidRootPart.RoarLoop:Stop()

				for _, animation in self._animations do
					animation:Stop()
				end

				self._animations.Death:Play()
				self:_playSound("Death")
				self:Delay(4)

				for _, part in self.Model:GetDescendants() do
					if not part:IsA("BasePart") then
						continue
					end

					part.Anchored = true
					TweenService:Create(part, TweenInfo.new(5.5, Enum.EasingStyle.Quad), {
						LocalTransparencyModifier = 1
					}):Play()
				end
			end
		}
	})

	self._animationSequence = {
		Phase2 = function()
			self:_playSound("Phase2")
			self._animations.RageMode:Play()
			self._stopAllAnimations = true
			self:_updateWalkSound()
		end,
		Teleport_Out = function()
			self:_playSound("Teleport")

			self._animations.Teleport_Out:Play()

			local clone = Drakobloxxer.MainBeam:Clone()
			clone:ScaleTo(2)
			clone.Parent = workspace.Trash
			clone:PivotTo(CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition) * CFrame.Angles(0, 0, 1.5707963267948966))

			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("ParticleEmitter") then
					descendant.Enabled = true
					TimescaleUtilities.Delay(1, function()
						descendant.Enabled = false
					end)
				end

				if not descendant:IsA("Light") then
					continue
				end

				TweenService:Create(descendant, TweenInfo.new(1), { Brightness = 25 }):Play()
				TimescaleUtilities.Delay(1, function()
					TweenService:Create(descendant, TweenInfo.new(1), { Brightness = 0 }):Play()
				end)
			end

			TimescaleUtilities.CleanUp(clone, 10)
		end,
		Teleport_In = function()
			self._animations.Teleport_In:Play()

			self:_animateVignette({
				transparency = 0.6,
				tweenInfo = TweenInfo.new(0.7, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				color = Color3.fromRGB(255, 55, 212)
			})

			TimescaleUtilities.Delay(0.7, function()
				self:_animateVignette({
					transparency = 1,
					tweenInfo = TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
					color = Color3.fromRGB(255, 55, 212)
				})
			end)

			Shaker:Shake({ 1, 30, 0, 1.5 }, 0.1, 4)
		end,
		BigLaserStop = function()
			self._animations.BigLaser:Stop(0.4)

			local crystal = self.Model.Crystal

			crystal.Flare.Flare.Enabled = false

			local bigLaser = workspace.Terrain:FindFirstChild("BigLaser")

			if bigLaser then
				bigLaser:Destroy()
			end

			for _, effect in crystal.DeathBeam:GetChildren() do
				if effect:IsA("ParticleEmitter") then
					effect.Enabled = false
				end

				if effect:IsA("Beam") then
					effect.Enabled = false
				end
			end

			for _, child in crystal.Once:GetChildren() do
				child:Emit(1)
			end

			TweenService:Create(crystal.Flare.Light, TweenInfo.new(0.05), { Brightness = 25 }):Play()
			TimescaleUtilities.Delay(0.05, function()
				TweenService:Create(
					crystal.Flare.Light,
					TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 0 }
				):Play()
			end)
		end,
		BigLaser = function()
			self:_playSound("NightmareBlast")
			self._animations.BigLaser:Play()

			local crystal = self.Model.Crystal

			crystal.Flare.Flare.Enabled = true

			local bigLaser = Instance.new("Attachment")
			bigLaser.Parent = workspace.Terrain
			bigLaser.Name = "BigLaser"
			bigLaser.WorldPosition = Vector3.new(0, 241.861, 0)

			for _, effect in crystal.DeathBeam:GetChildren() do
				if effect:IsA("ParticleEmitter") then
					effect.Enabled = true
				end

				if not effect:IsA("Beam") then
					continue
				end

				effect.Enabled = true
				effect.Attachment1 = bigLaser
			end

			for _, child in crystal.Once:GetChildren() do
				child:Emit(1)
			end

			crystal.Flare.Light.Enabled = true

			TweenService:Create(crystal.Flare.Light, TweenInfo.new(0.05), { Brightness = 25 }):Play()
			TimescaleUtilities.Delay(0.05, function()
				TweenService:Create(
					crystal.Flare.Light,
					TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 5 }
				):Play()
			end)
		end,
		MiniBeam = function()
			self:_playSound("LaserIntro")

			TimescaleUtilities.Delay(1, function()
				self:_playSound("LaserLoop")
			end)

			if self._stopAllAnimations then
				return
			end

			self._animations.SmallLaserIntro:Play()
			self._animations.SmallLaserLoop:Play()
		end,
		BeamOutro = function()
			local crystal = self.Model.Crystal

			crystal.Flare.Flare.Enabled = false
			TweenService:Create(crystal.Flare.Light, TweenInfo.new(0.05), { Brightness = 25 }):Play()
			TimescaleUtilities.Delay(0.05, function()
				TweenService:Create(
					crystal.Flare.Light,
					TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 0 }
				):Play()
			end)

			self._animations.SmallLaserLoop:Stop()
			self._animations.SmallLaserOutro:Play(0)
		end
	}

	self.Executables = {
		PlayAnimation = function(p)
			if self._animationSequence[p] then
				self._animationSequence[p]()
				return
			end

			if self._stopAllAnimations then
				return
			end

			self._animations[p]:Play()
		end,
		CrystalEffect = function(enabled)
			for _, child in self.Model.Crystal.Lighting:GetChildren() do
				child.Enabled = enabled
			end
		end,
		SummonEffect = function(position)
			EmitterManager.Emit("EnemyPurpleImpact", CFrame.new(position), 2)
		end,
		StormEffects = function()
			self:_playSound("NightmareStorm")

			for _, emitter in self.Model.LightingVFX:GetChildren() do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				emitter.Enabled = true

				TimescaleUtilities.Delay(3, function()
					emitter.Enabled = false
				end)
			end
		end,
		UnlockAnimations = function()
			self._stopAllAnimations = false
		end,
		ChangeState = function(p, ...)
			if not self._stateManager._states[p] then
				return
			end

			self._stateManager:changeState(p, ...)
		end,
		Phase2SkinSwitch = function()
			self:_changeSkin()
		end,
		Projectile = function(p, position, p2)
			local v = CFrame.new()

			local clone = Drakobloxxer.Projectile:Clone()
			clone.Parent = workspace
			clone:PivotTo(CFrame.new(Vector3.new(), position))

			clone.Skull.Loop:Play()

			local renderSteppedConnection = nil
			local total = 0
			local RunService2 = game:GetService("RunService")
			renderSteppedConnection = RunService2.RenderStepped:Connect(function(dt)
				total += dt / p2

				if clone and clone.Parent and not (total >= 1) then
					local cframe = CFrame.new(math.noise(total) * 25, math.noise(total * 2) * 12, 0)

					local lerped = p:Lerp(position, total)

					local v2 = CFrame.new(lerped) * cframe

					local v3 = (v.Position - v2.Position).Unit * 2

					clone:PivotTo(CFrame.new(v2.Position, v2.Position - v3))

					v = v2
				else
					if clone and clone.Parent then
						EmitterManager.Emit("EnemyPurpleImpact", CFrame.new(position), 2)

						clone:Destroy()
					end

					renderSteppedConnection:Disconnect()
				end
			end)
		end,
		TeleportEffect = function(position)
			local clone = Drakobloxxer.TeleportEffects:Clone()
			clone.Parent = workspace.Trash

			local v = { progress = 0.001 }

			clone.Finish:ScaleTo(0.001)
			clone.Start:ScaleTo(0.001)

			spr.target(v, 0.3, 4, { progress = 1 })

			local heartbeatConnection = RunService.Heartbeat:Connect(function()
				clone.Start:ScaleTo(v.progress)
				clone.Finish:ScaleTo(v.progress)

				clone.Start:PivotTo(CFrame.new(self.Model.Crystal.Position))
			end)

			clone.Finish:PivotTo(CFrame.new(position) * CFrame.new(0, 8, 0))

			self:Delay(3)

			spr.target(v, 1, 0.5, { progress = 0.001 })

			self:Delay(3)

			heartbeatConnection:Disconnect()
			clone:Destroy()
		end,
		LaneSwitch = function(pathName, pathDistance)
			self.PathDistance = pathDistance

			self.PathName = pathName
			self:RefreshPath(nil, nil, true)

			local position = self.Position
			local scalar = self.Path:GetScalar(pathDistance + 1)

			self.LastPosition = scalar

			local cframe = CFrame.new(position, scalar) * CFrame.new(0, self.Height + 1, 0)

			EffectsController.GroundSmash(CFrame.new(position), 50)

			local folder = self:_createBeam(CFrame.new(position), 50)
			folder.Parent = workspace.Trash

			for _, part in folder:GetDescendants() do
				if part:IsA("BasePart") then
					TweenService:Create(part, TweenInfo.new(0.3), { Size = Vector3.new(0, 400, 0) }):Play()
				end
			end

			self:_flash()

			self:_teleportExplosion()

			self.Model.HumanoidRootPart.CFrame = cframe

			TimescaleUtilities.CleanUp(folder, 0.5)
		end,
		Face = function(p)
			local vector3 = Vector3.new(p.X, self.Model.HumanoidRootPart.Position.Y, p.Z)
			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
				{
					CFrame = CFrame.new(self.Model.HumanoidRootPart.Position, vector3)
				}
			):Play()
		end,
		CleanMiniBeam = function()
			self:_playSound("LaserOutro")
			self:_stopSound("LaserLoop")

			if self._beamLoop then
				self._beamLoop:Disconnect()
			end

			if self.Model:FindFirstChild("Beam") then
				local beam = self.Model.Beam
				beam.Parent = workspace.Trash

				for _, child in beam.Once:GetChildren() do
					child:Emit(1)
				end

				for _, effect in beam:GetDescendants() do
					if effect:IsA("Beam") or effect:IsA("ParticleEmitter") then
						effect.Enabled = false
					end
				end

				TimescaleUtilities.CleanUp(beam, 3)
			end
		end,
		MiniBeamLoop = function(data)
			task.spawn(function()
				local crystal = self.Model.Crystal

				crystal.Flare.Flare.Enabled = true
				crystal.Flare.Light.Enabled = true
				crystal.Flare.Light.Brightness = 0
				TweenService:Create(crystal.Flare.Light, TweenInfo.new(0.05), { Brightness = 25 }):Play()
				TimescaleUtilities.Wait(0.05)
				TweenService:Create(
					crystal.Flare.Light,
					TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 5 }
				):Play()
			end)

			local cframe = CFrame.new(self.Model.Crystal.Position)

			local clone = Drakobloxxer.Beam:Clone()

			for _, child in clone.Once:GetChildren() do
				child:Emit(1)
			end

			clone.Parent = self.Model
			clone.CFrame = cframe

			local v = {
				["Front"] = CFrame.new(0, 0, -data.Range),
				Back = CFrame.new(0, 0, data.Range),
				Left = CFrame.new(-data.Range, 0, 0),
				Right = CFrame.new(data.Range, 0, 0)
			}

			local clones = {}
			local total = 0
			local v2 = 0

			for k, _ in v do
				local clone2 = Drakobloxxer.BeamDrag:Clone()
				clone2:ScaleTo(data.Size / 2)
				clone2.Parent = clone
				clones[k] = clone2
			end

			self._beamLoop = RunService.Stepped:Connect(function(_, dt)
				total += dt * data.RotationSpeed * GameState.TimeScale
				v2 = math.clamp(v2 + dt * 2, 0, 1)

				clone.Enable.WorldPosition = self.Model.Crystal.Position

				for k, v3 in v do
					local v4 = cframe * CFrame.Angles(0, math.rad(total), 0)
					local position = (v4 * v3 * CFrame.new(0, -data.Y, 0)).Position

					local raycastResult = workspace:Raycast(v4.Position, position - v4.Position, raycastParams)

					if raycastResult then
						position = raycastResult.Position
					end

					local cframe2 = CFrame.new(v4.Position:Lerp(position, v2))

					clone[k].WorldCFrame = cframe2

					clones[k]:PivotTo(cframe2)
				end
			end)
		end,
		BigLaserEffect = function(_: number)
			local clone = Drakobloxxer.BigBeam:Clone()

			clone.CFrame = CFrame.new(0, 0, 0)

			local clone2 = Drakobloxxer.MainBeam:Clone()
			clone2:PivotTo(CFrame.new(0, 0.1, 0) * CFrame.Angles(0, 0, 1.5707963267948966))
			clone2:ScaleTo(3)
			clone2.Parent = workspace.Trash

			for _, light in clone2:GetDescendants() do
				if light:IsA("Light") then
					light.Brightness = 35
				end
			end

			clone.Parent = workspace.Trash
			Shaker:Shake({ 1, 20, 0, 1.5 }, 0.1, 7)

			self:_flash()

			TimescaleUtilities.Delay(4, function()
				for _, effect in clone:GetDescendants() do
					if effect:IsA("ParticleEmitter") then
						effect.Enabled = false
					end

					if effect:IsA("Beam") then
						TweenService:Create(
							effect,
							TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
							{ Width0 = 0, Width1 = 0 }
						):Play()
					end
				end

				TimescaleUtilities.CleanUp(clone, 3)
				TimescaleUtilities.CleanUp(clone2, 6)
			end)

			TimescaleUtilities.Delay(1, function()
				for _, light in clone2:GetDescendants() do
					if light:IsA("Light") then
						TweenService:Create(
							light,
							TweenInfo.new(6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
							{ Brightness = 0 }
						):Play()
					end
				end
			end)
		end,
		PlaySound = function(p)
			self:_playSound(p)
		end
	}

	self._stateManager:changeState("Idle")
	self:_setUp()
end

return Animator