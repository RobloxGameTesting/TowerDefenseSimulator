local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

local function leftOrRight(): number -- 1 equivalent call inferred from this helper
	return if random:NextInteger(0, 1) == 1 then 1 else -1
end

local connectionsByBone = {}
local v = {}

function Animator:_getOrCreatePool(data)
	self._soundPools = self._soundPools or {}
	local pool = self._soundPools[data]

	if pool then
		return pool
	end

	local v2 = string.match(data.SoundId or "", "%d+")
	local id = v2 and tonumber(v2) or nil

	if not id then
		return pool
	end

	pool = SoundPool.new({
		id = id,
		parent = data.Parent,
		volume = data.Volume,
		size = 4,
		audioGroup = "Towers",
		timeScaled = true
	})

	self._soundPools[data] = pool

	if self.Maid then
		self.Maid:Mark(function()
			pool:destroy()
		end)
	end

	return pool
end

function Animator:Face(p, bone, callback)
	if bone:IsA("Bone") then
		local lookVector = bone.WorldCFrame.lookVector
		local unit = (p - bone.WorldPosition).Unit
		local v2 = math.deg(math.atan2(lookVector.Z, lookVector.X) - math.atan2(unit.Z, unit.X)) * 0.017453292519943295

		local cframe = bone.CFrame

		if not v[bone] then
			v[bone] = bone.CFrame
		end

		if connectionsByBone[bone] then
			spr.stop(bone)
			connectionsByBone[bone]:Disconnect()
		end

		local cframe2 = cframe * CFrame.Angles(0, v2, 0)
		cframe2 = callback and callback(cframe2) or cframe2
		bone.CFrame = cframe2
		local lastTime = tick()
		connectionsByBone[bone] = RunService.Heartbeat:Connect(function(_)
			if (tick() - lastTime) * GameState.TimeScale > 4 then
				spr.target(bone, 1, 0.5 * GameState.TimeScale, { CFrame = v[bone] })
				connectionsByBone[bone]:Disconnect()
			end
		end)
	else
		local lookVector = bone.Part1.CFrame.lookVector
		local unit = (p - bone.Part1.Position).Unit

		local v2 = math.deg(math.atan2(lookVector.Z, lookVector.X) - math.atan2(unit.Z, unit.X)) * 0.017453292519943295

		local c0 = bone.C0

		if not v[bone] then
			v[bone] = bone.C0
		end

		if connectionsByBone[bone] then
			spr.stop(bone)
			connectionsByBone[bone]:Disconnect()
		end

		bone.C0 = c0 * CFrame.Angles(0, v2, 0)

		local lastTime = tick()

		connectionsByBone[bone] = RunService.Heartbeat:Connect(function(_)
			if (tick() - lastTime) * GameState.TimeScale > 4 then
				spr.target(bone, 1, 0.5 * GameState.TimeScale, { C0 = v[bone] })
				connectionsByBone[bone]:Disconnect()
			end
		end)
	end
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local position = primaryPart.Position

	if self.FBXModel then
		if self.Animations.Fire then
			self.Animations.Fire:Play()
		end

		local fire = self.Model.TurretFire.Fire
		local pool = self:_getOrCreatePool(fire)
		local playbackSpeed = random:NextNumber(0.88, 1) * GameState.TimeScale

		if pool then
			pool:play({ playbackSpeed = playbackSpeed, volume = fire.Volume })
		else
			fire.PlaybackSpeed = playbackSpeed
			fire:Play()
		end

		EmitterManager.manualEmit(self.Model.TurretFire.Start)
		local turretBone = self.Model:FindFirstChild("TurretBone")
		local gunnerBone = self.Model:FindFirstChild("GunnerBone")

		if turretBone and turretBone.Value then
			local customRotation = turretBone:GetAttribute("CustomRotation")
			local v2

			if customRotation and typeof(customRotation) == "Vector3" then
				v2 = function(p)
					return p * CFrame.Angles(
						math.rad(customRotation.X),
						math.rad(customRotation.Y),
						(math.rad(customRotation.Z))
					)
				end or nil
			end

			self:Face(position, turretBone.Value, v2)
		end

		if gunnerBone and gunnerBone.Value then
			self:Face(position, gunnerBone.Value, function(_)
				return turretBone.Value.CFrame * CFrame.new(0, 0, 0.2)
			end)
		end

		self:Bullet({
			["Start"] = self.Model.TurretFire.Position,
			End = position,
			Spread = 50,
			Speed = 140
		})

		self:Delay(self.Cooldown)
	else
		local torso = self.Model.Chasis:FindFirstChild("Torso")
		local rotate = self.Model.Chasis:FindFirstChild("Rotate")

		if torso then
			self:Face(position, self.Model.Chasis.Torso)
		end

		if rotate then
			self:Face(position, self.Model.Chasis.Rotate)
		end

		self.Animations.Fire:Play()

		local handle = self.Model.Weapon.Gun.Handle
		local fire = handle.Fire
		local start = handle.Start

		local pool = self:_getOrCreatePool(fire)
		local number = random:NextNumber(0.88, 1)

		if pool then
			pool:play({ playbackSpeed = number, volume = fire.Volume })
		else
			fire.PlaybackSpeed = number
			fire:Play()
		end

		EmitterManager.manualEmit(start)

		self:Bullet({ ["Start"] = start.WorldPosition, End = position, Spread = 50, Speed = 140 })

		self:Delay(self.Cooldown)
	end
end

function Animator:Initialize()
	self.Model.PrimaryPart:WaitForChild("Drive"):Play()
	self.Replicator:Set("Name", "Swat Van Gunner")

	local health = self.Replicator:Get("Health")
	self.Replicator:GetStateChangedSignal("Health"):Connect(function()
		if self.Replicator:Get("Health") < health then
			local hit = self.Model.PrimaryPart.Hit
			local pool = self:_getOrCreatePool(hit)
			local number = random:NextNumber(0.88, 1)

			if pool then
				pool:play({ playbackSpeed = number, volume = hit.Volume })
			else
				hit.PlaybackSpeed = number
				hit:Play()
			end
		end
	end)

	self.Animations = {}

	for _, childName in { "Fire", "Walk" } do
		if not self.Model.Animations:FindFirstChild(childName) then
			continue
		end

		local v2 = Animation.new({
			Track = self.Model.Animations:WaitForChild(childName),
			Target = self.Model:WaitForChild("AnimationController"):WaitForChild("Animator"),
			IgnorePriority = true
		})

		self.Animations[childName] = v2
	end

	self.Animations.Walk:Play()

	if self.Maid then
		self.Maid:Mark(function()
			if self._soundPools then
				for _, soundPool in pairs(self._soundPools) do
					soundPool:destroy()
				end

				self._soundPools = nil
			end
		end)
	end

	self.Executables = {
		Death = function(p)
			self.Animations.Walk:Stop()

			local death = self.Model.PrimaryPart.Death
			local pool = self:_getOrCreatePool(death)
			local playbackSpeed = death.PlaybackSpeed == 0 and 1 or death.PlaybackSpeed or 1

			if pool then
				pool:play({ playbackSpeed = playbackSpeed, volume = death.Volume })
			else
				death.PlaybackSpeed = playbackSpeed
				death:Play()
			end

			self.Dead = true

			local number = random:NextNumber(-40, 40)
			local cframe = self.Model.PrimaryPart.CFrame * CFrame.new(leftOrRight() * 2.5, -0.5, 0) * CFrame.Angles(0, math.rad(number), 0) -- inferred equivalent call

			for _, descendant in pairs(self.Model:GetDescendants()) do
				if descendant:IsA("SpecialMesh") then
					descendant.TextureId = ""
				elseif descendant:IsA("SurfaceAppearance") then
					descendant:Destroy()
				elseif descendant:IsA("BasePart") then
					descendant.BrickColor = BrickColor.new("Black")
					descendant.Material = Enum.Material.CorrodedMetal

					if descendant:IsA("MeshPart") then
						descendant.TextureID = ""
					end
				end
			end

			EffectsController.Explosion({ Position = self.Model.Hitbox.Position, Radius = 3 })

			for _, child in ReplicatedStorage.Assets.Effects.Client.VehicleFlames:GetChildren() do
				local clone = child:Clone()
				clone.Parent = self.Model.Hitbox
			end

			self.Model.PrimaryPart:WaitForChild("Drive"):Stop()

			local numberValue = Instance.new("NumberValue")
			numberValue.Value = 1

			spr.target(self.Model.PrimaryPart, 0.36, 2, { CFrame = cframe })
			spr.target(numberValue, 1, 3, { Value = 0.8 })

			local renderSteppedConnection = RunService.RenderStepped:Connect(function()
				self.Model:ScaleTo(numberValue.Value)
			end)

			self:Delay(p)
			spr.stop(numberValue)
			numberValue:Destroy()

			if self.Model and self.Model.Parent and self.Model.PrimaryPart then
				spr.stop(self.Model.PrimaryPart)
			end

			renderSteppedConnection:Disconnect()
		end
	}

	self:Thread(function()
		local target = self:FindTarget()

		if target and self:IsAlive() then
			self:Fire(target)
		end
	end)
end

return Animator