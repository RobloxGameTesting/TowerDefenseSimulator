local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local trash = workspace:FindFirstChild("Trash") or workspace

local Spitball = ReplicatedStorage.Assets.Effects.Mob.Spitball
local posionPuddles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Misc"):WaitForChild("PosionPuddles")

local Animator = {}

Animator.__index = Animator

function Animator:UpdatePuddles(items)
	if items == nil then
		return
	end

	for childName, item in items do
		if (item.EndTime - workspace:GetServerTimeNow()) * GameState.TimeScale < 0.1 then
			local child = trash:FindFirstChild(childName)

			if child then
				child:Destroy()
			end

			local v = self._puddleLoops and self._puddleLoops[childName]

			if v then
				EasySound.Destroy(v)
				self._puddleLoops[childName] = nil
			end
		elseif not trash:FindFirstChild(childName) then
			local clone = posionPuddles[math.random(1, #posionPuddles:GetChildren())]:Clone()
			clone.Name = childName
			clone.Transparency = 1
			clone.Size = Vector3.new(0, 0, 0)
			clone.CFrame = CFrame.new(item.Position + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, math.rad((math.random(0, 360))), 0)
			clone.Parent = trash

			self._puddleLoops = self._puddleLoops or {}
			local v = EasySound.Create({
				id = "rbxassetid://17332105887",
				parent = clone,
				volume = 0.01,
				looped = true,
				soundGroupName = "Enemies"
			})

			self._puddleLoops[childName] = v

			local tween = TweenService:Create(
				clone,
				TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{
					Size = Vector3.new(item.Radius / 2, 0.068, item.Radius / 2),
					Transparency = 0
				}
			)

			tween:Play()

			clone.Color = Color3.fromRGB(75, 255, 240)

			TimescaleUtilities.Delay(1.5, function()
				tween:Cancel()
				local v2 = math.clamp(item.EndTime - workspace:GetServerTimeNow(), 0, 20)
				TweenService:Create(clone, TweenInfo.new(v2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					Size = Vector3.new(item.Radius, 0.068, item.Radius) / 4,
					Transparency = 1
				}):Play()

				TimescaleUtilities.Delay(v2 + 5, function()
					self.animating[childName] = nil
				end)

				TimescaleUtilities.Delay(v2, function()
					local v3 = self._puddleLoops and self._puddleLoops[childName]

					if v3 then
						EasySound.Destroy(v3)
						self._puddleLoops[childName] = nil
					end

					clone:Destroy()
				end)
			end)
		end
	end
end

function Animator:_setUpAnimations()
	local animations = self.Model.Animations
	local animator = self.Model.AnimationController.Animator

	self.Animations = {}

	for _, child in animations:GetChildren() do
		self.Animations[child.Name] = Animation.new({
			Track = child,
			Target = animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		})
	end

	self.Animations.WalkAnim:Play()

	self.currentWalk = self.Animations.WalkAnim
end

function Animator:_emitEffect(childName)
	local child = self.Model["Right Hand"]:FindFirstChild(childName)

	if child then
		if self.emitThreads[childName] then
			task.cancel(self.emitThreads[childName])
		end

		self.emitThreads[childName] = task.spawn(function()
			local children = {}

			for _, child2 in child:GetChildren() do
				if child2:IsA("ParticleEmitter") then
					table.insert(children, child2)
				end

				if not child2:IsA("PointLight") then
					continue
				end

				TweenService:Create(
					child2,
					TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 18 }
				):Play()
				TimescaleUtilities.Delay(0.1, function()
					TweenService:Create(
						child2,
						TweenInfo.new(1.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Brightness = 0 }
					):Play()
				end)
			end

			for _, emitter in children do
				local emitDelay = emitter:GetAttribute("EmitDelay") or 0
				local emitCount = emitter:GetAttribute("EmitCount") or 0
				local emitDuration = emitter:GetAttribute("EmitDuration") or 0

				task.delay(emitDelay, function()
					if emitter:IsA("ParticleEmitter") then
						emitter:Emit(emitCount)
					end

					if emitDuration > 0 then
						task.defer(function()
							emitter.Enabled = true
							TimescaleUtilities.Wait(emitDuration)
							emitter.Enabled = false
						end)
					end
				end)
			end
		end)
	end
end

function Animator:_rageEffect(flag: boolean)
	if flag == false then
		for _, child in self.Model.Veins:GetChildren() do
			child.Transparency = 1
			child.Rage.Enabled = false
		end
	else
		for _, instance in self.Model.Veins:GetChildren() do
			TweenService:Create(instance, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Transparency = 0
			}):Play()
			instance.Rage.Enabled = true
		end
	end
end

function Animator:_playSound(childName, p)
	local sound = self.Model.HumanoidRootPart:FindFirstChild(childName)

	if not (sound and sound:IsA("Sound")) then
		return
	end

	local playbackSpeed = sound.PlaybackSpeed * GameState.TimeScale

	if p then
		playbackSpeed += Random.new():NextNumber(-0.2, 0.2)
	end

	EasySound.Play({
		id = sound.SoundId,
		parent = self.Model.HumanoidRootPart,
		volume = sound.Volume,
		playbackSpeed = playbackSpeed,
		destroyOnEnd = true,
		soundGroupName = "Enemies"
	})
end

function Animator:_rageWalkStomp()
	self.Maid:Mark(self.currentWalk.Controller:GetMarkerReachedSignal("Stomp"):Connect(function()
		if not workspace.CurrentCamera then
			return
		end

		self:_playSound("Stomp", true)
		Shaker:Shake({ 0.25, 15, 0.1, 1 }, 0.2, 0.25)
	end))
end

function Animator:Initialize()
	self:_rageEffect(false)
	self.animating = {}
	self.emitThreads = {}
	self._puddleLoops = {}
	self:_setUpAnimations()

	local summonEffect = self.Model["Right Hand"]:FindFirstChild("SummonEffect")

	local v = self.Replicator:Get("Health")
	local thread = nil
	local flag = false

	self.Replicator:GetStateChangedSignal("Health"):Connect(function(p)
		if v < p then
			if thread then
				task.cancel(thread)
			end

			thread = task.spawn(function()
				for _, child in self.Model.HumanoidRootPart.Healing:GetChildren() do
					child.Enabled = true
				end

				TimescaleUtilities.Wait(2)

				for _, child in self.Model.HumanoidRootPart.Healing:GetChildren() do
					child.Enabled = false
				end
			end)
		end

		v = p
	end)

	self.Replicator:GetStateChangedSignal("Puddles"):Connect(function(p)
		self:UpdatePuddles(p)
	end)

	self:UpdatePuddles(self.Replicator:Get("Puddles"))

	self.Executables = {
		Death = function()
			flag = true

			for _, animation in self.Animations do
				animation:Stop(0)
			end

			self.currentWalk:Stop(0)

			for _, child in self.Model.Flask:GetChildren() do
				child.Transparency = 1
			end

			self:_playSound("Dead")
			self.Animations.Death:Play(0)
			self:Delay(10)
		end,
		Rage = function()
			self.currentWalk:Stop()
			self.Animations.RageIntro:Play(0)
			self:_playSound("Rage", false)
			self:_rageEffect(true)
			self:Delay(4)

			if flag then
				return
			end

			self.currentWalk = self.Animations.RageWalk
			self.currentWalk:Play()
			self:_rageWalkStomp()
		end,
		ProjectileAnimation = function()
			self:_playSound("EquipCannon")
			self.currentWalk:Stop(0)
			self.Animations.CannonIntro:Play(0)
			self.Animations.CannonIdle:Play()
		end,
		Shoot = function()
			self:_emitEffect("CannonEffect")

			self:_playSound("ShootCannon", true)
			self.Animations.CannonFire:Play(0)
		end,
		StopProjectileAnimations = function()
			self:_playSound("UnequipCannon")
			self.Animations.CannonOutro:Play(0)
			self.Animations.CannonIdle:Stop()
			self.currentWalk:Play(0.5)
		end,
		SummonAnimation = function()
			self.currentWalk:Stop()
			self:_playSound("Summon", false)
			self.Animations.Summon:Play(0)

			TimescaleUtilities.Delay(0.6, function()
				if not flag then
					self:_emitEffect("SummonEffect")

					Laser:Lightning({
						Color = Color3.fromRGB(0, 255, 115),
						Start = summonEffect.WorldPosition * Vector3.new(0, 1, 0) * 15,
						End = summonEffect.WorldPosition,
						Lifetime = 0.75,
						Offset = Random.new():NextNumber(0.25, 0.5),
						minWidth = 0.15000000000000002,
						maxWidth = 0.30000000000000004,
						Bursts = 2
					})
				end
			end)

			self:Delay(2.5)

			if not flag then
				self.currentWalk:Play()
			end
		end,
		Stomp = function()
			self:_playSound("Stun", false)
			self.currentWalk:Stop()
			self.Animations.Stun:Play(0)
			self:Delay(3)

			if not flag then
				self.currentWalk:Play()
			end
		end,
		StompEffect = function(p)
			EffectsController.GroundSmash(CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition), p)
			Shaker:Shake({ 8, 30, 0.1, 1 }, 0.1, 0.5)
		end,
		FlaskThrow = function()
			self.Animations.FlaskThrow:Play(0)
		end,
		FlaskEquip = function()
			self:_playSound("FlaskEquip", true)
			self.currentWalk:Stop()
			self.Animations.FlaskEquip:Play(0)
			self.Animations.FlaskIdle:Play()

			self:Delay(0.25)

			if not flag then
				for _, child in self.Model.Flask:GetChildren() do
					child.Transparency = child:GetAttribute("Transparency")
				end
			end
		end,
		FlaskUnequip = function()
			self.Animations.FlaskUnequip:Play()
			self.Animations.FlaskIdle:Stop()

			self:Delay(0.35)

			if flag then
				return
			end

			self:_playSound("FlaskThrow", true)

			local clone = ReplicatedStorage.Assets.Effects.Client.Flask:Clone()
			clone.Parent = trash
			clone.Flask.FlaskBreak.Volume = 0.2

			local position = (self.Model.HumanoidRootPart.CFrame * CFrame.new(20, 0, 0)).Position

			local v2 = {
				Gravity = -2,
				Velocity = 3,
				dtMultiplier = 4,
				startPosition = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition) * CFrame.new(1.5, 0, 0),
				endPosition = CFrame.new(position.X, self.Model.HumanoidRootPart.Node.WorldPosition.Y, position.Z)
			}

			ItemDrop.Drop(
				v2.startPosition,
				v2.endPosition,
				clone,
				v2.dtMultiplier,
				v2.Gravity,
				v2.Velocity,
				function(p, p2, p3)
					return CFrame.lookAt(p3, p2).Rotation * CFrame.Angles(math.rad(100 * p), 0, 0)
				end
			):andThen(function()
				clone:Destroy()
			end)

			for _, child in self.Model.Flask:GetChildren() do
				child.Transparency = 1
			end

			self.currentWalk:Play(0.5)
		end,
		Flask = function(data)
			local v2 = {
				startPosition = self.Model.Folder.HandCore_Glow.Position,
				endPosition = data.endPosition,
				dtMultiplier = data.dtMultiplier,
				Gravity = data.Gravity,
				Velocity = data.Velocity
			}

			local clone = ReplicatedStorage.Assets.Effects.Client.Flask:Clone()
			clone.Parent = trash

			for _, child in self.Model.Flask:GetChildren() do
				child.Transparency = 1
			end

			self:_playSound("FlaskThrow", true)

			TimescaleUtilities.Delay(0.35, function()
				for _, child in self.Model.Flask:GetChildren() do
					child.Transparency = child:GetAttribute("Transparency")
				end
			end)

			ItemDrop.Drop(
				v2.startPosition,
				v2.endPosition,
				clone,
				v2.dtMultiplier,
				v2.Gravity,
				v2.Velocity,
				function(p, p2, p3)
					return CFrame.lookAt(p3, p2).Rotation * CFrame.Angles(math.rad(90 * p), 0, 0)
				end
			):andThen(function()
				EmitterManager.Emit("BileExplosion", CFrame.new(v2.endPosition), 6)
				clone:Destroy()
			end)
		end,
		ShotgunOrb = function(items)
			for _, item in items do
				item.startPosition = self.Model.Folder.HandCore_Glow.Position

				local toxicOrb = Spitball:Clone()
				toxicOrb.Transparency = 0
				toxicOrb.Parent = trash

				TimescaleUtilities.Delay(0.01, function()
					toxicOrb.Bits.Enabled = true
					toxicOrb.Trail.Enabled = true
				end)

				toxicOrb.Name = "ToxicOrb"
				toxicOrb.Size = Vector3.new(0.5, 0.5, 0.5)

				local v2 = {
					Gravity = item.Gravity,
					Velocity = item.Velocity,
					dtMultiplier = item.dtMultiplier
				}

				ItemDrop.Drop(
					item.startPosition,
					item.endPosition,
					toxicOrb,
					v2.dtMultiplier,
					v2.Gravity,
					v2.Velocity,
					function(_, p, p2)
						local cframe = CFrame.new(p2, p)
						return cframe - cframe.Position
					end
				):andThen(function()
					EmitterManager.Emit("BileExplosion", CFrame.new(item.endPosition), 4)

					toxicOrb.CFrame = CFrame.new(item.endPosition)
					toxicOrb.Transparency = 1
					toxicOrb.Bits.Enabled = false
					toxicOrb.Trail.Enabled = false

					self:Delay(3, function()
						toxicOrb:Destroy()
					end)
				end)

				self:Delay(0.02)
			end
		end,
		LookAt = function(vector3: Vector3)
			local position = self.Model.PrimaryPart.Position
			TweenService:Create(
				self.Model.PrimaryPart,
				TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{
					CFrame = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))
				}
			):Play()
		end,
		ToxicOrb = function(p, position, data)
			local toxicOrb = Spitball:Clone()
			toxicOrb.Transparency = 0
			toxicOrb.Parent = trash

			TimescaleUtilities.Delay(0.01, function()
				toxicOrb.Bits.Enabled = true
				toxicOrb.Trail.Enabled = true
			end)

			toxicOrb.Name = "ToxicOrb"

			local gravity = data.Gravity
			local velocity = data.Velocity
			local dtMultiplier = data.dtMultiplier

			ItemDrop.Drop(p, position, toxicOrb, dtMultiplier, gravity, velocity, function(_, p2, p3)
				local cframe = CFrame.new(p3, p2)
				return cframe - cframe.Position
			end):andThen(function()
				EmitterManager.Emit("BileExplosion", CFrame.new(position), 4)

				toxicOrb.CFrame = CFrame.new(position)
				toxicOrb.Transparency = 1
				toxicOrb.Bits.Enabled = false
				toxicOrb.Trail.Enabled = false

				self:Delay(3, function()
					toxicOrb:Destroy()
				end)
			end)
		end
	}
end

return Animator