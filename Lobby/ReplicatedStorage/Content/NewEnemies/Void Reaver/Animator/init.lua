local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local LightningBolt = require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local VignetteStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.VignetteStore)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local VoidReaver = ReplicatedStorage.Assets.Effects.Mob.VoidReaver

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	for _, model in VoidReaver:GetDescendants() do
		if model:GetAttribute("WorldPivot") and model:IsA("Model") then
			model.WorldPivot = model:GetAttribute("WorldPivot")
		end
	end

	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self.stateManager = StateManager.new()
	self.animations = {}
	self.sounds = {}

	for k, sound in self.Stats.Sounds do
		local sound2 = Instance.new("Sound")
		sound2.Name = k
		sound2.SoundId = "rbxassetid://" .. sound.id
		sound2.RollOffMaxDistance = self.Stats.SoundEmitter.RollOffMaxDistance
		sound2.RollOffMinDistance = self.Stats.SoundEmitter.RollOffMinDistance
		sound2.RollOffMode = self.Stats.SoundEmitter.RollOffMode
		sound2.Parent = self.Model.PrimaryPart
		sound2.Looped = sound.looped or false
		sound2.Volume = sound.volume or self.Stats.SoundEmitter.Volume or 0.5

		self.sounds[k] = sound2
	end

	function self:_playSound(p: string, flag: boolean)
		if flag then
			local clone = self.sounds[p]:Clone()
			clone.Parent = self.Model.PrimaryPart
			clone:Play()
			TimescaleUtilities.Delay(clone.TimeLength + 1, function()
				clone:Destroy()
			end)
		end

		local sound = self.sounds[p]

		if sound then
			sound:Play()
		end
	end

	function self._stopSound(p, p2: string)
		local sound = p.sounds[p2]

		if sound then
			sound:Stop()
		end
	end

	for _, child in animations:GetChildren(), nil, nil do
		local v = Animation.new({
			Track = child,
			Target = animationController,
			IgnorePriority = true,
			Preload = true,
			Entity = { TimeScaled = true }
		})

		self.animations[child.Name] = v
	end

	local function connectStompSound(p, object)
		if object then
			return object:GetMarkerReachedSignal("Stomp"):Connect(function()
				if not self:IsAlive() then
					return
				end

				if math.random() < 0.5 then
					self.sounds.stomp1:Play()
				else
					self.sounds.stomp2:Play()
				end

				self:_shakeProximity(3, 60)
			end)
		end

		return p.Controller:GetMarkerReachedSignal("Stomp"):Connect(function()
			if self._finalStand or not self:IsAlive() then
				return
			end

			if math.random() < 0.5 then
				self.sounds.stomp1:Play()
			else
				self.sounds.stomp2:Play()
			end

			self:_shakeProximity(3, 50)
		end)
	end

	task.defer(function()
		self.Maid:Mark(connectStompSound(nil, self.WalkTrack))
		self.Maid:Mark(connectStompSound(nil, self.RageWalkAnimation))
	end)

	self._connectStompSound = connectStompSound

	local VoidReaverAnimatorStates = require(script:WaitForChild("VoidReaverAnimatorStates"))
	self.stateManager:addStates(VoidReaverAnimatorStates)
	self.stateManager:changeState("Walk", self)

	function self:_fadeInSound(p: string, duration: number)
		local sound = self.sounds[p]

		if sound then
			sound.Volume = 0
			sound:Play()
			TweenService:Create(sound, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Volume = self.Stats.SoundEmitter.Volume or 0.5
			}):Play()
		end
	end

	function self:_fadeOutSound(p: string, duration: number)
		local sound = self.sounds[p]

		if sound then
			TweenService:Create(sound, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Volume = 0
			}):Play()

			TimescaleUtilities.Delay(duration, function()
				sound:Stop()
			end)
		end
	end

	self.Executables = {
		ShieldApplied = function()
			for _, emitter in self.Model.Shield:GetDescendants() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			self:_fadeInSound("healing", 0.5)
		end,
		ShieldRemoved = function()
			for _, emitter in self.Model.Shield:GetDescendants() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = false
				end
			end

			self:_fadeOutSound("healing", 0.5)
		end,
		ProjectileEffect = function(p, p2, p3, p4)
			local clone = VoidReaver.Wave:Clone()
			clone:PivotTo(CFrame.new(p2, p3))
			local rotation = clone:GetPivot().Rotation
			clone.Parent = workspace

			clone:ScaleTo(0.01)
			local v = { scale = 0.01 }

			spr.target(v, 0.3, 0.6, { scale = 1 })

			local time = ServerTicks.getTime()

			local heartbeatConnection = RunService.Heartbeat:Connect(function()
				clone:ScaleTo((math.max(v.scale, 0.01)))
			end)

			local v2 = time - p
			local heartbeatConnection2 = nil
			heartbeatConnection2 = RunService.Heartbeat:Connect(function()
				local v3 = ServerTicks.getTime() - time
				v2 += v3

				local v4 = p2:Lerp(p3, v2 / p4.ProjectileTime) + Vector3.new(0, 2.5, 0)
				clone:PivotTo(CFrame.new(v4) * rotation)

				if v2 >= p4.ProjectileTime then
					for _, descendant in clone:GetDescendants() do
						if descendant:IsA("BasePart") then
							TweenService:Create(descendant, TweenInfo.new(0.35), {
								Transparency = 1
							}):Play()
						end

						if descendant:IsA("ParticleEmitter") then
							descendant.Enabled = false
						end

						if descendant:IsA("Beam") then
							TweenService:Create(descendant, TweenInfo.new(0.35), {
								Width0 = 0,
								Width1 = 0
							}):Play()
						end
					end

					spr.target(v, 0.9, 0.8, { scale = 0 })

					TimescaleUtilities.Delay(3, function()
						clone:Destroy()
						heartbeatConnection:Disconnect()
					end)

					if heartbeatConnection2.Connected then
						heartbeatConnection2:Disconnect()
						heartbeatConnection2 = nil
					end
				end
			end)

			self.Maid:Mark(heartbeatConnection2)
		end,
		VoidRuptureEffect = function(cframe)
			local clone = VoidReaver.Slash:Clone()
			clone:PivotTo(cframe)

			local frame = clone.Part.SurfaceGui.Frame
			frame.UIScale.Scale = 0.2
			frame.Parent.Brightness = 0

			TweenService:Create(
				clone.Part.Light.PointLight,
				TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ Brightness = 25 }
			):Play()

			TweenService:Create(frame.Parent, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Brightness = 50
			}):Play()

			for _, image in frame:GetChildren() do
				if not image:IsA("ImageLabel") then
					continue
				end

				image.ImageTransparency = 1
				TweenService:Create(image, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					ImageTransparency = 0
				}):Play()

				TimescaleUtilities.Delay(1, function()
					TweenService:Create(image, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
						ImageTransparency = 1
					}):Play()
				end)
			end

			TweenService:Create(frame.UIScale, TweenInfo.new(0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Scale = 1
			}):Play()

			TimescaleUtilities.Delay(1, function()
				TweenService:Create(
					clone.Part.Light.PointLight,
					TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ Brightness = 0 }
				):Play()

				TweenService:Create(
					frame.UIScale,
					TweenInfo.new(0.65, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
					{ Scale = 0.1 }
				):Play()
			end)

			self:Delay(0.65, function()
				local v = { WorldPosition = clone.Part.Position, WorldAxis = Vector3.new(0, 0, 1) }

				local v2 = LightningBolt.new(clone.Part.Above, v, 25)
				v2.Thickness = 2
				v2.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 51, 177))
				})

				v2.MaxRadius = 1.25
				v2.PulseSpeed = 9.8
				v2.AnimationSpeed = 23

				TimescaleUtilities.Delay(0.22, function()
					v2:DestroyDissipate(0.85)
				end)

				EmitterManager.manualEmit(clone)
				TimescaleUtilities.CleanUp(clone, 4)
			end)

			clone.Parent = workspace
		end,
		Knocked = function(flag: boolean)
			self:_knockAnimation(flag)
		end,
		CurseTower = function(instance)
			local primaryPart = instance and instance.PrimaryPart

			if primaryPart then
				self:Face(primaryPart.Position, TweenInfo.new(0.5))
			end
		end,
		ChangeState = function(p: string, ...)
			self.stateManager:changeState(p, self, ...)
		end
	}
end

function Animator:_chargeSwordEffect(flag: boolean, value: number)
	if flag then
		local clone = VoidReaver.ChargeUp:Clone()
		clone:ScaleTo(value or 1)
		clone.PrimaryPart.RigidConstraint.Attachment1 = self.Model.SwordTip.Value

		for _, emitter in clone:GetDescendants() do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = true
			end
		end

		clone.Parent = workspace.Trash
		self._chargeEffect = clone
	elseif self._chargeEffect then
		for _, emitter in self._chargeEffect:GetDescendants() do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = false
			end
		end

		TimescaleUtilities.CleanUp(self._chargeEffect, 4)
	end
end

function Animator:_shakeProximity(p: number, radius: number)
	Shaker:Shake({ p, 15, 0, 1 }, 0.01, 0.6, {
		position = self.Model.PrimaryPart.Position,
		radius = radius
	})
end

function Animator._shake(_, data)
	return Shaker:Shake(
		{ data.mag, data.rough, data.fadeIn, data.posInfluence, data.rotInfluence },
		data.cancelTime,
		data.fadeOut
	)
end

function Animator:_emissiveTween(flag: boolean)
	for _, surfaceAppearance in self.Model:GetDescendants() do
		if
			not surfaceAppearance:IsA("SurfaceAppearance")
			or surfaceAppearance:IsDescendantOf(self.Model.RageObjects)
		then
			continue
		end

		if flag then
			TweenService:Create(
				surfaceAppearance,
				TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{ EmissiveTint = Color3.fromRGB(218, 85, 255) }
			):Play()
		else
			TweenService:Create(surfaceAppearance, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				EmissiveTint = Color3.fromRGB(0, 0, 0)
			}):Play()
		end
	end
end

function Animator:_knockAnimation(flag: boolean)
	if self._knockedThread then
		task.cancel(self._knockedThread)
		self._knockedThread = nil
	end

	if flag then
		TweenService:Create(
			workspace.CurrentCamera,
			TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			{ FieldOfView = 60 }
		):Play()

		TimescaleUtilities.Delay(0.1, function()
			TweenService:Create(
				workspace.CurrentCamera,
				TweenInfo.new(4, Enum.EasingStyle.Circular, Enum.EasingDirection.Out),
				{ FieldOfView = 70 }
			):Play()
		end)

		self:_animateVignette({
			transparency = 0,
			tweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			color = Color3.fromRGB(116, 66, 255)
		})

		TimescaleUtilities.Delay(0.05, function()
			self:_animateVignette({
				transparency = 1,
				tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				color = Color3.fromRGB(255, 255, 255)
			})
		end)

		for _, child in self.Model.RageBeams.Value:GetChildren() do
			child.Enabled = false
		end

		self:_emissiveTween(false)

		self:_playSound("rupture_cancel")

		local v = self:_playAnimation("DeathFake")

		if self._knockedLength then
			v:AdjustSpeed(self._knockedLength)
		end

		local length = v.Controller.Length

		if not self._knockedLength then
			self._knockedLength = v.Speed
		end

		self._knockedThread = TimescaleUtilities.Delay(length - 0.1, function()
			v:AdjustSpeed(0)
		end)
	else
		if self._didRage then
			for _, child in self.Model.RageBeams.Value:GetChildren() do
				child.Enabled = true
			end
		end

		self:_playSound("revive")

		self:_emissiveTween(true)
		self:_stopAnimation("DeathFake")
		self:_playAnimation("Revive")
	end
end

function Animator:_animateVignette(data)
	VignetteStore.setAnimationData({
		transparency = data.transparency,
		tweenInfo = data.tweenInfo,
		color = data.color
	})
end

function Animator:_playAnimation(p: string, p2: number?)
	local animation = self.animations[p]

	if animation then
		animation:Play(p2)
	end

	return animation
end

function Animator:_stopAnimation(p: string)
	local animation = self.animations[p]

	if animation then
		animation:Stop()
	end
end

return Animator