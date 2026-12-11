local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local random = Random.new()
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")
	local humanoidRootPart = self.Model:WaitForChild("HumanoidRootPart")
	local tamer = self.Model:WaitForChild("Tamer")
	local animations2 = tamer:WaitForChild("Animations")
	local animationController2 = tamer:WaitForChild("AnimationController")

	self._stateManager = StateManager.new()
	self._monsterAnimations = {}
	self:_loadAnimations(animations, animationController, self._monsterAnimations)

	self._animationEvents = {
		Stomp = function()
			Shaker:Shake({ 0.2, 10, 0, 1.5 }, 0.5, 1, {
				position = humanoidRootPart.Position,
				radius = 100
			})

			EasySound.Play({
				id = 17284713381,
				parent = humanoidRootPart,
				audioGroup = "Towers",
				playbackSpeed = random:NextNumber(0.5, 0.7),
				destroyOnEnd = true
			})
		end
	}

	self._tamerAnimations = {}
	self:_loadAnimations(animations2, animationController2, self._tamerAnimations)

	self._monsterAnimations.Idle:Play()
	self._tamerAnimations.Idle:Play()

	self._idleSound = EasySound.Play({
		id = 122886978415824,
		parent = humanoidRootPart,
		looped = true,
		soundGroupName = "Towers"
	})

	self:_walk(true)

	self.Executables = {
		Fire = function(vector3: Vector3)
			self:_walk(false)

			self._monsterAnimations.Fire:Play()

			local face = self:Face(vector3, TweenInfo.new(0.5))
			self.Rotation = CFrame.new() * face.Rotation

			EasySound.Play({
				id = 89315293569545,
				parent = humanoidRootPart,
				destroyOnEnd = true,
				soundGroupName = "Towers"
			})
		end,
		Swipe = function(vector3: Vector3, p: number)
			self:_walk(false)

			if p % 2 == 0 then
				self._monsterAnimations["Right Swipe"]:Play()
			else
				self._monsterAnimations["Left Swipe"]:Play()
			end

			local face = self:Face(vector3, TweenInfo.new(0.5))
			self.Rotation = CFrame.new() * face.Rotation

			EasySound.Play({
				id = 78052617806815,
				parent = humanoidRootPart,
				destroyOnEnd = true,
				playbackSpeed = random:NextNumber(0.8, 1.2),
				soundGroupName = "Towers"
			})
		end,
		Walk = function()
			self:_walk(true)
		end,
		Death = function()
			self:_walk(false)
			self._tamerAnimations.Death:Play()
			self._monsterAnimations.Death:Play()

			EasySound.Play({
				id = 92002284693447,
				parent = humanoidRootPart,
				destroyOnEnd = true,
				soundGroupName = "Towers"
			})

			TimescaleUtilities.Delay(2.9, function()
				local worldCFrame = humanoidRootPart.Node.WorldCFrame
				EffectsController.GroundSmash(worldCFrame * CFrame.new(0, 0, -2), 40)
				Shaker:Shake({ 2, 10, 0, 1.5 }, 0.5, 1, {
					position = worldCFrame.Position,
					radius = 100
				})

				EasySound.Play({
					id = 82764043213693,
					parent = humanoidRootPart,
					destroyOnEnd = true,
					soundGroupName = "Towers"
				})
			end)
		end,
		AreaIndicator = function(p: number, radius: number, cframe: CFrame, lifeTime: number)
			local guid = HttpService:GenerateGUID(false)
			AreaIndicatorStore.create(guid, {
				type = p > 0 and "normal" or "full",
				radius = radius,
				initialAngle = p > 0 and 0 or false,
				desiredAngle = p > 0 and p,
				color3 = Color3.fromRGB(255, 255, 255),
				cframe = p > 0 and cframe,
				position = p == 0 and cframe.Position,
				tweenInfo = TweenInfo.new(0.25),
				lifeTime = lifeTime
			})

			self:Wait(lifeTime + 1)
			AreaIndicatorStore.remove(guid)
		end,
		FireProjectile = function(state)
			local clone = ReplicatedStorage.Assets.Effects.Mob.MoltenWarlord.Fireball:Clone()
			clone:ScaleTo(0.1)
			spr.target(clone, 1, 0.75, { Scale = 1 })
			clone.Parent = workspace.CurrentCamera

			state.start = self.Model.FireAttachment.Value.WorldPosition

			ItemDrop.Drop(
				state.start,
				state.goal,
				clone,
				state.dtMultiplier,
				state.gravity,
				state.velocity,
				function(p, _, _)
					return CFrame.Angles(-p * 2, 0, 0)
				end
			):andThen(function()
				clone:Destroy()

				local clone2 = ReplicatedStorage.Assets.Effects.Mob.MoltenWarlord.FireballExplosion:Clone()
				clone2:PivotTo(CFrame.new(state.goal))
				clone2:ScaleTo(state.radius)
				clone2.Parent = workspace.CurrentCamera
				EmitterManager.manualEmit(clone2)

				Shaker:Shake({ 1, 7, 0, 1.5 }, 0.5, 1, {
					position = humanoidRootPart.Position,
					radius = 100
				})

				self:Wait(3)
				clone2:Destroy()
			end)
		end
	}

	self.Maid:Mark(RunService.RenderStepped:Connect(function(_: number)
		local position = humanoidRootPart.Position
		local scalar = self.Path:GetScalar(self.PathDistance + 7)
		tamer:PivotTo(CFrame.lookAt(scalar, (Vector3.new(position.X, scalar.Y, position.Z))))
	end))
end

function Animator:_loadAnimations(instance, target, p)
	for _, child in ipairs(instance:GetChildren()) do
		local name = child.Name
		local v = Animation.new({
			Target = target,
			Track = child,
			IgnorePriority = name == "Idle"
		})

		p[name] = v

		local speed = child:GetAttribute("Speed")

		if speed then
			v:AdjustSpeed(speed)
		end
	end
end

function Animator:_walk(flag: boolean)
	if flag then
		self._walkTrackConn = self._monsterAnimations.Walk:Play(0.5):GetMarkerReachedSignal("Effect"):Connect(function(p: string)
			if self._animationEvents[p] then
				self._animationEvents[p]()
			end
		end)

		self._tamerAnimations.Walk:Play(0.5)
		self.Model.Tamer.Particles.Dirt.Enabled = true
		self.Model.Tamer.Particles.Dust.Enabled = true

		TweenService:Create(self._idleSound, TweenInfo.new(0.5), { Volume = 1 }):Play()
	else
		if self._walkTrackConn then
			self._walkTrackConn:Disconnect()
			self._walkTrackConn = nil
		end

		self._monsterAnimations.Walk:Stop(0.5)
		self._tamerAnimations.Walk:Stop(0.5)

		self.Model.Tamer.Particles.Dirt.Enabled = false
		self.Model.Tamer.Particles.Dust.Enabled = false

		TweenService:Create(self._idleSound, TweenInfo.new(0.5), { Volume = 0 }):Play()
	end
end

return Animator