local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local v = {
	["Spring Time"] = true,
	["Mecha Bunny"] = true,
	["Vampire Hunter"] = true,
	Shamrock = true,
	Patriotic = true,
	["Most Wanted"] = true,
	Eclipse = true
}

local Animator = {}
Animator.__index = Animator

local random = Random.new()

function Animator:Initialize()
	local name = self.Model.Name
	local weapon = self.Model.Weapon

	self.left = false
	self.spinning = false
	self.shootCount = 0
	self.outroTickStart = tick()
	self.canOutro = false
	self.hasOutro = false

	if not v[name] then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso["Left Shoulder"],
			self.Model.Torso["Right Shoulder"],
			self.Model.PrimaryPart.LeftHandle,
			self.Model.PrimaryPart.RightHandle
		})
	end

	if self.Model.Name == "Patriotic" then
		self:Animate("Horse_Idle")
	end

	self.Executables = {
		Cash = function(p, p2)
			if not self.Model:FindFirstChild("Owner") then
				return
			end

			self:_rewardCash(p)

			self.spinning = true

			local fire = self.Model.Animations.Fire
			local level = self:GetLevel()
			local spin

			if level >= 4 and fire:FindFirstChild("4") then
				spin = fire["4"]:FindFirstChild("Spin")
			elseif level >= 3 and fire:FindFirstChild("3") then
				spin = fire["3"]:FindFirstChild("Spin")
			else
				spin = fire["0"]:FindFirstChild("Spin")
			end

			local spinDuration = self.Stats.Attributes.SpinDuration
			local v2

			if spin then
				v2 = Animation.new({
					Track = spin,
					Target = self.Model.AnimationController,
					Entity = { TimeScaled = true }
				})

				v2:Play()

				local length = v2.Controller.Length
				local v3 = length > 0 and length or 1

				if spinDuration < v3 then
					v2:AdjustSpeed(1 / (spinDuration / v3))
				end
			end

			for _, child in weapon:GetChildren() do
				local configuration = child:FindFirstChild("Configuration")

				if configuration then
					local spin2 = child.Name == "Gun1" and configuration.Sounds:FindFirstChild("Spin")

					if spin2 then
						local value = spin2.Value

						if value and value:IsA("Sound") then
							EasySound.Play({
								id = value.SoundId,
								parent = value.Parent,
								audioGroup = "Towers",
								playbackSpeed = GameState.TimeScale,
								destroyOnEnd = true
							})
						end
					end

					local spin3 = configuration.Attachments:FindFirstChild("Spin")

					if spin3 then
						local value = spin3.Value

						local v3 = 1 / (spinDuration / value:FindFirstChildOfClass("ParticleEmitter").Lifetime.Min)

						for _, emitter in value:GetChildren() do
							if not emitter:IsA("ParticleEmitter") then
								continue
							end

							emitter.Lifetime = NumberRange.new(v3)
							emitter:Emit()
						end
					end
				else
					local v3 = 1 / (spinDuration / weapon.Gun1.Handle.Effect.Spin.Lifetime.Min)

					for _, child2 in weapon:GetChildren() do
						local handle = child2:FindFirstChild("Handle")

						if not handle then
							continue
						end

						handle.Effect.Spin.Lifetime = NumberRange.new(v3)
						handle.Effect.Spin:Emit(2)
					end

					self.Model.Head.Spin:Play()
				end
			end

			self:Delay(p2)

			if v2 then
				v2:Stop()
			end

			self.spinning = false
			self.outroTickStart = tick()
		end
	}

	self:Thread(function()
		local target = self:FindTarget()

		if target and not self.spinning then
			self.canOutro = false
			self:Fire(target)
			self.canOutro = true
			self.outroTickStart = tick()
		elseif self.canOutro and not self.spinning and tick() - self.outroTickStart > 0.5 * GameState.TimeScale then
			self.canOutro = false
			self:Outro()
		end
	end)

	self.Maid:Mark(function()
		if self._fireSoundPools then
			for _, fireSoundPool in self._fireSoundPools do
				fireSoundPool:destroy()
			end

			self._fireSoundPools = nil
		end
	end)

	self.OnUpgrade:Connect(function()
		if self._idleADSAnim then
			self._idleADSAnim:Stop()
			self._idleADSAnim = nil
		end

		if self._fireSoundPools then
			for _, fireSoundPool in self._fireSoundPools do
				fireSoundPool:destroy()
			end

			table.clear(self._fireSoundPools)
		end
	end)
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local torso = instance:FindFirstChild("Torso")
	local head = instance:FindFirstChild("Head")
	local position = torso and torso.Position or primaryPart.Position
	local level = self:GetLevel()
	local weapon = self.Model.Weapon
	local name = self.Model.Name
	local v2 = weapon:FindFirstChild("Gun2") ~= nil

	self:Face(position)

	if not v[name] then
		local v3

		if head then
			v3 = head.Position or position
		else
			v3 = position
		end

		SharedControllerFunctions.AimArmsAt(self, position)
		SharedControllerFunctions.AimHeadAt(self, v3)
	end

	local v3 = weapon:FindFirstChild(self.left and level >= 4 and v2 and "Gun2" or "Gun1")
		or weapon:FindFirstChild("Gun1")

	if not v3 then
		return
	end

	local fire = self.Model.Animations.Fire
	local track, idle

	if level >= 4 and fire:FindFirstChild("4") then
		local _4 = fire["4"]
		track = self.left and _4:FindFirstChild("FireL") or _4:FindFirstChild("FireR") or _4.Fire

		idle = _4:FindFirstChild("Idle")
	elseif level == 5 and fire:FindFirstChild("5") then
		local _5 = fire["5"]
		track = self.left and _5:FindFirstChild("FireL") or _5:FindFirstChild("FireR") or _5.Fire

		idle = _5:FindFirstChild("Idle")
	elseif level >= 3 and fire:FindFirstChild("3") then
		track = fire["3"].Fire
		idle = fire["3"]:FindFirstChild("Idle")
	else
		track = fire["0"].Fire
		idle = fire["0"]:FindFirstChild("Idle")
	end

	if idle and not self._idleADSAnim then
		local idleADSAnim = Animation.new({
			Track = idle,
			Target = self.Model.AnimationController,
			IgnorePriority = true,
			Preload = true,
			Entity = { TimeScaled = true }
		})

		idleADSAnim:Play(0)
		self._idleADSAnim = idleADSAnim
	end

	Animation.new({
		Track = track,
		Target = self.Model.AnimationController,
		IgnorePriority = true,
		Preload = true,
		Entity = { TimeScaled = true }
	}):Play(0)

	local configuration = v3:FindFirstChild("Configuration")

	if configuration then
		local fire2 = configuration.Sounds.Fire
		local value = fire2 and fire2.Value

		if value and value:IsA("Sound") then
			local v4 = string.match(value.SoundId or "", "%d+")
			local id = v4 and tonumber(v4)

			if id then
				self._fireSoundPools = self._fireSoundPools or {}
				local v5 = self._fireSoundPools[value]

				if not v5 then
					v5 = SoundPool.new({
						id = id,
						parent = value.Parent,
						size = 4,
						volume = value.Volume,
						audioGroup = "Towers"
					})

					self._fireSoundPools[value] = v5
				end

				v5:play({ playbackSpeed = random:NextNumber(0.8, 1.2), volume = value.Volume })
			end
		end

		local fireDelay = configuration:GetAttribute("FireDelay")
		local customBullet = configuration:GetAttribute("CustomBullet")

		if typeof(customBullet) ~= "string" then
			customBullet = nil
		end

		local starts = configuration.Attachments:FindFirstChild("Starts")
		local children = starts and starts:GetChildren() or { configuration.Attachments.Start }

		local function fireBullet()
			for _, child in children do
				local value2 = child.Value
				EmitterManager.manualEmit(value2)
				self:_bullet(value2.WorldPosition, position, level, name, customBullet)
			end
		end

		if fireDelay then
			task.delay(fireDelay, fireBullet)
		else
			fireBullet()
		end
	else
		local handle = v3:FindFirstChild("Handle")

		if not handle then
			return
		end

		local start = handle.Start
		local fire2 = handle:FindFirstChild("Fire")

		if fire2 and fire2:IsA("Sound") then
			local v4 = string.match(fire2.SoundId or "", "%d+")
			local id = v4 and tonumber(v4)

			if id then
				self._fireSoundPools = self._fireSoundPools or {}
				local v5 = self._fireSoundPools[fire2]

				if not v5 then
					v5 = SoundPool.new({
						id = id,
						parent = handle,
						size = 4,
						volume = fire2.Volume,
						audioGroup = "Towers"
					})

					self._fireSoundPools[fire2] = v5
				end

				v5:play({ playbackSpeed = random:NextNumber(0.8, 1.2), volume = fire2.Volume })
			end
		end

		EmitterManager.manualEmit(start)

		self:ClearOutro()

		self:_bullet(start.WorldPosition, position, level, name)
	end

	if level >= 4 and v2 then
		self.left = not self.left
	end

	self:Delay(self.Replicator:Get("Cooldown"))
end

function Animator:Outro()
	if self._idleADSAnim then
		self._idleADSAnim:Stop()
		self._idleADSAnim = nil
	end

	local fire = self.Model.Animations.Fire
	local level = self:GetLevel()
	local outro

	if level >= 4 and fire:FindFirstChild("4") then
		outro = fire["4"]:FindFirstChild("Outro")
	elseif level >= 3 and fire:FindFirstChild("3") then
		outro = fire["3"]:FindFirstChild("Outro")
	else
		outro = fire["0"]:FindFirstChild("Outro")
	end

	if not outro then
		return
	end

	local v2 = Animation.new({
		Track = outro,
		Target = self.Model.AnimationController,
		Preload = true,
		Entity = { TimeScaled = true }
	})

	v2:Play()

	for _, child in self.Model.Weapon:GetChildren() do
		local configuration = child:FindFirstChild("Configuration")

		if configuration then
			local outro2 = child.Name == "Gun1"
				and (configuration.Sounds:FindFirstChild("Outro") or configuration.Sounds:FindFirstChild("Spin"))

			if outro2 then
				local value = outro2.Value

				if value and value:IsA("Sound") then
					EasySound.Play({
						id = value.SoundId,
						parent = value.Parent,
						audioGroup = "Towers",
						playbackSpeed = GameState.TimeScale,
						destroyOnEnd = true
					})
				end
			end

			local spin = configuration.Attachments:FindFirstChild("Spin")

			if spin then
				local value = spin.Value
				EmitterManager.manualEmit(value)
			end
		else
			local handle = child.Handle
			handle.Effect.Spin.Lifetime = NumberRange.new(v2.Controller.Length)
			handle.Effect.Spin:Emit(2)
		end
	end
end

function Animator:ClearOutro()
	for _, child in self.Model.Weapon:GetChildren() do
		local configuration = child:FindFirstChild("Configuration")

		if configuration then
			local outro = configuration.Sounds:FindFirstChild("Outro") or configuration.Sounds:FindFirstChild("Spin")

			if outro and outro.Value.IsPlaying then
				outro.Value:Stop()
			end

			local spin = configuration.Attachments:FindFirstChild("Spin")

			if spin then
				for _, emitter in spin.Value:GetChildren() do
					if emitter:IsA("ParticleEmitter") then
						emitter:Clear()
					end
				end
			end
		else
			child.Handle.Effect.Spin:Clear()
			local outro = self.Model.Head:FindFirstChild("Outro")

			if outro then
				outro:Stop()
			end
		end
	end
end

function Animator:_bullet(start: Vector3, vector3: Vector3, p: number, p2: string, p3: string?)
	local v2 = nil
	local color = nil
	local noColor = false

	if p2 == "Spring Time" then
		v2 = p >= 4 and "SpringTimeCowboyMax" or "SpringTimeCowboyBase"
	elseif p2 == "Mecha Bunny" then
		color = p >= 4 and Color3.fromRGB(255, 0, 0) or nil
	end

	if p2 == "Patriotic" then
		v2 = ({ "Blue", "Red", "White" })[math.random(1, 3)] .. "Patriotic"
		noColor = true
	end

	self:Bullet({
		["Start"] = start,
		End = vector3,
		Spread = 50,
		Speed = 140,
		Color = color,
		NoColor = noColor,
		Bullet = p3 or v2
	})
end

function Animator:_rewardCash(p)
	local playerByUserId = Players:GetPlayerByUserId(self.Model.Owner.Value)
	local humanoidRootPart = playerByUserId
		and playerByUserId.Character
		and playerByUserId.Character:FindFirstChild("HumanoidRootPart")

	if playerByUserId and humanoidRootPart and p > 0 then
		local v2 = humanoidRootPart.CFrame * CFrame.new(
			humanoidRootPart.Size.X / 2 * random:NextNumber(-1, 1),
			humanoidRootPart.Size.Y / 2 * random:NextNumber(-1, 1),
			humanoidRootPart.Size.Z / 2 * random:NextNumber(-1, 1)
		)

		local cashParticle = self.Model.PrimaryPart:FindFirstChild("CashParticle")
		local amountSpawn = cashParticle and cashParticle:GetAttribute("AmountSpawn") or 1

		task.spawn(function()
			for _ = 1, amountSpawn do
				local folder = cashParticle

				if folder and folder:IsA("Folder") then
					folder = folder:GetChildren()[math.random(1, #folder:GetChildren())]
				end

				EffectsController.Cash(self.Model.PrimaryPart.Position, v2.p, folder)
				TimescaleUtilities.Wait(math.random(1, 2) / 15)
			end
		end)
	end
end

return Animator