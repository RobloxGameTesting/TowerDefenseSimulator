local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)

local Animator = {}
Animator.__index = Animator

local _ = { ElevationAngle = 75, DepressionAngle = 60, MaxLeft = 180, MaxRight = 180 }

local random = Random.new()

local v = {
	Fallen = function(start, p)
		Laser:Lightning({
			Color = Color3.fromRGB(0, 225, 255),
			Start = start,
			End = p,
			Lifetime = 0.25,
			Offset = random:NextNumber(0.25, 0.5),
			minWidth = 0.06,
			maxWidth = 0.07,
			Bursts = 2
		})
	end,
	Beach = function(p, worldPosition, p2)
		local clone = p2.Model.Bullet:Clone()
		local v = (p - worldPosition).Magnitude * 0.02

		clone.Front.Beam.Enabled = true

		clone.CFrame = CFrame.new(p, worldPosition) * CFrame.Angles(0, 0, 3.141592653589793)
		TweenService:Create(clone.Front, TweenInfo.new(0.01, Enum.EasingStyle.Linear), {
			WorldPosition = worldPosition
		}):Play()
		TimescaleUtilities.Delay(0.01, function()
			TweenService:Create(clone.Back, TweenInfo.new(v, Enum.EasingStyle.Linear), {
				WorldPosition = worldPosition
			}):Play()
		end)

		TimescaleUtilities.CleanUp(clone, v * 2)

		clone.Parent = workspace.Trash
	end,
	Bunny = function(p, worldPosition, p2)
		local clone = p2.Model.Bullet:Clone()
		local v = (p - worldPosition).Magnitude * 0.02

		EmitterManager.toggle(clone, true)

		clone.CFrame = CFrame.new(p, worldPosition) * CFrame.Angles(0, 0, 3.141592653589793)
		TweenService:Create(clone.Front, TweenInfo.new(0.01, Enum.EasingStyle.Linear), {
			WorldPosition = worldPosition
		}):Play()
		TimescaleUtilities.Delay(0.01, function()
			TweenService:Create(clone.Back, TweenInfo.new(v, Enum.EasingStyle.Linear), {
				WorldPosition = worldPosition
			}):Play()
		end)

		TimescaleUtilities.CleanUp(clone, v * 2)

		clone.Parent = workspace:FindFirstChild("Trash") or workspace
	end
}

function lookAt(state, p, p2, p3, p4)
	local v2 = state.Part0.CFrame * state.C0

	local eulerAnglesYXZ, v3 = CFrame.new(v2.Position, p2):ToEulerAnglesYXZ()

	local cframe = CFrame.fromEulerAnglesYXZ(
		p4 and math.clamp(eulerAnglesYXZ, -1.0471975511965976, 1.3089969389957472) or 0,
		p3 and math.clamp(v3, -3.141592653589793, 3.141592653589793) or 0,
		0
	)

	state.C0 = CFrame.new(p.p) * cframe
end

function Animator:DecayBar()
	if self.FBXModel then
		return
	end

	local head = self.Model:FindFirstChild("Head")

	if not head then
		return
	end

	local decayTime = head:WaitForChild("DecayTime")
	local bar = decayTime:WaitForChild("Progress"):WaitForChild("Bar")

	decayTime.Enabled = true
	TweenService:Create(
		bar,
		TweenInfo.new(self.Stats.Lifespan, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0),
		{ Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 66, 66) }
	):Play()
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local torso = instance:FindFirstChild("Torso") or instance:FindFirstChild("Upper Torso")
	local head = instance:FindFirstChild("Head")

	local position = torso and torso.Position or primaryPart.Position
	local v2

	if head then
		v2 = head.Position or position
	else
		v2 = position
	end

	local head2 = self.Model:FindFirstChild("Head")

	local start = head2
		and (head2:FindFirstChild("Start") or self.right and head2:FindFirstChild("Start1") or head2:FindFirstChild("Start2"))

	self.right = not self.right

	if self.torsoMotor then
		lookAt(self.torsoMotor, self.torsoOrigin, position, true, false)
	end

	if self.neckMotor then
		lookAt(self.neckMotor, self.neckOrigin, v2, false, true)
	end

	if not self.ogPosition and self.FBXModel then
		self.ogPosition = self.Model.NeckBone.Value.WorldPosition
	end

	if self.FBXModel then
		self.Model.NeckBone.Value.WorldCFrame = CFrame.lookAt(self.ogPosition, v2)
		self.animations.Fire["0"]:Play(0)
	end

	if self._fireSoundPool then
		self._fireSoundPool:play()
	end

	if not start then
		self:Delay(self.Cooldown)
		return
	end

	EmitterManager.manualEmit(start)

	if v[self.Model.Name] then
		v[self.Model.Name](start.WorldPosition, position, self)
	else
		self:Bullet({
			["Start"] = start.WorldPosition,
			End = position,
			Target = instance,
			Spread = 50
		})
	end

	self:Delay(self.Cooldown)
end

function Animator:BuildEffects(enabled)
	if self.FBXModel then
		return
	end

	local primaryPart = self.Model.PrimaryPart

	primaryPart.DustEmitter.Enabled = enabled
	primaryPart.SparkEmitter.Enabled = enabled
end

function Animator:BuildUp()
	if self.FBXModel then
		task.defer(function()
			EmitterManager.manualEmit(self.Model.Build)
		end)
		return
	end

	self.Model.PrimaryPart.Build:Play()
	self:BuildEffects(true)
end

function Animator:Initialize()
	self.lastFire = tick()
	self.slowing = true
	self.Replicator:Set("DisplayName", "Sentry")

	if script.Parent.CustomLogicAnimator:FindFirstChild(self.Model.Name) then
		self.CustomLogicAnimator = require(script.Parent.CustomLogicAnimator:FindFirstChild(self.Model.Name))
		self.CustomLogicAnimator:Initialize(self)
	else
		local fire = self.Model.Head:FindFirstChild("Fire")

		if fire and fire:IsA("Sound") then
			self._fireSoundPool = SoundPool.new({
				id = fire.SoundId,
				parent = self.Model.Head,
				volume = fire.Volume,
				audioGroup = "Towers"
			})

			self.Maid:Mark(self._fireSoundPool)
		end

		local rockets = self.Model:FindFirstChild("Rockets")
		local fire2 = rockets and rockets:FindFirstChild("Fire")

		if rockets and fire2 and fire2:IsA("Sound") then
			self._rocketFireSoundPool = SoundPool.new({
				id = fire2.SoundId,
				parent = self.Model.PrimaryPart,
				volume = fire2.Volume,
				size = 3,
				audioGroup = "Towers"
			})

			self.Maid:Mark(self._rocketFireSoundPool)
		end

		if self.FBXModel then
			self.animations = {}

			for _, child in self.Model.Animations:GetChildren() do
				if not self.animations[child.Name] then
					self.animations[child.Name] = {}
				end

				for _, child2 in child:GetChildren() do
					self.animations[child.Name][child2.Name] = Animation.new({
						Track = child2,
						Target = self.Model:WaitForChild("AnimationController"):WaitForChild("Animator"),
						IgnorePriority = true
					})
				end
			end
		else
			self.neckMotor = self.Model.Torso:WaitForChild("Neck")
			self.neckOrigin = self.neckMotor.C0

			self.torsoMotor = self.Model.PrimaryPart:WaitForChild("Torso")
			self.torsoOrigin = self.torsoMotor.C0
		end

		self.depthSpring = SpringClass.new(0, 0.5, 20)
		self.baseDepthSpring = SpringClass.new(0, 0.5, 15)

		if not self.FBXModel then
			if self.Model:FindFirstChild("Spin") then
				self.barrelMotor = self.Model.Spin.Barrel
			else
				self.barrelMotor = self.Model.Head.Barrel
			end

			self.barrelBaseC1 = self.barrelMotor.C1

			self.torsoMotor = self.Model.PrimaryPart.Torso
			self.torsoBaseC1 = self.torsoMotor.C1
		end

		local endedConnection = nil
		local v2 = 0
		local v3 = false
		local v4 = 0
		local v5 = 0
		self.RevTime = 1.4

		function self.OnStepFunction(_)
			if self.FBXModel then
				return
			end

			local p = self.depthSpring.p

			if self.barrelMotor and (math.abs(p) > 0.001 or math.abs(v4) > 0.001) then
				local v6 = math.abs(p) <= 0.001 and 0 or p

				if math.abs(v6 - v4) > 0.001 then
					self.barrelMotor.C1 = self.barrelBaseC1 * CFrame.new(0, 0, v6)
					v4 = v6
				end
			end

			local p2 = self.baseDepthSpring.p

			if math.abs(p2) > 0.001 or math.abs(v5) > 0.001 then
				local v6 = math.abs(p2) <= 0.001 and 0 or p2

				if math.abs(v6 - v5) > 0.001 then
					self.torsoMotor.C1 = self.torsoBaseC1 * CFrame.new(0, 0, v6)
					v5 = v6
				end
			end
		end

		self.Executables = {
			Projectile = function(instance, radius, p)
				local primaryPart = instance.PrimaryPart

				if not primaryPart then
					return
				end

				local position = primaryPart.Position
				local v6 = 1
				local rockets2 = self.Model:FindFirstChild("Rockets")

				if not rockets2 then
					return
				end

				v3 = not v3
				local v7 = v3 and 1 or 2
				local child = rockets2:FindFirstChild("Ammo" .. v7)
				local child2 = rockets2:FindFirstChild("Start" .. v7)

				if not (child and child2) then
					return
				end

				local clone = child:Clone()
				clone.Anchored = true

				for _, trail in clone:GetDescendants() do
					if trail:IsA("Trail") then
						trail.Enabled = true
					end
				end

				clone:FindFirstChildWhichIsA("WeldConstraint"):Destroy()
				clone.Parent = workspace.Trash

				task.spawn(function()
					self.baseDepthSpring.p = -0.35
					child.Transparency = 1

					for _, emitter in pairs(child2:GetChildren()) do
						if not emitter:IsA("ParticleEmitter") then
							continue
						end

						local emitCount = emitter:GetAttribute("EmitCount")

						if emitCount then
							emitter:Emit(emitCount)
						end
					end

					TimescaleUtilities.Delay(p / 2, function()
						if not child:GetAttribute("IgnoreTransparency") then
							child.Transparency = 0
						end
					end)
				end)

				if clone then
					local v8 = {
						["Part"] = clone,
						Speed = 45,
						Gravity = 0,
						Type = "Linear",
						Start = child2.WorldCFrame,
						End = position,
						Turn = 0
					}

					v6 = Projectile:CalcDuration(v8)
					Projectile:Throw(v8)
				end

				if self._rocketFireSoundPool then
					self._rocketFireSoundPool:play({ playbackSpeed = random:NextNumber(0.9, 1.15) })
				end

				self:Delay(v6)
				clone.Transparency = 1
				game.Debris:AddItem(clone, 1)

				if not self.Model:FindFirstChild("Explosion") then
					EffectsController.Explosion({
						Position = position,
						Radius = radius,
						Sound = 4725504496
					})

					return
				end

				local clone2 = self.Model.Explosion:Clone()
				clone2.Parent = workspace.Trash
				clone2.Position = position
				EmitterManager.manualEmit(clone2)
				TimescaleUtilities.CleanUp(clone2, 4)
			end,
			Shield = function(p)
				local shield = self.Model:WaitForChild("Shield")
				local mesh = shield:FindFirstChild("Mesh")
				local decal = shield:FindFirstChild("Decal")
				local effect = shield:FindFirstChild("Effect")
				local vfx = shield:FindFirstChild("VFX")

				if not p then
					local pop = shield:FindFirstChild("Pop")

					if pop and pop:IsA("Sound") then
						EasySound.Play({
							id = pop.SoundId,
							parent = shield,
							volume = pop.Volume,
							destroyOnEnd = true,
							audioGroup = "Towers"
						})
					end

					if effect then
						for _, emitter in pairs(effect:GetChildren()) do
							if not emitter:IsA("ParticleEmitter") then
								continue
							end

							local emitCount = emitter:GetAttribute("EmitCount")

							if emitCount then
								emitter:Emit(emitCount)
							end
						end
					end
				end

				if vfx then
					EmitterManager.toggle(vfx, p == true)
				end

				if mesh then
					local scale = mesh and mesh.Scale

					TweenService:Create(
						mesh,
						TweenInfo.new(1.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0),
						{
							Scale = p and scale or Vector3.new(0, 0, 0)
						}
					):Play()
				end

				TweenService:Create(
					decal or shield,
					TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
					{
						Transparency = p and 0.8 or 1
					}
				):Play()
			end
		}

		local shield = self.Model:WaitForChild("Shield")
		local mesh = shield:FindFirstChild("Mesh")
		local decal = shield:FindFirstChild("Decal")

		if decal then
			decal.Transparency = 1
		else
			shield.Transparency = 1
		end

		if mesh then
			mesh.Scale = Vector3.new(0, 0, 0)
		end

		self:BuildUp()
		self:Delay(self.Stats.Attributes.SendTime)

		if self.easterEgg then
			self.Model.Teddy.Transparency = 0
		end

		if self.Maid then
			self:BuildEffects(false)
			self:DecayBar()
			self:Thread(function()
				local target = self:FindTarget()
				local now = tick()

				if target and self.Dead == false then
					if self.slowing then
						v2 = now
						self.slowing = false

						if self.Model.Head:FindFirstChild("Rev") then
							self.Model.Head.Rev:Play()
							endedConnection = self.Model.Head.Rev.Ended:Connect(function()
								self.Model.Head.SpinSound:Play()
							end)
						end

						if self.Model.Head:FindFirstChild("Spin") then
							local maxVelocity = self.Model.Head.Spin.MaxVelocity

							NewTween(
								self.Model.Head.Spin,
								TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
								function(p)
									self.Model.Head.Spin.MaxVelocity = maxVelocity * (1 - p) + 0.3 * p
								end
							)
						end
					end

					if self.slowing == false and (now - v2) * GameState.TimeScale >= self.RevTime then
						self:Fire(target)
						self.lastFire = now
					else
						local head = target:FindFirstChild("Head")

						if not head then
							return
						end

						local position = target.PrimaryPart.Position
						local position2 = head.Position

						if not self.FBXModel then
							lookAt(self.torsoMotor, self.torsoOrigin, position, true, false)
							lookAt(self.neckMotor, self.neckOrigin, position2, false, true)
						end
					end
				elseif
					self.Dead == false
					and self.slowing == false
					and tick() - self.lastFire >= 0.5
					and self.Dead == false
					and self.slowing == false
					and (tick() - self.lastFire) * GameState.TimeScale >= 0.5
				then
					self.slowing = true

					if endedConnection then
						endedConnection:Disconnect()
						endedConnection = nil
					end

					if self.Model.Head:FindFirstChild("Spin") then
						self.Model.Head.SpinSound:Stop()
						self.Model.Head.Rev:Stop()
						self.Model.Head.Slow:Play()

						TweenService:Create(
							self.Model.Head.Spin,
							TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
							{ MaxVelocity = 0 }
						):Play()
					end
				end
			end)
		end
	end
end

return Animator