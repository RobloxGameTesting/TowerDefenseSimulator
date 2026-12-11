local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CharmUtil = require(ReplicatedStorage.Shared.Modules.CharmUtil)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local Tags = require(ReplicatedStorage.Shared.Modules.StatusEffects.Tags)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)

local Sounds = require(script.Parent.Sounds)

local Animator = {}
Animator.__index = Animator

local random = Random.new()

local v = { "Head", "Helmet", "Mask" }

local v2 = { "HumanoidRootPart", "UpperTorso", "Torso" }

local operator = nil
local particleLODController = nil
local playerReplicator = nil
local towerReplicator = nil

local v3 = {}
local v4 = {}
local v5 = {}
local v6 = {}
local heartbeatConnection = nil
local v7 = nil
local total = 0.25

local function getOperatorEffects() -- 1 equivalent call inferred from this helper
	if operator and operator.Parent then
		return operator
	end

	operator = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Misc"):WaitForChild("Operator")

	return operator
end

local function getOperatorEffect(childName: string, value: string?) -- 5 equivalent calls inferred from this helper
	local operatorEffects = getOperatorEffects() -- inferred equivalent call

	local v8 = operatorEffects:FindFirstChild(value or "Default") or operatorEffects:FindFirstChild("Default")

	return v8 and v8:FindFirstChild(childName)
end

local function getParticleLODController() -- 4 equivalent calls inferred from this helper
	if not particleLODController then
		local ParticleLODController = require(ReplicatedStorage.Client.Modules.ParticleLODController)
		particleLODController = ParticleLODController
	end

	return particleLODController
end

local function getPlayerReplicator()
	if not playerReplicator then
		local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
		playerReplicator = PlayerReplicator
	end

	return playerReplicator
end

local function getTowerReplicator() -- 2 equivalent calls inferred from this helper
	if not towerReplicator then
		local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)
		towerReplicator = TowerReplicator
	end

	return towerReplicator
end

local function getTrashContainer() -- 4 equivalent calls inferred from this helper
	return workspace:FindFirstChild("Trash") or workspace
end

local function prepareVFXRoot(part)
	if part:IsA("BasePart") then
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
	end

	for _, part2 in part:GetDescendants() do
		if not part2:IsA("BasePart") then
			continue
		end

		part2.Anchored = true
		part2.CanCollide = false
		part2.CanTouch = false
		part2.CanQuery = false
		part2.CastShadow = false
	end
end

local function setVFXEnabled(folder, enabled: boolean)
	for _, effect in folder:GetDescendants() do
		if not (effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail")) then
			continue
		end

		effect.Enabled = enabled
	end
end

local function getEffectPosition(instance)
	if instance:IsA("Attachment") then
		return instance.WorldPosition
	end

	if instance:IsA("BasePart") then
		return instance.Position
	end

	if instance:IsA("Model") then
		local primaryPart = instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)

		if primaryPart then
			return primaryPart.Position
		end

		return instance:GetPivot().Position
	else
		local attachment = instance:FindFirstChildWhichIsA("Attachment", true)

		if attachment then
			return attachment.WorldPosition
		end

		local basePart = instance:FindFirstChildWhichIsA("BasePart", true)

		if basePart then
			return basePart.Position
		end

		return Vector3.new(0, 0, 0)
	end
end

local function setEffectCFrame(instance, cframe: CFrame) -- 5 equivalent calls inferred from this helper
	if instance:IsA("Model") then
		instance:PivotTo(cframe)
	elseif instance:IsA("BasePart") or instance:IsA("Attachment") then
		instance.CFrame = cframe
	end
end

local function getTowerValue(p, p2: string) -- 16 equivalent calls inferred from this helper
	if not p then
		return nil
	end

	if p[p2] ~= nil then
		return p[p2]
	end

	if p.State and p.State[p2] ~= nil then
		return p.State[p2]
	end

	if p.Replicator then
		return p.Replicator:Get(p2)
	end

	return nil
end

local function getTowerAttributes(p) -- 3 equivalent calls inferred from this helper
	return p and p.Stats and p.Stats.Attributes or {}
end

local function statusEffectRendererHasTag(statusEffectRenderer, towerDisabled: string)
	if not statusEffectRenderer then
		return false
	end

	if statusEffectRenderer.hasAnyWithTag then
		return statusEffectRenderer:hasAnyWithTag(towerDisabled)
	end

	for _, v8 in statusEffectRenderer._activeEffects or {} do
		for _, v9 in v8.tags or {} do
			if v9 == towerDisabled then
				return true
			end
		end
	end

	return false
end

local function isTowerDisabled(p) -- 10 equivalent calls inferred from this helper
	local statusEffectRenderer = p and p.StatusEffectRenderer
	return statusEffectRendererHasTag(statusEffectRenderer, Tags.TowerDisabled)
end

local function getTowerName(data) -- 1 equivalent call inferred from this helper
	return data and (data.Name or data.TowerName or data.Type or data.State and data.State.Type)
end

local function isOperatorTower(data): boolean -- 6 equivalent calls inferred from this helper
	return getTowerName(data) == "EvolvedOperator" and data.Model ~= nil and data.Model.Parent ~= nil -- inferred equivalent call
end

local function getCoordinationRange(p) -- 2 equivalent calls inferred from this helper
	return getTowerAttributes(p).CoordinationRange or 0 -- inferred equivalent call
end

local function getPlacementCoordinationRange(tower)
	local coordinationRange = (tower and tower.Stats and tower.Stats.Attributes or {}).CoordinationRange or 0

	if coordinationRange > 0 then
		return coordinationRange
	end

	local upgrades = tower
		and tower.Asset
		and tower.Asset.Stats
		and tower.Asset.Stats.Default
		and tower.Asset.Stats.Default.Upgrades

	if not upgrades then
		return 6.5
	end

	for _, upgrade in upgrades do
		local attributes = upgrade.Stats and upgrade.Stats.Attributes
		local coordinationRange2 = attributes and attributes.CoordinationRange or 0
		local coordinationDamage = attributes and attributes.CoordinationDamage or 0

		if coordinationRange2 > 0 and coordinationDamage > 0 then
			return coordinationRange2
		end
	end

	return 6.5
end

local function hasCoordination(p): boolean
	if isTowerDisabled(p) then -- inferred equivalent call
		return false
	end

	local towerAttributes = getTowerAttributes(p) -- inferred equivalent call
	return (towerAttributes.CoordinationDamage or 0) > 0 and (towerAttributes.CoordinationRange or 0) > 0
end

local function hasSharedOptics(p): boolean
	if isTowerDisabled(p) then -- inferred equivalent call
		return false
	end

	local towerValue = getTowerValue(p, "Upgrade") -- inferred equivalent call

	if getTowerAttributes(p).SharedOptics == true then -- inferred equivalent call
		return true
	elseif typeof(towerValue) == "number" then
		return towerValue >= 5
	else
		return false
	end
end

local function getTowerTeam(p)
	return getTowerValue(p, "Team")
end

local function areAllied(p, p2): boolean -- 2 equivalent calls inferred from this helper
	local towerValue = getTowerValue(p, "Team") -- inferred equivalent call
	local towerValue2 = getTowerValue(p2, "Team") -- inferred equivalent call

	if towerValue ~= nil or towerValue2 ~= nil then
		return towerValue == towerValue2
	end

	local towerValue3 = getTowerValue(p, "OwnerId") -- inferred equivalent call
	return towerValue3 ~= nil and towerValue3 == getTowerValue(p2, "OwnerId") -- inferred equivalent call
end

local function getTowerPosition(p)
	local model = p and p.Model

	if not (model and model.Parent) then
		return nil
	end

	local primaryPart = model.PrimaryPart

	if not primaryPart then
		return model:GetPivot().Position
	end

	local heightOffset = primaryPart:FindFirstChild("HeightOffset")

	if heightOffset and heightOffset:IsA("Attachment") then
		return heightOffset.WorldPosition
	end

	return primaryPart.Position
end

local function getModelPosition(instance) -- 1 equivalent call inferred from this helper
	if not (instance and instance.Parent) then
		return nil
	end

	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return instance:GetPivot().Position
	end

	local heightOffset = primaryPart:FindFirstChild("HeightOffset")

	if heightOffset and heightOffset:IsA("Attachment") then
		return heightOffset.WorldPosition
	end

	return primaryPart.Position
end

local function getModelEffectCFrame(model) -- 2 equivalent calls inferred from this helper
	local modelPosition = getModelPosition(model) -- inferred equivalent call

	if not modelPosition then
		return nil
	end

	local primaryPart = model.PrimaryPart

	if primaryPart then
		return CFrame.new(modelPosition) * (primaryPart.CFrame - primaryPart.CFrame.Position)
	end

	return CFrame.new(modelPosition)
end

local function getModelRootPart(instance) -- 1 equivalent call inferred from this helper
	return instance.PrimaryPart
		or instance:FindFirstChild("HumanoidRootPart")
		or instance:FindFirstChild("RootPart")
		or instance:FindFirstChildWhichIsA("BasePart")
end

local function getModelRootCFrame(instance) -- 3 equivalent calls inferred from this helper
	if instance and instance.Parent then
		local modelRootPart = getModelRootPart(instance) -- inferred equivalent call
		return modelRootPart and modelRootPart.CFrame or instance:GetPivot()
	end

	return nil
end

local function getModelRootPosition(model) -- 3 equivalent calls inferred from this helper
	local modelRootCFrame = getModelRootCFrame(model) -- inferred equivalent call
	return modelRootCFrame and modelRootCFrame.Position
end

local function getTowerRootPosition(p) -- 6 equivalent calls inferred from this helper
	local model = p and p.Model

	if not (model and model.Parent) then
		return nil
	end

	return getModelRootPosition(model) -- inferred equivalent call
end

local function getTowerAttackRange(object)
	if object and type(object.GetRange) == "function" then
		local success, result = pcall(function()
			return object:GetRange()
		end)

		if success and typeof(result) == "number" then
			return result
		end
	end

	local towerValue = getTowerValue(object, "Range") -- inferred equivalent call
	return if typeof(towerValue) == "number" then towerValue else 0
end

local function planarDistanceSquared(vector3: Vector3, towerPosition: Vector3) -- 4 equivalent calls inferred from this helper
	local v8 = vector3.X - towerPosition.X
	local v9 = vector3.Z - towerPosition.Z

	return v8 * v8 + v9 * v9
end

local function getTowerUID(p) -- 8 equivalent calls inferred from this helper
	local towerValue = getTowerValue(p, "UID") -- inferred equivalent call

	if towerValue == nil then
		return (tostring(p.Model))
	end

	return (tostring(towerValue))
end

local function getMuzzleFromModel(instance)
	local weapon = instance:FindFirstChild("Weapon")
	local gun = weapon and weapon:FindFirstChild("Gun")
	local configuration = gun and gun:FindFirstChild("Configuration")
	local attachments = configuration and configuration:FindFirstChild("Attachments")
	local muzzle = attachments and attachments:FindFirstChild("Muzzle")

	if muzzle and muzzle:IsA("ObjectValue") and muzzle.Value and muzzle.Value:IsA("Attachment") then
		return muzzle.Value
	end

	return nil
end

local function getSharedOpticsAnchorParent(instance)
	if instance.PrimaryPart then
		return instance.PrimaryPart
	end

	for _, childName in v2 do
		local part = instance:FindFirstChild(childName, true)

		if part and part:IsA("BasePart") then
			return part
		end
	end

	local muzzleFromModel = getMuzzleFromModel(instance)

	if muzzleFromModel and muzzleFromModel.Parent and muzzleFromModel.Parent:IsA("BasePart") then
		return muzzleFromModel.Parent
	end

	return instance:FindFirstChildWhichIsA("BasePart", true)
end

local function getSharedOpticsWorldPosition(instance)
	for _, childName in v do
		local part = instance:FindFirstChild(childName, true)

		if part and part:IsA("BasePart") then
			return part.Position + Vector3.new(0, 1, 0) * (part.Size.Y * 0.5 + 0.8)
		end
	end

	local boundingBox, v8 = instance:GetBoundingBox()
	return boundingBox.Position + Vector3.new(0, 1, 0) * (v8.Y * 0.5 + 0.35)
end

local function getSharedOpticsParent(model)
	local sharedOpticsAnchorParent = getSharedOpticsAnchorParent(model)
	local sharedOpticsWorldPosition = getSharedOpticsWorldPosition(model)

	if sharedOpticsAnchorParent and sharedOpticsWorldPosition then
		return
			sharedOpticsAnchorParent,
			sharedOpticsAnchorParent.CFrame:ToObjectSpace(CFrame.new(sharedOpticsWorldPosition))
	end

	return nil, nil
end

local function shouldSwapTowerOrder(p, p2): boolean
	local towerValue = getTowerValue(p, "UID") -- inferred equivalent call
	local towerValue2 = getTowerValue(p2, "UID") -- inferred equivalent call

	if typeof(towerValue) == "number" and typeof(towerValue2) == "number" then
		return towerValue2 < towerValue
	end

	return tostring(towerValue or p.Model) > tostring(towerValue2 or p2.Model)
end

local function getPairKey(p, p2)
	if shouldSwapTowerOrder(p, p2) then
		p2, p = p, p2
	end

	return `{getTowerUID(p)}:{getTowerUID(p2)}`, p, p2 -- inferred equivalent call
end

local function canShowCoordinationAura(operatorTower, operatorTower2): boolean
	if not isOperatorTower(operatorTower) then -- inferred equivalent call
		return false
	end

	if not isOperatorTower(operatorTower2) then -- inferred equivalent call
		return false
	end

	local v8

	if isTowerDisabled(operatorTower) then -- inferred equivalent call
		v8 = false
	else
		local attributes = operatorTower and operatorTower.Stats and operatorTower.Stats.Attributes or {}

		if (attributes.CoordinationDamage or 0) > 0 then
			v8 = (attributes.CoordinationRange or 0) > 0
		else
			v8 = false
		end
	end

	if not v8 then
		return false
	end

	local v9

	if isTowerDisabled(operatorTower2) then -- inferred equivalent call
		v9 = false
	else
		local attributes = operatorTower2 and operatorTower2.Stats and operatorTower2.Stats.Attributes or {}

		if (attributes.CoordinationDamage or 0) > 0 then
			v9 = (attributes.CoordinationRange or 0) > 0
		else
			v9 = false
		end
	end

	if not (v9 and areAllied(operatorTower, operatorTower2)) then -- inferred equivalent call
		return false
	end

	local towerPosition = getTowerPosition(operatorTower)
	local towerPosition2 = getTowerPosition(operatorTower2)

	if not (towerPosition and towerPosition2) then
		return false
	end

	local v10 = planarDistanceSquared(towerPosition, towerPosition2) -- inferred equivalent call
	local coordinationRange = getCoordinationRange(operatorTower) -- inferred equivalent call
	local coordinationRange2 = getCoordinationRange(operatorTower2) -- inferred equivalent call
	return v10 <= coordinationRange * coordinationRange or v10 <= coordinationRange2 * coordinationRange2
end

local function isInAttackRange(p, p2): boolean -- 1 equivalent call inferred from this helper
	local towerPosition = getTowerPosition(p)
	local towerPosition2 = getTowerPosition(p2)

	if not (towerPosition and towerPosition2) then
		return false
	end

	local towerAttackRange = getTowerAttackRange(p)

	return towerAttackRange > 0
		and planarDistanceSquared(towerPosition, towerPosition2) <= towerAttackRange * towerAttackRange -- inferred equivalent call
end

local function canLinkSharedOptics(p, item)
	if not isOperatorTower(p) then -- inferred equivalent call
		return false
	end

	if not isOperatorTower(item) then -- inferred equivalent call
		return false
	end

	local v8

	if isTowerDisabled(p) then -- inferred equivalent call
		v8 = false
	else
		local towerValue = getTowerValue(p, "Upgrade") -- inferred equivalent call

		if (p and p.Stats and p.Stats.Attributes or {}).SharedOptics == true then
			v8 = true
		elseif typeof(towerValue) == "number" then
			v8 = towerValue >= 5
		else
			v8 = false
		end
	end

	if not v8 then
		return v8
	end

	if isTowerDisabled(item) then -- inferred equivalent call
		v8 = false
	else
		local towerValue = getTowerValue(item, "Upgrade") -- inferred equivalent call

		if (item and item.Stats and item.Stats.Attributes or {}).SharedOptics == true then
			v8 = true
		elseif typeof(towerValue) == "number" then
			v8 = towerValue >= 5
		else
			v8 = false
		end
	end

	if not v8 then
		return v8
	end

	v8 = areAllied(p, item) -- inferred equivalent call

	if not v8 then
		return v8
	end

	v8 = isInAttackRange(p, item) -- inferred equivalent call

	if v8 then
		return v8
	end

	local towerPosition = getTowerPosition(item)
	local towerPosition2 = getTowerPosition(p)

	if not (towerPosition and towerPosition2) then
		return false
	end

	local towerAttackRange = getTowerAttackRange(item)

	if towerAttackRange > 0 then
		return planarDistanceSquared(towerPosition, towerPosition2) <= towerAttackRange * towerAttackRange -- inferred equivalent call
	else
		return false
	end

	return false
end

local function getLinkEndpointParts(folder)
	local part = folder:FindFirstChild("1", true) or folder:FindFirstChild("Link.1", true)
	local part2 = folder:FindFirstChild("2", true) or folder:FindFirstChild("Link.2", true)

	local parts = {}

	for _, part3 in folder:GetDescendants() do
		if part3:IsA("BasePart") then
			table.insert(parts, part3)
		end
	end

	if not (part and part:IsA("BasePart")) then
		part = parts[1]
	end

	if part2 and part2:IsA("BasePart") then
		return part, part2
	end

	if parts[1] == part then
		return part, parts[2]
	end

	part2 = parts[1]

	return part, part2
end

local function wireLinkBeams(folder, linkEndpointParts, instance)
	local attachment = linkEndpointParts:FindFirstChildWhichIsA("Attachment", true)
	local attachment2 = instance:FindFirstChildWhichIsA("Attachment", true)

	if not (attachment and attachment2) then
		return
	end

	for _, effect in folder:GetDescendants() do
		if effect:IsA("Beam") then
			effect.Attachment0 = attachment
			effect.Attachment1 = attachment2
			effect.Enabled = true
		elseif effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
			effect.Enabled = true
		end
	end
end

local function destroyLinkRecord(p: string) -- 4 equivalent calls inferred from this helper
	local v8 = v4[p]

	if not v8 then
		return
	end

	v4[p] = nil

	if v8.unregisterLOD then
		v8.unregisterLOD()
	end

	if v8.model then
		v8.model:Destroy()
	end
end

local function destroySharedOpticsBuffAura(k: string) -- 4 equivalent calls inferred from this helper
	local v8 = v6[k]

	if not v8 then
		return
	end

	v6[k] = nil

	if v8.attachment then
		v8.attachment:Destroy()
	end
end

local function destroyCoordinationAura(k: string) -- 4 equivalent calls inferred from this helper
	local v8 = v5[k]

	if not v8 then
		return
	end

	v5[k] = nil

	if v8.unregisterLOD then
		v8.unregisterLOD()
	end

	if v8.aura then
		v8.aura:Destroy()
	end
end

local function updateCoordinationAuraRecord(p): boolean -- 2 equivalent calls inferred from this helper
	local tower = p.tower
	local model = tower and tower.Model

	if not (model and model.Parent) then
		return false
	end

	local modelEffectCFrame = getModelEffectCFrame(model) -- inferred equivalent call

	if not (modelEffectCFrame and (p.aura and p.aura.Parent)) then
		return false
	end

	setEffectCFrame(p.aura, modelEffectCFrame) -- inferred equivalent call
	return true
end

local function createCoordinationAura(k: string, tower)
	local name = tower and tower.Model and tower.Model.Name
	local operatorEffect = getOperatorEffect("PlacementAura", name) -- inferred equivalent call

	if not operatorEffect then
		return nil
	end

	local model = tower and tower.Model

	if not (model and model.Parent) then
		return nil
	end

	local modelEffectCFrame = getModelEffectCFrame(model) -- inferred equivalent call

	if not modelEffectCFrame then
		return nil
	end

	local operatorCoordinationAuraVFX = operatorEffect:Clone()
	operatorCoordinationAuraVFX.Name = "OperatorCoordinationAuraVFX"
	prepareVFXRoot(operatorCoordinationAuraVFX)
	setVFXEnabled(operatorCoordinationAuraVFX, true)
	setEffectCFrame(operatorCoordinationAuraVFX, modelEffectCFrame) -- inferred equivalent call
	operatorCoordinationAuraVFX.Parent = getTrashContainer() -- inferred equivalent call

	local v8 = {
		aura = operatorCoordinationAuraVFX,
		tower = tower,
		unregisterLOD = getParticleLODController().registerRoot(operatorCoordinationAuraVFX, function() -- inferred equivalent call
			return (getEffectPosition(operatorCoordinationAuraVFX))
		end)
	}

	v5[k] = v8
	return v8
end

local function updateSharedOpticsBuffAuraRecord(p): boolean
	local tower = p.tower
	local v8

	if isTowerDisabled(tower) then -- inferred equivalent call
		v8 = false
	else
		local towerValue = getTowerValue(tower, "Upgrade") -- inferred equivalent call

		if (tower and tower.Stats and tower.Stats.Attributes or {}).SharedOptics == true then
			v8 = true
		elseif typeof(towerValue) == "number" then
			v8 = towerValue >= 5
		else
			v8 = false
		end
	end

	if not v8 then
		return false
	end

	local model = tower and tower.Model

	if not (model and model.Parent) then
		return false
	end

	local sharedOpticsAnchorParent = getSharedOpticsAnchorParent(model)
	local sharedOpticsWorldPosition = getSharedOpticsWorldPosition(model)
	local cframe

	if sharedOpticsAnchorParent and sharedOpticsWorldPosition then
		cframe = sharedOpticsAnchorParent.CFrame:ToObjectSpace(CFrame.new(sharedOpticsWorldPosition))
	else
		sharedOpticsAnchorParent = nil
	end

	if not (sharedOpticsAnchorParent and cframe and (p.attachment and p.attachment.Parent)) then
		return false
	end

	if p.attachment.Parent ~= sharedOpticsAnchorParent then
		p.attachment.Parent = sharedOpticsAnchorParent
	end

	p.attachment.CFrame = cframe
	return true
end

local function createSharedOpticsBuffAura(k: string, tower)
	local v8

	if isTowerDisabled(tower) then -- inferred equivalent call
		v8 = false
	else
		local towerValue = getTowerValue(tower, "Upgrade") -- inferred equivalent call

		if (tower and tower.Stats and tower.Stats.Attributes or {}).SharedOptics == true then
			v8 = true
		elseif typeof(towerValue) == "number" then
			v8 = towerValue >= 5
		else
			v8 = false
		end
	end

	if not v8 then
		return nil
	end

	local name = tower and tower.Model and tower.Model.Name
	local operatorEffect = getOperatorEffect("SharedOptics", name) -- inferred equivalent call

	if not (operatorEffect and operatorEffect:IsA("Attachment")) then
		return nil
	end

	local model = tower and tower.Model

	if not (model and model.Parent) then
		return nil
	end

	local sharedOpticsAnchorParent = getSharedOpticsAnchorParent(model)
	local sharedOpticsWorldPosition = getSharedOpticsWorldPosition(model)
	local cframe

	if sharedOpticsAnchorParent and sharedOpticsWorldPosition then
		cframe = sharedOpticsAnchorParent.CFrame:ToObjectSpace(CFrame.new(sharedOpticsWorldPosition))
	else
		sharedOpticsAnchorParent = nil
	end

	if not (sharedOpticsAnchorParent and cframe) then
		return nil
	end

	local operatorSharedOpticsBuffVFX = operatorEffect:Clone()
	operatorSharedOpticsBuffVFX.Name = "OperatorSharedOpticsBuffVFX"
	setVFXEnabled(operatorSharedOpticsBuffVFX, true)
	operatorSharedOpticsBuffVFX.CFrame = cframe
	operatorSharedOpticsBuffVFX.Parent = sharedOpticsAnchorParent

	local v9 = { attachment = operatorSharedOpticsBuffVFX, tower = tower }

	v6[k] = v9
	return v9
end

local function createLinkRecord(formatted: string, towerA, towerB, model)
	if not (model and model:IsA("Model")) then
		return nil
	end

	local clone = model:Clone()
	local linkEndpointParts, partB = getLinkEndpointParts(clone)

	if not (linkEndpointParts and partB) then
		clone:Destroy()
		return nil
	end

	prepareVFXRoot(clone)
	wireLinkBeams(clone, linkEndpointParts, partB)

	local v8 = {
		model = clone,
		template = model,
		partA = linkEndpointParts,
		partB = partB,
		towerA = towerA,
		towerB = towerB,
		unregisterLOD = nil
	}
	local towerRootPosition = getTowerRootPosition(towerA) -- inferred equivalent call
	local towerRootPosition2 = getTowerRootPosition(towerB) -- inferred equivalent call

	if towerRootPosition and towerRootPosition2 then
		linkEndpointParts.CFrame = CFrame.new(towerRootPosition)
		partB.CFrame = CFrame.new(towerRootPosition2)
	end

	clone.Parent = getTrashContainer() -- inferred equivalent call
	v8.unregisterLOD = getParticleLODController().registerRoot(clone, function() -- inferred equivalent call
		local towerRootPosition3 = getTowerRootPosition(v8.towerA) -- inferred equivalent call
		local towerRootPosition4 = getTowerRootPosition(v8.towerB) -- inferred equivalent call

		if towerRootPosition3 and towerRootPosition4 then
			return (towerRootPosition3 + towerRootPosition4) * 0.5
		end

		return (getEffectPosition(clone))
	end)

	EmitterManager.manualEmit(linkEndpointParts, "ParticleEmitter")
	EmitterManager.manualEmit(partB, "ParticleEmitter")
	v4[formatted] = v8
	return v8
end

local function getOperatorTowers()
	local towers = getTowerReplicator().getTowers() -- inferred equivalent call
	local towers2 = {}

	for _, tower in towers do
		if isOperatorTower(tower) then -- inferred equivalent call
			table.insert(towers2, tower)
		end
	end

	table.sort(towers2, function(a, b): boolean
		return not shouldSwapTowerOrder(a, b)
	end)

	return towers2
end

local function getSelectedOperatorTower(operatorTowers)
	local state = UpgradesStore.getState()
	local model = state and state.model

	if typeof(model) ~= "Instance" or not model:IsA("Model") then
		return nil
	end

	for _, item in operatorTowers do
		if item.Model == model then
			return item
		end
	end

	return nil
end

local function getSharedOpticsEdges(p, operatorTowers)
	local set = {}
	local sharedOpticsEdges = {}

	if not p then
		return sharedOpticsEdges
	end

	local v8

	if isTowerDisabled(p) then -- inferred equivalent call
		v8 = false
	else
		local towerValue = getTowerValue(p, "Upgrade") -- inferred equivalent call

		if (p and p.Stats and p.Stats.Attributes or {}).SharedOptics == true then
			v8 = true
		elseif typeof(towerValue) == "number" then
			v8 = towerValue >= 5
		else
			v8 = false
		end
	end

	if not v8 then
		return sharedOpticsEdges
	end

	set[p] = true
	local v9 = { p }
	local v10 = 1

	while v10 <= #v9 do
		local towerA = v9[v10]
		v10 += 1

		for _, item in operatorTowers do
			if set[item] or not canLinkSharedOptics(towerA, item) then
				continue
			end

			set[item] = true
			table.insert(sharedOpticsEdges, { towerA = towerA, towerB = item })

			table.insert(v9, item)
		end
	end

	return sharedOpticsEdges
end

local function refreshCoordinationLinks()
	local set = {}
	local operatorTowersByTowerUID = {}
	local v8 = {}
	local operatorTowers = getOperatorTowers()
	local v9 = getSelectedOperatorTower(operatorTowers)
	local sharedOpticsEdges = getSharedOpticsEdges(v9, operatorTowers)

	if v9 then
		v9 = getOperatorEffect("Link", v9.Model.Name) -- inferred equivalent call
	end

	for i = 1, #operatorTowers do
		for j = i + 1, #operatorTowers do
			local operatorTower = operatorTowers[i]
			local operatorTower2 = operatorTowers[j]

			if not canShowCoordinationAura(operatorTower, operatorTower2) then
				continue
			end

			local towerUID = getTowerUID(operatorTower) -- inferred equivalent call
			operatorTowersByTowerUID[towerUID] = operatorTower
			local towerUID2 = getTowerUID(operatorTower2) -- inferred equivalent call
			operatorTowersByTowerUID[towerUID2] = operatorTower2
		end
	end

	for _, sharedOpticsEdge in sharedOpticsEdges do
		local towerB = sharedOpticsEdge.towerA
		local towerA = sharedOpticsEdge.towerB
		local towerUID = getTowerUID(towerB) -- inferred equivalent call
		v8[towerUID] = towerB
		local towerUID2 = getTowerUID(towerA) -- inferred equivalent call
		v8[towerUID2] = towerA

		if not shouldSwapTowerOrder(towerB, towerA) then
			towerB, towerA = towerA, towerB
		end

		local formatted = `{getTowerUID(towerA)}:{getTowerUID(towerB)}` -- inferred equivalent call

		set[formatted] = true

		local v10 = v4[formatted]

		if v10 and v10.template ~= v9 then
			destroyLinkRecord(formatted) -- inferred equivalent call
			v10 = nil
		end

		if v10 then
			v10.towerA = towerA
			v10.towerB = towerB
		else
			createLinkRecord(formatted, towerA, towerB, v9)
		end
	end

	for k in v4 do
		if not set[k] then
			destroyLinkRecord(k) -- inferred equivalent call
		end
	end

	for k, tower in operatorTowersByTowerUID do
		local v10 = v5[k]

		if v10 then
			v10.tower = tower

			if not updateCoordinationAuraRecord(v10) then -- inferred equivalent call
				destroyCoordinationAura(k) -- inferred equivalent call
				createCoordinationAura(k, tower)
			end
		else
			createCoordinationAura(k, tower)
		end
	end

	for k in v5 do
		if not operatorTowersByTowerUID[k] then
			destroyCoordinationAura(k) -- inferred equivalent call
		end
	end

	for k, tower in v8 do
		local v10 = v6[k]

		if v10 then
			v10.tower = tower

			if not updateSharedOpticsBuffAuraRecord(v10) then
				destroySharedOpticsBuffAura(k) -- inferred equivalent call
				createSharedOpticsBuffAura(k, tower)
			end
		else
			createSharedOpticsBuffAura(k, tower)
		end
	end

	for k in v6 do
		if not v8[k] then
			destroySharedOpticsBuffAura(k) -- inferred equivalent call
		end
	end
end

local function updateCoordinationAuraPositions()
	for k, v8 in v5 do
		if not updateCoordinationAuraRecord(v8) then -- inferred equivalent call
			destroyCoordinationAura(k) -- inferred equivalent call
		end
	end
end

local function updateCoordinationLinkPositions()
	local v8 = {}
	local cframes = {}

	for k, v9 in v4 do
		local towerRootPosition = getTowerRootPosition(v9.towerA) -- inferred equivalent call
		local towerRootPosition2 = getTowerRootPosition(v9.towerB) -- inferred equivalent call

		if towerRootPosition and towerRootPosition2 and v9.partA.Parent and v9.partB.Parent then
			table.insert(v8, v9.partA)
			table.insert(cframes, CFrame.new(towerRootPosition))
			table.insert(v8, v9.partB)
			table.insert(cframes, CFrame.new(towerRootPosition2))
		else
			destroyLinkRecord(k) -- inferred equivalent call
		end
	end

	if #v8 > 0 then
		workspace:BulkMoveTo(v8, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local function updateSharedOpticsBuffAuraPositions()
	for k, v8 in v6 do
		if not updateSharedOpticsBuffAuraRecord(v8) then
			destroySharedOpticsBuffAura(k) -- inferred equivalent call
		end
	end
end

local function stepCoordinationLinks(p: number)
	total += p

	if total >= 0.25 then
		total = 0
		refreshCoordinationLinks()
	end

	updateCoordinationLinkPositions()
	updateCoordinationAuraPositions()
	updateSharedOpticsBuffAuraPositions()
end

local function stopCoordinationLinkManager()
	if heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end

	if v7 then
		v7()
		v7 = nil
	end

	for k in v4 do
		destroyLinkRecord(k) -- inferred equivalent call
	end

	for k in v5 do
		destroyCoordinationAura(k) -- inferred equivalent call
	end

	for k in v6 do
		destroySharedOpticsBuffAura(k) -- inferred equivalent call
	end
end

local function startCoordinationLinkManager()
	if heartbeatConnection then
		return
	end

	total = 0.25
	heartbeatConnection = RunService.Heartbeat:Connect(stepCoordinationLinks)
	v7 = CharmUtil.watch(function()
		return UpgradesStore.getState().model
	end, function()
		total = 0.25
		refreshCoordinationLinks()
	end)
end

local function registerOperatorAnimator(object) -- 1 equivalent call inferred from this helper
	v3[object] = true
	startCoordinationLinkManager()
end

local function unregisterOperatorAnimator(object) -- 1 equivalent call inferred from this helper
	v3[object] = nil

	if next(v3) == nil then
		stopCoordinationLinkManager()
	end
end

local function getLocalPlacementTeam() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		if not playerReplicator then
			local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
			playerReplicator = PlayerReplicator
		end

		return playerReplicator.GetLocalPlayerRaw()
	end)

	return if success and result then result.Team else nil
end

local function isAlliedPlacementProvider(tower, localPlacementTeam): boolean -- 1 equivalent call inferred from this helper
	if not isOperatorTower(tower) then -- inferred equivalent call
		return false
	end

	if not isTowerDisabled(tower) then -- inferred equivalent call
		if localPlacementTeam == nil then
			return getTowerValue(tower, "OwnerId") == Players.LocalPlayer.UserId -- inferred equivalent call
		end

		return getTowerValue(tower, "Team") == localPlacementTeam -- inferred equivalent call
	end

	return false
end

local function isPlacementNearCoordinationProvider(vector3: Vector3, model): boolean
	local localPlacementTeam = getLocalPlacementTeam() -- inferred equivalent call
	local towers = getTowerReplicator().getTowers() -- inferred equivalent call

	for _, tower in towers do
		if not ((not model or tower.Model ~= model) and isAlliedPlacementProvider(tower, localPlacementTeam)) then -- inferred equivalent call
			continue
		end

		local towerPosition = getTowerPosition(tower)
		local placementCoordinationRange = getPlacementCoordinationRange(tower)

		if
			towerPosition
			and placementCoordinationRange > 0
			and planarDistanceSquared(vector3, towerPosition) <= placementCoordinationRange * placementCoordinationRange -- inferred equivalent call
		then
			return true
		end
	end

	return false
end

local function createPlacementAura(modelRootCFrame: CFrame, name: string?)
	local operatorEffect = getOperatorEffect("PlacementAura", name) -- inferred equivalent call

	if not operatorEffect then
		return nil, nil
	end

	local clone = operatorEffect:Clone()
	prepareVFXRoot(clone)
	setVFXEnabled(clone, true)
	setEffectCFrame(clone, modelRootCFrame) -- inferred equivalent call
	clone.Parent = getTrashContainer() -- inferred equivalent call

	return clone, (getParticleLODController().registerRoot(clone, function() -- inferred equivalent call
		return (getEffectPosition(clone))
	end))
end

local function emitPlacementTrigger(cframe: CFrame, object, name: string?)
	local operatorEffect = getOperatorEffect("PlacementTrigger", name) -- inferred equivalent call

	if not operatorEffect then
		return
	end

	local clone = operatorEffect:Clone()
	prepareVFXRoot(clone)
	setEffectCFrame(clone, cframe) -- inferred equivalent call
	clone.Parent = getTrashContainer() -- inferred equivalent call

	local root = getParticleLODController().registerRoot(clone, function() -- inferred equivalent call
		return (getEffectPosition(clone))
	end)

	local flag = false
	local function cleanup()
		if flag then
			return
		end

		flag = true

		if root then
			root()
		end

		clone:Destroy()
	end

	if object then
		object:Mark(cleanup)
	end

	EmitterManager.manualEmit(clone)
	task.delay(2, cleanup)
end

function Animator:_playADS()
	self:_stopOutro()

	if self._adsTrack and self._adsTrack.IsPlaying then
		self._adsTrack:AdjustSpeed(GameState.TimeScale)
		return
	end

	self:_stopADS()
	self._adsTrack = self:Animate("ADS", nil, { 0.08 })

	if self._adsTrack then
		self._adsTrack.Looped = true
		self._adsTrack:AdjustSpeed(GameState.TimeScale)
	end
end

function Animator:_stopADS()
	if self._adsTrack then
		self._adsTrack:Stop(0.08 * GameState.TimeScale)
		self._adsTrack = nil
	end
end

function Animator:_playOutro()
	self:_resetAnimationState()

	self._outroTrack = self:Animate("Outro", nil, { 0.08 })

	if self._outroTrack then
		self._outroTrack.Looped = false
		self._outroTrack:AdjustSpeed(GameState.TimeScale)
	end
end

function Animator:_stopOutro()
	if self._outroTrack then
		self._outroTrack:Stop(0)
		self._outroTrack = nil
	end
end

function Animator:_stepAnimations()
	if self._lastFireTime and ServerTicks.getTime() - self._lastFireTime >= 3 then
		self:_playOutro()
	end
end

function Animator:_getMuzzle()
	return getMuzzleFromModel(self.Model)
end

function Animator:_getFireSoundName(): string
	return if self:GetLevel() >= 3 then "FireSMG" else "FirePistol"
end

function Animator:_getSoundParent(p)
	return p or self.Model.PrimaryPart
end

function Animator:_getSoundPool(p: string, parent, size: number?)
	local sound = Sounds[p]

	if not sound then
		return nil
	end

	if self._soundPoolParents[p] == parent then
		return self._soundPools[p]
	end

	if self._soundPools[p] then
		self._soundPools[p]:destroy()
	end

	self._soundPools[p] = SoundPool.new({
		id = sound.id,
		parent = parent,
		volume = sound.volume,
		size = size,
		audioGroup = sound.audioGroup,
		timeScaled = true
	})

	self._soundPoolParents[p] = parent

	return self._soundPools[p]
end

function Animator:_playPooledSound(p: string, p2, p3: number?)
	local sound = Sounds[p]
	local soundPool = self:_getSoundPool(p, self:_getSoundParent(p2), p3)

	if sound and soundPool then
		soundPool:play({ playbackSpeed = random:NextNumber(0.95, 1.05), volume = sound.volume })
	end
end

function Animator:_playFireSound(p)
	self:_playPooledSound(self:_getFireSoundName(), p, 6)
end

function Animator:_destroySoundPools()
	for _, soundPool in self._soundPools do
		soundPool:destroy()
	end

	table.clear(self._soundPools)
	table.clear(self._soundPoolParents)
end

function Animator._getSharedOpticsParent(p)
	return getSharedOpticsParent(p.Model)
end

function Animator:_playFireAnimation()
	if self._fireTrack and self._fireTrack.IsPlaying then
		self._fireTrack:Stop(0)
	end

	self._fireTrack = self:Animate("Fire", nil, { 0.02 })

	if self._fireTrack then
		self._fireTrack.Looped = false
		self._fireTrack:AdjustSpeed(GameState.TimeScale)
	end
end

function Animator:_resetAnimationState()
	self._lastFireTime = nil
	self:_stopADS()

	if self._fireTrack then
		self._fireTrack:Stop(0)
		self._fireTrack = nil
	end

	self:_stopOutro()
end

function Animator:Fire(model)
	if not (model and model:IsA("Model")) then
		model = self:FindTarget()
	end

	if not (model and model.PrimaryPart) then
		return
	end

	local primaryPart = model.PrimaryPart
	local torso = model:FindFirstChild("Torso")
	local position = torso and torso.Position or primaryPart.Position
	local muzzle = self:_getMuzzle()
	local worldPosition = muzzle and muzzle.WorldPosition or self.Model.PrimaryPart.Position

	self._lastFireTime = ServerTicks.getTime()
	self:_playADS()
	self:_playFireAnimation()
	self:Face(position)

	if muzzle then
		EmitterManager.manualEmit(muzzle)
	end

	self:_playFireSound(muzzle)

	self:Bullet({
		Start = worldPosition,
		End = position,
		Spread = 35,
		Speed = 140,
		Bullet = "Normal"
	})
end

function Animator.PreviewPlacement(_, p)
	local v8 = nil
	local v9 = nil
	local v10 = false
	local total2 = 0.25

	local function cleanupAura() -- 4 equivalent calls inferred from this helper
		if v9 then
			v9()
			v9 = nil
		end

		if v8 then
			v8:Destroy()
			v8 = nil
		end
	end

	p.maid:Mark(cleanupAura)

	p.maid:Mark(RunService.Heartbeat:Connect(function(dt)
		if p.model and p.model.Parent then
			local modelRootCFrame = getModelRootCFrame(p.model) -- inferred equivalent call
			local modelRootPosition = getModelRootPosition(p.model) -- inferred equivalent call

			if modelRootCFrame and modelRootPosition then
				total2 += dt

				if total2 >= 0.25 then
					total2 = 0

					v10 = isPlacementNearCoordinationProvider(modelRootPosition, p.model)

					if not v10 then
						cleanupAura() -- inferred equivalent call
					end
				end

				if not v10 then
					return
				end

				if not (v8 and v8.Parent) then
					cleanupAura() -- inferred equivalent call
					v8, v9 = createPlacementAura(modelRootCFrame, p.model.Name)
				end

				if v8 then
					setEffectCFrame(v8, modelRootCFrame) -- inferred equivalent call
				end
			else
				cleanupAura() -- inferred equivalent call
			end
		else
			cleanupAura() -- inferred equivalent call
		end
	end))
end

function Animator.Placed(_, data)
	local model = data.model
	local v8

	if model then
		v8 = getModelRootPosition(model) or data.position -- inferred equivalent call
	else
		v8 = data.position
	end

	if not (v8 and isPlacementNearCoordinationProvider(v8, model)) then
		return
	end

	local v9

	if model then
		v9 = getModelRootCFrame(model) -- inferred equivalent call
	else
		v9 = model
	end

	emitPlacementTrigger(v9 or CFrame.new(v8) * (data.rotation or CFrame.new()), nil, model and model.Name)
end

function Animator:Initialize()
	self._adsTrack = nil
	self._fireTrack = nil
	self._outroTrack = nil
	self._lastFireTime = nil
	self._soundPools = {}
	self._soundPoolParents = {}
	registerOperatorAnimator(self) -- inferred equivalent call

	function self.OnStepFunction()
		self:_stepAnimations()
	end

	self.Maid:Mark(self.OnUpgrade:Connect(function()
		self:_resetAnimationState()
		self:_destroySoundPools()
	end))

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Reloading"):Connect(function(p)
		if p then
			self:_playPooledSound("Reload", self.Model.PrimaryPart, 2)
		end
	end))

	self:Thread(function()
		local target = self:FindTarget()

		if target and not self.Replicator:Get("Reloading") then
			self:Fire(target)
			self:Delay(self:GetCooldown())
		end
	end)

	self.Maid:Mark(function()
		unregisterOperatorAnimator(self) -- inferred equivalent call
		self:_resetAnimationState()
		self:_destroySoundPools()
	end)
end

return Animator