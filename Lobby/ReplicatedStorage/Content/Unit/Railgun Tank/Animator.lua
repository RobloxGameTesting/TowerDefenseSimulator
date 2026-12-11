local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local random = Random.new()
local Animator = {}
Animator.__index = Animator

local function leftOrRight(): number -- 1 equivalent call inferred from this helper
	return if random:NextInteger(0, 1) then 1 else -1
end

local connectionsByBone = {}
local v = {}

function Animator:_face(p, bone, callback)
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
		bone.CFrame = cframe2

		if callback then
			callback(cframe2)
		end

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

function Animator:FireMissile(model, radius)
	if not (model:IsA("Model") and model.Parent) then
		return
	end

	local primaryPart = model.PrimaryPart

	if not primaryPart then
		return
	end

	local position = primaryPart.Position

	if self.FBXModel then
		local value = self.Model.CannonBone.Value

		if self.Model.CannonBone and self.Model.CannonBone:GetAttribute("UseTankCannon") == true then
			local clone = ReplicatedStorage.Assets.Effects.Projectile.TankShell:Clone()

			self.Animations.Fire_Cannon:Play()
			local start = self.Model.CannonFire.Start
			EmitterManager.manualEmit(start)
			local fireCannon = self.Model.CannonFire:FindFirstChild("FireCannon")

			if fireCannon then
				EasySound.Play({
					id = fireCannon.SoundId,
					parent = self.Model.CannonFire,
					volume = fireCannon.Volume,
					playbackSpeed = random:NextNumber(0.8, 1.2),
					destroyOnEnd = true,
					audioGroup = "Towers"
				})
			end

			self:_face(position, value)

			clone.Parent = workspace
			local worldPosition = start.WorldPosition
			clone.CFrame = CFrame.new(worldPosition)

			ItemDrop.Drop(worldPosition, position, clone, 4.5, -2.5, 2, function(_, p, p2)
				CFrame.new()
				local cframe = CFrame.lookAt(p, p2)

				return (cframe - cframe.Position) * CFrame.Angles(0, 3.141592653589793, 0)
			end):andThen(function()
				clone:Destroy()

				local explosion = self.Model:FindFirstChild("Explosion")

				if not explosion then
					EffectsController.Explosion({ Position = position, Radius = radius })

					return
				end

				local clone2 = explosion:Clone()
				clone2.Anchored = true
				local weldConstraint = clone2:FindFirstChildWhichIsA("WeldConstraint")

				if weldConstraint then
					weldConstraint:Destroy()
				end

				clone2.Parent = workspace.Trash
				local v2 = position + Vector3.new(0, clone2.Size.Y / 2, 0)
				local raycastParams = RaycastParams.new()
				raycastParams.FilterType = Enum.RaycastFilterType.Include
				local parts = {}

				if workspace.Map:FindFirstChild("Road") then
					for _, part in ipairs(workspace.Map.Road:GetDescendants()) do
						if part:IsA("BasePart") then
							table.insert(parts, part)
						end
					end
				end

				if workspace.Map:FindFirstChild("Ground") then
					for _, part in ipairs(workspace.Map.Ground:GetDescendants()) do
						if part:IsA("BasePart") then
							table.insert(parts, part)
						end
					end
				end

				if #parts > 0 then
					raycastParams.FilterDescendantsInstances = parts
					local v3 = position + Vector3.new(0, 50, 0)

					local raycastResult = workspace:Raycast(v3, Vector3.new(0, -100, 0), raycastParams)

					if raycastResult then
						v2 = raycastResult.Position + Vector3.new(0, clone2.Size.Y / 2, 0)
					end
				end

				clone2.CFrame = CFrame.new(v2)
				EmitterManager.manualEmit(clone2)

				if self.Maid then
					self.Maid:Mark(clone2)
				end

				TimescaleUtilities.CleanUp(clone2, 1.5)
			end)
		else
			self.Animations.Fire_Cannon:Play()
			local start = self.Model.CannonFire.Start
			EmitterManager.manualEmit(start)
			local fire = self.Model.CannonFire.Fire
			EasySound.Play({
				id = fire.SoundId,
				parent = self.Model.CannonFire,
				volume = fire.Volume,
				playbackSpeed = random:NextNumber(0.8, 1.2),
				destroyOnEnd = true,
				audioGroup = "Towers"
			})

			self:_face(position, value)

			task.defer(function()
				Laser:Lightning({
					Color = self.Model:GetAttribute("BeamColor") or Color3.fromRGB(0, 170, 255),
					Start = start.WorldPosition,
					End = position,
					Lifetime = 0.75,
					Offset = random:NextNumber(0.25, 0.5),
					minWidth = 0.15000000000000002,
					maxWidth = 0.30000000000000004,
					Bursts = 2
				})
			end)
		end
	else
		local fire = self.Model.Weapon.Cannon.CannonBarrel.Fire
		local start = self.Model.Weapon.Cannon.CannonBarrel.Start

		self:_face(position, self.Model.Chasis.HeadRotate)

		Laser:Lightning({
			Color = self.Model:GetAttribute("BeamColor") or Color3.fromRGB(0, 170, 255),
			Start = start.WorldPosition,
			End = position,
			Lifetime = 0.75,
			Offset = random:NextNumber(0.25, 0.5),
			minWidth = 0.15000000000000002,
			maxWidth = 0.30000000000000004,
			Bursts = 2
		})

		self.Animations.Fire_Cannon:Play()
		EasySound.Play({
			id = fire.SoundId,
			parent = self.Model.Weapon.Cannon.CannonBarrel,
			volume = fire.Volume,
			playbackSpeed = random:NextNumber(0.8, 1.2),
			destroyOnEnd = true,
			audioGroup = "Towers"
		})

		EmitterManager.manualEmit(start)
		EmitterManager.Emit("RailgunExplosion", primaryPart.CFrame, radius)
	end
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local position = primaryPart.Position

	if self.FBXModel then
		self.Animations.Fire_Turret:Play()

		local fire = self.Model.TurretFire.Fire
		EasySound.Play({
			id = fire.SoundId,
			parent = self.Model.TurretFire,
			volume = fire.Volume,
			playbackSpeed = random:NextNumber(0.88, 1),
			destroyOnEnd = true,
			audioGroup = "Towers"
		})

		EmitterManager.manualEmit(self.Model.TurretFire.Start)
		local turretBone = self.Model:FindFirstChild("TurretBone")
		local gunnerBone = self.Model:FindFirstChild("GunnerBone")

		if turretBone and turretBone.Value then
			self:_face(position, self.Model.TurretBone.Value)
		end

		if gunnerBone and gunnerBone.Value then
			self:_face(position, self.Model.GunnerBone.Value, function(_)
				self.Model.GunnerBone.Value.WorldCFrame = self.Model.TurretBone.Value.WorldCFrame * CFrame.new(0, -0.1, 0.2)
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
		local start = self.Model.Weapon.Gun.Handle.Start
		local fire = self.Model.Weapon.Gun.Handle.Fire

		self:_face(position, self.Model:WaitForChild("GunRig"):WaitForChild("HeadRotate"):WaitForChild("Rotate"))

		self.Animations.Fire_Turret:Play()
		EasySound.Play({
			id = fire.SoundId,
			parent = self.Model.Weapon.Gun.Handle,
			volume = fire.Volume,
			playbackSpeed = random:NextNumber(0.8, 1.2),
			destroyOnEnd = true,
			audioGroup = "Towers"
		})

		EmitterManager.manualEmit(start)

		self:Bullet({ ["Start"] = start.WorldPosition, End = position, Spread = 50, Speed = 140 })

		self:Delay(self.Cooldown)
	end
end

function Animator:Initialize()
	self.PathOffset = 0

	self.Animations = {}

	for _, childName in { "Fire_Cannon", "Fire_Turret", "Walk" } do
		local v2 = Animation.new({
			Track = self.Model.Animations:WaitForChild(childName),
			Target = self.Model:WaitForChild("AnimationController"):WaitForChild("Animator"),
			IgnorePriority = true
		})

		self.Animations[childName] = v2
	end

	self.Animations.Walk:Play()
	local drive = self.Model.PrimaryPart:WaitForChild("Drive")
	self._driveLoop = EasySound.Create({
		id = drive.SoundId,
		parent = self.Model.PrimaryPart,
		volume = drive.Volume,
		looped = true,
		playbackSpeed = drive.PlaybackSpeed or 1,
		audioGroup = "Towers"
	})

	self._driveLoop:Play()

	self.Executables = {
		Missile = function(p, p2)
			self:FireMissile(p, p2)
		end,
		Death = function(p)
			self.Animations.Walk:Stop()

			self.Dead = true

			local number = random:NextNumber(-40, 40)
			local cframe = self.Model.PrimaryPart.CFrame * CFrame.new(leftOrRight() * 2.5, -0.5, 0) * CFrame.Angles(0, math.rad(number), 0) -- inferred equivalent call

			for _, descendant in pairs(self.Model:GetDescendants()) do
				if descendant:IsA("SpecialMesh") then
					descendant.TextureId = ""
				elseif descendant:IsA("BasePart") then
					descendant.BrickColor = BrickColor.new("Black")
					descendant.Material = Enum.Material.CorrodedMetal

					if descendant:IsA("MeshPart") then
						descendant.TextureID = ""
					end
				end
			end

			EffectsController.Explosion({ Position = self.Model.Hitbox.Position, Radius = 6 })

			for _, child in ReplicatedStorage.Assets.Effects.Client.VehicleFlames:GetChildren() do
				local clone = child:Clone()
				clone.Parent = self.Model.Hitbox
			end

			self.Model.PrimaryPart:WaitForChild("Drive"):Stop()

			local numberValue = Instance.new("NumberValue")
			numberValue.Value = 1

			spr.target(self.Model.PrimaryPart, 0.36, 2, { CFrame = cframe })
			spr.target(numberValue, 1, 3, { Value = 0.8 })

			local renderSteppedConnection = RunService.RenderStepped:Connect(function(_)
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

		if target and self.Dead == false then
			self:Fire(target)
		end
	end)
end

return Animator