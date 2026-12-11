local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Effects = ReplicatedStorage.Assets.Effects
local Game = SettingsController.Game
local Animator = {}

Animator.__index = Animator

local v = {
	Default = { BeeGrenade = 139814454216572, GunShoot = 92902966179654, Throw = 89892429755765 }
}

local random = Random.new()

function Animator:_playAnimation(p: string, value)
	return self:Animate(p, nil, { value or 0.1 })
end

function Animator:Initialize()
	self._repositionToken = 0

	if self.Replicator and self.Replicator.GetStateChangedSignal then
		self.Maid:Mark(self.Replicator:GetStateChangedSignal("Position"):Connect(function()
			self._repositionToken += 1
		end))
	end

	self.Executables = {
		Face = function(p)
			self:Face(p, TweenInfo.new(0.45), true)
		end,
		BeeGrenade = function(data)
			self:_playAnimation("Throw")

			self:Delay(0.2)

			EasySound.Play({
				id = v[self.Model.Name].Throw,
				parent = self.Model.PrimaryPart,
				volume = 0.25,
				playbackSpeed = 0.87,
				destroyOnEnd = true,
				audioGroup = "Towers"
			})

			local clone = Effects.Projectile.BeeGrenade:Clone()
			clone.Position = data.startPosition
			clone.Parent = workspace
			local v2 = false
			ItemDrop.Drop(
				data.startPosition,
				data.endPosition,
				clone,
				data.dtMultiplier,
				data.gravity,
				data.speed,
				function(p, p2, p3)
					return CFrame.new(p3, p2).Rotation * CFrame.Angles(math.rad(p * 150), 0, 0)
				end
			):andThen(function()
				if Game:Get("HQ Explosions") then
					local clone2 = Effects.Particles.HoneyExplosion:Clone()
					clone2.Parent = workspace
					clone2.Position = data.endPosition + Vector3.new(0, 0.05, 0)
					EmitterManager.manualEmit(clone2)

					EasySound.Play({
						id = v[self.Model.Name].BeeGrenade,
						parent = clone2,
						volume = 0.25,
						playbackSpeed = random:NextNumber(0.9, 1.1),
						destroyOnEnd = true,
						audioGroup = "Towers"
					})

					TimescaleUtilities.CleanUp(clone2, 4)
				else
					EffectsController.Explosion({ Radius = 5, Position = data.endPosition })

					EasySound.Play({
						id = v[self.Model.Name].BeeGrenade,
						parent = data.endPosition,
						volume = 0.25,
						playbackSpeed = random:NextNumber(0.9, 1.1),
						destroyOnEnd = true,
						audioGroup = "Towers"
					})
				end

				for _, emitter in clone:GetDescendants() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end

				clone.Transparency = 1
				v2 = true
				TimescaleUtilities.CleanUp(clone, 4)
			end):finally(function()
				if not v2 then
					clone:Destroy()
				end
			end)
		end,
		GunProjectile = function(state)
			if not Game:Get("HQ Effects") then
				return
			end

			local clone = Effects.Projectile.HoneyProjectile:Clone()
			clone.Position = state.startPosition
			clone.Parent = workspace

			state.startPosition = self.Model.Configuration.GunAttachment.Value.WorldPosition

			ItemDrop.Drop(
				state.startPosition,
				state.endPosition,
				clone,
				state.dtMultiplier,
				state.gravity,
				state.speed,
				function(p, p2, p3)
					return CFrame.new(p3, p2).Rotation * CFrame.Angles(math.rad(p * 150), 0, 0)
				end
			):andThen(function()
				EmitterManager.Emit("HoenyHit", CFrame.new(state.endPosition), 1.25)
				TimescaleUtilities.CleanUp(clone, 3)
			end)
		end,
		Projectile = function(data)
			if not self.Model.Weapon:FindFirstChild("Beehive") then
				return
			end

			EasySound.Play({
				id = v[self.Model.Name].Throw,
				parent = self.Model.PrimaryPart,
				volume = 0.25,
				playbackSpeed = random:NextNumber(0.9, 1),
				destroyOnEnd = true,
				audioGroup = "Towers"
			})

			local beehive = self.Model.Weapon.Beehive
			self:Face(data.endPosition, TweenInfo.new(0.25), true)

			local clone = self.Model.Weapon.Beehive:Clone()
			clone.Parent = workspace
			clone.Anchored = true

			for _, rigidConstraint in clone:GetChildren() do
				if rigidConstraint:IsA("RigidConstraint") then
					rigidConstraint:Destroy()
				end
			end

			beehive.Transparency = 1
			TimescaleUtilities.Delay(0.2, function()
				beehive.Transparency = 0
			end)

			for _, trail in clone.Trail:GetChildren() do
				if trail:IsA("Trail") then
					trail.Enabled = true
				end
			end

			ItemDrop.Drop(
				data.startPosition,
				data.endPosition,
				clone,
				data.dtMultiplier,
				data.gravity,
				data.speed,
				function(p, p2, p3)
					return CFrame.new(p3, p2).Rotation * CFrame.Angles(math.rad(p * 250), 0, 0)
				end
			):andThen(function()
				EmitterManager.Emit("HoenyHit", CFrame.new(data.endPosition), 1)
				clone.Transparency = 1
				TimescaleUtilities.CleanUp(clone, 3)
			end)
		end
	}

	self:Thread(function()
		local repositionToken = self._repositionToken
		local target = self:FindTarget()

		if target then
			if repositionToken ~= self._repositionToken then
				return
			end

			local primaryPart = target.PrimaryPart

			if not primaryPart then
				return
			end

			self:_playAnimation("Fire")
			self:Face(primaryPart.Position)

			local v2 = math.clamp(self:GetLevel(), 0, 4)
			local child = self.Model.Configuration.GunEffects:FindFirstChild(v2)

			if child then
				EasySound.Play({
					id = v[self.Model.Name].GunShoot,
					parent = self.Model.PrimaryPart,
					volume = 0.5,
					playbackSpeed = random:NextNumber(0.9, 1.1),
					destroyOnEnd = true,
					audioGroup = "Towers"
				})

				EmitterManager.manualEmit(child.Value)
			end

			self:Delay(self:GetCooldown())

			if repositionToken ~= self._repositionToken then
				return
			end
		end
	end)
end

return Animator