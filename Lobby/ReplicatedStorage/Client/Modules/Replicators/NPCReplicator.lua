local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local CharmUtil = require(ReplicatedStorage.Shared.Modules.CharmUtil)
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)

require(ReplicatedStorage.Client.Modules.Replicators.ClientGameMiddleware)
local DebugController = require(ReplicatedStorage.Client.Controllers.Shared.DebugController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local HumanoidUtil = require(ReplicatedStorage.Shared.Modules.HumanoidUtil)
local NPCUtils = require(ReplicatedStorage.Shared.Modules.NPCUtils)
local ParticleLODController = require(ReplicatedStorage.Client.Modules.ParticleLODController)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local SpringValue = require(ReplicatedStorage.Client.Interfaces.Hooks.Utility.SpringValue)

local StatusEffectRenderer = require(ReplicatedStorage.Client.Modules.StatusEffects.StatusEffectRenderer)
local TaggedInstances = require(ReplicatedStorage.Shared.Modules.TaggedInstances)
local TimeFieldParticles = require(ReplicatedStorage.Client.Modules.TimeFieldParticles)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TransientVFX = require(ReplicatedStorage.Client.Modules.TransientVFX)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Upgrades = require(ReplicatedStorage.Shared.Modules.Upgrades)
local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local NPCReplicator = {}
NPCReplicator.__index = NPCReplicator
function NPCReplicator.__tostring(p)
	return "NPC_" .. p.Name
end

local npcs = Instance.new("Folder")
npcs.Name = "NPCs"
npcs.Parent = workspace

for _, name in { "Red", "Blue" } do
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = npcs

	local highlight = Instance.new("Highlight")
	highlight.FillTransparency = 1
	highlight.OutlineTransparency = 0.5
	highlight.OutlineColor = name == "Red" and Color3.fromRGB(255, 71, 71) or Color3.fromRGB(0, 170, 255)

	highlight.Parent = model
end

local Enemies = ReplicatedStorage.Assets.Enemies
local NewEnemies = ReplicatedStorage.Assets.NewEnemies
local random = Random.new()

local v = {}
local v2 = {}
local v3 = {}
local v4 = {}
local function scanReplace(models)
	local UnitReplicator = require(ReplicatedStorage.Client.Modules.Replicators.UnitReplicator)
	require(ReplicatedStorage.Shared.Modules.HumanoidUtil)
	local v5 = true

	for k, folder in pairs(models) do
		if typeof(folder) == "table" and not scanReplace(folder) then
			v5 = false
		end

		if not (typeof(folder) == "Instance" and folder:IsA("Folder")) then
			continue
		end

		local v6 = NPCReplicator.GetNPCFromFolder(folder) or UnitReplicator.GetNPCFromFolder(folder)

		if v6 then
			models[k] = v6.Model
		elseif CollectionService:HasTag(folder, "Enemies") or CollectionService:HasTag(folder, "Units") then
			v5 = false
		end
	end

	return v5
end

local function lerp(heightYOffset, heightYOffset2, value) -- 1 equivalent call inferred from this helper
	return heightYOffset * (1 - value) + heightYOffset2 * value
end

local Gizmo = DebugController.Gizmo

DebugController.createGizmo("Enemy Hitboxes", function()
	Gizmo.PushProperty(Gizmo.Styles.Color, Color3.fromRGB(255, 141, 141))

	for _, v5 in v3 do
		if v5.Type ~= "Units" then
			Gizmo.Box:Draw(v5.Hitbox.CFrame, v5.Hitbox.Size, false)
		end
	end
end)

DebugController.createGizmo("Unit Hitboxes", function()
	Gizmo.PushProperty(Gizmo.Styles.Color, Color3.fromRGB(141, 166, 255))

	for _, v5 in v3 do
		if v5.Type == "Units" then
			Gizmo.Box:Draw(v5.Hitbox.CFrame, v5.Hitbox.Size, false)
		end
	end
end)

Network.Channel("Replicate"):On("NPCInstance", function(items)
	for _, list in items do
		task.spawn(function()
			local item = list[2]
			local item2 = list[1]
			local v5 = { unpack(list, 3) }

			local v6 = v2[item]

			if v6 then
				if not (scanReplace(v5) and v6.Executables) then
					return
				end

				if v6.Executables[item2] then
					v6.Executables[item2](unpack(v5))
				else
					warn("NPC " .. v6.Name .. " has no executable " .. item2)
				end
			end
		end)
	end
end)

local function getVerticalOffsetScale(data, value: number) -- 2 equivalent calls inferred from this helper
	return value * (data.BaseScale * data.StateScale / data.PositionOffsetScaleBaseline)
end

function NPCReplicator.new(instance, replicator)
	local statusEffects = replicator.Folder:WaitForChild("StatusEffects", 5)

	if not statusEffects then
		return
	end

	local asset = Asset("NewEnemies", replicator:WaitForState("ModelName"))
	local animator = asset.Animator

	local legacy = replicator:Get("Legacy")
	local modelName = replicator:WaitForState("ModelName")
	local enemySkinName = replicator:Get("EnemySkinName")

	local v5 = GameState.NewGameModes and not legacy

	local v6 = (v5 and NewEnemies or Enemies):FindFirstChild(modelName)

	v6 = legacy and (v5 and NewEnemies or Enemies):FindFirstChild(`{modelName} Legacy`) or v6

	assert(v6, "Enemy model " .. modelName .. " does not exist.")

	local object = setmetatable({}, animator and setmetatable(animator, NPCReplicator) or NPCReplicator)
	object.Maid = Maid.new()

	local v7 = replicator:Get("HasNewModel") == true
	local v8

	if enemySkinName then
		v8 = v6[enemySkinName]
	else
		v8 = v7 and v6:FindFirstChild("NewModel") and v6.NewModel or v6.Model
	end

	object.FBXModel = HumanoidUtil.findFirstRigBone(v8)
	object.Model = v8:Clone()
	object.Model.Name = `{modelName}Enemy`
	object.Maid:Mark(TimeFieldParticles.track(object.Model))
	object.BoneVFX = object.Model:FindFirstChild("BoneVFX")

	local animationHost, animationAnimator = HumanoidUtil.createAnimationHost(object.Model, object.FBXModel ~= nil)
	object.AnimationController = animationHost
	object.AnimationAnimator = animationAnimator

	object.BaseScale = object.Model:GetScale()
	object.StateScale = replicator:Get("Scale") or 1

	if object.StateScale ~= 1 then
		object.Model:ScaleTo(object.StateScale * object.BaseScale)
	end

	object.Model.PrimaryPart.Anchored = true
	object.PrimaryPart = object.Model.PrimaryPart
	object.HumanoidRootPart = object.Model.PrimaryPart
	object.OnDestroy = Signal.new()
	object.Tagged = TaggedInstances.getTaggedInstances(object.Model)

	local extentsSize = object.Model:GetExtentsSize()
	local extentsSize2 = NPCUtils.getExtentsSize(object.Model, asset.Stats.HitboxIgnoredParts)
	local v9 = (extentsSize2.X + extentsSize2.Z) / 3
	object.Height = extentsSize.Y / 2
	object.HeightYOffset = 0
	object.RenderRadius = extentsSize.Magnitude / 2

	if object.Model:FindFirstChild("Hitbox") then
		object.Hitbox = object.Model.Hitbox
	else
		local hitbox = Instance.new("Part")
		hitbox.Name = "Hitbox"
		hitbox.Anchored = false
		hitbox.CanCollide = false
		hitbox.CanTouch = false
		hitbox.CanQuery = true
		hitbox.Transparency = 1
		hitbox.Size = Vector3.new(v9, math.abs(object.PrimaryPart.Node.Position.Y) * 2, v9)
		hitbox.CFrame = object.Model:GetPivot()
		hitbox.Parent = object.Model
		object.Hitbox = hitbox

		CollectionService:AddTag(hitbox, "NPCHitbox")
	end

	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = object.Model.PrimaryPart
	weldConstraint.Part1 = object.Hitbox
	weldConstraint.Parent = object.Model.PrimaryPart

	local head = object.Model:FindFirstChild("Head")

	if head then
		local death = head:FindFirstChild("Death")

		if death and death:IsA("Sound") then
			death.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2) * death.PlaybackSpeed
			death.SoundGroup = SoundService:FindFirstChild("Enemies")

			object.DeathSound = death
		end
	end

	object.Type = replicator:WaitForState("Type")
	object.Upgrade = replicator:Get("Upgrade") or 0

	if object.Type == "Units" and object.Model:FindFirstChild("UpgradesModule") then
		for i = 1, object.Upgrade do
			Upgrades.upgrade(object, i, "unit")
		end
	end

	object.FolderPointer = Instance.new("ObjectValue")
	object.FolderPointer.Name = "RootPointer"
	object.FolderPointer.Value = instance
	object.FolderPointer.Parent = object.Model

	object.ShouldLoop = replicator:Get("ShouldLoop")

	object.ScalePositionOffset = Vector3.new(1, 1, 1)
	object.PositionOffset = -object.PrimaryPart.Node.Position
	object.PositionOffsetScaleBaseline = object.Model:GetScale()
	object.AdditiveOffset = replicator:Get("PositionOffset")
	object.DisableSpawnTween = replicator:Get("DisableSpawnTween")
	object.EntityId = replicator:Get("ID")
	object.ForcePosition = replicator:Get("ForcePosition")
	object._forcePositionChanged = object.ForcePosition ~= nil
	object.Maid:Mark(replicator:GetStateChangedSignal("ForcePosition"):Connect(function(forcePosition)
		object.ForcePosition = forcePosition
		object._forcePositionChanged = true

		if forcePosition == nil then
			object.PathDistance = replicator:Get("PathDistance") or object.PathDistance
		end
	end))
	object.Team = replicator:WaitForState("Team")

	local pathName = replicator:WaitForState("PathName")
	local pathTeam = replicator:WaitForState("PathTeam")

	object.PathName = pathName
	object.PathTeam = tostring(pathTeam)

	object.UpdateScale = false
	object.ScaleSpring = SpringValue.new(1, 5, 0.5)
	object.ControllerStats = asset.Stats.ControllerStats
	object.Stats = asset.Stats

	object.IntroPathName = replicator:Get("IntroPathName")

	if object.IntroPathName then
		object.IntroPath = GameState.Paths[object.PathTeam][object.IntroPathName]
		object.IntroDone = false
	end

	local path2 = GameState.Paths[object.PathTeam][tonumber(pathName)] or GameState.Paths[object.PathTeam][pathName]
	object.Path = path2

	if not v4[path2] then
		v4[path2] = {}
	end

	v4[path2][object] = true

	object.Replicator = replicator
	object.PathDistance = replicator:Get("PathDistance") or 0
	object.LastPathDistance = object.PathDistance

	if object.Path then
		pcall(function()
			local scalar = object.Path:GetScalar(object.PathDistance)
			object.Model:PivotTo(CFrame.new(scalar))
			object.Position = scalar
		end)
	end

	local parent = npcs
	object.Model.Parent = parent
	NPCUtils.configureModelParts(object.Model)

	local magnitude = object.Model:GetExtentsSize().Magnitude

	local v10 = (ReplicatedStorage.State.Mode.Value == "DefendTheCenter" or ReplicatedStorage.State.Mode.Value == "Duck Hunt")
		and 0
		or math.clamp((15 - magnitude) / 15, 0, 1)

	if object.Type ~= "Units" then
		local clone = ReplicatedStorage.Assets.Effects.Mob.DeathEffect:Clone()

		object.Effect = clone
		object.Particles = {}

		local head2 = object.Model:FindFirstChild("Head")
			or object.Model:FindFirstChild("Torso")
			or object.Model.PrimaryPart
		local torso = object.Model:FindFirstChild("Torso") or head2

		if object.HumanoidRootPart:FindFirstChild("DeathParticle") then
			for _, child in pairs(object.HumanoidRootPart.DeathParticle:GetChildren()) do
				local clone2 = child:Clone()
				clone2.Parent = clone.MainAttachment
				table.insert(object.Particles, clone2)
			end
		else
			for _, child in pairs(clone.MainAttachment:GetChildren()) do
				table.insert(object.Particles, child)
				child.Enabled = false

				if child.Name == "Chunks2" then
					child.Color = ColorSequence.new(torso.Color)
				else
					child.Color = ColorSequence.new(head2.Color)
				end
			end
		end
	end

	object.PathOffset = replicator:Get("PathOffset") or random:NextNumber(-v10, v10)

	object.Lifespan = replicator:Get("Lifespan")
	object.Health = replicator:WaitForState("Health")
	object.MaxHealth = replicator:WaitForState("MaxHealth")
	object.Shield = replicator:Get("Shield") or 0
	object.MaxShield = replicator:Get("MaxShield") or 0
	object.Replicator:GetStateChangedSignal("Health"):Connect(function(health)
		object.Health = health
	end)
	object.Replicator:GetStateChangedSignal("Shield"):Connect(function(shield)
		object.Shield = shield
	end)
	object.Replicator:GetStateChangedSignal("MaxHealth"):Connect(function(maxHealth)
		object.MaxHealth = maxHealth
	end)
	object.Replicator:GetStateChangedSignal("Scale"):Connect(function(value)
		object.StateScale = value or 1
		local value2 = object.ScaleSpring:GetValue()

		if not object.FBXModel then
			object.Model:ScaleTo(object.BaseScale * object.StateScale * value2)
			object.RenderRadius = object.Model:GetExtentsSize().Magnitude / 2
		end

		if object.FBXModel then
			object.ScalePositionOffset = Vector3.new(1, value2, 1)
			return
		end

		object.ScalePositionOffset = Vector3.new(1, getVerticalOffsetScale(object, value2), 1) -- inferred equivalent call
	end)

	object.BaseSpeed = replicator:WaitForState("BaseSpeed")
	object.SpeedLerp = replicator:Get("SpeedLerp")
	object.Speed = replicator:WaitForState("Speed")
	object.NewSpeed = object.Speed
	object.ForceSpeed = replicator:Get("ForceSpeed") or 0

	object.FakeUnit = replicator:Get("FakeUnit") == true
	object.Replicator:GetStateChangedSignal("FakeUnit"):Connect(function(fakeUnit)
		object.FakeUnit = fakeUnit

		if object.FakeUnit then
			object.Type = "Units"

			TimescaleUtilities.Delay(0.1, function()
				for _, v11 in object.AnimationAnimator:GetPlayingAnimationTracks() do
					if v11.Name:lower():sub(1, 4) == "walk" then
						continue
					end

					v11:Stop()
					v11:Destroy()
				end
			end)
		end
	end)

	object.TimeScaled = replicator:Get("TimeScaled")
	object.Replicator:GetStateChangedSignal("TimeScaled"):Connect(function(timeScaled)
		object.TimeScaled = timeScaled
	end)

	object.Reverse = replicator:Get("Reverse")
	object.Replicator:GetStateChangedSignal("Reverse"):Connect(function(reverse)
		object.Reverse = reverse
	end)

	object.Replicator:GetStateChangedSignal("SpeedLerp"):Connect(function(speedLerp)
		object.SpeedLerp = speedLerp
	end)

	object.Replicator:GetStateChangedSignal("Speed"):Connect(function(p)
		if object.Speed ~= p then
			object.Speed = p
			object._pendingAdjustWalkSpeed = true
		end

		object.NewSpeed = p
	end)
	object.Replicator:GetStateChangedSignal("ForceSpeed"):Connect(function(forceSpeed)
		object.ForceSpeed = forceSpeed
	end)
	object.Replicator:GetStateChangedSignal("Lifespan"):Connect(function(lifespan)
		object.Lifespan = lifespan
	end)

	object.Replicator:GetStateChangedSignal("PathDistance"):Connect(function(pathDistance)
		if object.NewSpeed == 0 or math.abs(object.PathDistance - pathDistance) > 0.5 then
			object.PathDistance = pathDistance
		end
	end)

	object.TimeScaleChanged = GameState.Replicator:GetStateChangedSignal("TimeScale"):Connect(function(p)
		object:AdjustWalkSpeed(p)
	end)

	task.defer(function()
		while object.Model.Parent ~= parent do
			task.wait()
		end

		if not object.Model.Animations:FindFirstChild("Walk") then
			return
		end

		local v11

		if object.Model.Animations.Walk:IsA("Folder") then
			v11 = object.Model.Animations.Walk:GetChildren()[math.random(1, #object.Model.Animations.Walk:GetChildren())]
		else
			v11 = object.Model.Animations.Walk
		end

		local rageWalk = object.Model.Animations:FindFirstChild("RageWalk")

		local track = rageWalk and object.AnimationAnimator:LoadAnimation(rageWalk)

		object.RageWalkAnimation = track

		local track2 = object.AnimationAnimator:LoadAnimation(v11)

		local animSpeed = object.PrimaryPart:FindFirstChild("AnimSpeed")
		local speed = v11:GetAttribute("Speed")

		object.WalkAnimSpeed = (animSpeed and animSpeed.Value or speed or 1) * (object.Stats.WalkAnimationSpeed or 1)
		object.WalkTrack = track2

		while object.WalkTrack.Length == 0 do
			task.wait()
		end

		object:AdjustWalkSpeed()
	end)

	object.Replicator:GetStateChangedSignal("RageWalk"):Connect(function()
		if object.AnimationsFrozen or not object.RageWalkAnimation then
			return
		end

		if object.WalkTrack then
			object.WalkTrack:Stop(0)
		end

		object.WalkTrack = object.RageWalkAnimation
		object.WalkTrack:Play()
		object:AdjustWalkSpeed()
	end)

	if object.Replicator:Get("RageWalk") and not object.AnimationsFrozen and object.RageWalkAnimation then
		if object.WalkTrack then
			object.WalkTrack:Stop(0)
		end

		object.WalkTrack = object.RageWalkAnimation
		object.WalkTrack:Play()
		object:AdjustWalkSpeed()
	end

	object._onStepFunctions = {}

	object.Maid:Mark(function()
		table.clear(object._onStepFunctions)

		local path = object.Path
		local v11 = v4[path]

		if not v11 then
			return
		end

		v11[object] = nil

		if not next(v11) then
			v4[path] = nil
		end
	end)

	pcall(function()
		local v11 = object.Path:GetScalar(object.PathDistance) + Vector3.new(0, object.PositionOffset.Y, 0)
		object.Model:PivotTo(CFrame.new(v11))
	end)

	object.Stopped = replicator:Get("Stopped")
	object.Replicator:GetStateChangedSignal("Stopped"):Connect(function(stopped)
		object.Stopped = stopped
		object:AdjustWalkSpeed()
	end)

	object.OwnerName = replicator:Get("OwnerName")
	object.Defense = replicator:Get("Defense")
	object.Replicator:GetStateChangedSignal("Defense"):Connect(function(defense)
		object.Defense = defense
	end)

	object.Name = replicator:Get("DisplayName") or replicator:Get("ModelName")
	object.Replicator:GetStateChangedSignal("DisplayName"):Connect(function(name)
		object.Name = name
	end)

	object.Modifiers = TagReplicator.getReplicatorEntityFromFolder(statusEffects)
	object.Maid:Mark(object.Modifiers)

	object.StatusEffectRenderer = StatusEffectRenderer.new(object, statusEffects, object.Modifiers)
	object.Maid:Mark(object.StatusEffectRenderer)

	v3[object.Model] = object
	v2[instance] = object

	table.insert(v, object)

	ParticleLODController.registerModel(object.Model, function()
		return object.Model.PrimaryPart and object.Model.PrimaryPart.Position or Vector3.new(0, 0, 0)
	end)

	object.Maid:Mark(function()
		local index = table.find(v, object)

		if index then
			table.remove(v, index)
		end
	end)

	object.Maid:Mark(function()
		v2[instance] = nil
	end)

	object.Maid:Mark(function()
		ParticleLODController.unregisterModel(object.Model)
		v3[object.Model] = nil
		object.Model:Destroy()
	end)

	if object.Initialize then
		object:Initialize()
	end

	task.delay(0, function()
		local layeredHats = instance:WaitForChild("LayeredHats", 1)

		if layeredHats then
			for _, child in pairs(layeredHats:GetChildren()) do
				object:EquipHat(child.Value, true, not child.Value:GetAttribute("NoLayer"))
			end
		end
	end)

	if not object.Executables then
		object.Executables = {}
	end

	function object.Executables.LegacyFace(p, tweenInfo)
		local humanoidRootPart = object.HumanoidRootPart

		if tweenInfo then
			TweenService:Create(humanoidRootPart, tweenInfo, {
				CFrame = CFrame.new(
					humanoidRootPart.CFrame.Position,
					(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
				)
			}):Play()
		else
			humanoidRootPart.CFrame = CFrame.new(
				humanoidRootPart.CFrame.Position,
				(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
			)
		end
	end

	if object.FakeUnit then
		object.Type = "Units"
	end

	ClientAtoms.enemyReplicators(function(p)
		return CharmUtil.set(p, instance, object)
	end)

	object.Maid:Mark(function()
		ClientAtoms.enemyReplicators(function(p)
			return CharmUtil.deleteKey(p, instance)
		end)
	end)

	return object
end

function NPCReplicator:SetWalkAnimation(childName: string)
	if self.AnimationsFrozen then
		return
	end

	local child = self.Model.Animations:FindFirstChild(childName)

	if not child then
		return
	end

	self.WalkTrack:Stop(0)
	self.WalkTrack = self.AnimationAnimator:LoadAnimation(child)
	self.WalkTrack:Play()
	self:AdjustWalkSpeed()
end

function NPCReplicator:LoadAnimations()
	self._animations = {}

	for _, animation in self.Model:WaitForChild("Animations"):GetChildren() do
		if animation:IsA("Animation") and animation.Name ~= "Walk" then
			self._animations[animation.Name] = Animation.new({
				Track = animation,
				Target = self.AnimationAnimator,
				IsPersistent = true,
				IgnorePriority = true,
				Preload = true,
				Entity = self
			})
		end
	end
end

function NPCReplicator:PlayAnimation(p, p2)
	if self.AnimationsFrozen then
		return
	end

	self._animations[p]:Play(p2)
end

function NPCReplicator:StopAnimation(p)
	self._animations[p]:Stop()
end

function NPCReplicator:WaitForAnimationFrame(p, p2)
	return self._animations[p].Controller:GetMarkerReachedSignal(p2):Wait()
end

function NPCReplicator:SetYHeight(heightYOffset: number)
	self.HeightYOffset = heightYOffset
end

function NPCReplicator:AnimateYOffset(heightYOffset, data)
	local heightYOffset2 = self.HeightYOffset

	local total = 0
	local heartbeatConnection = nil

	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt / (data and data.Time or 0.5)

		self.HeightYOffset = lerp( -- inferred equivalent call
			heightYOffset2,
			heightYOffset,
			TweenService:GetValue(total, data.EasingStyle, data.EasingDirection)
		)

		if total >= 1 then
			self.HeightYOffset = heightYOffset
			heartbeatConnection:Disconnect()
		end
	end)
end

function NPCReplicator:IsAlive(): boolean
	return (self.Health or 0) > 0 and self.Maid ~= nil
end

function NPCReplicator.GetNPCFromFolder(p)
	return v2[p]
end

function NPCReplicator.GetNPCFromModel(p)
	return v3[p]
end

function NPCReplicator.Wait(_, p)
	return TimescaleUtilities.Wait(p)
end

function NPCReplicator.Delay(_, p, p2)
	if p2 then
		return TimescaleUtilities.Delay(p, p2)
	end

	return TimescaleUtilities.Wait(p)
end

function NPCReplicator.Tween(p, instance, data, goal)
	local timeScale = p.TimeScaled and GameState.TimeScale or 1

	return TweenService:Create(
		instance,
		TweenInfo.new(
			data.Time / timeScale,
			data.EasingStyle,
			data.EasingDirection,
			data.RepeatCount,
			data.Reverses,
			data.DelayTime / timeScale
		),
		goal
	)
end

function NPCReplicator:SetWalkAnimationSpeed(walkAnimSpeed: number)
	self.WalkAnimSpeed = walkAnimSpeed
	self:AdjustWalkSpeed()
end

function NPCReplicator:AdjustWalkSpeed(p: number?)
	if self.AnimationsFrozen then
		if self.WalkTrack then
			self.WalkTrack:AdjustSpeed(0)
			self.WalkTrack:SetAttribute("Speed", 0)
		end
	else
		local v5 = p or GameState.TimeScale

		local v6 = not self.TimeScaled and 1 or v5

		if not self.WalkTrack then
			return
		end

		if not (self.WalkTrack.IsPlaying or self.Stopped) then
			self.WalkTrack:Play()
			task.defer(function()
				self.WalkTrack.TimePosition = random:NextNumber(0, self.WalkTrack.Length)
			end)
		end

		local v7 = (self.Stopped and 0 or self.Speed) / (self.WalkTrack.Length * 2.7) * self.WalkAnimSpeed

		self.WalkTrack:AdjustSpeed(v7 * v6)
	end
end

local function findHeadBone(folder)
	local v5 = nil

	for _, bone in folder:GetDescendants() do
		if not bone:IsA("Bone") or bone:FindFirstAncestor("BoneVFX") then
			continue
		end

		local name = string.lower(bone.Name)

		if name == "head" then
			return bone
		end

		if v5 or not string.find(name, "head", 1, true) then
			continue
		end

		v5 = bone
	end

	return v5
end

function NPCReplicator:EquipBoneHat(part, instance, flag: boolean): boolean
	local v5 = if part:IsA("BasePart") then part else part.PrimaryPart
	local basePart = instance:FindFirstAncestorWhichIsA("BasePart")

	if not (v5 and basePart) then
		part:Destroy()
		return false
	end

	self.FBXHeadHeight = self.FBXHeadHeight or self.Model:GetExtentsSize().Y * 0.2 / self.Model:GetScale()
	local v6 = self.FBXHeadHeight * self.Model:GetScale()

	if flag then
		local v7 = v6 / 0.5709999799728394

		if part:IsA("BasePart") then
			part.Size *= v7
		else
			part:ScaleTo(part:GetScale() * v7)
		end
	end

	local transformedWorldCFrame = instance.TransformedWorldCFrame
	local objectSpace = transformedWorldCFrame:ToObjectSpace((basePart.CFrame.Rotation + transformedWorldCFrame.Position + basePart.CFrame.UpVector * v6 * 0.9) * v5.CFrame:ToObjectSpace(part:GetPivot()):Inverse())

	for _, part2 in part:IsA("BasePart") and { part } or part:GetDescendants() do
		if not part2:IsA("BasePart") then
			continue
		end

		part2.Anchored = false
		part2.CanCollide = false
		part2.Massless = true
	end

	local weld = Instance.new("Weld")
	weld.Part0 = basePart
	weld.Part1 = v5
	weld.C0 = basePart.CFrame:ToObjectSpace(transformedWorldCFrame * objectSpace)
	weld.Parent = v5
	part.Parent = self.Model

	self.BoneHats = self.BoneHats or {}
	table.insert(self.BoneHats, {
		weld = weld,
		bone = instance,
		offset = objectSpace,
		scale = self.Model:GetScale()
	})

	return true
end

function NPCReplicator:UpdateBoneHats()
	local scale = self.Model:GetScale()

	for i = #self.BoneHats, 1, -1 do
		local boneHat = self.BoneHats[i]
		local part0 = boneHat.weld.Part0

		if boneHat.weld.Parent and part0 then
			local v5 = boneHat.offset

			if scale ~= boneHat.scale then
				v5 = v5.Rotation + v5.Position * (scale / boneHat.scale)
			end

			boneHat.weld.C0 = part0.CFrame:ToObjectSpace(boneHat.bone.TransformedWorldCFrame * v5)
		else
			table.remove(self.BoneHats, i)
		end
	end

	if #self.BoneHats == 0 then
		self.BoneHats = nil
	end
end

function NPCReplicator:EquipHat(instance, flag: boolean, flag2: boolean?)
	if self.Hat and not flag2 then
		self.Hat:Destroy()
	end

	local v5

	if self.FBXModel then
		v5 = findHeadBone(self.Model)
	end

	if v5 then
		local clone = instance:Clone()

		if self:EquipBoneHat(clone, v5, flag) and not flag2 then
			self.Hat = clone
		end
	else
		local head = self.Model:FindFirstChild("Head")

		if head then
			local clone = instance:Clone()
			clone:PivotTo(head.CFrame * CFrame.new(0, head.Size.Y * 0.49, 0))

			if flag then
				local v6 = math.max(head.Size.X, head.Size.Y, head.Size.Z) / 0.5709999799728394
				clone.Size *= v6
			end

			clone.Parent = head.Parent
			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Part0 = head
			weldConstraint.Part1 = clone
			weldConstraint.Parent = clone

			if not flag2 then
				self.Hat = clone
			end
		end
	end
end

function NPCReplicator.RefreshAllNPCsByPath(p, value: number?, flag: boolean?)
	if not v4[p] then
		return
	end

	for k, _ in v4[p] do
		if k:IsAlive() and k.PathDistance <= (value or 1e999) then
			k:RefreshPath(nil, flag, flag)
		end
	end
end

function NPCReplicator:RefreshPath(value: string?, flag: boolean?, p)
	local path = self.Path
	v4[path][self] = nil

	if not next(v4[path]) then
		v4[path] = nil
	end

	self.Path = GameState.Paths[self.PathTeam][self.PathName] or GameState.Paths[self.PathTeam][tonumber(self.PathName)]

	if not v4[self.Path] then
		v4[self.Path] = {}
	end

	v4[self.Path][self] = true

	if not p then
		EmitterManager.Emit(value or "SnowExplosion", CFrame.new(self.Position))
	end

	if not (p or flag) then
		self.PathDistance /= 2
	end

	self.DistanceToEnd = self.Path:GetDistanceToEnd(self.PathDistance)
	self.Position = self.Path:GetScalar(self.PathDistance)

	task.delay(0, function()
		if p then
			return
		end

		EmitterManager.Emit(value or "SnowExplosion", CFrame.new(self.Position))
	end)
end

function NPCReplicator:ScaleBy(p: number, p2: number?, p3: number?)
	if self.Model:FindFirstChild("Head") and self.Model.Head:FindFirstChild("Death") then
		self.Model.Head.Death.PlaybackSpeed /= p
	end

	if self.FBXModel then
		local v5 = p * self.PositionOffsetScaleBaseline
		self.Model:ScaleTo(v5)
		self.ScalePositionOffset = Vector3.new(1, p, 1)
	else
		if p2 then
			self.ScaleSpring:SetSpeed(p2)
		end

		if p3 then
			self.ScaleSpring:SetDamper(p3)
		end

		self.ScaleSpring:SetGoal(p)
		self.UpdateScale = true
	end
end

function NPCReplicator:BindToStep(p: string, callback)
	self._onStepFunctions[p] = callback
end

function NPCReplicator:Destroy()
	if self.TimeScaleChanged then
		self.TimeScaleChanged:Disconnect()
		self.TimeScaleChanged = nil
	end

	if self.Maid then
		if self.Type ~= "Units" then
			debug.profilebegin("VFX_NPCDeathEffectEmit")
			self.Effect.Parent = workspace.Trash
			self.Effect:PivotTo(CFrame.new(self.Model:FindFirstChild("Head") and self.Model.Head.Position or self.Model.PrimaryPart.Position))

			TransientVFX.track(self.Effect, { ttl = 3, profileName = "NPCDeathEffect" })

			for _, particle in pairs(self.Particles) do
				particle:Emit(particle:GetAttribute("EmitCount") or 7)
			end

			local deathEffect = self.Model:FindFirstChild("HumanoidRootPart")
				and self.HumanoidRootPart:FindFirstChild("DeathEffect")

			if deathEffect then
				local clone = deathEffect:Clone()
				local worldPosition = clone.WorldPosition
				clone.Parent = workspace.Trash
				clone.WorldPosition = worldPosition
				local max = 0

				for _, descendant in pairs(clone:GetDescendants()) do
					if descendant:IsA("ParticleEmitter") then
						max = math.max(max, descendant.Lifetime.Max)
						descendant:Emit(tonumber(descendant:GetAttribute("EmitCount")) or 1)
					elseif descendant:IsA("Sound") then
						SoundService:PlayLocalSound(descendant)
					end
				end

				TransientVFX.track(clone, {
					ttl = max + 1,
					profileName = "NPCDeathAttachment"
				})
			end

			debug.profileend()
		end

		self.OnDestroy:Fire()

		if self.Type ~= "Units" and self.DeathSound and self.Health <= 0 then
			self.DeathSound.PlayOnRemove = true
		end

		self.Maid:Sweep()
		self.Maid = nil
	end
end

function NPCReplicator:Step(p: number)
	for _, onStepFunction in self._onStepFunctions do
		onStepFunction(p)
	end
end

function NPCReplicator.GetLookCFrame(p)
	return p.Model.PrimaryPart.CFrame
end

function NPCReplicator:Face(vector3: Vector3, tweenInfo, flag: boolean?)
	local primaryPart = self.Model.PrimaryPart
	local cframe = CFrame.lookAt(primaryPart.Position, (Vector3.new(vector3.X, primaryPart.Position.Y, vector3.Z)))

	self.Rotation = CFrame.new() * cframe.Rotation

	if tweenInfo then
		TweenService:Create(primaryPart, tweenInfo, { CFrame = cframe }):Play()
		return cframe
	end

	primaryPart.CFrame = cframe

	return cframe
end

function NPCReplicator.CreateAreaIndicator(_, data)
	local areaIndicator = HttpService:GenerateGUID(false)
	AreaIndicatorStore.create(areaIndicator, {
		type = data.angle < 360 and "normal" or "full",
		radius = data.radius,
		initialAngle = data.angle < 360 and 0 or false,
		desiredAngle = data.angle < 360 and data.angle,
		color3 = data.color or Color3.fromRGB(255, 0, 64),
		cframe = data.angle < 360 and data.cframe,
		position = data.angle == 360 and data.cframe.Position,
		tweenInfo = TweenInfo.new(0.25),
		lifeTime = data.openTime
	})

	TimescaleUtilities.Delay(data.openTime + 1, function()
		AreaIndicatorStore.remove(areaIndicator)
	end)

	return areaIndicator
end

function NPCReplicator:StepPath(p: number)
	if not self.Replicator.Folder:IsDescendantOf(ReplicatedStorage) then
		self._pendingDestroy = true
		return
	end

	if not self.PathDistance then
		self.PathDistance = 0
	end

	debug.profilebegin("NPCUpdate")

	if not self.ForcePosition and (not self.Stopped or self.ForceSpeed) then
		local v5 = self.Stopped and 0 or self.Speed or 0

		if self.Reverse then
			self.PathDistance += p * (-v5 + self.ForceSpeed)
		else
			self.PathDistance += p * (v5 + self.ForceSpeed)
		end

		if self.IntroPath and not self.IntroDone then
			if self.PathDistance >= self.IntroPath.PathDistance then
				self.PathDistance -= self.IntroPath.PathDistance
				self.IntroDone = true
			end
		elseif self.Reverse then
			if self.PathDistance <= 0 and self.ShouldLoop then
				self.PathDistance += self.Path.PathDistance
			end
		elseif self.PathDistance >= self.Path.PathDistance and self.ShouldLoop then
			self.PathDistance -= self.Path.PathDistance
		end
	end

	debug.profilebegin("AdditiveOffset")

	if self.AdditiveOffset and not self.DisableSpawnTween then
		self.AdditiveOffset = self.AdditiveOffset:Lerp(Vector3.new(), p * self.Speed)
	end

	debug.profileend()

	if self:IsAlive() and self.UpdateScale then
		local updateScale = self.ScaleSpring:Update(p)
		local value = self.ScaleSpring:GetValue()
		local pendingScale = self.BaseScale * self.StateScale * value

		if not self.FBXModel then
			self._pendingScale = pendingScale
		end

		self.ScalePositionOffset = Vector3.new(1, getVerticalOffsetScale(self, value), 1) -- inferred equivalent call
		self.UpdateScale = updateScale
	end

	debug.profilebegin("GetPath")
	local lastPosition = self.ForcePosition
	local v5, v6

	if not self.ForcePosition then
		local scalar

		if self.IntroPath and not self.IntroDone then
			local _
			scalar, _, v5, v6 = self.IntroPath:GetScalar(self.PathDistance, self.PathOffset)
		else
			local _
			scalar, _, v5, v6 = self.Path:GetScalar(self.PathDistance, self.PathOffset)
		end

		lastPosition = scalar + self.PositionOffset * self.ScalePositionOffset

		if self.HeightYOffset then
			lastPosition += Vector3.new(0, self.HeightYOffset, 0)
		end

		if self.FlyingAnimation then
			if not self.FlyingSeed then
				self.FlyingSeed = random:NextNumber()
			end

			lastPosition += Vector3.new(0, math.sin((tick() + self.FlyingSeed) * 6) * 0.8, 0)
		end
	end

	debug.profileend()

	if self:IsAlive() then
		self._pendingStepDt = (self._pendingStepDt or 0) + p
	end

	if
		self.LastPosition
		and self.LastPathDistance ~= self.PathDistance
		and self.LastPosition ~= lastPosition
		and v5
		and v6
	then
		debug.profilebegin("CFrameLook")

		if GameState.Difficulty == "Duck Hunt" then
			v5 -= Vector3.new(0, v5.Y, 0)
			v6 -= Vector3.new(0, v6.Y, 0)
		end

		local cframe

		if self.Reverse then
			cframe = CFrame.lookAt(v6, v5)
		else
			cframe = CFrame.lookAt(v5, v6)
		end

		debug.profileend()

		if self.Rotation then
			self.Rotation = self.Rotation.Rotation:Lerp(
				cframe.Rotation,
				(math.clamp(p * self.Speed * (self.TimeScaled and GameState.TimeScale or 1), 0, 1))
			)
		else
			self.Rotation = cframe.Rotation
		end
	end

	local v7, primaryPart

	if
		(self.Rotation or self.ForcePosition)
		and (self.PathDistance ~= self.LastPathDistance or self._forcePositionChanged)
	then
		debug.profilebegin("TableSet")

		local additiveOffset = self.AdditiveOffset or Vector3.new(0, 0, 0)

		if GameState.Difficulty == "Duck Hunt" then
			lastPosition = Vector3.new(lastPosition.X, 4.1 + self.PositionOffset.Y, lastPosition.Z)
		end

		v7 = self.ForcePosition
			and CFrame.new(self.ForcePosition) * (self.Rotation or CFrame.identity) + additiveOffset
			or CFrame.new(lastPosition) * self.Rotation + additiveOffset
		primaryPart = self.PrimaryPart

		debug.profileend()
	end

	self._forcePositionChanged = false
	self.LastPosition = lastPosition
	self.LastPathDistance = self.PathDistance
	debug.profileend()

	return primaryPart, v7
end

local Hz15 = Enum.StepFrequency.Hz15

local values = {}
local renderParts = {}

local function isOffScreen(worldToViewportPoint: Vector3, flag: boolean, renderRadius: number, viewportSize: Vector2, p: number, p2: number, fieldOfView: number): boolean
	if flag then
		return false
	end

	local v5 = math.max(worldToViewportPoint.Z, 1)
	local v6 = renderRadius * (viewportSize.Y / (math.tan(fieldOfView / 2) * 2 * v5))
	local v7 = p + v6
	local v8 = p2 + v6

	return worldToViewportPoint.X < -v7
		or worldToViewportPoint.X > viewportSize.X + v7
		or worldToViewportPoint.Y < -v8
		or worldToViewportPoint.Y > viewportSize.Y + v8
end

Scheduler.bindToSimulation("NPCReplicator", function(p)
	local serverTimeNow = workspace:GetServerTimeNow()

	if #v <= 0 then
		return
	end

	local v5 = p * GameState.TimeScale

	debug.profilebegin("StepNPCs")

	for _, v6 in ipairs(v) do
		local v7 = if v6.TimeScaled then v5 else p
		local renderPart, targetRenderCFrame = v6:StepPath(v7)

		if not (renderPart and targetRenderCFrame) then
			continue
		end

		v6.RenderPart = renderPart

		if v6._renderTargetDirty then
			v6.PrevRenderCFrame = v6.TargetRenderCFrame or targetRenderCFrame
		else
			v6.PrevRenderCFrame = renderPart.CFrame
		end

		v6._renderTargetDirty = true
		v6.TargetRenderCFrame = targetRenderCFrame
		v6.RenderStepStartTime = serverTimeNow
		v6.RenderStepDuration = 1 / 15
	end

	debug.profileend()
end, Hz15)

Scheduler.add("NPCReplicatorRender", RunService.Heartbeat, function()
	if #v <= 0 then
		return
	end

	local serverTimeNow = workspace:GetServerTimeNow()

	table.clear(values)
	table.clear(renderParts)

	debug.profilebegin("RenderNPCs")
	local currentCamera = workspace.CurrentCamera
	local viewportSize = currentCamera and currentCamera.ViewportSize or Vector2.zero
	local v5 = viewportSize.X * 0.15
	local v6 = viewportSize.Y * 0.15
	local fieldOfView = currentCamera and math.rad(currentCamera.FieldOfView) or 0
	local v7 = 1

	for _, v8 in ipairs(v) do
		if v8._pendingDestroy then
			v8._pendingDestroy = nil
			v8:Destroy()
		else
			if v8._pendingScale then
				local pendingScale = v8._pendingScale
				v8._pendingScale = nil

				if v8.Model and not v8.FBXModel then
					v8.Model:ScaleTo(pendingScale)
					v8.RenderRadius = v8.Model:GetExtentsSize().Magnitude / 2
				end
			end

			if v8._pendingAdjustWalkSpeed then
				v8._pendingAdjustWalkSpeed = nil
				v8:AdjustWalkSpeed()
			end

			local pendingStepDt = v8._pendingStepDt

			if pendingStepDt and pendingStepDt > 0 then
				v8._pendingStepDt = nil

				if v8:IsAlive() then
					v8:Step(pendingStepDt)
				end

				if v8.OnStepFunction and not v8.FakeUnit then
					v8.OnStepFunction(pendingStepDt)
				end
			end

			if not v8.DisablePathRendering then
				local renderPart = v8.RenderPart
				local targetRenderCFrame = v8.TargetRenderCFrame
				local prevRenderCFrame = v8.PrevRenderCFrame

				if renderPart and targetRenderCFrame and prevRenderCFrame then
					local renderStepDuration = v8.RenderStepDuration or 1 / 15

					local v9 = not (renderStepDuration > 0) and 1
						or math.clamp((serverTimeNow - v8.RenderStepStartTime) / renderStepDuration, 0, 1)

					if v9 >= 1 then
						if not v8._renderTargetDirty then
							continue
						end

						v8._renderTargetDirty = nil
					end

					local lerped = prevRenderCFrame:Lerp(targetRenderCFrame, v9)

					if currentCamera then
						local renderRadius = v8.RenderRadius or 0

						local worldToViewportPoint, v10 = currentCamera:WorldToViewportPoint(lerped.Position)
						local worldToViewportPoint2, v11 = currentCamera:WorldToViewportPoint(renderPart.Position)

						if
							isOffScreen(worldToViewportPoint, v10, renderRadius, viewportSize, v5, v6, fieldOfView)
							and isOffScreen(worldToViewportPoint2, v11, renderRadius, viewportSize, v5, v6, fieldOfView)
						then
							continue
						end
					end

					renderParts[v7] = renderPart
					values[v7] = lerped
					v7 += 1
				end
			end
		end
	end

	debug.profileend()

	if v7 > 1 then
		workspace:BulkMoveTo(renderParts, values, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)

Scheduler.add("NPCAnimations", RunService.Heartbeat, function(p)
	for _, v5 in ipairs(v) do
		if v5 then
			if v5.AnimationsFrozen then
				for _, v6 in v5.AnimationAnimator:GetPlayingAnimationTracks() do
					v6:AdjustSpeed(0)
					v6:SetAttribute("Speed", 0)
				end
			elseif v5.StepAnimations then
				v5.StepAnimations(p)
			end

			if v5.BoneHats then
				v5:UpdateBoneHats()
			end
		else
			warn("NPC is nil")
		end
	end
end)

task.delay(1, function()
	TagReplicator.hook("Enemies", function(p, p2)
		return LegacyMiddleware:RunFunction(Enum2.HookType.SpawnEnemy, nil, NPCReplicator.new, p, p2)
	end)
end)

return NPCReplicator