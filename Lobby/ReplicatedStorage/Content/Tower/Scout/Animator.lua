local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local v = nil

local Animator = {}
Animator.__index = Animator

local random = Random.new()

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local torso = instance:FindFirstChild("Torso")
	local head = instance:FindFirstChild("Head")
	local weapon = self.Model.Weapon
	local level = self:GetLevel()

	local position = torso and torso.Position or primaryPart.Position
	local v2

	if head then
		v2 = head.Position or position
	else
		v2 = position
	end

	self:Face(position)
	SharedControllerFunctions.AimArmsAt(self, position)
	SharedControllerFunctions.AimHeadAt(self, v2)

	if self.lastFireAnim then
		self.lastFireAnim:Stop()
		self.lastFireAnim = nil
	end

	local handle

	if level < 4 then
		handle = self.Model.Weapon.Gun1.Handle
		self.lastFireAnim = Animation.new({
			Track = self.Model.Animations.Fire[0].Fire,
			Target = self.Model.AnimationController
		})

		self.lastFireAnim:Play()
	else
		if self.right then
			handle = self.Model.Weapon.Gun1.Handle
			self.lastFireAnim = Animation.new({
				Track = self.Model.Animations.Fire[4].Right,
				Target = self.Model.AnimationController
			})
		else
			handle = self.Model.Weapon.Gun2.Handle
			self.lastFireAnim = Animation.new({
				Track = self.Model.Animations.Fire[4].Left,
				Target = self.Model.AnimationController
			})
		end

		self.lastFireAnim:Play()

		self.right = not self.right
	end

	if handle then
		if self.FBXModel then
			local v3 = weapon:FindFirstChild(self.right and level >= 4 and "Gun1" or "Gun2")
				or weapon:FindFirstChild("Gun1")

			if not v3 then
				return
			end

			local configuration = v3:FindFirstChild("Configuration")

			if configuration then
				local value = configuration.Sounds.Fire.Value

				if value and value:IsA("Sound") then
					self._firePools = self._firePools or {}
					local v4 = self._firePools[value]

					if not v4 then
						local v5 = string.match(value.SoundId or "", "%d+")
						local id = v5 and tonumber(v5)

						if id then
							v4 = SoundPool.new({
								id = id,
								parent = value.Parent,
								volume = value.Volume,
								size = 6
							})

							self._firePools[value] = v4
						end
					end

					if v4 then
						v4:play({
							playbackSpeed = random:NextNumber(0.8, 1.2),
							volume = value.Volume
						})
					end
				end

				local starts = configuration.Attachments:FindFirstChild("Starts")

				for _, v4 in starts and starts:GetChildren() or { configuration.Attachments.Start } do
					local value2 = v4.Value
					EmitterManager.manualEmit(value2)
					self:Bullet({
						["Start"] = value2.WorldPosition,
						End = position,
						Spread = 30,
						Speed = 100
					})
				end
			end
		else
			local start = handle:WaitForChild("Start")

			local fire = handle:FindFirstChild("Fire")

			if fire and fire:IsA("Sound") then
				self._firePools = self._firePools or {}
				local v3 = self._firePools[handle]

				if not v3 then
					local v4 = string.match(fire.SoundId or "", "%d+")
					local id = v4 and tonumber(v4)

					if id then
						v3 = SoundPool.new({
							id = id,
							parent = handle,
							volume = fire.Volume,
							size = 6
						})

						self._firePools[handle] = v3
					end
				end

				if v3 then
					v3:play({
						playbackSpeed = random:NextNumber(fire.PlaybackSpeed * 0.9, fire.PlaybackSpeed * 1.2),
						volume = fire.Volume
					})
				end
			end

			for _, emitter in pairs(start:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount") or 1

				if emitCount then
					emitter:Emit(emitCount)
				end
			end

			if self.Model.Name == "Guest" or self.Model.Name == "Champion" then
				local clone = v:Clone()
				clone.CFrame = CFrame.new(handle.Start.WorldPosition, position)
				clone.Parent = workspace

				if self.Model.Name == "Champion" then
					EmitterManager.toggle(clone, true)
				end

				local v3 = (clone.Position - position).Magnitude / 100

				TweenService:Create(clone, TweenInfo.new(v3, Enum.EasingStyle.Linear), {
					Position = position
				}):Play()

				TimescaleUtilities.Delay(v3, function()
					clone:Destroy()
				end)
			else
				self:Bullet({
					["Start"] = handle.Start.WorldPosition,
					End = position,
					Spread = 30,
					Speed = 100
				})
			end
		end
	end

	self:Delay(self:GetCooldown())
end

function Animator:Initialize()
	if self.Model.Name == "Guest" then
		Animation.new({
			Track = self.Model.Animations.PlaceAnimation,
			Target = self.Model.AnimationController,
			Preload = true,
			IgnorePriority = true
		}):Play(0)

		v = Create("Part", {
			Size = Vector3.new(0.25, 0.25, 1.25),
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			BrickColor = BrickColor.Yellow(),
			Parent = nil
		})

		local v2 = { "101", "1234", "1337", "0" }

		local v3 = {
			"Happy Easter",
			"Go to sleep",
			"Happy trails",
			"Thanks for playing",
			"I like your style",
			"Hello",
			"Hi",
			"What's new?",
			"I can only use quick chat!",
			"Wanna be friends?"
		}

		local function updateGuestUI(level)
			if level == 4 then
				TextChatService:DisplayBubble(
					self.Model.Head,
					v3[math.random(1, #v3)],
					5,
					Color3.fromRGB(255, 255, 255)
				)
			end

			self.Model.Head.Guest.BillboardGui.Label.Text = `Guest {v2[level] or "10"}`
		end

		self.OnUpgrade:Connect(updateGuestUI)
		updateGuestUI(self:GetLevel())
	elseif self.Model.Name == "Champion" then
		v = self.Model.Effects.Bullet0
	end

	self.right = true
	self.lastFireAnim = nil

	local handle1 = self.Model.PrimaryPart:FindFirstChild("Handle1")
	local handle2 = self.Model.PrimaryPart:FindFirstChild("Handle2")

	if self.Model:FindFirstChild("Torso") then
		SharedControllerFunctions.RegisterJoints(self, { self.Model.Torso["Right Shoulder"] })
	end

	if handle1 then
		SharedControllerFunctions.RegisterJoints(self, { handle1 })
	end

	self.OnUpgrade:Connect(function(p)
		if p >= 4 then
			if self.Model.Name == "Champion" then
				v = self.Model.Effects.Bullet4
			end

			if self.Model:FindFirstChild("Torso") then
				SharedControllerFunctions.AppendJoints(self, { self.Model.Torso["Left Shoulder"] })
			end

			if handle2 then
				SharedControllerFunctions.AppendJoints(self, { handle2 })
			end
		end
	end)

	self.Maid:Mark(function()
		if self._firePools then
			for _, firePool in self._firePools do
				firePool:destroy()
			end

			self._firePools = nil
		end
	end)

	self:Thread(function()
		local target = self:FindTarget()

		if target then
			self:Fire(target)
		end
	end)
end

return Animator