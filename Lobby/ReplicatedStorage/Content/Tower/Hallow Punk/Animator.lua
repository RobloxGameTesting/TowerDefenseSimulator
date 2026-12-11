local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

local v = {
	Lunar = { HallowExplosionMax = "LunarExplosionMax", HallowExplosion = "LunarExplosion" }
}

local v2 = { Lunar = 0.25 }

function Animator:Initialize()
	self.animations = {}
	self._lastRepositionServerTime = -1e999
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	if self.Replicator and self.Replicator.GetStateChangedSignal then
		self.Maid:Mark(self.Replicator:GetStateChangedSignal("Position"):Connect(function()
			self._lastRepositionServerTime = workspace:GetServerTimeNow()
		end))
	end

	local function adjustLvl(childName: number) -- 1 equivalent call inferred from this helper
		if self.Model.Animations.Fire:FindFirstChild(childName) then
			return childName
		end

		return if childName >= 1 then 1 else 0
	end

	function self:_loadAnimations(p)
		for _, animation in pairs(self.animations) do
			animation:Stop(0)
		end

		table.clear(self.animations)
		local v3 = 0

		for i = 1, p do
			if animations:WaitForChild("Fire"):FindFirstChild(i) then
				v3 = i
			end
		end

		local v4 = animations:WaitForChild("Fire")[v3]

		for _, child in ipairs(v4:GetChildren()) do
			self.animations[child.Name] = Animation.new({
				Target = animationController,
				Track = child,
				Preload = true,
				IgnorePriority = true,
				IsPersistent = true
			})
		end
	end

	function self:_reloadAnimation()
		local ammo = self.Model.Weapon:WaitForChild("Ammo")
		local cooldown = self:GetCooldown()
		local v3 = cooldown - cooldown * 0.72

		TimescaleUtilities.Delay(v3, function()
			if self.animations.Fire.Controller.IsPlaying then
				self.animations.Fire:Stop(0)
			end

			self.animations.Reload:Play(0)

			local v4 = self.animations.Reload.Controller.Length / (cooldown * 0.72)
			self.animations.Reload.Controller:AdjustSpeed(v4 * GameState.TimeScale)

			self:_playWeaponSound("Reload", v4)

			task.wait(0.1)

			for _, part in pairs(ammo:GetChildren()) do
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end
		end)
	end

	function self:_playWeaponSound(childName: string, p: number?)
		local handle = self.Model.Weapon.Weapon:WaitForChild("Handle")
		local child = handle:FindFirstChild(childName)

		if not child then
			return
		end

		EasySound.Play({
			id = child.SoundId,
			parent = handle,
			audioGroup = "Towers",
			playbackSpeed = p or Random.new():NextNumber(child.PlaybackSpeed * 0.9, child.PlaybackSpeed * 1.2),
			destroyOnEnd = true,
			volume = child.Volume or 1
		})
	end

	self.Executables = {
		Fire = function(p, position, p2)
			if p2 and p2 < self._lastRepositionServerTime then
				return
			end

			local handle = self.Model.Weapon.Weapon:WaitForChild("Handle")
			local ammo = self.Model.Weapon:WaitForChild("Ammo")
			local clone = ammo:Clone()
			local v3 = CFrame.new()

			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("WeldConstraint") then
					descendant:Destroy()
				elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
					descendant.Enabled = true
				end
			end

			clone.Parent = workspace
			clone.PrimaryPart.Anchored = true

			self:Face(position)

			if self.animations.Reload.Controller.IsPlaying then
				self.animations.Reload:Stop(0)
			end

			self.animations.Fire:Play()
			self:_playWeaponSound("Fire")

			for _, emitter in pairs(handle:GetDescendants()) do
				if not (emitter:IsA("ParticleEmitter") and (emitter.Parent.Name == "Start" or emitter.Parent.Name == "Back")) then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount")

				if emitCount then
					emitter:Emit(emitCount)
				end
			end

			for _, part in pairs(ammo:GetChildren()) do
				if part:IsA("BasePart") then
					part.Transparency = 1
				end
			end

			self:_reloadAnimation()

			local heartbeatConnection = nil
			local total = 0
			local position2 = clone:GetPivot().Position
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				total += dt * GameState.TimeScale / p

				if clone and clone.Parent and not (total >= 1) then
					local cframe = CFrame.new(math.noise(total * p) * 8, math.noise(total * p * 2) * 4, 0)

					local lerped = position2:Lerp(position, total)

					local v4 = CFrame.new(lerped) * cframe

					local v5 = (v3.Position - v4.Position).Unit * 2

					clone:PivotTo(CFrame.new(v4.Position, v4.Position - v5))

					v3 = v4
				else
					if clone and clone.Parent then
						local v4 = self:GetLevel() >= 3 and "HallowExplosionMax" or "HallowExplosion"

						v4 = v[self.Model.Name] and v[self.Model.Name][v4] or v4

						local v5 = v2[self.Model.Name] or 1

						EmitterManager.Emit(v4, CFrame.new(position), self.Stats.Attributes.ExplosionRadius * v5)

						for _, descendant in pairs(clone:GetDescendants()) do
							if descendant:IsA("BasePart") then
								descendant.Transparency = 1
							elseif descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") then
								descendant.Enabled = false
							end
						end

						TimescaleUtilities.CleanUp(clone, 2)
					end

					heartbeatConnection:Disconnect()
				end
			end)
		end
	}

	self:_loadAnimations(self:GetLevel())

	self.Replicator:GetStateChangedSignal("Upgrade"):Connect(function(childName)
		local prevAnimLevel = adjustLvl(childName) -- inferred equivalent call

		if self.prevAnimLevel == prevAnimLevel then
			return
		end

		self:_loadAnimations(prevAnimLevel)
		self.prevAnimLevel = prevAnimLevel
	end)
end

return Animator