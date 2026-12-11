local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local Animator = {}
Animator.__index = Animator

function Animator:Face(instance, p)
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local child = self.Model.HumanoidRootPart:FindFirstChild(instance.Name)

	local lookVector = humanoidRootPart.CFrame.lookVector
	local unit = (p - humanoidRootPart.Position).Unit

	local v = math.deg(math.atan2(lookVector.Z, lookVector.X) - math.atan2(unit.Z, unit.X)) * 0.017453292519943295

	child.C0 *= CFrame.Angles(0, v, 0)
end

function Animator:FireUnit(data, p)
	self:Face(data, p)

	local weapon = data.Weapon
	local start = weapon.Handle.Start

	data.AnimationController:LoadAnimation(data.Animations.Fire):Play()

	start.Flash:Emit(1)
	start.Spark:Emit(1)

	if weapon then
		self:Bullet({ ["Start"] = start.WorldPosition, End = p, Spread = 50, Speed = 140 })
	end
end

function Animator:Fire(p)
	local position = p.HumanoidRootPart.Position
	local humanoidRootPart = self.Model:FindFirstChild("HumanoidRootPart")

	self:FireUnit(self.Units[self.shootNumber], position)

	self.shootNumber += 1

	if self.shootNumber > #self.Units then
		self.shootNumber = 1
	end

	if humanoidRootPart then
		local fire = humanoidRootPart:FindFirstChild("Fire")

		if fire and fire:IsA("Sound") then
			local playbackSpeed = fire.PlaybackSpeed
			local number = Random.new():NextNumber(playbackSpeed * 0.9, playbackSpeed * 1.2)
			EasySound.Play({
				id = fire.SoundId,
				parent = humanoidRootPart,
				volume = fire.Volume,
				playbackSpeed = number,
				destroyOnEnd = true,
				audioGroup = "Towers"
			})
		end
	end

	self:Delay(self.Cooldown)
end

function Animator:Initialize()
	self.Replicator:Set("DisplayName", "Body Guard")

	self.Units = { self.Model.Crook1 }

	self.shootNumber = 1
	self.originalC0 = {}
	self.walkAnims = {}
	self.idleAnims = {}

	for _, unit in pairs(self.Units) do
		local animationController = unit:FindFirstChild("AnimationController")

		if not animationController then
			continue
		end

		self.walkAnims[unit] = animationController:LoadAnimation(unit.Animations.Walk)
		self.idleAnims[unit] = animationController:LoadAnimation(unit.Animations.Idle)

		local child = self.Model.HumanoidRootPart:FindFirstChild(unit.Name)

		if child then
			local c0 = child.C0
			self.originalC0[unit] = c0
		end

		local walkAnim = self.walkAnims[unit]
		walkAnim:Play()
		walkAnim:AdjustSpeed(self.Speed / 3.5)
	end

	self.Connections:Mark(self.Replicator:GetStateChangedSignal("Speed"):Connect(function(p)
		if p == 0 then
			for _, unit in pairs(self.Units) do
				self.walkAnims[unit]:Stop(0.5)
				self.idleAnims[unit]:Play(0.5)
			end
		else
			for _, unit in pairs(self.Units) do
				local child = unit:FindFirstChild("HumanoidRootPart")
					and self.Model.HumanoidRootPart:FindFirstChild(unit.Name)

				if child then
					TweenService:Create(
						child,
						TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
						{ C0 = self.originalC0[unit] }
					):Play()
				end

				local walkAnim = self.walkAnims[unit]
				local v = p / 3.5

				walkAnim:Play(0.1)
				walkAnim:AdjustSpeed(v)
			end
		end
	end))

	self.Connections:Mark(self.Replicator:GetStateChangedSignal("Stopped"):Connect(function(p)
		if p then
			for _, unit in pairs(self.Units) do
				self.walkAnims[unit]:Stop(0.5)
				self.idleAnims[unit]:Play(0.5)
			end
		else
			for _, unit in pairs(self.Units) do
				local child = unit:FindFirstChild("HumanoidRootPart")
					and self.Model.HumanoidRootPart:FindFirstChild(unit.Name)

				if child then
					TweenService:Create(
						child,
						TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
						{ C0 = self.originalC0[unit] }
					):Play()
				end

				local walkAnim = self.walkAnims[unit]
				local v = self.Speed / 3.5

				walkAnim:Play(0.1)
				walkAnim:AdjustSpeed(v)
			end
		end
	end))

	self:Thread(function()
		local target = self:FindTarget()

		if target and not self.Dead then
			self:Fire(target)
		end
	end)

	self.Executables = {
		Death = function(_)
			self.Dead = true

			for _, unit in pairs(self.Units) do
				unit:FindFirstChild("AnimationController"):LoadAnimation(unit.Animations.Death):Play()

				unit.Weapon:ClearAllChildren()
			end
		end
	}
end

return Animator