local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Trophy = ReplicatedStorage.Assets.Effects.Mob.Trophy

local Animator = {}
Animator.__index = Animator
local random = Random.new()

local function createAreaIndicator(position, radius, openTime)
	local guid = HttpService:GenerateGUID(false)
	AreaIndicatorStore.create(guid, {
		type = "full",
		radius = radius,
		initialAngle = 360,
		desiredAngle = 360,
		color3 = Color3.fromRGB(255, 0, 64),
		position = position,
		tweenInfo = TweenInfo.new(0.25),
		lifeTime = openTime
	})

	TimescaleUtilities.Delay(openTime + 1, function()
		AreaIndicatorStore.remove(guid)
	end)
end

function Animator:Initialize()
	local primaryPart = self.Model.PrimaryPart
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._animations = {}

	for _, child in ipairs(animations:GetChildren()) do
		local v = Animation.new({
			Track = child,
			Target = animationController,
			Properties = {
				Looped = child.Name == "Walk"
			}
		})

		self._animations[child.Name] = v
	end

	task.defer(function()
		self.WalkTrack:GetMarkerReachedSignal("Step"):Connect(function()
			Shaker:Shake({ 0.2, 10, 0, 1.5 }, 0.5, 1, {
				position = primaryPart.Position,
				radius = 100
			})

			EasySound.Play({
				id = 139317505417353,
				playbackSpeed = random:NextNumber(1.5, 2),
				parent = primaryPart,
				volume = 0.25,
				soundGroupName = "Enemies",
				destroyOnEnd = true
			})
		end)
	end)

	self.Replicator:GetStateChangedSignal("Stopped"):Connect(function(flag: boolean)
		if flag then
			self.WalkTrack:Stop()
			return
		end

		self.WalkTrack:Play()
		self:AdjustWalkSpeed(GameState.TimeScale)
	end)

	self.Executables = {
		AreaIndicator = function(list)
			for _, item in ipairs(list) do
				local delay = item.delay or 0
				TimescaleUtilities.Delay(delay, function()
					createAreaIndicator(item.position, item.radius, item.openTime)
				end)
			end
		end,
		Rocks = function(list)
			for _, item in ipairs(list) do
				local delay = item.delay or 0
				TimescaleUtilities.Delay(delay, function()
					self:_projectile(item)
				end)
			end
		end,
		Smash = function(position, _, p)
			self._animations.Smash:Play()
			self:_face(position)
			EasySound.Play({
				id = 128565483867337,
				destroyOnEnd = true,
				parent = self.Model.PrimaryPart,
				soundGroupName = "Enemies"
			})

			TimescaleUtilities.Wait(p)
			local clone = Trophy.Smash:Clone()
			clone.Size = Vector3.new(4, clone.Size.Y, 4)
			clone.CFrame = CFrame.new(position)
			clone.Parent = workspace.Trash
			EmitterManager.manualEmit(clone)
			Debris:AddItem(clone, 3)
			Shaker:Shake({ 1.5, 7, 0, 1.5 }, 0.5, 1, { position = position, radius = 100 })
		end,
		Throw = function(p, p2)
			self:_face(p)
			self._animations.Throw:Play(0)
			self.Model.Rock.Transparency = 0
			EasySound.Play({
				id = 104745489790264,
				destroyOnEnd = true,
				parent = primaryPart,
				playbackSpeed = 0.75,
				soundGroupName = "Enemies"
			})

			self:Wait(p2.delay)
			self:_projectile(p2)
		end,
		Death = function()
			self.WalkTrack:Stop()
			self._animations.Death:Play()
			EasySound.Play({
				id = 96313381301741,
				destroyOnEnd = true,
				parent = self.Model.PrimaryPart,
				soundGroupName = "Enemies"
			})
		end
	}
end

function Animator:_face(vector3: Vector3, value: number)
	local primaryPart = self.Model.PrimaryPart
	local cframe = CFrame.lookAt(primaryPart.Position, (Vector3.new(vector3.X, primaryPart.Position.Y, vector3.Z)))

	local tween = TweenService:Create(primaryPart, TweenInfo.new(value or 0.5), { CFrame = cframe })

	tween.Completed:Connect(function()
		self.Rotation = CFrame.new() * cframe.Rotation
	end)
	tween:Play()

	return cframe
end

function Animator:_projectile(data)
	local clone = self.Model.Rock:Clone()
	clone.Anchored = true
	clone.Transparency = 0
	EmitterManager.toggle(clone, true)
	clone.Parent = workspace.CurrentCamera

	if data.scale then
		clone.Size *= data.scale
	end

	if not data.shard then
		self.Model.Rock.Transparency = 1
	end

	local rotX = data.rotX or 0
	local rotY = data.rotY or 0

	local primaryPart = self.Model.PrimaryPart
	EasySound.Play({
		id = 104745489790264,
		destroyOnEnd = true,
		parent = primaryPart,
		soundGroupName = "Enemies"
	})

	local cframe = CFrame.lookAt(primaryPart.Position, (Vector3.new(data.goal.X, primaryPart.Position.Y, data.goal.Z)))
	ItemDrop.Drop(data.start, data.goal, clone, data.dtMultiplier, data.gravity, data.velocity, function(p, _, _)
		return cframe.Rotation * CFrame.Angles(math.rad(rotX) * p, math.rad(rotY) * p, 0)
	end):andThen(function()
		local clone2 = (data.shard and Trophy.Rocks or Trophy.Throw):Clone()
		clone2.Size = Vector3.new(4, clone2.Size.Y, 4)
		clone2.CFrame = CFrame.new(data.goal)
		clone2.Parent = workspace.Trash
		EmitterManager.manualEmit(clone2)
		TimescaleUtilities.CleanUp(clone2, 3)

		local id = data.shard and 139317505417353 or 120959631780770
		EasySound.Play({
			id = id,
			playbackSpeed = random:NextNumber(0.8, 1.2),
			soundGroupName = "Enemies",
			parent = clone2,
			destroyOnEnd = true
		})

		if data.shard then
			TweenService:Create(clone, TweenInfo.new(5), { Transparency = 1 }):Play()
			TimescaleUtilities.CleanUp(clone, 5)
			Shaker:Shake({ 0.5, 5, 0, 1.5 }, 0.5, 1, { position = data.goal, radius = 100 })
		else
			clone:Destroy()
			Shaker:Shake({ 0.75, 7, 0, 1.5 }, 0.5, 1, { position = data.goal, radius = 100 })
		end
	end)
end

return Animator