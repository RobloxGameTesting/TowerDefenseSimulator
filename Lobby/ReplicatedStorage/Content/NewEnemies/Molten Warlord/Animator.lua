local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local CurrentCamera = workspace.CurrentCamera
local random = Random.new()

local Animator = {}
Animator.__index = Animator

local function toggleParticles(folder, enabled: boolean)
	for _, emitter in ipairs(folder:GetDescendants()) do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = enabled
		end
	end
end

local function createFireball(data, p: number)
	local clone = p >= 10 and ReplicatedStorage.Assets.Effects.Mob.MoltenWarlord.Fireball:Clone()
		or ReplicatedStorage.Assets.Effects.Mob.MoltenWarlord.SmallFireball:Clone()
	clone:ScaleTo(0.1)
	clone.Parent = CurrentCamera
	spr.target(clone, 0.6, 1, {
		Scale = p * 1.5
	})

	ItemDrop.Drop(
		data.startPosition,
		data.endPosition,
		clone,
		data.dtMultiplier,
		data.gravity,
		data.velocity,
		function(_, p2, p3)
			return CFrame.lookAt(p3, p2).Rotation
		end
	):andThen(function()
		clone:Destroy()

		local clone2 = p >= 10 and ReplicatedStorage.Assets.Effects.Mob.MoltenWarlord.FireballExplosion:Clone()
			or ReplicatedStorage.Assets.Effects.Mob.MoltenWarlord.SmallFireballExplosion:Clone()
		clone2:ScaleTo(data.radius * 2)
		clone2:PivotTo(CFrame.new(data.endPosition))
		clone2.Parent = CurrentCamera

		EmitterManager.manualEmit(clone2)
		Shaker:Shake({ 1, 7, 0, 1.5 }, 0.5, 1, { position = data.endPosition, radius = 100 })
	end)
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")
	local humanoidRootPart = self.Model:WaitForChild("HumanoidRootPart")

	self._stateManager = StateManager.new()
	self._animations = {}
	self._effects = {
		CameraShake = function()
			Shaker:Shake({ 0.2, 10, 0, 1.5 }, 0.5, 1, {
				position = humanoidRootPart.Position,
				radius = 100
			})

			self:_playSound("Step", 0.8, 1.2)
		end,
		ExplodeLimbs = function()
			EffectsController.Explosion({ Position = humanoidRootPart.Position, Radius = 15 })

			local position = self.Model:GetPivot().Position
			self.Model:BreakJoints()

			for _, part in ipairs(self.Model:GetChildren()) do
				if
					part:IsA("BasePart")
					and not (string.match(part.Name, "Neon$") and string.match(part.Name, "^Fake"))
					and part.Transparency < 1
				then
					local v = part.Position - position
					part.Anchored = true
					part.CanQuery = false
					part.CanCollide = false
					part.CanTouch = false

					part.CollisionGroup = "Players"

					local total = 0
					local number = random:NextNumber()

					TweenService:Create(part, TweenInfo.new(1), {
						Color = Color3.fromRGB(78, 33, 35),
						Transparency = 0
					})

					if part:IsA("MeshPart") and part.TextureID == "" then
						part.Material = Enum.Material.Basalt
					end

					Projectile:throwWithPhysics({
						start = part.Position,
						velocity = v * random:NextNumber(10, 20),
						gravity = -Vector3.new(0, 30, 0),
						asset = part,
						include = {
							workspace:FindFirstChild("Map"),
							workspace:FindFirstChild("Ground"),
							workspace:FindFirstChild("Cliff")
						},
						rotation = function(vector3: Vector3)
							total += 0.1 * vector3.Magnitude / 10
							return CFrame.Angles(number + total, number + total, 0)
						end
					}):andThen(function()
						part.CanCollide = true
						part.Anchored = false
					end):catch(function() end)
				else
					part:Destroy()
				end
			end
		end
	}

	for _, child in ipairs(animations:GetChildren()) do
		local v = Animation.new({ Track = child, Target = animationController })

		self._animations[child.Name] = v
	end

	self._stateManager:addStates({
		{
			name = "Walk",
			onEnter = function()
				self:_trackAnimationEvents(self.Replicator:Get("RageWalk") and self._animations.RageWalk:Play() or self._animations.Walk:Play())
			end
		},
		{
			name = "HammerSlam",
			onEnter = function(vector3: Vector3, p: number)
				local v = { 0.6, 0.73, 0.67 }

				local total = 0

				self._animations.HammerSlam:Play()

				local v2 = humanoidRootPart.CFrame - Vector3.new(0, self.Height, 0)

				local vector3_2 = vector3 and Vector3.new(vector3.X, v2.Position.Y, vector3.Z)
				v2 = vector3_2 and CFrame.lookAt(v2.Position, vector3_2) or v2
				local v3 = nil

				for i = 1, 3 do
					local v4 = v2 * CFrame.Angles(0, math.rad(total), 0) * CFrame.new(0, 0, -p)

					v3 = self:_face(v4.Position, 0.5)
					self:_playSound("HammerSwing")

					if self:Wait(v[i]) and not self:IsAlive() then
						return
					end

					self:_playSound("HammerImpact")
					EffectsController.GroundSmash(v4, p * 5)
					Shaker:Shake({ 1.5, 7, 0, 1.5 }, 0.5, 1, { position = vector3_2, radius = 100 })

					total += 120
				end

				self:Wait(0.25)

				self.Rotation = CFrame.new() * v3.Rotation
			end
		},
		{
			name = "Fireball",
			onEnter = function(p)
				local torso = self.Model.Torso
				local face = self:_face(p.endPosition, 1)
				self._animations.Fireball:Play()
				p.startPosition = torso.Position

				local clone = ReplicatedStorage.Assets.Effects.Mob.MoltenWarlord.Charge:Clone()
				clone.Parent = CurrentCamera
				clone.Motor6D.Part0 = torso
				EmitterManager.manualEmit(clone)

				self:_playSound("FireballChargeUp")

				if self:Wait(1) and not self:IsAlive() then
					return
				end

				self:_playSound("FireballLaunch")

				createFireball(p, 2)

				self:Wait(0.5)
				clone:Destroy()

				self.Rotation = CFrame.new() * face.Rotation
			end
		},
		{
			name = "EruptionSlam",
			onEnter = function(vector3: Vector3)
				local face = self:_face(vector3)
				self._animations.EruptionSlam:Play()
				self:_playSound("EruptionScream")
				self:Wait(2.25)
				self.Rotation = CFrame.new() * face.Rotation
			end
		},
		{
			name = "MoltenRain",
			onEnter = function(_)
				self:_playSound("Scream")
				self._animations.MoltenRain:Play()
			end
		},
		{
			name = "WarCry",
			onEnter = function()
				self._animations.WarCry:Play()
				self:Wait(1)
				self:_playSound("Scream")
				Shaker:Shake({ 3, 10, 0, 1.5 }, 1, 1, {
					position = self.Model.PrimaryPart.Position,
					radius = 100
				})

				toggleParticles(self.Model.Head.Scream, true)
				self:Wait(2)
				toggleParticles(self.Model.Head.Scream, false)
			end
		},
		{
			name = "RageMode",
			onEnter = function()
				self._animations.RageMode:Play()
				self:Wait(2.5)
				self:_playSound("Rage")
				Shaker:Shake({ 3, 10, 0, 1.5 }, 1, 1, {
					position = self.Model.PrimaryPart.Position,
					radius = 100
				})

				toggleParticles(self.Model.Head.Scream, true)
				self:Wait(2.5)
				toggleParticles(self.Model.Head.Scream, false)
				self.Model.Mask.Transparency = 1
			end
		},
		{
			name = "Death",
			onEnter = function()
				self:_trackAnimationEvents((self._animations.Death:Play()))

				self:_playSound("Death")
				self:Wait(1.5)

				for _ = 1, 5 do
					local vector3 = Vector3.new(
						random:NextNumber(-4, 4),
						random:NextNumber(-4, 4),
						random:NextNumber(-4, 4)
					)

					EffectsController.Explosion({
						Position = humanoidRootPart.Position + vector3,
						Radius = random:NextNumber(5, 7),
						Sound = 72893177488770
					})

					self:Wait(0.25)
				end
			end
		}
	})

	self.Executables = {
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end,
		AreaIndicator = function(radius: number, position: CFrame, duration: number, color: Color3?)
			local guid = HttpService:GenerateGUID(false)
			local color2 = color or Color3.fromRGB(255, 0, 64)

			AreaIndicatorStore.create(guid, {
				type = "full",
				radius = radius,
				color3 = color2,
				position = position,
				tweenInfo = TweenInfo.new(duration),
				lifeTime = duration,
				fadeInTime = 0.5
			})

			TimescaleUtilities.Wait(duration + 0.25)

			AreaIndicatorStore.remove(guid)
		end,
		Eruption = function(position: Vector3, p: number)
			local cframe = CFrame.new(position)

			local clone = ReplicatedStorage.Assets.Effects.Mob.MoltenWarlord.Eruption:Clone()
			clone:ScaleTo(p * 1.75)
			clone:PivotTo(cframe)
			clone.Parent = CurrentCamera

			EffectsController.GroundSmash(cframe, p * 7.5)
			EmitterManager.manualEmit(clone)
			Shaker:Shake({ 1.5, 7, 0, 1.5 }, 0.5, 1, { position = cframe.Position, radius = 100 })

			TimescaleUtilities.Wait(4)

			clone:Destroy()
		end,
		MoltenRain = function(list)
			for _, item in ipairs(list) do
				TimescaleUtilities.Delay(item.delay, function()
					createFireball(item, 1)
				end)
			end
		end
	}

	self._stateManager:changeState("Walk")
end

function Animator:_trackAnimationEvents(object)
	local connection = object:GetMarkerReachedSignal("Effect"):Connect(function(p: string)
		local effect = self._effects[p]

		if effect then
			effect()
		end
	end)
	object.Ended:Connect(function()
		connection:Disconnect()
	end)
end

function Animator:_face(vector3: Vector3, value: number)
	local position = self.Model.PrimaryPart.Position
	local cframe = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))

	TweenService:Create(
		self.Model.PrimaryPart,
		TweenInfo.new(value or 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
		{ CFrame = cframe }
	):Play()

	return cframe
end

function Animator:_playSound(childName: string, p: number, p2: number)
	local child = self.Model.PrimaryPart:FindFirstChild(childName)

	if child then
		child.PlaybackSpeed = (p and p2 and random:NextNumber(p, p2) or 1) * GameState.TimeScale
		child:Play()
	end
end

return Animator