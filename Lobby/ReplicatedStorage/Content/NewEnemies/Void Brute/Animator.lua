local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local VoidBrute = ReplicatedStorage.Assets.Effects.Mob.VoidBrute

local Animator = {}
Animator.__index = Animator

function Animator:_attack(position, items)
	self.Model.PrimaryPart.Attack:Play()

	local function clusterBomb(position2)
		self:_area(
			0,
			self.Stats.ClusterRadius * 0.5,
			CFrame.new(position2),
			0.55,
			TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		)

		local clone = self.Model.Boulder_low:Clone()

		for _, trail in clone.BoulderTrail:GetDescendants() do
			if trail:IsA("Trail") then
				trail.Enabled = true
			end
		end

		local model = Instance.new("Model")
		clone.Parent = model
		model:ScaleTo(0.5)

		clone.Anchored = true
		clone.Parent = workspace.Trash
		clone.Transparency = 0

		local projectileData = self.Stats.ProjectileData
		ItemDrop.Drop(
			position,
			position2,
			clone,
			projectileData.dtMultiplier,
			projectileData.Gravity,
			projectileData.Velocity,
			function(p, p2, p3)
				return CFrame.lookAt(p3, p2).Rotation * CFrame.Angles(0, math.rad(p) * 10, 0)
			end
		):andThen(function()
			local clone2 = VoidBrute.ClusterExplosion:Clone()
			clone2.Position = position2
			clone2.Parent = workspace.Trash
			EmitterManager.manualEmit(clone2)
			TimescaleUtilities.CleanUp(clone2, 4)

			local clone3 = self.Model.PrimaryPart.LittleExplosion:Clone()
			clone3.PlaybackSpeed = 1 + math.random() * 0.3
			clone3.Parent = clone2
			clone3:Play()

			Shaker:Shake({ 2, 10, 0.1, 1 }, 0.1, 0.25, {
				position = self.Model.PrimaryPart.Position,
				radius = 50
			})

			clone:Destroy()
			model:Destroy()
		end)
	end

	self:_area(
		0,
		self.Stats.AttackRadius * 0.5,
		CFrame.new(position),
		3,
		TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	)

	TimescaleUtilities.Delay(0.1, function()
		self.Model.Boulder_low.Transparency = 0
	end)

	self:WaitForAnimationFrame("Throw", "Throw")
	self.Model.PrimaryPart.Throw:Play()

	self.Model.Boulder_low.Transparency = 1

	local clone = self.Model.Boulder_low:Clone()

	for _, trail in clone.BoulderTrail:GetDescendants() do
		if trail:IsA("Trail") then
			trail.Enabled = true
		end
	end

	clone.Anchored = true
	clone.Parent = workspace.Trash
	clone.Transparency = 0

	local projectileData = self.Stats.ProjectileData
	ItemDrop.Drop(
		self.Model.RockPositionValue.Value.WorldPosition,
		position,
		clone,
		projectileData.dtMultiplier,
		projectileData.Gravity,
		projectileData.Velocity,
		function(p, p2, p3)
			return CFrame.lookAt(p3, p2).Rotation * CFrame.Angles(0, math.rad(p) * 60, 0)
		end
	):andThen(function()
		local clone2 = VoidBrute.BigRockExplosion:Clone()
		clone2.Position = position
		clone2.Parent = workspace.Trash
		EmitterManager.manualEmit(clone2)
		TimescaleUtilities.CleanUp(clone2, 4)

		local clone3 = self.Model.PrimaryPart.BigExplosion:Clone()
		clone3.PlaybackSpeed = 1 + math.random() * 0.3
		clone3.Parent = clone2
		clone3:Play()

		Shaker:Shake({ 6, 10, 0.1, 1 }, 0.1, 0.25, {
			position = self.Model.PrimaryPart.Position,
			radius = 50
		})

		task.spawn(function()
			for _, item in items do
				clusterBomb(item)
				TimescaleUtilities.Wait(math.random() * 0.1)
			end
		end)

		clone:Destroy()
	end)
end

function Animator:_area(p: number, radius: number, cframe: CFrame, lifeTime: number, p2)
	local guid = HttpService:GenerateGUID(false)
	AreaIndicatorStore.create(guid, {
		type = p > 0 and "normal" or "full",
		radius = radius,
		initialAngle = p > 0 and 0 or false,
		desiredAngle = p > 0 and p,
		color3 = Color3.fromRGB(255, 0, 64),
		cframe = p > 0 and cframe,
		position = p == 0 and cframe.Position,
		tweenInfo = p2 or TweenInfo.new(0.25),
		lifeTime = lifeTime
	})

	self:Delay(lifeTime + 1, function()
		AreaIndicatorStore.remove(guid)
	end)
end

function Animator:Initialize()
	for _, sound in self.Model.PrimaryPart:GetChildren() do
		if sound:IsA("Sound") then
			sound.SoundGroup = SoundService:FindFirstChild("Enemies")
		end
	end

	self.Model.Boulder_low.Transparency = 1
	self.Executables = {
		Attack = function(p, p2)
			self:PlayAnimation("Throw")
			self:Face(p, TweenInfo.new(0.85), true)
			self._throwTask = task.spawn(function()
				self:_attack(p, p2)
			end)
		end,
		Death = function()
			self.Model.PrimaryPart.Death:Play()

			if self._throwTask then
				task.cancel(self._throwTask)
			end

			self:StopAnimation("Throw")
			self:PlayAnimation("Death")
		end
	}

	self:LoadAnimations()
end

return Animator