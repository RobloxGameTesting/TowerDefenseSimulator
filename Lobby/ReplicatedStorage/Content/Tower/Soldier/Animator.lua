local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Animator = {}
Animator.__index = Animator

function Animator:Fire(instance)
	if not instance.PrimaryPart then
		return
	end

	local primaryPart = self.Model.PrimaryPart
	local gun = self.Model.Weapon.Gun
	local configuration = gun:FindFirstChild("Configuration")
	local value = configuration and configuration.Start.Value or gun.Handle:FindFirstChild("Start")
	local value2 = configuration and configuration.Fire.Value or gun.Handle:FindFirstChild("Fire")

	if value2 and value2:IsA("Sound") then
		self._soundPools = self._soundPools or {}
		local v = self._soundPools[value2]

		if not v then
			local v2 = string.match(value2.SoundId or "", "%d+")
			local id = v2 and tonumber(v2)

			if id then
				v = SoundPool.new({
					id = id,
					parent = primaryPart,
					volume = value2.Volume,
					size = 6,
					audioGroup = "Towers",
					timeScaled = true
				})

				self._soundPools[value2] = v
			end
		end

		if v then
			v:play({
				playbackSpeed = Random.new():NextNumber(value2.PlaybackSpeed * 0.9, value2.PlaybackSpeed * 1.2),
				volume = value2.Volume
			})
		end
	end

	local p = instance.PrimaryPart.CFrame.p
	local head = instance:FindFirstChild("Head")
	local v

	if head then
		v = head.Position or p
	else
		v = p
	end

	self:Face(p)
	SharedControllerFunctions.AimArmsAt(self, p)
	SharedControllerFunctions.AimHeadAt(self, v)
	local bullet, noColor

	if self.Model.Name == "Patriotic" then
		bullet = ({ "Blue", "Red", "White" })[math.random(1, 3)] .. "Patriotic"
		noColor = true
	else
		noColor = false
	end

	self:Bullet({
		["Start"] = value.WorldPosition,
		End = p,
		Spread = 50,
		Speed = 140,
		NoColor = noColor,
		Bullet = bullet,
		Color = configuration and configuration.Color.Value or nil
	})

	if self.fireOutro ~= nil and self.fireOutro.Controller.IsPlaying then
		self.fireOutro:Stop()
		self.fireOutro = nil

		if self.outroThread ~= nil then
			task.cancel(self.outroThread)
			self.outroThread = nil
		end
	end

	if self.fireAnim ~= nil and self.fireAnim.Controller.IsPlaying then
		self.fireAnim:Stop()
		self.fireAnim = nil
	end

	self.fireAnim = Animation.new({
		Track = self.Model.Animations.Fire[0].Fire,
		Target = self.Model.AnimationController
	})

	self.fireAnim:Play()

	for _, emitter in pairs(value:GetChildren()) do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local emitCount = emitter:GetAttribute("EmitCount")

		if emitCount then
			emitter:Emit(emitCount)
		end
	end

	self:Delay(self.Stats.Cooldown)
end

function Animator:Initialize()
	self.reloading = false
	self.fireAnim = nil
	self.fireOutro = nil
	self.outroThread = nil
	self.FBXModel = self.Model.PrimaryPart:FindFirstChildOfClass("Bone")

	if not self.FBXModel then
		SharedControllerFunctions.RegisterJoints(self, {
			self.Model.Torso["Left Shoulder"],
			self.Model.Torso["Right Shoulder"],
			self.Model.PrimaryPart.Handle
		})
	end

	self:Thread(function()
		local v = self:FindTarget() and not self.reloading and self:FindTarget()

		if v then
			self:Fire(v)
		end
	end)

	self.Maid:Mark(function()
		if self._soundPools then
			for _, soundPool in self._soundPools do
				soundPool:destroy()
			end

			self._soundPools = nil
		end
	end)

	self.OnUpgrade:Connect(function()
		if self._soundPools then
			for _, soundPool in self._soundPools do
				soundPool:destroy()
			end

			for k in self._soundPools do
				self._soundPools[k] = nil
			end
		end
	end)

	self.Executables = {
		Reloading = function(reloading: boolean)
			self.reloading = reloading

			if self.Model.Animations.Fire[0]:FindFirstChild("Outro") and reloading == true then
				self.outroThread = task.spawn(function()
					if self.fireAnim then
						self.fireAnim.Controller.Stopped:Wait()

						if self.fireAnim.Controller.IsPlaying == false then
							self.fireOutro = Animation.new({
								Track = self.Model.Animations.Fire[0].Idle,
								Target = self.Model.AnimationController
							})

							self.fireOutro:Play(0)
						end

						task.wait(2)

						if self.fireOutro ~= nil and self.fireOutro.Controller.IsPlaying then
							self.fireOutro:Stop()
							self.fireOutro = Animation.new({
								Track = self.Model.Animations.Fire[0].Outro,
								Target = self.Model.AnimationController
							})

							self.fireOutro:Play(0)
						end
					end
				end)
			end
		end
	}
end

return Animator