local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local random = Random.new()
local children = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Client"):WaitForChild("ScrapMetal"):GetChildren()

local function getImpactPosition(instance, p)
	if typeof(p) == "Vector3" then
		return p
	end

	if typeof(instance) ~= "Instance" then
		return Vector3.new(0, 0, 0)
	end

	if instance:IsA("BasePart") then
		return instance.Position
	end

	if not instance:IsA("Model") then
		return Vector3.new(0, 0, 0)
	end

	local primaryPart = instance.PrimaryPart or instance:FindFirstChild("Part")

	if primaryPart and primaryPart:IsA("BasePart") then
		return primaryPart.Position
	end

	return instance:GetPivot().Position
end

local Animator = {}
Animator.__index = Animator

function Animator:FaceWithTween(p)
	local primaryPart = self.Model.PrimaryPart
	local face = self:Face(p, nil, false)

	TweenService:Create(
		primaryPart,
		TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
		{ CFrame = face }
	):Play()
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local handle = self.Model.Weapon.Gun:FindFirstChild("Handle") or self.Model.Weapon.Gun

	local torso = instance:FindFirstChild("Torso") or instance:FindFirstChild("UpperTorso")
	local head = instance:FindFirstChild("Head")
	local position = torso and torso.Position or primaryPart.Position
	local v

	if head then
		v = head.Position or position
	else
		v = position
	end

	local ammo = self.Model.Weapon.Gun.Ammo

	self:Face(position)

	if not self.FBXModel then
		SharedControllerFunctions.AimArmsAt(self, position)
		SharedControllerFunctions.AimHeadAt(self, v)
	end

	local v2 = self.Model.Animations.Fire:FindFirstChild(self:GetLevel()) or self.Model.Animations.Fire[0]

	self.CancelFireAnim()
	self.fireAnim = Animation.new({
		Track = v2.Fire,
		Target = self.Model.AnimationController,
		Entity = { TimeScaled = true }
	})

	local fire = handle:FindFirstChild("Fire") or self.Model.PrimaryPart:FindFirstChild("Fire")

	if fire and fire:IsA("Sound") then
		EasySound.Play({
			id = fire.SoundId,
			parent = handle,
			audioGroup = "Towers",
			playbackSpeed = random:NextNumber(0.8, 1.2),
			destroyOnEnd = true
		})
	end

	local handleStart

	if self.Model:FindFirstChild("HandleStart") then
		handleStart = self.Model.HandleStart
	else
		handleStart = self.Model.Weapon:FindFirstChild("HandleStart", true)
	end

	if handleStart then
		EmitterManager.manualEmit(handleStart)
	else
		EmitterManager.manualEmit(handle.Start)
	end

	self.fireAnim:Play()

	local length = self.fireAnim.Controller.Length

	if length then
		local cooldown = self.State.Cooldown

		if cooldown < length then
			local v3 = 1 / (cooldown / length)
			self.fireAnim:AdjustSpeed(v3)
		end
	end

	self.fireAnim.Controller:GetMarkerReachedSignal("Sound"):Connect(function(childName)
		local sound = handle:FindFirstChild(childName)

		if sound and sound:IsA("Sound") then
			EasySound.Play({
				id = sound.SoundId,
				parent = handle,
				audioGroup = "Towers",
				playbackSpeed = random:NextNumber(0.8, 1.2),
				destroyOnEnd = true
			})
		end
	end)

	self.fireAnim.Controller:GetMarkerReachedSignal("Toggle"):Connect(function(p)
		if p == "Hide" then
			ammo.Transparency = 1
		else
			ammo.Transparency = 0
		end
	end)

	local fireOutro = v2:FindFirstChild("FireOutro")

	if fireOutro then
		self.outroThread = task.spawn(function()
			if self.fireAnim then
				self.fireAnim.Controller.Stopped:Wait()

				if self.fireAnim.Controller.IsPlaying == false then
					self.fireOutro = Animation.new({
						Track = fireOutro,
						Target = self.Model.AnimationController,
						Entity = { TimeScaled = true }
					})

					self.fireOutro:Play(0)
				end
			end
		end)
	end

	self:Delay(self.State.Cooldown)
end

function Animator:Initialize()
	local v = false

	self.AmmoModel = self.Model.Weapon.Gun.Ammo:Clone()
	self.AmmoModel.Transparency = 0
	self.AmmoModel.Anchored = false
	self.AmmoModel.Ammo:Destroy()

	self.fireAnim = nil
	self.fireOutro = nil
	self.outroThread = nil

	local function setGunTransparency(transparency)
		local gun = self.Model.Weapon.Gun

		for _, part in ipairs(gun:GetChildren()) do
			if part:IsA("BasePart") then
				part.Transparency = transparency
			end
		end

		if gun:IsA("BasePart") then
			gun.Transparency = transparency
		end
	end

	if not self.FBXModel then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso["Left Shoulder"],
			self.Model.Torso["Right Shoulder"],
			self.Model.PrimaryPart.Handle
		})
	end

	function self.CancelFireAnim()
		if self.fireAnim ~= nil and self.fireAnim.Controller.IsPlaying then
			self.fireAnim:Stop(0)
			self.fireAnim = nil
		end

		if self.fireOutro ~= nil and self.fireOutro.Controller.IsPlaying then
			self.fireOutro:Stop(0)
			self.fireOutro = nil

			if self.outroThread ~= nil then
				task.cancel(self.outroThread)
				self.outroThread = nil
			end
		end
	end

	self:Thread(function()
		local target = self:FindTarget()

		if target and v == false then
			self:Fire(target)
		end
	end)

	self.Executables = {
		Build = function(p, position)
			v = true

			if self.Model.Name == "Ghost" then
				local clone = ReplicatedStorage.Assets.GhostTombstone:Clone()
				clone.Transparency = 1

				clone.CFrame = CFrame.new(position) * CFrame.new(0, 4, 0) * CFrame.Angles(0, 1.5707963267948966, 0)

				local size = clone.Size

				TweenService:Create(clone, TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					Transparency = 0
				}):Play()

				TweenService:Create(clone, TweenInfo.new(1, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
					Transparency = 0,
					CFrame = CFrame.new(position) * CFrame.new(0, size.Y / 2, 0)
				}):Play()
				TimescaleUtilities.Delay(0.5, function()
					for _, emitter in clone:GetDescendants() do
						if emitter:IsA("ParticleEmitter") then
							emitter.Enabled = true
						end
					end
				end)

				TimescaleUtilities.Delay(1.1, function()
					clone.Transparency = 1
					EmitterManager.manualEmit(clone.Explosion)

					TimescaleUtilities.CleanUp(clone, 2)
				end)

				clone.Parent = workspace.Terrain

				self.CancelFireAnim()

				local v2 = self.Model.Animations.Fire:FindFirstChild(self:GetLevel()) or self.Model.Animations.Fire[0]

				local v3 = Animation.new({
					Track = v2.Build,
					Target = self.Model.AnimationController,
					Entity = { TimeScaled = true }
				})

				v3:Play(0)
				v3:AdjustSpeed(1)

				self:FaceWithTween(position)
				self:Delay(p)
				v3:Stop(0)
				v = false
			else
				if self.Model.Name == "Bunny" then
					local eggThrow = self.Model.Weapon.Gun:FindFirstChild("EggThrow")

					if eggThrow and eggThrow:IsA("BasePart") then
						self.CancelFireAnim()
						eggThrow.Transparency = 0

						local v2 = self.Model.Animations.Fire:FindFirstChild(self:GetLevel())
							or self.Model.Animations.Fire[0]

						local v3 = Animation.new({
							Track = v2.Build,
							Target = self.Model.AnimationController,
							Entity = { TimeScaled = true }
						})

						v3:Play(0)
						v3:AdjustSpeed(1)

						local build = self.Model.PrimaryPart:FindFirstChild("Build")

						if build and build:IsA("Sound") then
							EasySound.Play({
								id = build.SoundId,
								parent = self.Model.PrimaryPart,
								audioGroup = "Towers",
								playbackSpeed = random:NextNumber(0.8, 1.2),
								destroyOnEnd = true,
								volume = build.Volume
							})
						end

						self:FaceWithTween(position)
						self:Delay(p)
						v3:Stop(0)
						eggThrow.Transparency = 1
						v = false
						return
					end
				end

				local wrench = self.Model.Weapon:FindFirstChild("Wrench")
				local handle = wrench and (wrench:FindFirstChild("Handle") or wrench)

				if not self.FBXModel then
					SharedControllerFunctions.ResetJoints(self)
				end

				if handle and handle:IsA("BasePart") then
					handle.Transparency = 0
				end

				setGunTransparency(1)
				self.CancelFireAnim()

				local v2 = self.Model.Animations.Fire:FindFirstChild(self:GetLevel()) or self.Model.Animations.Fire[0]

				local v3 = Animation.new({
					Track = v2.Build,
					Target = self.Model.AnimationController,
					Entity = { TimeScaled = true }
				})

				v3:Play(0)
				v3:AdjustSpeed(1)

				local build = self.Model.PrimaryPart:FindFirstChild("Build")

				if build and build:IsA("Sound") then
					EasySound.Play({
						id = build.SoundId,
						parent = self.Model.PrimaryPart,
						audioGroup = "Towers",
						playbackSpeed = random:NextNumber(0.8, 1.2),
						destroyOnEnd = true,
						volume = build.Volume
					})
				end

				local connection = v3.Controller:GetMarkerReachedSignal("Sound"):Connect(function(childName)
					if not handle then
						return
					end

					local sound = handle:FindFirstChild(childName)

					if handle:FindFirstChild("Hit") then
						EmitterManager.manualEmit(handle.Hit)
					end

					if sound then
						if sound:IsA("Sound") then
							EasySound.Play({
								id = sound.SoundId,
								parent = handle,
								audioGroup = "Towers",
								playbackSpeed = random:NextNumber(0.8, 1.2),
								destroyOnEnd = true,
								volume = sound.Volume
							})
						end

						if childName == "Hit" then
							EffectsController.Cash(
								self.Model.PrimaryPart.Position,
								position,
								children[random:NextInteger(1, #children)]
							)

							if handle:FindFirstChild("Effect") then
								EmitterManager.manualEmit(handle.Effect)
							end
						end
					end
				end)

				self:FaceWithTween(position)
				self:Delay(p)
				v3:Stop(0)

				if handle and handle:IsA("BasePart") then
					handle.Transparency = 1
				end

				setGunTransparency(0)
				v = false
				connection:Disconnect()
			end
		end,
		Projectile = function(instance, p)
			p.Projectile = self.AmmoModel
			p.Decay = 0.75
			local worldPosition

			if self.FBXModel then
				local handleStart

				if self.Model:FindFirstChild("HandleStart") then
					handleStart = self.Model.HandleStart
				else
					handleStart = self.Model.Weapon:FindFirstChild("HandleStart", true)
				end

				if not handleStart then
					return
				end

				worldPosition = handleStart.Value.WorldPosition
				EmitterManager.manualEmit(handleStart.Value)
			else
				worldPosition = self.Model.Weapon.Gun.Handle.Start.WorldPosition
			end

			p.Start = worldPosition

			Projectile:Pierce(p, function(model, p2)
				if not instance then
					return
				end

				if self.FBXModel then
					local primaryPart = instance.PrimaryPart or instance:FindFirstChild("Part") or instance
					local impactPosition = getImpactPosition(primaryPart, p2)
					local clone = self.Model.PrimaryPart.Hit:Clone()
					clone.Parent = workspace.Terrain

					if clone:IsA("BasePart") then
						clone.Position = impactPosition
					else
						clone.WorldPosition = impactPosition
					end

					EmitterManager.manualEmit(clone)

					game.Debris:AddItem(clone, 2)
				else
					local impactPosition = getImpactPosition(model, p2)
					local extentsSize = model:IsA("Model") and model:GetExtentsSize() or Vector3.new(0, 0, 0)

					local clone = self.Model.PrimaryPart.Hit:Clone()

					if clone:IsA("BasePart") then
						clone.CFrame = CFrame.lookAt(impactPosition, worldPosition)
						clone.Parent = workspace.Terrain
						EmitterManager.manualEmit(clone)
					else
						clone.Parent = workspace.Terrain
						clone.WorldPosition = impactPosition

						for _, child in pairs(clone:GetChildren()) do
							if child:IsA("ParticleEmitter") then
								child.ZOffset = extentsSize.X + extentsSize.Z
								local emitCount = child:GetAttribute("EmitCount")

								if emitCount then
									child:Emit(emitCount)
								end
							elseif child:IsA("Sound") then
								EasySound.Play({
									id = child.SoundId,
									parent = clone,
									audioGroup = "Towers",
									playbackSpeed = child.PlaybackSpeed * random:NextNumber(0.8, 1.1),
									destroyOnEnd = true,
									volume = child.Volume
								})

								child.PlaybackSpeed *= random:NextNumber(0.8, 1.1)
							end
						end
					end

					Debris:AddItem(clone, 1)
				end
			end)
		end
	}
end

return Animator