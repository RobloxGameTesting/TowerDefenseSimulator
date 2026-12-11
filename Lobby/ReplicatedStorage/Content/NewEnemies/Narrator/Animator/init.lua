local ContentProvider = game:GetService("ContentProvider")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local GlobalBus = require(ReplicatedStorage.Shared.Modules.GlobalBus)
local HandClientClass = require(script.HandClientClass)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local VignetteStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.VignetteStore)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local Narrator = ReplicatedStorage.Assets.Effects.Mob.Narrator
local Producer = ReplicatedStorage.Assets.Effects.Mob.Producer
local LocalPlayer = Players.LocalPlayer

local v = {
	Stomp = { Volume = 0.5 }
}

local v2 = {
	Shoot = 93704949210035,
	SummonAPCs = 137078319439767,
	CallToWar = 74891254412445,
	Stomp = 17284713381
}

local v3 = {
	HandSlam = 120554272138045,
	HandLaser = 125580591230947,
	MiniHandSummon = 75756328963396,
	BaseAttackCharge = 76206944707143,
	BaseAttackShoot = 87216640217606,
	BaseAttackHit = 124617607903379,
	BaseAttackFlameBall = 118051745175595,
	RageMode = 70630697760549,
	Stun = 112811207906968,
	Death = 104888589162594
}

local v4 = { BaseAttackCharge = true, BaseAttackShoot = true, BaseAttackHit = true }

local Animator = {}
Animator.__index = Animator

local create = Create("ColorCorrectionEffect", { Parent = Lighting })

local function curvedProgress(p: number, p2: number, value: number?) -- 1 equivalent call inferred from this helper
	if p2 <= 0 then
		return 0
	end

	return math.clamp(p / p2, 0, 1) ^ (value or 0.75)
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self:Delay(2, function()
		self._spotlight = self:createSpotlight(self.Model.PrimaryPart.Node.WorldPosition, 10, false)

		self.Maid:Mark(RunService.Heartbeat:Connect(function(_)
			self._spotlight:PivotTo(CFrame.new(self.Model.PrimaryPart.Node.WorldPosition))
		end))

		GlobalBus.Fire("ToggleMapLights", false)
		self.Maid:Mark(function()
			GlobalBus.Fire("ToggleMapLights", true)
		end)
	end)

	self.stateManager = StateManager.new()

	self.animations = {}
	self.legacySounds = {}
	self.sounds = {}

	for k, id in v2 do
		local v5 = EasySound.Create({
			id = id,
			name = k,
			audioGroup = "Enemies",
			parent = self.Model.PrimaryPart,
			volume = 2.8,
			looped = k == "Walk" or string.match(k, "Loop$")
		})

		if v[k] then
			for k2, v6 in v[k] do
				v5[k2] = v6
			end
		end

		self.sounds[k] = v5
	end

	for k, v5 in v3 do
		local v6 = v4[k]
		local parent

		if v6 then
			parent = LocalPlayer:WaitForChild("PlayerGui")
		else
			parent = self.Model.PrimaryPart
		end

		local create2 = Create("Sound", {
			Name = k,
			Volume = 2.8,
			SoundId = `rbxassetid://{v5}`,
			Looped = k == "Walk" or string.match(k, "Loop$"),
			Parent = parent,
			SoundGroup = SoundService.Enemies,
			RollOffMode = Enum.RollOffMode.Linear,
			RollOffMinDistance = 1,
			RollOffMaxDistance = 300
		})

		EasySound.bindTimeScale(create2)

		if v6 then
			self.Maid:Mark(create2)
		end

		self.legacySounds[k] = create2
	end

	for _, child in animations:GetChildren(), nil, nil do
		local v5 = Animation.new({
			Track = child,
			Target = animationController,
			IgnorePriority = true,
			Preload = true
		})

		self.animations[child.Name] = v5
	end

	task.spawn(function()
		ContentProvider:PreloadAsync(tbl.values(self.legacySounds))
	end)

	self.Maid:Mark(self.stateManager)

	local create2 = Create("Highlight", {
		Parent = self.Model,
		FillColor = Color3.fromRGB(255, 238, 0),
		OutlineColor = Color3.fromRGB(0, 0, 0),
		Enabled = true,
		OutlineTransparency = 1,
		FillTransparency = 1
	})

	local v5 = nil

	self.Replicator:GetStateChangedSignal("SpotLightsOnBoss"):Connect(function(p)
		v5 = p
	end)

	local v6 = 0

	self.Maid:Mark(RunService.Heartbeat:Connect(function(dt)
		local v7 = math.noise(os.clock() * 30) * 0.1
		local v8 = math.noise(os.clock() * 40) * 0.4

		local v9 = math.noise(os.clock() * 25) * 12

		if v5 then
			local v10 = v6
			local amountOn = v5.AmountOn
			local total = v5.Total
			v6 = math.lerp(v10, curvedProgress(amountOn, total, 1.5), dt * 2.5) -- inferred equivalent call

			self:_animateVignette({
				transparency = 1 - (v6 + v8 * v6) * 0.4,
				tweenInfo = TweenInfo.new(dt * 6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
				color = Color3.new(1, 1, 1):Lerp(Color3.fromRGB(255, 166, 0), v6)
			})

			Shaker:Shake({
				v6 * 0.65,
				55,
				0,
				7,
				4
			}, 0, 1)

			workspace.CurrentCamera.FieldOfView = math.lerp(
				workspace.CurrentCamera.FieldOfView,
				70 - (v6 * 20 + v9 * v6),
				dt * 2
			)

			create2.FillTransparency = math.lerp(create2.FillTransparency, 1 - v6 + v7, dt * 25)

			create2.OutlineTransparency = math.lerp(create2.OutlineTransparency, 1 - v6 + v7, dt * 25)
		else
			create2.FillTransparency = math.lerp(create2.FillTransparency, 1, dt * 1)
			create2.OutlineTransparency = math.lerp(create2.OutlineTransparency, 1, dt * 1)
		end
	end))

	self.Executables = {
		ChangeState = function(p: string, ...)
			self.stateManager:changeState(p, self, ...)
		end,
		SummonEffect = function(position)
			self.legacySounds.MiniHandSummon:Play()

			local clone = Narrator.SpawnEffects:GetChildren()[math.random(1, #Narrator.SpawnEffects:GetChildren())]:Clone()
			clone.Parent = workspace.Trash
			clone.CFrame = CFrame.new(position)
			EmitterManager.manualEmit(clone)
			clone.Parent = workspace
			TimescaleUtilities.CleanUp(clone, 5)
		end,
		StunEffect = function(position, p)
			local clone = Narrator.HandLaserStun:Clone()
			clone.Parent = workspace.Trash
			clone.HandLaserStun.Position = position
			clone:ScaleTo(0.01)

			local v7 = { progress = 0 }

			spr.target(v7, 0.75, 10, { progress = 1 })

			local renderSteppedConnection = RunService.RenderStepped:Connect(function(_)
				clone:ScaleTo((math.clamp(v7.progress, 0.01, 10)))
			end)

			TimescaleUtilities.CleanUp(clone, p)
			task.delay(6, function()
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
			end)
		end,
		Stunned = function(p)
			local v7 = p - workspace:GetServerTimeNow()

			self._baseMaid:Sweep()

			self.legacySounds.BaseAttackCharge:Stop()
			self.legacySounds.Stun:Play()

			TweenService:Create(create, TweenInfo.new(0.01), {
				Contrast = -10,
				TintColor = Color3.fromRGB(82, 229, 255)
			}):Play()

			TimescaleUtilities.Delay(0.012, function()
				self:_animateVignette({
					transparency = 0,
					tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
					color = Color3.fromRGB(64, 179, 255)
				})

				TimescaleUtilities.Delay(0.1, function()
					self:_animateVignette({
						transparency = 1,
						tweenInfo = TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						color = Color3.fromRGB(0, 0, 0)
					})
				end)

				TweenService:Create(create, TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
					Contrast = 0,
					TintColor = Color3.fromRGB(255, 255, 255)
				}):Play()
			end)

			TweenService:Create(
				workspace.CurrentCamera,
				TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ FieldOfView = 70 }
			):Play()

			self:_flash()

			for _, v8 in { "left", "right" } do
				local hand = self._hands[v8]
				hand:PlayAnimation("Stun")

				TimescaleUtilities.Delay(v7, function()
					hand:PlayAnimation("StunEnd")
					hand:StopAnimation("Stun")
				end)

				hand.handModel.Mesh.Material = Enum.Material.Neon
				TweenService:Create(
					hand.handModel.Mesh,
					TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Color = Color3.fromRGB(72, 182, 255) }
				):Play()

				TimescaleUtilities.Delay(0.17, function()
					hand.handModel.Mesh.Material = Enum.Material.Plastic

					TweenService:Create(
						hand.handModel.Mesh,
						TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Color = Color3.fromRGB(252, 250, 255) }
					):Play()
				end)
			end

			self:_cancelAnimateLoop(0)
			local v8 = self:animate("StunIntro")
			local v9 = self:animate("StunLoop")
			self:Wait(v7)
			v8:Stop(0)
			v9:Stop(0)
			self:animate("StunOutro")
		end,
		ShootBase = function(data)
			v5 = nil

			self.legacySounds.BaseAttackShoot:Play()

			self.animations.BaseAttackIntro:Stop(0)
			self:animate("BaseAttack")
			local position

			if self._flingBall then
				position = self._flingBall.Part.Position
				self._flingBall:Destroy()
				self._flingBall = nil
			end

			task.defer(function()
				TweenService:Create(
					workspace.CurrentCamera,
					TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ FieldOfView = 90 }
				):Play()

				TimescaleUtilities.Delay(0.1, function()
					TweenService:Create(
						workspace.CurrentCamera,
						TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ FieldOfView = 70 }
					):Play()
				end)

				self:_animateVignette({
					transparency = 0,
					tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
					color = Color3.fromRGB(218, 33, 33)
				})

				TimescaleUtilities.Delay(0.1, function()
					self:_animateVignette({
						transparency = 1,
						tweenInfo = TweenInfo.new(12, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						color = Color3.fromRGB(0, 0, 0)
					})
				end)
			end)

			self:_flash()

			self:Shake(2, 1.2)
			local v7 = {
				start = nil,
				goal = data.goal,
				dtMultiplier = data.dtMultiplier,
				gravity = data.gravity,
				velocity = data.velocity
			}

			local clone = Narrator.FlingBall.Part:Clone()
			clone.Parent = workspace.Trash
			clone.Position = position

			v7.start = clone.CFrame.Position

			ItemDrop.Drop(
				v7.start,
				v7.goal,
				clone,
				v7.dtMultiplier * Random.new():NextNumber(0.95, 1.05),
				v7.gravity,
				v7.velocity,
				function(_, p, p2)
					return CFrame.lookAt(p2, p).Rotation
				end
			):andThen(function()
				self.legacySounds.BaseAttackHit:Play()

				local clone2 = Narrator.BaseExplosion:Clone()
				clone2.Parent = workspace.Trash
				clone2.Position = data.goal
				EmitterManager.manualEmit(clone2)
				self:Shake(1, 0.3)
				clone:Destroy()

				TimescaleUtilities.CleanUp(clone2, 5)
			end)

			for _, v8 in { "left", "right" } do
				local hand = self._hands[v8]
				self[hand.handName .. "spring"].v += 7
				EmitterManager.manualEmit(hand.handModel.ParticleRef.MuzzleFlash.Value)
				hand:StopAnimation("ShootStart")
				hand:PlayAnimation("Shoot")

				hand.handModel.Mesh.Material = Enum.Material.Neon

				TweenService:Create(
					hand.handModel.Mesh,
					TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Color = Color3.fromRGB(255, 72, 133) }
				):Play()

				TimescaleUtilities.Delay(0.17, function()
					hand.handModel.Mesh.Material = Enum.Material.Plastic

					TweenService:Create(
						hand.handModel.Mesh,
						TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Color = Color3.fromRGB(252, 250, 255) }
					):Play()
				end)
			end
		end,
		AreaIndicator = function(p: number, radius: number, cframe: CFrame, lifeTime: number)
			local guid = HttpService:GenerateGUID(false)
			AreaIndicatorStore.create(guid, {
				type = p > 0 and "normal" or "full",
				radius = radius,
				initialAngle = p > 0 and 0 or false,
				desiredAngle = p > 0 and p,
				color3 = Color3.fromRGB(255, 0, 64),
				cframe = p > 0 and cframe,
				position = p == 0 and cframe.Position,
				tweenInfo = TweenInfo.new(0.25),
				lifeTime = lifeTime
			})

			self:Wait(lifeTime + 1)
			AreaIndicatorStore.remove(guid)
		end
	}

	local NarratorAnimatorStates = require(script:WaitForChild("NarratorAnimatorStates"))
	self.stateManager:addStates(NarratorAnimatorStates)
	self.stateManager:changeState("Walk", self)

	self._hands = {
		left = HandClientClass.new(self, "Left"),
		right = HandClientClass.new(self, "Right")
	}

	self:BindToStep("HandStep", function(p)
		for _, hand in self._hands do
			hand:Step(p)
		end
	end)

	self.Maid:Mark(function()
		for _, hand in self._hands do
			hand:Destroy()
		end
	end)
end

function Animator:_animateVignette(data)
	VignetteStore.setAnimationData({
		transparency = data.transparency,
		tweenInfo = data.tweenInfo,
		color = data.color
	})
end

function Animator:_animateLoop(p)
	local v5 = self:animate("Intro")
	local v6 = self:animate("Loop")

	self._delay = TimescaleUtilities.Delay(p, function()
		v5:Stop()
		v6:Stop()
		self:animate("Outro")
	end)
end

function Animator:_cancelAnimateLoop(p)
	if self._delay then
		task.cancel(self._delay)
		self._delay = nil
	end

	self:StopAnimation("Intro", p)
	self:StopAnimation("Loop", p)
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

function Animator:StopAnimation(p: string, p2)
	local animation = self.animations[p]

	if animation then
		animation:Stop(p2)
	end
end

function Animator:animate(p: string, value: number?)
	local animation = self.animations[p]

	if animation then
		animation:Play(value or 0.2, 1, 1)
	end

	return animation.Controller
end

function Animator.playSound(p, p2: string)
	local sound = p.sounds[p2]

	if sound then
		sound:Play()
	end
end

function Animator:Shake(p: number, p2: number)
	Shaker:Shake({ p, 10, 0.1, 1 }, p2, 0.25)
end

function Animator:createSpotlight(vector3: Vector3, p: number, flag: boolean)
	local width = p * 2 * 1.33
	local vector3_2 = Vector3.new(0.001, width, width)
	local clone

	if flag then
		clone = Producer.DebuffSpotlight:Clone()
	else
		clone = Producer.ProducerSpotlight:Clone()
	end

	clone.Size = Vector3.new(0.001, 0.001, 0.001)

	local lightRay = clone.LightRay
	local width0 = lightRay.Width0
	lightRay.Width0 = 0
	lightRay.Width1 = 0
	clone.Parent = workspace.CurrentCamera

	clone.CFrame = CFrame.new(vector3 + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, 1.5707963267948966)

	TweenService:Create(clone, TweenInfo.new(1), { Size = vector3_2 }):Play()

	TweenService:Create(lightRay, TweenInfo.new(1), { Width0 = width0, Width1 = width }):Play()

	local canvasGroup = clone.SurfaceGui.CanvasGroup
	canvasGroup.Transparency = 1
	TweenService:Create(canvasGroup, TweenInfo.new(3), { GroupTransparency = 0 }):Play()

	self.Maid:Mark(clone)

	return clone
end

function Animator.CameraShakeFromEnemy(p, p2: number)
	Shaker:Shake({ p2, 10, 0.1, 1 }, 0.1, 0.25, {
		position = p.Model.PrimaryPart.Position,
		radius = 30
	})
end

return Animator