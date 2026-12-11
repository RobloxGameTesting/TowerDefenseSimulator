local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local BlackOut = require(ReplicatedStorage.Client.Interfaces.Stores.Game.BlackOut)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local FakeKickStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.FakeKickStore)
local GlitchScreenStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.GlitchScreenStore)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local Effects = require(script.Effects)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TVStatic = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TVStatic)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local VignetteStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.VignetteStore)
local LocalPlayer = Players.LocalPlayer

local Shards = ReplicatedStorage.Assets.Effects.Mob.FallenKing.Shards

local Animator = {}
Animator.__index = Animator

local v = { Color3.fromRGB(255, 50, 238), Color3.fromRGB(0, 16, 22), Color3.new(1, 1, 1) }

local tweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)

local animation = Instance.new("Animation")
animation.AnimationId = "rbxassetid://15633504956"

local animation2 = Instance.new("Animation")
animation2.AnimationId = "rbxassetid://15633509599"

local track = nil
local track2 = nil

local v2 = { "Walk", "RageWalk" }

function Animator:_playSound(childName: string)
	local sound = self.Model.HumanoidRootPart:FindFirstChild(childName)

	if not (sound and sound:IsA("Sound")) then
		warn(`sound {childName} not found!`)
	elseif sound.Looped then
		sound:Play()
	else
		EasySound.Play({
			id = sound.SoundId,
			volume = sound.Volume,
			playbackSpeed = sound.PlaybackSpeed,
			parent = self.Model.HumanoidRootPart,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})
	end
end

function Animator:_playAnimation(p: string)
	for _, animation3 in self.Animations do
		animation3:Stop()
	end

	local animationCallback = self._animationCallbacks[p]

	if animationCallback then
		animationCallback.Start()
	end

	self.Animations[p]:Play()
end

function Animator:_emit(instance)
	for _, child in instance:GetChildren() do
		child:Emit(child:GetAttribute("EmitCount"))
	end
end

function Animator:_getPosition()
	return self.Model.HumanoidRootPart.Node.WorldPosition
end

function Animator:_lighting()
	task.spawn(function()
		local position = self:_getPosition()

		for _ = 1, 12 do
			local v3 = math.random(-15, 15)
			local start = position + Vector3.new(v3, 50, v3)
			local v4 = position + Vector3.new(v3, 0, v3)
			Laser:Lightning({
				Color = v[math.random(1, #v)],
				Start = start,
				End = v4,
				Lifetime = 0.75,
				Offset = Random.new():NextNumber(0.25, 0.5),
				minWidth = 0.15000000000000002,
				maxWidth = 0.30000000000000004,
				Bursts = 2
			})
			TimescaleUtilities.Wait(0.25)
		end
	end)
end

function Animator:_rageEffects(p: number)
	self:_animateVignette({
		transparency = 0.6,
		tweenInfo = TweenInfo.new(0.7, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		color = Color3.fromRGB(255, 126, 244)
	})

	TimescaleUtilities.Delay(0.7, function()
		self:_animateVignette({
			transparency = 1,
			tweenInfo = TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			color = Color3.fromRGB(255, 126, 244)
		})
	end)

	local position = self:_getPosition()
	EffectsController.GroundSmash(CFrame.new(position), p)
	self:_emit(self.Model.HumanoidRootPart[self.phase])
	Shaker:Shake({ 3, 10, 0, 1.5 }, 0.1, 1)

	TweenService:Create(workspace.CurrentCamera, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		FieldOfView = 65
	}):Play()

	self:Delay(0.18, function()
		TweenService:Create(
			workspace.CurrentCamera,
			TweenInfo.new(6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
			{ FieldOfView = 70 }
		):Play()
	end)
end

function Animator:_setUpAnimations()
	self.Animations = {}

	for _, animation3 in self.Model.Animations:GetChildren() do
		if not animation3:IsA("Animation") or table.find(v2, animation3.Name) then
			continue
		end

		self.Animations[animation3.Name] = Animation.new({
			Track = animation3,
			Target = self.Model.AnimationController.Animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true,
			Callback = function()
				if not self._animationCallbacks[animation3.Name] then
					return
				end

				self._animationCallbacks[animation3.Name].End()
			end
		})
	end
end

function Animator:_displayComets(items)
	EmitterManager.Emit("SnowExplosionSmall", CFrame.new(self:_getPosition()) * CFrame.new(0, 30, 0), 10)

	EmitterManager.Emit("Storm", CFrame.new(self:_getPosition()) * CFrame.new(0, 30, 0), 10, nil, nil, nil, {
		priority = "Telegraph"
	})

	for _, position in items do
		TimescaleUtilities.Wait(Random.new():NextNumber(0.05, 0.1))

		local clone = Shards:GetChildren()[math.random(1, #Shards:GetChildren())]:Clone()
		clone.Color = v[math.random(1, #v)]

		local cframe = CFrame.new(position + Vector3.new(0, 1, 0) * math.random(35, 45))
		local cframe2 = CFrame.new(position)

		clone.CFrame = cframe

		task.spawn(function()
			local guid = HttpService:GenerateGUID(false)

			AreaIndicatorStore.create(guid, {
				type = "full",
				radius = 2,
				tweenInfo = tweenInfo,
				lifeTime = tweenInfo.Time,
				color3 = Color3.fromRGB(255, 0, 64),
				position = cframe2.Position,
				fadeInTime = 0.35
			})

			TimescaleUtilities.Wait(tweenInfo.Time + 1)

			AreaIndicatorStore.remove(guid)
		end)

		TweenService:Create(clone, tweenInfo, {
			CFrame = cframe2 * CFrame.Angles(0, math.rad((math.random(0, 360))), 0),
			Size = clone.Size * 0.4
		}):Play()

		clone.Parent = workspace

		TimescaleUtilities.Delay(1.5, function()
			for _, child in clone.Center:GetChildren() do
				child:Emit(child:GetAttribute("EmitCount"))
			end

			Shaker:Shake({ 1.3, 20.5, 0.1, 1 }, 0.3, 0.2)
			clone.Transparency = 1

			if clone:FindFirstChild("Impact") and clone.Impact:IsA("Sound") then
				EasySound.Play({
					id = clone.Impact.SoundId,
					volume = clone.Impact.Volume,
					playbackSpeed = clone.Impact.PlaybackSpeed,
					parent = clone,
					destroyOnEnd = true,
					soundGroupName = clone.Impact.SoundGroup and clone.Impact.SoundGroup.Name or nil
				})
			end

			task.delay(4, function()
				clone:Destroy()
			end)
		end)
	end
end

function Animator:_animateVignette(data)
	VignetteStore.setAnimationData({
		transparency = data.transparency,
		tweenInfo = data.tweenInfo,
		color = data.color
	})
end

function Animator:_toggleSounds(flag: boolean)
	if flag then
		if not self._volumes then
			return
		end

		for _, child in SoundService:GetChildren() do
			pcall(function()
				child.Volume = self._volumes[child]
			end)
		end
	else
		self._volumes = {}

		for _, child in SoundService:GetChildren() do
			pcall(function()
				self._volumes[child] = child.Volume
				child.Volume = 0
			end)
		end
	end
end

function Animator:Initialize()
	self:_setUpAnimations()

	self._effect = self.Model.Torso
	self.phase = 1
	self._time = Lighting.ClockTime

	self._animationCallbacks = {
		SwordSpin = {
			Start = function()
				if self.phase == 2 then
					self.Model.model2.Sword.Trail1.Enabled = true
					self.Model.model2.Sword.Trail2.Enabled = true
				else
					self.Model.Sword.Trail1.Enabled = true
					self.Model.Sword.Trail2.Enabled = true
				end
			end,
			End = function()
				if self.phase == 2 then
					self.Model.model2.Sword.Trail1.Enabled = false
					self.Model.model2.Sword.Trail2.Enabled = false
				else
					self.Model.Sword.Trail1.Enabled = false
					self.Model.Sword.Trail2.Enabled = false
				end
			end
		}
	}

	if self.Replicator:Get("RageWalk") then
		self.Model.model2.Shield.Transparency = 1
		self.Model.model2.Shield["Shield.001"].Transparency = 1
	end

	self.Executables = {
		PlaySound = function(p: string)
			self:_playSound(p)
		end,
		ClearEffects = function()
			TVStatic.setEnabled(false)
		end,
		CharacterAnimate = function(p)
			local character = LocalPlayer.Character

			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

			if humanoidRootPart then
				humanoidRootPart.Anchored = true
				local tween = TweenService:Create(
					humanoidRootPart,
					TweenInfo.new(8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
					{
						CFrame = humanoidRootPart.CFrame + Vector3.new(0, 12 * -p, 0)
					}
				)

				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")

				if not track then
					track = animator and animator:LoadAnimation(animation)
				end

				if not track2 then
					track2 = animator and animator:LoadAnimation(animation2)
				end

				if track and track2 and p == -1 then
					track:Play()
					track.Stopped:Connect(function()
						track2:Play()
					end)
					tween:Play()
				end

				if p == 1 then
					humanoidRootPart.Anchored = false

					if track then
						track:Stop()
						track = nil
					end

					if track2 then
						track2:Stop()
						track2 = nil
					end
				end
			end
		end,
		Blackout = function()
			self:_toggleSounds(false)

			FakeKickStore.setEnabled(
				true,
				"You were kicked from this experience: Defeating the Fallen King\n(Error Code: 267)"
			)

			task.delay(5, function()
				EasySound.Play({
					id = 18726498624,
					volume = 0.75,
					parent = self.Model.HumanoidRootPart,
					destroyOnEnd = true,
					soundGroupName = "Enemies"
				})
			end)

			if self._effects then
				task.cancel(self._randomBrightness)

				for _, effect in self._effects do
					effect:Destroy()
				end
			end

			BlackOut.setEnabled(true)
		end,
		["Hidden Wave Intro"] = function()
			EasySound.Play({
				id = 18726499158,
				volume = 0.75,
				parent = self.Model.HumanoidRootPart,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			TVStatic.setEnabled(true)

			local create = Create("ColorCorrectionEffect", {
				Name = "HiddenWave",
				Parent = Lighting
			})

			create:AddTag("DONT_TOUCH")

			local create2 = Create("ColorCorrectionEffect", {
				Name = "HiddenWave2",
				Parent = Lighting
			})

			create2:AddTag("DONT_TOUCH")

			local create3 = Create("ColorCorrectionEffect", {
				Name = "HiddenWave3",
				Parent = Lighting
			})

			create3:AddTag("DONT_TOUCH")

			local thread = task.spawn(function()
				while task.wait(Random.new():NextNumber(0.1, 0.2)) do
					create3.Brightness = 0.02
					task.wait(0.01)
					create3.Brightness = 0
				end
			end)

			GlitchScreenStore.setEnabled(true)

			TimescaleUtilities.Delay(1, function()
				GlitchScreenStore.setEnabled(false)
			end)

			self._effects = { create, create2, create3 }

			self._randomBrightness = thread

			TweenService:Create(create2, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
				Saturation = -1,
				Brightness = -0.1,
				TintColor = Color3.fromRGB(222, 90, 255)
			}):Play()

			TweenService:Create(create, TweenInfo.new(26, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Contrast = 15
			}):Play()

			TweenService:Create(
				workspace.CurrentCamera,
				TweenInfo.new(26, Enum.EasingStyle.Linear, Enum.EasingDirection.In),
				{ FieldOfView = 120 }
			):Play()
		end,
		Death = function()
			self:_playAnimation("Death")
			self:_playSound("DeathFull")

			TimescaleUtilities.Delay(3, function()
				Effects.DeathEffect(self)
			end)

			self:Delay(3)

			TVStatic.setEnabled(false)

			if Lighting:FindFirstChild("FallenAtmosphere") then
				TweenService:Create(Lighting.FallenAtmosphere, TweenInfo.new(5), {
					Density = 0,
					Glare = 0,
					Haze = 0
				}):Play()

				TweenService:Create(Lighting, TweenInfo.new(5), { ClockTime = self._time }):Play()

				local fallenVFX = workspace.CurrentCamera:FindFirstChild("FallenVFX")

				if fallenVFX then
					for _, child in fallenVFX:GetChildren() do
						child.Enabled = false
					end
				end
			end

			for _, descendant in self.Model:GetDescendants() do
				if descendant:IsA("ParticleEmitter") or descendant:IsA("Light") then
					descendant.Enabled = false
				end
			end

			for _, part in self.Model:GetDescendants() do
				if part:IsA("BasePart") and part.Transparency ~= 1 then
					TweenService:Create(part, TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
						Transparency = 1
					}):Play()
				end
			end

			for _, child in self.Model.HumanoidRootPart.Vanish:GetChildren() do
				self:Delay(2, function()
					child.Enabled = true
					self:Delay(1)
					child.Enabled = false
				end)
			end

			for _, child in self.Model.Sword.Vanish:GetChildren() do
				self:Delay(2, function()
					child.Enabled = true
					self:Delay(1)
					child.Enabled = false
				end)
			end
		end,
		Revive = function()
			self:_toggleSounds(true)

			BlackOut.setEnabled(false)

			FakeKickStore.setEnabled(false)

			self.phase = 2
			self._effect = self.Model.model2.Torso

			Effects.phase2(self)

			Effects.splines(self)

			local v3 = self.Path:GetScalar(self.PathDistance - 1) + Vector3.new(0, self.PositionOffset.Y, 0)
			local scalar = self.Path:GetScalar(self.PathDistance + 1)
			local vector3 = Vector3.new(scalar.X, v3.Y, scalar.Z)
			local cframe = CFrame.new(v3, vector3)
			self.Model:PivotTo(cframe)
			self.Rotation = cframe.Rotation

			self:_playAnimation("SpawnIn")
			self:_playSound("Intro")

			TimescaleUtilities.Delay(1, function()
				self:_rageEffects(60)
			end)

			TimescaleUtilities.Delay(2, function()
				for _, child in self.Model.model2.Outfit.Eyes:GetChildren() do
					if child:FindFirstChild("Shine") then
						child.Shine.Enabled = true
					end

					if child:FindFirstChild("Flare_Flash") then
						child.Flare_Flash:Emit(1)
					end
				end
			end)

			for _, child in self.Model.HumanoidRootPart.Aura_PhaseTwo:GetChildren() do
				child.Enabled = true
			end

			for _, part in self.Model.model2:GetDescendants() do
				if part:IsA("BasePart") then
					TweenService:Create(part, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Transparency = 0
					}):Play()
				end
			end
		end,
		FadeAway = function()
			self:_playAnimation("FadeAway")
			self:_playSound("Phase1Death")

			for _, child in self.Model.HumanoidRootPart.Vanish:GetChildren() do
				self:Delay(2, function()
					child.Enabled = true
					self:Delay(1)
					child.Enabled = false
				end)
			end

			for _, child in self.Model.Sword.Vanish:GetChildren() do
				self:Delay(2, function()
					child.Enabled = true
					self:Delay(1)
					child.Enabled = false
				end)
			end

			self:Delay(1.25, function()
				self:_animateVignette({
					transparency = 0.6,
					tweenInfo = TweenInfo.new(0.7, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					color = Color3.fromRGB(126, 236, 255)
				})

				TimescaleUtilities.Delay(0.7, function()
					self:_animateVignette({
						transparency = 1,
						tweenInfo = TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						color = Color3.fromRGB(126, 236, 255)
					})
				end)

				local position = self:_getPosition()
				EffectsController.GroundSmash(CFrame.new(position), 20)
				self:_emit(self.Model.HumanoidRootPart[self.phase])
				Shaker:Shake({ 3, 10, 0, 1.5 }, 0.1, 1)

				TweenService:Create(
					workspace.CurrentCamera,
					TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ FieldOfView = 65 }
				):Play()

				self:Delay(0.18, function()
					TweenService:Create(
						workspace.CurrentCamera,
						TweenInfo.new(6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ FieldOfView = 70 }
					):Play()
				end)

				for _, part in self.Model:GetDescendants() do
					if part:IsA("BasePart") and part.Transparency ~= 1 then
						TweenService:Create(part, TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
							Transparency = 1
						}):Play()
					end
				end
			end)

			self:Delay(20)
		end,
		SwingVFX = function()
			self:_playSound(`SwordSwing{self.phase}`)

			self:Wait(0.73)
			self:_emit(self._effect[1])
			self:Wait(0.7)
			self:_emit(self._effect[2])
			self:Wait(1)
			self:_emit(self._effect[3])
		end,
		FallenComet = function(p)
			self:_playAnimation("CometSummon")
			self:_playSound("ShardAttack")
			self:Delay(0.75)
			self:_lighting()
			task.spawn(function()
				self:_displayComets(p)
			end)
			local ground = self.Model.Sword.Ground

			if self.phase == 2 then
				ground = self.Model.model2.Sword.Ground
			end

			self:_emit(ground)

			Shaker:Shake({ 2, 30, 0.1, 1 }, 0.1, 0.5)
			self:Delay(2.7)
			self:_emit(ground)
			Shaker:Shake({ 2, 30, 0.1, 1 }, 0.1, 0.5)
		end,
		AreaIndicator = function(radius: number, desiredAngle: number, cframe: CFrame, lifeTime: number)
			local guid = HttpService:GenerateGUID(false)

			AreaIndicatorStore.create(guid, {
				type = "normal",
				radius = radius,
				initialAngle = 0,
				desiredAngle = desiredAngle,
				color3 = Color3.fromRGB(255, 0, 64),
				cframe = cframe * CFrame.new(0, -3.5, 0),
				tweenInfo = TweenInfo.new(0.25),
				lifeTime = lifeTime
			})

			TimescaleUtilities.Wait(lifeTime + 1)

			AreaIndicatorStore.remove(guid)
		end,
		PlayAnimation = function(p: string)
			self:_playAnimation(p)
		end,
		Rage = function(p: number)
			task.spawn(function()
				self:Delay(1.25)
				self:_rageEffects(p)
			end)
			self:_playAnimation("Rage")
			self:_playSound("RageStomp")
			self:Delay(1)
			TweenService:Create(
				self.Model.model2.Shield,
				TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{ Transparency = 1 }
			):Play()
			TweenService:Create(
				self.Model.model2.Shield["Shield.001"],
				TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{ Transparency = 1 }
			):Play()
		end,
		LookAt = function(vector3: Vector3)
			local position = self.Model.PrimaryPart.Position
			TweenService:Create(
				self.Model.PrimaryPart,
				TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{
					CFrame = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))
				}
			):Play()
		end
	}
end

return Animator