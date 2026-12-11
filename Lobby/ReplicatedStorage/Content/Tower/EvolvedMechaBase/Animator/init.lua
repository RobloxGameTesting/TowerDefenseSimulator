local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage.Shared.Modules
local modules = ReplicatedStorage.Client.Modules
local Interfaces = ReplicatedStorage.Client.Interfaces
local Game = ReplicatedStorage.Client.Controllers.Game
local Shared = script.Parent.Shared

local Asset = require(Modules.Asset)
local BlissOfFinalityAnimator = require(script.BlissOfFinalityAnimator)
local CircularRangeRing = require(Interfaces.Game.Components.NewTowerRange.CircularRangeRing)
local EasySound = require(Modules.EasySound)
local EmitterManager = require(Modules.EmitterManager)
local FractalitySpring = require(ReplicatedStorage.Packages.FractalitySpring)
local GameState = require(Modules.GameState)
local Maid = require(Modules.Maid)
local MechaBaseUtils = require(Shared.MechaBaseUtils)
local ModelCursor = require(modules.ModelCursor)
local Notification = require(modules.Universal.Interface.Components.Notification)
local PathPlacementCursorController = require(Game.PathPlacementCursorController)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local ShockBarrierAnimator = require(script.ShockBarrierAnimator)
local Sounds = require(script.Sounds)
local UnitStatResolver = require(Modules.UnitStatResolver)

local color = Color3.fromRGB(80, 170, 255)
local color2 = Color3.fromRGB(255, 70, 70)
local color3 = Color3.fromRGB(236, 0, 0)

local v = nil
local v2 = nil

local function preparePathModel(folder, childName: string)
	local v3 = assert(folder.PrimaryPart, "Placement model needs a primary part")

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		if part == v3 then
			part.Anchored = true
		end

		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
	end

	local attachment = v3:FindFirstChild(childName)
	assert(attachment and attachment:IsA("Attachment"), "Placement model needs a ground attachment")
	v3.PivotOffset = attachment.CFrame

	local highlight = Instance.new("Highlight")
	highlight.Adornee = folder
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillTransparency = 0.5
	highlight.FillColor = color2
	highlight.OutlineColor = color2
	highlight.Parent = folder
	return folder
end

local function prepareBarrierModel(name: string, object) -- 1 equivalent call inferred from this helper
	local clone = MechaBaseUtils.getMechaBaseAsset("ShockBarrier", name):Clone()
	object:Mark(clone)
	local assert = assert(clone.PrimaryPart, "Barrier model needs a primary part")
	assert.Color = color2
	return preparePathModel(clone, "HeightOffset")
end

local function prepareCommanderMechModel(name: string, object)
	local asset = Asset("NewUnitsModel", "EvolvedMech5", name)
	assert(asset, "Commander Mech model is unavailable")
	local clone = asset:Clone()
	object:Mark(clone)
	preparePathModel(clone, "Node")
	local animations = clone:WaitForChild("Animations")
	local animationController = clone:WaitForChild("AnimationController")
	local spawn = animations:WaitForChild("Spawn")
	local track = animationController:LoadAnimation(spawn)
	track.Looped = true
	track.Priority = Enum.AnimationPriority.Action
	object:Mark(track)
	track:Play(0, 1, spawn:GetAttribute("Speed") or 1)
	return clone
end

local function createRangeRing(parent, p: number, object)
	local highlight = parent:FindFirstChild("Highlight")
	local primaryPart = parent.PrimaryPart

	local node = primaryPart and (primaryPart:FindFirstChild("Node") or primaryPart:FindFirstChild("HeightOffset"))

	if not (highlight and node) then
		return
	end

	local rangeRing = Instance.new("Folder")
	rangeRing.Name = "RangeRing"
	rangeRing.Parent = parent

	local root = ReactRoblox.createRoot(rangeRing)
	object:Mark(function()
		root:unmount()
		rangeRing:Destroy()
	end)

	local binding = React.createBinding(p)
	local binding2, v3 = React.createBinding(highlight.FillColor)
	object:Mark(highlight:GetPropertyChangedSignal("FillColor"):Connect(function()
		v3(highlight.FillColor)
	end))

	root:render(React.createElement(CircularRangeRing, {
		target = node,
		radius = binding,
		color = binding2,
		alwaysOnTop = true
	}))
end

local Animator = {}
Animator.__index = Animator

function Animator:getConfigValue(childName: string)
	local config = self.Model:FindFirstChild("Config")
	local objectValue = config and config:FindFirstChild(childName)

	if objectValue and objectValue:IsA("ObjectValue") then
		return objectValue.Value
	end

	return nil
end

function Animator:_playSound(p: string)
	local sound = self._sounds[p]

	if sound and not (sound.Looping and sound.IsPlaying) then
		sound.TimePosition = 0
		sound:Play()
	end
end

function Animator:_updateBlissOfFinality(state, skipIntro: boolean?)
	if self.Replicator:Get("OwnerId") == Players.LocalPlayer.UserId then
		if state then
			v2 = self
		elseif v2 == self then
			v2 = nil
		end
	end

	local blissOfFinality = self._blissOfFinality

	if state then
		if blissOfFinality and blissOfFinality.id ~= state.id then
			blissOfFinality:Destroy()
			self._blissOfFinality = nil
		end

		if self._blissOfFinality then
			self._blissOfFinality:updateState(state)
		else
			self._blissOfFinality = BlissOfFinalityAnimator.new({
				tower = self,
				state = state,
				skipIntro = skipIntro
			})
		end
	elseif blissOfFinality then
		blissOfFinality:depart()
	end
end

function Animator:_createBarrier(id: string, data)
	if self._barriers[id] then
		return
	end

	self._barriers[id] = ShockBarrierAnimator.new({
		id = id,
		tower = self,
		pathDistance = data.pathDistance,
		pathName = data.pathName,
		boundary = data.boundary,
		cframe = data.cframe,
		range = data.range,
		spawnedAt = data.spawnedAt,
		lifetime = data.lifetime,
		damage = data.damage
	})
end

function Animator:_updateBarriers(items)
	for k, barrier in self._barriers do
		if items[k] then
			continue
		end

		barrier:Destroy()
		self._barriers[k] = nil
	end

	for k, item in items do
		self:_createBarrier(k, item)
	end
end

function Animator:_isValidPathPlacement(p: string, vector3: Vector3, p2)
	if not p2 then
		return false
	end

	local pathDistance = MechaBaseUtils.getPathDistance(p2, vector3)

	if p == "CommanderMech" then
		return pathDistance > 0 and pathDistance <= p2.PathDistance
	else
		local v3 = GameState.Paths[self.Team] or {}
		local v4 = {}

		for k, barrier in ShockBarrierAnimator._barriers do
			if barrier._tower.Team == self.Team then
				v4[k] = {
					path = v3[barrier.pathName] or v3[tonumber(barrier.pathName)],
					pathDist = barrier._pathDistance,
					boundary = barrier.boundary
				}
			end
		end

		return MechaBaseUtils.checkValidPlacement(pathDistance, self.Stats.Attributes.ShockBarrierBoundary, p2, v4)
	end
end

function Animator:_startPlacement(p: string)
	if not self.Maid then
		return false
	end

	local placementMaid = self._placementMaid
	local v3 = v
	local placementMaid2 = Maid.new()
	self._placementMaid = placementMaid2
	v = placementMaid2
	self.Maid:Mark(placementMaid2)

	if placementMaid then
		self.Maid:Unmark(placementMaid)
		placementMaid:Sweep()
	end

	if v3 and v3 ~= placementMaid then
		v3:Sweep()
	end

	PathPlacementCursorController:Stop()

	local function finishPlacement() -- 2 equivalent calls inferred from this helper
		if v == placementMaid2 then
			v = nil
		end

		if self._placementMaid == placementMaid2 then
			self._placementMaid = nil
			self._placementCursor = nil
		end

		if self.Maid then
			self.Maid:Unmark(placementMaid2)
		end

		placementMaid2:Sweep()
	end

	local success, result = pcall(function()
		if p == "ShockBarrier" then
			local parent = prepareBarrierModel(self.Model.Name, placementMaid2) -- inferred equivalent call
			createRangeRing(parent, self.Stats.Attributes.ShockBarrierRange, placementMaid2)
			return parent
		else
			local parent = prepareCommanderMechModel(self.Model.Name, placementMaid2)
			createRangeRing(
				parent,
				UnitStatResolver.resolve(Asset("NewUnits", "EvolvedMech5"), { upgrade = 0 }).Attributes.LandingRadius,
				placementMaid2
			)

			return parent
		end
	end)

	if
		success
		and self.Maid
		and self._placementMaid == placementMaid2
		and v == placementMaid2
		and not PathPlacementCursorController.active
	then
		local cursorRotationSpring = self._cursorRotationSpring
		local v4 = nil
		local v5 = nil
		local v6 = nil
		local function updateCFrame(vector3: Vector3, p2, p3: number)
			local v7

			if not PathPlacementCursorController.CantPlace and self:_isValidPathPlacement(p, vector3, p2) then
				v7 = color
			else
				v7 = color2
			end

			if result then
				local highlight = result:FindFirstChildWhichIsA("Highlight")

				if highlight then
					highlight.FillColor = v7
					highlight.OutlineColor = v7
				end

				if p == "ShockBarrier" and result.PrimaryPart then
					result.PrimaryPart.Color = v7
				end
			end

			if not p2 then
				return nil
			end

			local pathDistance = MechaBaseUtils.getPathDistance(p2, vector3)

			if p2 == v4 and pathDistance == v5 and cursorRotationSpring:canSleep() then
				return v6
			end

			local v8 = MechaBaseUtils.getPlacementCFrame(p2, pathDistance) * CFrame.Angles(0, 3.141592653589793, 0)

			if not v4 then
				cursorRotationSpring:setPosition(v8.Rotation)
				cursorRotationSpring:setVelocity((table.create(6, 0)))
			end

			cursorRotationSpring:setGoal(v8.Rotation)
			v6 = CFrame.new(v8.Position) * cursorRotationSpring:step(p3).Rotation
			v4 = p2
			v5 = pathDistance

			return v6
		end

		local placementCursor = ModelCursor.new(result, updateCFrame, {
			team = self.Team,
			constrainToPath = true,
			isValidPlacement = function(p2, p3)
				return self:_isValidPathPlacement(p, p2, p3)
			end,
			onInvalidPlacement = function()
				Notification.Create({
					Text = p == "ShockBarrier" and "You cannot place a barrier there!" or "You cannot place a Commander Mech there!",
					Color = color3,
					Sound = "Error"
				})
			end
		})

		self._placementCursor = placementCursor
		placementMaid2:Mark(placementCursor)

		local v7, v8 = placementCursor:start():await()
		finishPlacement() -- inferred equivalent call

		if not (v7 and self.Maid) then
			return false
		end

		local pathName = v8.pathName and tonumber(v8.pathName)
		local v9 = pathName and GameState.getPath(self.Team, pathName)

		if v9 then
			return {
				pathName = v8.pathName,
				pathDistance = MechaBaseUtils.getPathDistance(v9, v8.position)
			}
		end

		return false
	end

	finishPlacement() -- inferred equivalent call
	return false
end

function Animator:Initialize()
	self._sounds = {}

	for k, v3 in Sounds.Tower[self.Model.Name] or Sounds.Tower.Default do
		self._sounds[k] = EasySound.Create({
			id = v3.id,
			volume = v3.volume,
			emitter = v3.emitter,
			parent = self.Model.PrimaryPart,
			audioGroup = "Towers"
		})
	end

	local BOF_Call = self._sounds.BOF_Call
	local configValue = self:getConfigValue("BOFCallVFX")

	if BOF_Call and configValue then
		EmitterManager.toggle(configValue, false)
		self.Maid:Mark(BOF_Call:GetPropertyChangedSignal("IsPlaying"):Connect(function()
			EmitterManager.toggle(configValue, BOF_Call.IsPlaying)
		end))
	end

	self._cursorRotationSpring = FractalitySpring.new(1, 5, CFrame.identity, CFrame.identity)

	self._barriers = {}
	self.Maid:Mark(function()
		for _, sound in self._sounds do
			EasySound.Destroy(sound)
		end

		table.clear(self._sounds)

		if v2 == self then
			v2 = nil
		end

		for _, barrier in self._barriers do
			barrier:Destroy()
		end

		table.clear(self._barriers)

		if self._blissOfFinality then
			self._blissOfFinality:Destroy()
			self._blissOfFinality = nil
		end
	end)

	self.AbilityCallbacks = {
		["Bliss of Finality"] = function()
			if not v2 then
				return {}
			end

			Notification.Create({
				Text = "\"Bliss of Finality\" is already active",
				Color = color3,
				Sound = "Error"
			})

			return false
		end,
		["Shock Barrier"] = function()
			return self:_startPlacement("ShockBarrier")
		end,
		["Emergency Order"] = function()
			return self:_startPlacement("CommanderMech")
		end
	}

	self.Executables = {
		EmergencyOrder = function()
			self:_playSound("EmergencyOrder")
		end,
		SummonBOF = function()
			self:_playSound("BOF_Call")
			Notification.Create({
				Text = "Support from another universe has arrived...",
				Color = Color3.fromRGB(170, 85, 255)
			})
		end,
		BlissOfFinality = function(p: string, p2: string, ...)
			local blissOfFinality = self.Replicator:Get("BlissOfFinality")

			if not blissOfFinality or blissOfFinality.id ~= p then
				return
			end

			self:_updateBlissOfFinality(blissOfFinality)

			local _blissOfFinality = self._blissOfFinality

			if p2 == "FireBullets" then
				_blissOfFinality:fireBullets(...)
			elseif p2 == "FireMissile" then
				_blissOfFinality:fireMissile(...)
			end
		end,
		Barrier = function(p: string, p2: string, model)
			if p2 == "Create" then
				local v3 = (self.Replicator:Get("ShockBarriers") or {})[p]

				if v3 then
					self:_createBarrier(p, v3)
				end
			elseif p2 == "Hit" then
				if model and model:IsA("Model") and model.PrimaryPart then
					EmitterManager.Emit("Spark", CFrame.new(model.PrimaryPart.Position))
				end
			elseif p2 == "Zap" then
				local barrier = self._barriers[p]

				if barrier then
					barrier:zap()
				end
			else
				local v3 = p2 == "Destroy" and self._barriers[p]

				if v3 then
					v3:Destroy()
					self._barriers[p] = nil
				end
			end
		end
	}

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("ShockBarriers"):Connect(function(options)
		self:_updateBarriers(options or {})
	end))
	self:_updateBarriers(self.Replicator:Get("ShockBarriers") or {})
	self.Maid:Mark(self.Replicator:GetStateChangedSignal("BlissOfFinality"):Connect(function(p)
		self:_updateBlissOfFinality(p)
	end))
	self:_updateBlissOfFinality(self.Replicator:Get("BlissOfFinality"), true)
end

return Animator