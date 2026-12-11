local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UnitReplicator = {}
UnitReplicator.__index = UnitReplicator
function UnitReplicator.__tostring(p)
	return "Unit_" .. tostring(p.Name)
end

local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local DebugController = require(ReplicatedStorage.Client.Controllers.Shared.DebugController)
local HumanoidUtil = require(ReplicatedStorage.Shared.Modules.HumanoidUtil)
local NPCReplicator = require(ReplicatedStorage.Client.Modules.Replicators.NPCReplicator)
local NPCUtils = require(ReplicatedStorage.Shared.Modules.NPCUtils)
local ParticleLODController = require(ReplicatedStorage.Client.Modules.ParticleLODController)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local StatusEffectRenderer = require(ReplicatedStorage.Client.Modules.StatusEffects.StatusEffectRenderer)
local TaggedInstances = require(ReplicatedStorage.Shared.Modules.TaggedInstances)
local TimeFieldParticles = require(ReplicatedStorage.Client.Modules.TimeFieldParticles)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local UnitStatResolver = require(ReplicatedStorage.Shared.Modules.UnitStatResolver)
local Upgrades = require(ReplicatedStorage.Shared.Modules.Upgrades)
local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local clientUnits = Instance.new("Folder")
clientUnits.Name = "ClientUnits"
clientUnits.Parent = workspace

local goldenPerks = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Particles"):WaitForChild("GoldenPerks")

local channel = Network.Channel("Streaming")
local random = Random.new()

local v = {}
local v2 = {}

local Gizmo = DebugController.Gizmo
DebugController.createGizmo("Unit Hitboxes", function()
	Gizmo.PushProperty(Gizmo.Styles.Color, Color3.fromRGB(141, 166, 255))

	for _, v3 in v2 do
		Gizmo.Box:Draw(v3.Hitbox.CFrame, v3.Hitbox.Size, false)
	end
end)

function UnitReplicator.new(instance, replicator)
	local modelName = replicator:WaitForState("ModelName")
	local v3 = replicator:Get("Skin") or "Default"

	local v4 = channel:InvokeServer("SelectUnit", modelName, v3, true)

	if not v4 or v4 < 1 then
		v3 = "Default"
		channel:FireServer("SelectUnit", modelName, v3, true)
	end

	local asset = Asset("NewUnits", modelName)
	assert(asset, "Unit data " .. modelName .. " does not exist.")

	local asset2 = Asset("NewUnitsModel", modelName, v3)
	assert(asset2, "Unit model " .. modelName .. " does not exist.")

	local statusEffects = instance:WaitForChild("StatusEffects", 5)

	if not statusEffects then
		return
	end

	local object = setmetatable({}, asset.Animator and setmetatable(asset.Animator, UnitReplicator) or UnitReplicator)

	object.Maid = Maid.new()
	object.PathTeam = replicator:Get("PathTeam")

	local clone = asset2:Clone()
	object.BaseScale = clone:GetScale()
	clone:ScaleTo(replicator:Get("Scale") * object.BaseScale)

	object.TimeScaled = true
	object.Name = modelName
	object.Model = clone
	object.Maid:Mark(TimeFieldParticles.track(object.Model))
	object.Model.PrimaryPart.Anchored = true
	object.Model.Parent = clientUnits
	object.PrimaryPart = object.Model.PrimaryPart
	object.FBXModel = HumanoidUtil.findFirstRigBone(object.Model)

	local animationHost, animationAnimator = HumanoidUtil.createAnimationHost(object.Model, object.FBXModel ~= nil)
	object.AnimationController = animationHost
	object.AnimationAnimator = animationAnimator

	NPCUtils.configureModelParts(object.Model)
	object.BoneVFX = object.Model:FindFirstChild("BoneVFX")

	object.Tagged = TaggedInstances.getTaggedInstances(object.Model)

	object.Golden = replicator:Get("Golden")
	object.Upgrade = replicator:Get("Upgrade") or 0
	object.UpgradePath = replicator:Get("UpgradePath") or 0
	object.OnDestroy = Signal.new()

	if object.Golden then
		for _, part in object.Model:GetDescendants() do
			if not part:IsA("BasePart") or part.Name ~= "Torso" or part:FindFirstChild("Shine") then
				continue
			end

			local clone_2 = goldenPerks.Shine:Clone()
			clone_2.Parent = part
		end
	end

	if object.Model:FindFirstChild("UpgradesModule") then
		for i = 1, object.Upgrade do
			Upgrades.upgrade(object, i, "unit")
		end
	end

	local resolved = UnitStatResolver.resolve(asset, {
		golden = object.Golden,
		upgrade = object.Upgrade,
		upgradePath = object.UpgradePath
	})

	object.Stats = resolved

	if object.Model:FindFirstChild("Effects") then
		object.Effects = require(object.Model.Effects)
	end

	local hitbox = object.Model:FindFirstChild("Hitbox")
	local size = hitbox and hitbox.Size or NPCUtils.getExtentsSize(object.Model, resolved.HitboxIgnoredParts)
	local v5 = math.max(size.X, size.Z)
	object.RenderRadius = size.Magnitude / 2

	local hitbox2 = hitbox or Instance.new("Part")
	hitbox2.Anchored = false
	hitbox2.CanCollide = false
	hitbox2.CanTouch = false
	hitbox2.CanQuery = true
	hitbox2.Transparency = 1
	hitbox2.CFrame = object.Model:GetPivot()

	if not hitbox then
		hitbox2.Name = "Hitbox"
		hitbox2.Size = Vector3.new(v5, math.abs(object.PrimaryPart.Node.Position.Y * 2), v5)

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Part0 = object.Model.PrimaryPart
		weldConstraint.Part1 = hitbox2
		weldConstraint.Parent = object.Model.PrimaryPart
		hitbox2.Parent = object.Model
	end

	object.Hitbox = hitbox2

	object.FolderPointer = Instance.new("ObjectValue")
	object.FolderPointer.Name = "RootPointer"
	object.FolderPointer.Value = instance
	object.FolderPointer.Parent = object.Model

	local v6 = math.clamp((15 - object.Model:GetExtentsSize().Magnitude) / 15, 0, 1)

	object.PositionHeightOffset = -object.PrimaryPart.Node.Position
	object.EntityId = replicator:Get("ID")
	object.Type = replicator:Get("Type")
	object.Rotation = CFrame.new()

	object.Replicator = replicator
	object.Scale = replicator:Get("Scale")
	object.PathDistance = replicator:Get("PathDistance")
	object.SendTime = replicator:Get("SendTime")
	object.LastPathDistance = object.PathDistance
	object.PathOffset = random:NextNumber(-v6, v6)
	object.ForcePosition = replicator:Get("ForcePosition")
	object.AdditiveOffset = replicator:Get("PositionOffset")
	object.Lifetime = replicator:Get("Lifetime")

	object.Modifiers = TagReplicator.getReplicatorEntityFromFolder(statusEffects)
	object.Maid:Mark(object.Modifiers)

	object.StatusEffectRenderer = StatusEffectRenderer.new(object, statusEffects, object.Modifiers)
	object.StatusEffects = object.StatusEffectRenderer
	object.Maid:Mark(object.StatusEffectRenderer)

	if not object.ForcePosition then
		object.Path = GameState.Paths[object.PathTeam][replicator:Get("PathName")]
			or GameState.Paths[object.PathTeam][tonumber(replicator:Get("PathName"))]
	end

	object.Lifespan = replicator:Get("Lifespan")
	object.MaxLifespan = replicator:Get("MaxLifespan")
	object.Replicator:GetStateChangedSignal("Lifespan"):Connect(function(lifespan)
		object.Lifespan = lifespan
	end)
	object.Replicator:GetStateChangedSignal("MaxLifespan"):Connect(function(maxLifespan)
		object.MaxLifespan = maxLifespan
	end)

	object.Reverse = replicator:Get("Reverse")
	object.Replicator:GetStateChangedSignal("Reverse"):Connect(function(reverse)
		object.Reverse = reverse
	end)

	object.Cooldown = replicator:Get("Cooldown")
	object.Replicator:GetStateChangedSignal("Cooldown"):Connect(function(cooldown)
		object.Cooldown = cooldown
	end)

	object.Speed = replicator:Get("Speed")
	object.Replicator:GetStateChangedSignal("Speed"):Connect(function(speed)
		object.Speed = speed
	end)

	object.Stopped = false
	object.Replicator:GetStateChangedSignal("Stopped"):Connect(function(stopped)
		object.Stopped = stopped
	end)

	task.defer(function()
		instance:SetAttribute("Speed", object.Speed)
	end)

	object.Replicator:GetStateChangedSignal("PathDistance"):Connect(function(pathDistance)
		if math.abs(object.PathDistance - pathDistance) > 0.5 then
			object.PathDistance = pathDistance
		end
	end)

	object.Replicator:GetStateChangedSignal("Scale"):Connect(function(p)
		clone:ScaleTo(p * object.BaseScale)
		object.RenderRadius = clone:GetExtentsSize().Magnitude / 2
	end)

	object.Replicator:Hook(object)
	object.Name = replicator:Get("DisplayName") or replicator:Get("ModelName")
	object.Replicator:GetStateChangedSignal("DisplayName"):Connect(function(p)
		object.Name = p or object.Replicator:Get("ModelName")
	end)

	object.Connections = object.Maid
	object.Dead = false

	table.insert(v, object)

	ParticleLODController.registerModel(object.Model, function()
		return object.Model.PrimaryPart and object.Model.PrimaryPart.Position or Vector3.new(0, 0, 0)
	end)

	object.Maid:Mark(function()
		ParticleLODController.unregisterModel(object.Model)
	end)
	object.Maid:Mark(object.Model)
	object.Maid:Mark(function()
		object.Connections = nil
		local index = table.find(v, object)

		if index then
			table.remove(v, index)
		end
	end)

	v2[instance] = object

	object.Maid:Mark(function()
		v2[instance] = nil
	end)

	object:Initialize()
	local v7

	if object.ForcePosition then
		v7 = object.ForcePosition
	else
		v7 = object.Path:GetScalar(object.PathDistance, object.PathOffset)
	end

	object.Model:PivotTo(CFrame.new(v7 + object.PositionHeightOffset))

	if object.Effects then
		object.Effects.Initialize(object)
	end

	return object
end

function UnitReplicator:Thread(threadFunction)
	self.ThreadFunction = threadFunction
	self._threadCo = nil
	self._threadDelayRemaining = 0
end

function UnitReplicator.Wait(_, p)
	return TimescaleUtilities.Wait(p)
end

function UnitReplicator:Delay(p, p2)
	if p2 then
		return TimescaleUtilities.Delay(p, p2)
	end

	self:Wait(p)
end

function UnitReplicator:IsAlive(): boolean
	return self.Maid ~= nil and not self.Dead
end

function UnitReplicator.GetNPCFromFolder(p)
	return v2[p]
end

local function scanReplace(models)
	local v3 = true

	for k, _ in pairs(models) do
		if typeof(models[k]) == "table" and not scanReplace(models[k]) then
			v3 = false
		end

		if not (typeof(models[k]) == "Instance" and models[k]:IsA("Folder")) then
			continue
		end

		local v4 = UnitReplicator.GetNPCFromFolder(models[k]) or NPCReplicator.GetNPCFromFolder(models[k])

		if v4 then
			models[k] = v4.Model
		elseif CollectionService:HasTag(models[k], "Enemies") or CollectionService:HasTag(models[k], "Units") then
			v3 = false
		end
	end

	return v3
end

Network.Channel("Replicate"):On("UnitInstance", function(items)
	debug.profilebegin("UnitInstanceDispatch")

	for _, list in items do
		task.spawn(function()
			local item = list[2]
			local item2 = list[1]
			local v3 = { unpack(list, 3) }

			local v4 = v2[item]

			if v4 then
				debug.profilebegin("UnitInstanceScanReplace")
				local v5 = scanReplace(v3)
				debug.profileend()

				if v5 and v4.Executables then
					v4.Executables[item2](unpack(v3))
				end
			end
		end)
	end

	debug.profileend()
end)

function UnitReplicator.Bullet(_, data)
	if data.End == nil or data.Start == nil then
		return
	end

	local magnitude = (data.Start - data.End).Magnitude
	local v3 = CFrame.new(data.Start, data.End) * CFrame.Angles(
		math.rad(random:NextNumber(-data.Spread, data.Spread) / magnitude),
		math.rad(random:NextNumber(-data.Spread, data.Spread) / magnitude),
		0
	)

	Laser:Cast({
		["Start"] = v3.p,
		Pos = v3 * CFrame.new(0, 0, -magnitude).Position,
		Color = not data.NoColor and (data.Color or BrickColor.new("Cork").Color),
		Transparency = data.Transparency or 0.1,
		Size = data.Size or 0.04,
		Fade = data.Speed or 90,
		Type = "Bullet",
		Bullet = data.Bullet or "Normal",
		Reversed = data.Reversed or false
	})
end

function UnitReplicator.FindTarget(p)
	local target = p.Replicator.Folder:FindFirstChild("Target")

	if not target then
		return
	end

	local npc = NPCReplicator.GetNPCFromFolder(target.Value)
	return npc and npc.Model or nil
end

function UnitReplicator:Animate(childName, items)
	local animations = self.Model:FindFirstChild("Animations")

	if not animations then
		return
	end

	if not self.LoadedAnimations then
		self.LoadedAnimations = {}
	end

	if not self.LoadedAnimations[childName] then
		self.LoadedAnimations[childName] = self.AnimationAnimator:LoadAnimation(animations:FindFirstChild(childName))
	end

	local loadedAnimation = self.LoadedAnimations[childName]

	if not (loadedAnimation and loadedAnimation) then
		return
	end

	if items then
		for k, item in pairs(items) do
			loadedAnimation[k] = item
		end
	end

	return loadedAnimation
end

function UnitReplicator:Face(vector3: Vector3, tweenInfo)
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

function UnitReplicator:Destroy()
	if self.Maid then
		self.OnDestroy:Fire()

		self.Dead = true
		self.Maid:Sweep()
		self.Maid = nil
	end
end

local function currentTimeScale() -- 1 equivalent call inferred from this helper
	local state = GameState.State

	return state and state.TimeScale or GameState.TimeScale or 1
end

function UnitReplicator:Step(p)
	NPCUtils.stepThread(self, p * currentTimeScale()) -- inferred equivalent call
end

local Hz15 = Enum.StepFrequency.Hz15

local values = {}
local renderParts = {}

local function queueRenderTarget(instance, targetRenderCFrame: CFrame, serverTimeNow: number) -- 2 equivalent calls inferred from this helper
	instance.RenderPart = instance.PrimaryPart
	instance.PrevRenderCFrame = instance.TargetRenderCFrame or targetRenderCFrame
	instance.TargetRenderCFrame = targetRenderCFrame
	instance.RenderStepStartTime = serverTimeNow
	instance.RenderStepDuration = 1 / 15
end

local function isOffScreen(worldToViewportPoint: Vector3, flag: boolean, renderRadius: number, viewportSize: Vector2, p: number, p2: number, fieldOfView: number): boolean
	if flag then
		return false
	end

	local v3 = math.max(worldToViewportPoint.Z, 1)
	local v4 = renderRadius * (viewportSize.Y / (math.tan(fieldOfView / 2) * 2 * v3))
	local v5 = p + v4
	local v6 = p2 + v4

	return worldToViewportPoint.X < -v5
		or worldToViewportPoint.X > viewportSize.X + v5
		or worldToViewportPoint.Y < -v6
		or worldToViewportPoint.Y > viewportSize.Y + v6
end

Scheduler.bindToSimulation("UnitReplicator", function(p)
	local serverTimeNow = workspace:GetServerTimeNow()

	if #v <= 0 then
		return
	end

	local v3 = p * GameState.TimeScale

	debug.profilebegin("StepUnits")

	for _, v4 in ipairs(v) do
		if v4.FolderPointer.Value.Parent == nil then
			v4._pendingDestroy = true
		elseif v4:IsAlive() then
			local v5 = if v4.TimeScaled then v3 else p

			v4._pendingStepDt = (v4._pendingStepDt or 0) + v5

			if v4.ForcePosition then
				local additiveOffset = v4.AdditiveOffset or Vector3.new(0, 0, 0)
				local v6 = not v4._stationaryRenderInitialized

				if additiveOffset.Magnitude > 0.001 then
					debug.profilebegin("AdditiveOffset")
					local lerped = additiveOffset:Lerp(Vector3.new(0, 0, 0), v5 * v4.Speed)
					additiveOffset = lerped.Magnitude <= 0.001 and Vector3.new(0, 0, 0) or lerped

					v4.AdditiveOffset = additiveOffset

					debug.profileend()
					v6 = true
				else
					v4.AdditiveOffset = Vector3.new(0, 0, 0)
				end

				if v6 then
					queueRenderTarget( -- inferred equivalent call
						v4,
						CFrame.new(v4.ForcePosition + v4.PositionHeightOffset + additiveOffset) * v4.Rotation,
						serverTimeNow
					)

					v4._stationaryRenderInitialized = true
				end
			elseif v4.Speed ~= 0 and not v4.Stopped then
				if v4.Reverse then
					v4.PathDistance -= v5 * v4.Speed
				else
					v4.PathDistance += v5 * v4.Speed
				end

				debug.profilebegin("AdditiveOffset")
				v4.AdditiveOffset = v4.AdditiveOffset:Lerp(Vector3.new(), v5 * v4.Speed)
				debug.profileend()

				debug.profilebegin("GetPath")

				local scalar, _, v6, v7 = v4.Path:GetScalar(v4.PathDistance, v4.PathOffset)
				local lastPosition = scalar + v4.PositionHeightOffset
				debug.profileend()

				if v4.LastPosition then
					local v8

					if v4.Reverse then
						v8 = v4.LastPathDistance > v4.PathDistance
					else
						v8 = v4.LastPathDistance < v4.PathDistance
					end

					if v8 and v4.LastPosition ~= lastPosition and v6 and v7 then
						debug.profilebegin("CFrameLook")

						if GameState.Difficulty == "Duck Hunt" then
							v6 -= Vector3.new(0, v6.Y, 0)
							v7 -= Vector3.new(0, v7.Y, 0)
						end

						local cframe

						if v4.Reverse then
							cframe = CFrame.lookAt(v7, v6)
						else
							cframe = CFrame.lookAt(v6, v7)
						end

						debug.profileend()

						if v4.Rotation then
							v4.Rotation = v4.Rotation:Lerp(cframe - cframe.Position, v5 * v4.Speed)
						else
							v4.Rotation = cframe - cframe.Position
						end
					end
				end

				v4.LastPosition = lastPosition
				v4.LastPathDistance = v4.PathDistance

				if v4.Rotation and not v4.Stopped then
					if GameState.Difficulty == "Duck Hunt" then
						lastPosition = Vector3.new(lastPosition.X, 4.1 + v4.PositionHeightOffset.Y, lastPosition.Z)
					end

					queueRenderTarget(v4, CFrame.new(lastPosition) * v4.Rotation + v4.AdditiveOffset, serverTimeNow) -- inferred equivalent call
				end
			end
		end
	end

	debug.profileend()
end, Hz15)

Scheduler.add("UnitReplicatorRender", RunService.Heartbeat, function()
	if #v <= 0 then
		return
	end

	local serverTimeNow = workspace:GetServerTimeNow()
	table.clear(values)
	table.clear(renderParts)

	local currentCamera = workspace.CurrentCamera
	local viewportSize = currentCamera and currentCamera.ViewportSize or Vector2.zero
	local v3 = viewportSize.X * 0.15
	local v4 = viewportSize.Y * 0.15
	local fieldOfView = currentCamera and math.rad(currentCamera.FieldOfView) or 0

	debug.profilebegin("RenderUnits")
	local v5 = 1

	for _, v6 in ipairs(v) do
		if v6._pendingDestroy then
			v6._pendingDestroy = nil
			v6:Destroy()
		else
			local pendingStepDt = v6._pendingStepDt

			if pendingStepDt and pendingStepDt > 0 then
				debug.profilebegin("RenderUnitsStep")
				v6._pendingStepDt = nil

				if v6:IsAlive() then
					v6:Step(pendingStepDt)
				end

				if v6.OnStepFunction then
					v6.OnStepFunction(pendingStepDt)
				end

				debug.profileend()
			end

			local renderPart = v6.RenderPart
			local targetRenderCFrame = v6.TargetRenderCFrame
			local prevRenderCFrame = v6.PrevRenderCFrame

			if renderPart and targetRenderCFrame and prevRenderCFrame then
				local renderStepDuration = v6.RenderStepDuration or 1 / 15

				local v7 = not (renderStepDuration > 0) and 1
					or math.clamp((serverTimeNow - v6.RenderStepStartTime) / renderStepDuration, 0, 1)

				debug.profilebegin("RenderUnitsInterpolate")
				local lerped = prevRenderCFrame:Lerp(targetRenderCFrame, v7)
				debug.profileend()

				if lerped ~= v6.LastCFrame then
					local v8

					if currentCamera then
						debug.profilebegin("RenderUnitsVisibility")
						local renderRadius = v6.RenderRadius or 0
						local worldToViewportPoint, v9 = currentCamera:WorldToViewportPoint(lerped.Position)
						local worldToViewportPoint2, v10 = currentCamera:WorldToViewportPoint(renderPart.Position)
						v8 = isOffScreen(worldToViewportPoint, v9, renderRadius, viewportSize, v3, v4, fieldOfView)
							and isOffScreen(worldToViewportPoint2, v10, renderRadius, viewportSize, v3, v4, fieldOfView)

						debug.profileend()
					else
						v8 = false
					end

					if not v8 then
						debug.profilebegin("RenderUnitsQueueMove")
						values[v5] = lerped
						renderParts[v5] = renderPart
						v5 += 1
						v6.LastCFrame = lerped
						debug.profileend()
					end
				end
			end
		end
	end

	debug.profileend()

	if v5 > 1 then
		debug.profilebegin("RenderUnitsBulkMoveTo")
		workspace:BulkMoveTo(renderParts, values, Enum.BulkMoveMode.FireCFrameChanged)

		debug.profileend()
	end
end)

TagReplicator.hook("Units", function(p, p2)
	return (UnitReplicator.new(p, p2))
end)

return UnitReplicator