local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Slash = ReplicatedStorage.Assets.Effects.Particles.Slash

local part = Instance.new("Part")
part.Size = Vector3.new(1, 1, 1)
part.Anchored = true
part.CanCollide = false
part.CanTouch = false
part.Transparency = 1

local crit = Instance.new("Model")
crit.Name = "Crit"
part.Parent = crit

local random = Random.new()

local Animator = {}

Animator.__index = Animator

function Animator:resolveWeaponConfig()
	local weapon = self.Model.Weapon
	return (weapon:FindFirstChild("Knife") or self.FBXModel and weapon:FindFirstChild("Weapon")):FindFirstChildOfClass("Configuration")
end

function Animator:getWeaponConfigValue(childName: string)
	local weaponConfig = self:resolveWeaponConfig()

	if not weaponConfig then
		return
	end

	local objectValue = weaponConfig:FindFirstChild(childName, true)

	if objectValue and objectValue:IsA("ObjectValue") then
		return objectValue.Value
	end

	return objectValue
end

function Animator:resolveSound(p: string, p2: string?)
	local sound = self:getWeaponConfigValue(p)

	if sound and sound:IsA("Sound") then
		return sound
	end

	local weapon = self.Model:FindFirstChild("Weapon")
	local sound2 = weapon and weapon:FindFirstChild(p2 or p, true)

	if sound2 and sound2:IsA("Sound") then
		return sound2
	end
end

function Animator:resolveTrail()
	return (self:getWeaponConfigValue("Trail"))
end

function Animator:resolveParry()
	local weaponConfigValue = self:getWeaponConfigValue("Parry")

	if weaponConfigValue then
		return weaponConfigValue
	end

	local humanoidRootPart = self.Model:FindFirstChild("HumanoidRootPart") or self.Model.PrimaryPart
	return humanoidRootPart and humanoidRootPart:FindFirstChild("Parry")
end

function Animator:disableActiveTrails()
	if not self._activeTrails then
		return
	end

	for _, activeTrail in self._activeTrails do
		if activeTrail.Parent then
			EmitterManager.toggle(activeTrail, false)
		end
	end

	table.clear(self._activeTrails)
end

function Animator:toggleTrail(flag: boolean)
	if not flag then
		self:disableActiveTrails()
		return
	end

	self:disableActiveTrails()

	local activeTrails = {}
	local trail = self:resolveTrail()

	if trail then
		EmitterManager.toggle(trail, true)
		table.insert(activeTrails, trail)
		self._activeTrails = activeTrails
	else
		local weapon = self.Model:FindFirstChild("Weapon")

		if not weapon then
			return
		end

		for _, descendant in weapon:GetDescendants() do
			if not descendant:GetAttribute("Trail") then
				continue
			end

			EmitterManager.toggle(descendant, true)
			table.insert(activeTrails, descendant)
		end

		self._activeTrails = activeTrails
	end
end

function Animator:_loadAnimations(p: number)
	for _, animation in pairs(self._animations) do
		animation:Stop(0)
	end

	table.clear(self._animations)
	local v = 0

	for i = 1, p do
		if self._animationFolder:WaitForChild("Fire"):FindFirstChild(i) then
			v = i
		end
	end

	for _, child in self._animationFolder:WaitForChild("Fire")[v]:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Target = self._animator,
			Track = child,
			Preload = true,
			IgnorePriority = true,
			IsPersistent = true,
			Speed = 1.8
		})
	end

	local track = self._animationFolder:WaitForChild("Idle")[v]
	self._animations.Idle = Animation.new({
		Target = self._animator,
		Track = track,
		IgnorePriority = true,
		IsPersistent = true
	}):Play(0)
end

function Animator:Initialize()
	self._animator = self.Model:WaitForChild("AnimationController"):WaitForChild("Animator")
	self._animationFolder = self.Model:WaitForChild("Animations")

	self._animations = {}
	self._activeTrails = {}
	self:_loadAnimations(self:GetLevel())

	self.Maid:Mark(self.OnUpgrade:Connect(function()
		if self.FBXModel then
			if self._swingThread then
				task.cancel(self._swingThread)
				self._swingThread = nil
			end

			self:disableActiveTrails()
		end

		self:_loadAnimations(self:GetLevel())
	end))

	if self.FBXModel then
		self.Maid:Mark(function()
			if self._swingThread then
				task.cancel(self._swingThread)
			end

			self:disableActiveTrails()

			for _, animation in self._animations do
				animation:Stop(0)
			end
		end)
	end

	local function swingVFX(p)
		local sound = self:resolveSound("Swing" .. p)

		if sound then
			EasySound.Play({
				id = sound.SoundId,
				parent = sound.Parent,
				audioGroup = "Towers",
				playbackSpeed = sound.PlaybackSpeed,
				destroyOnEnd = true,
				timeScaled = true
			})
		end

		if self._swingThread then
			task.cancel(self._swingThread)
		end

		self:toggleTrail(true)
		self._swingThread = task.spawn(function()
			TimescaleUtilities.Wait(0.5)
			self:toggleTrail(false)
			self._swingThread = nil
		end)
	end

	self.Executables = {
		Crit = function(parent)
			if not parent then
				return
			end

			local clone = crit:Clone()
			local parry = self:resolveParry()

			if not parry then
				return
			end

			local clone2 = parry:Clone()
			clone2.Parent = clone.Part
			clone:ScaleTo(parent.Hitbox.Size.Y / 1.5)
			clone.Parent = parent

			local v = math.random(-1, 1)
			local v2 = math.random(-1, 1)
			local v3 = math.random(-1, 1)

			clone:PivotTo(parent.PrimaryPart.CFrame * CFrame.new(v, v2, v3))
			EmitterManager.manualEmit(clone2)

			TimescaleUtilities.CleanUp(clone, 2)
		end,
		Hit = function(parent)
			if not parent then
				return
			end

			local sound = self:resolveSound("Hit", "HitSFX")

			if sound then
				EasySound.Play({
					id = sound.SoundId,
					parent = sound.Parent,
					audioGroup = "Towers",
					playbackSpeed = sound.PlaybackSpeed,
					destroyOnEnd = true,
					timeScaled = true
				})
			end

			if not parent:FindFirstChild("Slash") then
				local number = random:NextNumber(-0.5, 0.5)
				local number2 = random:NextNumber(-0.5, 0.5)
				local number3 = random:NextNumber(-0.5, 0.5)
				local number4 = random:NextNumber(-45, 45)

				local v = CFrame.new(number, number2, number3) * CFrame.Angles(
					math.rad(number4),
					math.rad(number4),
					(math.rad(number4))
				)

				local clone = Slash:Clone()
				clone:ScaleTo(parent.Hitbox.Size.Y / 2)
				clone:PivotTo(parent.PrimaryPart.CFrame * v)

				clone.Parent = parent

				EmitterManager.manualEmit(clone)

				local weldConstraint = Instance.new("WeldConstraint")
				weldConstraint.Part0 = clone.VFX
				weldConstraint.Part1 = parent.PrimaryPart
				weldConstraint.Parent = clone.VFX

				TimescaleUtilities.CleanUp(clone, 1.05)
			end
		end,
		Attack = function(p)
			swingVFX(p)

			if self._swingAnim then
				self._swingAnim:Stop(0)
			end

			self._swingAnim = self._animations["Swing" .. p]
			self._swingAnim:Play(0)
		end
	}

	self.OnUpgrade:Connect(function(childName)
		for _, descendant in self.Model.Weapon:GetDescendants() do
			if descendant:GetAttribute("VFX") then
				EmitterManager.toggle(descendant, true)
			end
		end

		if not self.Model.Upgrades:FindFirstChild(childName) then
			return
		end

		for _, descendant in self.Model.Upgrades[childName]:GetDescendants() do
			if descendant:GetAttribute("Face") then
				descendant.Transparency = 0
			end
		end
	end)
end

return Animator