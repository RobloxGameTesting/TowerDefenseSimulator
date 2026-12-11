local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TweenService2 = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local function openBeam(instance)
	local originalWidth0 = instance:GetAttribute("OriginalWidth0") or instance.Width0
	local originalWidth1 = instance:GetAttribute("OriginalWidth1") or instance.Width1

	instance.Enabled = true
	instance.Width0 = 0
	instance.Width1 = 0
	TweenService2:Create(instance, TweenInfo.new(1), {
		Width0 = originalWidth0,
		Width1 = originalWidth1
	}):Play()
end

local function closeBeam(instance)
	TweenService2:Create(instance, TweenInfo.new(0.5), { Width0 = 0, Width1 = 0 }):Play()
end

local function getCircleVFX() -- 1 equivalent call inferred from this helper
	local clone = ReplicatedStorage.Assets.Effects.Mob.CrystalianCircle:Clone()
	clone.Anchored = true
	clone.CanCollide = false

	return clone
end

function Animator:Initialize()
	local model = self.Model

	local animations = model:WaitForChild("Animations")
	self._anims = {}

	for _, animation in animations:GetChildren() do
		if animation:IsA("Animation") and animation.Name ~= "Walk" then
			self._anims[animation.Name] = Animation.new({
				Track = animation,
				Target = model.AnimationController.Animator,
				Preload = true
			})
		end
	end

	local configuration = model.Configuration
	self._beamStart = configuration.Start.Value
	self._beamEnd = configuration.BeamEnd.Value

	for _, beam in model:GetDescendants() do
		if not beam:IsA("Beam") then
			continue
		end

		local width0 = beam.Width0
		local width1 = beam.Width1
		beam:SetAttribute("OriginalWidth0", width0)
		beam:SetAttribute("OriginalWidth1", width1)
	end

	self.Executables = {
		Attack = function(vector3: Vector3)
			self._attackCancelled = false

			local windup = self.Stats.Windup
			local v = self:_playAnimation("Windup", windup)

			self:Face(vector3, TweenInfo.new(windup))

			self:Wait(windup)

			if self._attackCancelled or not self:IsAlive() then
				if v then
					v:Stop()
				end
			else
				self:_fireLaser(vector3)

				if not self._attackCancelled and self:IsAlive() then
					self:_playAnimation("Recovery", self.Stats.RecoveryTime)
				end
			end
		end,
		CancelAttack = function()
			self._attackCancelled = true

			if self._laserAnimation then
				self._laserAnimation:cancel()
			end

			self:_toggleLaser(false)

			for _, anim in pairs(self._anims) do
				anim:Stop()
			end
		end,
		Death = function()
			if not self._dead then
				self._dead = true
				self._attackCancelled = true

				if self._laserAnimation then
					self._laserAnimation:cancel()
				end

				self:_toggleLaser(false)

				for _, anim in pairs(self._anims) do
					anim:Stop()
				end

				self:_playAnimation("Death")
			end
		end
	}
end

function Animator:_playAnimation(p: string, p2: number?)
	local anim = self._anims[p]

	if not anim then
		return nil
	end

	local v = anim:Play()

	if p2 then
		task.spawn(function()
			while v.Length == 0 do
				task.wait()
			end

			v:AdjustSpeed((v.Length > 0 and v.Length or 1) / p2)
		end)
	end

	return v
end

function Animator:_toggleLaser(enabled: boolean)
	local v = enabled and openBeam or closeBeam
	local beamStart = self._beamStart
	local beamEnd = self._beamEnd
	local effectSet = {}

	local function toggleInst(effect) -- 2 equivalent calls inferred from this helper
		if effectSet[effect] then
			return
		end

		effectSet[effect] = true

		if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
			effect.Enabled = enabled
		elseif effect:IsA("Beam") then
			v(effect)
		end
	end

	local function toggleRoot(folder) -- 2 equivalent calls inferred from this helper
		toggleInst(folder) -- inferred equivalent call

		for _, descendant in folder:GetDescendants() do
			toggleInst(descendant) -- inferred equivalent call
		end
	end

	toggleRoot(beamStart) -- inferred equivalent call
	toggleRoot(beamEnd) -- inferred equivalent call
end

function Animator:_fireLaser(vector3: Vector3)
	local attackTime = self.Stats.AttackTime
	local attackRange = self.Stats.AttackRange

	local position = self.Model.PrimaryPart.Position

	if self._laserAnimation then
		self._laserAnimation:cancel()
	end

	if self._circleVFX then
		self._circleVFX:Destroy()
		self._circleVFX = nil
	end

	local circleVFX = getCircleVFX() -- inferred equivalent call
	circleVFX.Parent = workspace.Trash
	circleVFX.Size = Vector3.new(attackRange * 2, 0.0001, attackRange * 2)
	circleVFX.CFrame = CFrame.new(position - Vector3.new(0, self.Height - 0.1, 0))
	EmitterManager.toggle(circleVFX, true)

	EasySound.Play({
		id = "rbxassetid://82788670024044",
		parent = self.Model.PrimaryPart,
		volume = 0.6,
		destroyOnEnd = true,
		audioGroup = "Enemies",
		playbackSpeed = 2
	})

	Shaker:Shake({ 1, 30.5, 0.25, 0.1 }, 0.1, 3)

	local v = self:_playAnimation("Cast", attackTime)

	local beamEnd = self._beamEnd

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { workspace:WaitForChild("Map") }

	local function getBeamPosition(p: number)
		local v2 = position + Vector3.new(math.cos(p), 0, (math.sin(p))) * attackRange
		local v3 = v2 - position

		if v3.Magnitude == 0 then
			return v2
		end

		local v4 = position
		local unit = v3.Unit

		for _ = 1, 5 do
			local v5 = v2 - v4

			if v5.Magnitude <= 0 then
				return v2
			end

			local raycastResult = workspace:Raycast(v4, v5, raycastParams)

			if not raycastResult then
				return v2
			end

			if not raycastResult.Instance:IsA("BasePart") or raycastResult.Instance.Transparency < 1 then
				return raycastResult.Position
			end

			v4 = raycastResult.Position + unit * 0.1
		end

		return v2
	end

	local v2 = false
	self._laserAnimation = Promise.new(function(callback, _, callback2)
		local v3 = 0

		local v4 = math.max(attackTime - 0.5, 0)

		local v5 = vector3 - position
		local v6 = not (v5.Magnitude > 0) and 0 or math.atan2(v5.Z, v5.X)

		beamEnd.WorldPosition = getBeamPosition(v6)
		self:_toggleLaser(true)

		local renderSteppedConnection = nil

		callback2(function()
			if renderSteppedConnection and renderSteppedConnection.Connected then
				renderSteppedConnection:Disconnect()
			end
		end)

		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			if self:IsAlive() then
				local v7 = dt * GameState.TimeScale
				v3 = math.min(v3 + v7, attackTime)

				beamEnd.WorldPosition = getBeamPosition(v6 - 6.283185307179586 * TweenService:GetValue(
					v3 / attackTime,
					Enum.EasingStyle.Sine,
					Enum.EasingDirection.InOut
				))

				if not v2 and v4 <= v3 then
					v2 = true
					self:_toggleLaser(false)
				end

				if attackTime <= v3 then
					beamEnd.CFrame = CFrame.identity
					renderSteppedConnection:Disconnect()
					callback()
				end
			else
				renderSteppedConnection:Disconnect()
				callback()
			end
		end)
	end):finally(function()
		self._laserAnimation = nil

		if not v2 then
			self:_toggleLaser(false)
		end

		if v and v.IsPlaying then
			v:Stop()
		end

		EmitterManager.toggle(circleVFX, false)
		Debris:AddItem(circleVFX, 3)
	end)

	self:Wait(attackTime)
end

return Animator