local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local Animator = {}
Animator.__index = Animator

function Animator._debugLog(_, _: string) end

function Animator:_getAnimationTimeScale()
	return (math.max(GameState.TimeScale or 1, 0))
end

function Animator:_syncTrackSpeed(object)
	if object then
		object:AdjustSpeed(self:_getAnimationTimeScale())
	end
end

function Animator:_isValidTarget(model)
	if not model then
		return false
	end

	if typeof(model) == "Instance" then
		if not model:IsA("Model") then
			return model.Parent ~= nil
		end

		local humanoid = model:FindFirstChild("Humanoid")
		return model.Parent ~= nil and (not humanoid or humanoid.Health > 0)
	elseif type(model) == "table" and type(model.IsAlive) == "function" then
		return model:IsAlive()
	else
		return false
	end
end

function Animator:_resolveTarget()
	local target = self:FindTarget()

	if target then
		self._lastTarget = target
		self._lastTargetSeenAt = tick()
		return target
	elseif tick() - (self._lastTargetSeenAt or 0) <= 0.35 and self:_isValidTarget(self._lastTarget) then
		return self._lastTarget
	else
		return nil
	end
end

function Animator:_stopTrack(object, value)
	if object then
		object:Stop(value or 0)
	end
end

function Animator:_playStance(stanceName: string)
	if self._stanceName == stanceName and self._stanceTrack then
		return
	end

	local priority

	if stanceName == "ADS" then
		priority = Enum.AnimationPriority.Action2
	else
		priority = Enum.AnimationPriority.Action
	end

	local stanceTrack = self:Animate(stanceName, { Priority = priority }, { 0.2 })

	if stanceTrack or stanceName ~= "ADS" then
		self._stanceName = stanceName
	else
		stanceTrack = self:Animate("Idle", { Priority = Enum.AnimationPriority.Action }, { 0 })
		self._stanceName = "Idle"
	end

	self:_stopTrack(self._stanceTrack, 0.2)
	self._stanceTrack = stanceTrack
	self:_syncTrackSpeed(self._stanceTrack)
end

function Animator:_playReloadVisual()
	if self._actionName == "Reload" then
		return
	end

	self:_playReloadSfx()
	self:_stopTrack(self._actionTrack, 0.1)
	self._actionName = "Reload"
	self._actionTrack = self:Animate("Reload", { Priority = Enum.AnimationPriority.Action4 }, { 0.1, 1 })

	self:_syncTrackSpeed(self._actionTrack)

	if self._actionTrack then
		local actionTrack = self._actionTrack
		self._actionTrack.Stopped:Once(function()
			if self._actionTrack ~= actionTrack or actionTrack.IsPlaying then
				return
			end

			self._actionTrack = nil
			self._actionName = nil
		end)
	end
end

function Animator:_playReloadSfx()
	local reload = self._sounds and self._sounds.Reload

	if not reload then
		return
	end

	EasySound.Play({
		id = reload.id,
		parent = self.Model.PrimaryPart,
		volume = reload.volume,
		soundGroupName = "Towers",
		destroyOnEnd = true
	})
end

function Animator:_emitMuzzleVfx()
	for _, configFireAttachment in self._configFireAttachments do
		EmitterManager.manualEmit(configFireAttachment)
	end
end

function Animator:_spawnProjectile(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local level = self:GetLevel()
	local weapon = self.Model:FindFirstChild("Weapon")
	local configuration = weapon and weapon:FindFirstChild("Configuration")
	local projectile = configuration and configuration:FindFirstChild("Projectile")
	local v

	if projectile and projectile:IsA("ObjectValue") and projectile.Value then
		v = projectile.Value
	end

	local v2 = level >= 4 and "SuperSlimeProjectile" or "SlimeProjectile"

	if not v then
		local projectile2 = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Projectile")
		v = projectile2:FindFirstChild(v2) or projectile2:FindFirstChild("SlimeProjectile")

		if not v then
			warn(`SlimeTrooper: missing projectile template "{v2}" and fallback "SlimeProjectile"`)

			return
		end
	end

	local v3

	if self._configFireAttachments[1] then
		v3 = self._configFireAttachments[1].WorldPosition
	else
		v3 = self.Model.PrimaryPart.Position + Vector3.new(0, 2, 0)
	end

	local position = primaryPart.Position

	local clone = v:Clone()
	clone.Parent = workspace.CurrentCamera
	clone.CFrame = CFrame.new(v3, position)

	CustomProjectile:ThrowProjectile(v3, position, (v3 - position).Magnitude / 40, clone, function(state)
		local goal

		if instance.PrimaryPart then
			goal = instance.PrimaryPart.Position
		else
			goal = state.goal
		end

		state.goal = goal
		local lerped = state.start:Lerp(goal, state.alpha)
		return CFrame.lookAt(lerped, goal)
	end, function(p)
		clone:Destroy()
		EmitterManager.Emit(level >= 4 and "SlimeSplatter" or "SlimeHit", CFrame.new(p.goal))

		EasySound.Play({
			id = self._sounds.Impact.id,
			parent = workspace.Terrain,
			position = p.goal,
			volume = self._sounds.Impact.volume,
			soundGroupName = "Towers",
			destroyOnEnd = true,
			timeScaled = true
		})
	end)
end

function Animator:Fire(lastTarget)
	local primaryPart = lastTarget and lastTarget.PrimaryPart

	if not primaryPart then
		return
	end

	self._lastTarget = lastTarget
	self._lastTargetSeenAt = tick()
	self:Face(primaryPart.Position)
	self:_playStance("ADS")

	self:_stopTrack(self._actionTrack, 0)
	self._actionName = "Fire"
	self._actionTrack = self:Animate("Fire", { Priority = Enum.AnimationPriority.Action4 }, { 0.1, 1 })

	self:_syncTrackSpeed(self._actionTrack)

	EasySound.Play({
		id = self._sounds.Fire.id,
		parent = self.Model.PrimaryPart,
		volume = self._sounds.Fire.volume,
		soundGroupName = "Towers",
		destroyOnEnd = true
	})

	self:_emitMuzzleVfx()
	self:_spawnProjectile(lastTarget)

	if self._actionTrack then
		local actionTrack = self._actionTrack
		self._actionTrack.Stopped:Once(function()
			if self._actionTrack ~= actionTrack then
				return
			end

			self._actionTrack = nil
			self._actionName = nil

			if self._pendingReloadVisual and self._reloading then
				self._pendingReloadVisual = false
				self:_playReloadVisual()
			end
		end)
	end
end

function Animator:Initialize()
	self._sounds = require(script.Parent:WaitForChild("Sounds"))
	self._reloading = false
	self._pendingReloadVisual = false
	self._actionTrack = nil
	self._actionName = nil
	self._stanceTrack = nil
	self._stanceName = nil
	self._lastTarget = nil
	self._lastTargetSeenAt = 0

	self._configFireAttachments = {}
	local configuration = self.Model:FindFirstChild("Configuration", true)

	if configuration then
		for _, objectValue in configuration:GetChildren() do
			if objectValue.Name == "Fire" and objectValue:IsA("ObjectValue") and objectValue.Value then
				table.insert(self._configFireAttachments, objectValue.Value)
			end
		end
	end

	local animations = self.Model:FindFirstChild("Animations")

	if animations then
		for _, child in animations:GetChildren() do
			for _, child2 in child:GetChildren() do
				if child2:IsA("Animation") then
					self.Model.AnimationController:LoadAnimation(child2)
				elseif child2:IsA("Folder") then
					for _, animation in child2:GetChildren() do
						if animation:IsA("Animation") then
							self.Model.AnimationController:LoadAnimation(animation)
						end
					end
				end
			end
		end
	end

	self.Executables = {
		Fire = function(p)
			if p then
				self:Fire(p)
			end
		end,
		Reloading = function(reloading: boolean)
			self._reloading = reloading

			if not reloading then
				self._pendingReloadVisual = false

				return
			end

			if self._actionName == "Fire" then
				self._pendingReloadVisual = true
				return
			end

			self._pendingReloadVisual = false
			self:_playReloadVisual()
		end
	}

	self:_playStance("Idle")

	self:Thread(function()
		self:_syncTrackSpeed(self._stanceTrack)
		self:_syncTrackSpeed(self._actionTrack)

		if self._actionTrack and self._actionTrack.IsPlaying then
			return
		end

		if self:_resolveTarget() then
			self:_playStance("ADS")
		else
			self:_playStance("Idle")
		end
	end)

	self.OnUpgrade:Connect(function()
		self._reloading = false
		self._pendingReloadVisual = false
		self._lastTarget = nil
		self._lastTargetSeenAt = 0
		self:_stopTrack(self._actionTrack, 0)
		self._actionTrack = nil
		self._actionName = nil
		self:_playStance("Idle")
	end)
end

return Animator