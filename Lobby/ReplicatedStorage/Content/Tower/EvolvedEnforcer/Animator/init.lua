local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CharmUtil = require(ReplicatedStorage.Shared.Modules.CharmUtil)
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local EnforcerAbilityAnimation = require(script.EnforcerAbilityAnimation)
local Sounds = require(script.Sounds)

local Animator = {}
Animator.__index = Animator

local cloneTowerAtom = ClientAtoms.cloneTowerAtom
local HackerAssets = ReplicatedStorage.Assets.HackerAssets

local random = Random.new()
local numberRange = NumberRange.new(0.85, 1.15)

local function getArcCFrame(vector3: Vector3, vector3_2: Vector3, p: number, p2: number)
	local v = vector3:Lerp(vector3_2, p2) + Vector3.new(0, 1, 0) * (p * 4 * p2 * (1 - p2))
	local v2 = vector3_2 - vector3 + Vector3.new(0, 1, 0) * (p * 4 * (1 - p2 * 2))

	return CFrame.lookAt(v, v + v2)
end

local function setCloneSelectionState(data)
	cloneTowerAtom({
		enabled = data.enabled,
		selected = data.selected,
		dontSelect = data.dontSelect,
		dontSelectList = data.dontSelectList,
		dontSelectModel = data.dontSelectModel,
		ownedTowersOnly = data.ownedTowersOnly,
		blockOtherAbilities = data.blockOtherAbilities,
		allowHolograms = data.allowHolograms,
		isCloning = data.isCloning,
		costPercent = data.costPercent
	})
end

function Animator:_playSound(p: string, value: number?)
	local sound = self._sounds[p]

	if not sound then
		return nil
	end

	sound.TimePosition = 0
	sound.PlaybackSpeed = value or 1
	sound:Play()
	return sound
end

function Animator:_playAnimation(p: string, priority)
	local v = self:Animate(p)

	if v and priority then
		v.Priority = priority
	end

	return v
end

function Animator:_getWeaponConfigValue(childName: string, flag: boolean?)
	local child = self.Model.Weapon.Weapon:FindFirstChild("Configuration"):FindFirstChild(childName, flag == true)

	return child and child.Value
end

function Animator:_playFlashbangExplosion(position: Vector3, p: number, instance)
	self:_playSound("FlashbangExplosion")

	local model = Instance.new("Model")
	instance.Parent = model
	model:ScaleTo(p)
	instance:PivotTo(CFrame.new(position))
	model.Parent = workspace
	EmitterManager.manualEmit(instance)

	TimescaleUtilities.Delay(2, function()
		if model.Parent then
			model:Destroy()
		end
	end)
end

function Animator:_throwFlashbangTo(vector3: Vector3, p: number, p2: number, vector3_2: Vector3, enforcerFlashbangProjectile, p3)
	enforcerFlashbangProjectile.Transparency = 0
	enforcerFlashbangProjectile.Parent = workspace
	enforcerFlashbangProjectile.Name = "EnforcerFlashbangProjectile"
	local motor6D = enforcerFlashbangProjectile:FindFirstChildWhichIsA("Motor6D")

	if motor6D then
		motor6D:Destroy()
	end

	local v = math.max(2, (vector3 - vector3_2).Magnitude * 0.1)

	local total = 0
	local renderSteppedConnection = nil
	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		total += dt / TimescaleUtilities.GetScaledTime(1)
		local v2 = math.clamp(total / p2, 0, 1)
		enforcerFlashbangProjectile:PivotTo(getArcCFrame(vector3_2, vector3, v, v2))

		if v2 < 1 then
			return
		end

		renderSteppedConnection:Disconnect()
		enforcerFlashbangProjectile:Destroy()
		self:_playFlashbangExplosion(vector3, p, p3)
	end)
end

function Animator:_destroySoundCache()
	for _, sound in self._sounds do
		EasySound.Destroy(sound)
	end

	table.clear(self._sounds)
end

function Animator:_cancelHelicopterSelection()
	self._helicopterSelectionMaid:Sweep()

	setCloneSelectionState({
		enabled = false,
		selected = nil,
		dontSelect = nil,
		dontSelectList = {},
		dontSelectModel = nil,
		ownedTowersOnly = false,
		blockOtherAbilities = false,
		allowHolograms = false,
		isCloning = false,
		costPercent = 0
	})
end

function Animator:_tryBeginHelicopterSelection(): boolean
	if self._helicopterSelectionInProgress then
		return false
	end

	self._helicopterSelectionInProgress = true
	return true
end

function Animator:_endHelicopterSelection()
	self._helicopterSelectionInProgress = false
end

function Animator:_getTowerToReposition()
	local v = "CancelHelicopterReposition" .. self.UID
	ContextActionService:BindAction(v, function()
		self:_cancelHelicopterSelection()
	end, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)

	self._helicopterSelectionMaid:Mark(function()
		ContextActionService:UnbindAction(v)
	end)

	self:DeselectTowers()
	local allowHolograms = self.Replicator:Get("CanRepositionClones") == true

	local repositionTowerBlacklist = self.Replicator:Get("RepositionTowerBlacklist") or {}
	local set = {}

	for _, v2 in repositionTowerBlacklist do
		if typeof(v2) == "string" then
			set[v2] = true
		end
	end

	setCloneSelectionState({
		enabled = true,
		selected = nil,
		dontSelect = nil,
		dontSelectList = repositionTowerBlacklist,
		dontSelectModel = self.Model,
		ownedTowersOnly = true,
		blockOtherAbilities = true,
		allowHolograms = allowHolograms,
		isCloning = false,
		costPercent = 0
	})

	local flag = false
	local selected = nil
	local function v2() end
	v2 = CharmUtil.watch(function()
		return ClientAtoms.cloneTowerAtom().isCloning
	end, function(flag2: boolean)
		if flag2 then
			selected = ClientAtoms.cloneTowerAtom().selected

			if selected == "none" then
				cloneTowerAtom({ isCloning = false })

				return
			end

			if type(selected) == "table" then
				local name = selected.State and selected.State.Name or selected.Name

				if name and set[name] then
					cloneTowerAtom({ isCloning = false, selected = "none" })

					selected = nil
					flag = true
					v2()

					return
				end
			end

			flag = true
			v2()
		end
	end)
	self._helicopterSelectionMaid:Mark(v2)

	local v3 = TypedPromise.new(function(callback, _, callback2)
		local renderSteppedConnection = nil

		callback2(function()
			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end
		end)

		renderSteppedConnection = RunService.RenderStepped:Connect(function()
			if flag then
				renderSteppedConnection:Disconnect()
				callback()
			end
		end)
	end)

	self._helicopterSelectionMaid:Mark(function()
		if v3 then
			v3:cancel()
		end
	end)

	v3:await()

	if flag and selected then
		self._helicopterSelectionMaid:Sweep()

		setCloneSelectionState({
			enabled = false,
			selected = selected,
			dontSelect = nil,
			dontSelectList = {},
			dontSelectModel = nil,
			ownedTowersOnly = false,
			blockOtherAbilities = true,
			allowHolograms = false,
			isCloning = false,
			costPercent = 0
		})

		return selected
	end

	self:_cancelHelicopterSelection()

	return nil
end

function Animator:Initialize()
	self._helicopterSelectionMaid = Maid.new()
	self._helicopterSelectionInProgress = false
	self._flashbangSequenceId = 0
	self._sounds = {}

	local primaryPart = self.Model.PrimaryPart
	local name = self.Model.Name

	for k, v in Sounds.Tower do
		local id = v[name] or v.Default

		if id then
			self._sounds[k] = EasySound.Create({
				id = id,
				parent = primaryPart,
				audioGroup = "Towers",
				timeScaled = true
			})
		end
	end

	self.Maid:Mark(function()
		cloneTowerAtom(function(p)
			if p.blockOtherAbilities ~= true then
				return p
			end

			local clone = table.clone(p)
			clone.blockOtherAbilities = false
			return clone
		end)

		self._helicopterSelectionInProgress = false
		self._helicopterSelectionMaid:Sweep()
		self:_destroySoundCache()
	end)

	local v = Maid.new()
	local flag = true

	local function cleanPlacementPreview()
		self:ToggleReposition({ enabled = false, range = 0, towerData = nil, ignoredTower = nil })

		ClientAtoms.cloneTowerRangeRing({
			position = Vector3.new(0, 0, 0),
			enabled = false,
			range = 0,
			towerBoundary = 0,
			color = Color3.fromRGB(255, 255, 255)
		})

		if self.crossHair then
			self.crossHair:Destroy()
			self.crossHair = nil
		end

		v:Sweep()
	end

	self.Executables = {
		Fire = function(vector3: Vector3, items, _, p: number?)
			local configuration = self.Model.Weapon.Weapon:FindFirstChild("Configuration")
			local autoFire = configuration:GetAttribute("AutoFire") == true
			local v2 = self:_playAnimation("Fire", Enum.AnimationPriority.Action)

			if v2 then
				v2:AdjustSpeed((math.max(self:GetBuffCount("Cooldown"), -90) / 100 + 1) * GameState.TimeScale)
			end

			self:_playSound(autoFire and "FireAuto" or "FirePump", random:NextNumber(numberRange.Min, numberRange.Max))

			self:Face(vector3)

			local bulletType = configuration:GetAttribute("BulletType")

			if bulletType == "" then
				bulletType = nil
			end

			local weaponConfigValue = self:_getWeaponConfigValue("Start", true)

			for _, item in items do
				self:Bullet({
					Start = weaponConfigValue.WorldPosition,
					End = item,
					Size = 0.05,
					Spread = 30,
					Speed = 180,
					Bullet = bulletType
				})
			end

			if not autoFire and p and p > 0 then
				self:_playSound("Pump")
			end
		end,
		Flashbang = function(vector3: Vector3, p: number, p2: number)
			self._flashbangSequenceId += 1
			local flashbangSequenceId = self._flashbangSequenceId
			local weaponConfigValue = self:_getWeaponConfigValue("Flashbang", true)
			local clone = weaponConfigValue:Clone()

			local clone2 = self:_getWeaponConfigValue("FlashbangExplosion", true):Clone()
			local worldPosition = self:_getWeaponConfigValue("Start", true).WorldPosition
			weaponConfigValue.Transparency = 0

			self:Face(vector3)
			self:_playAnimation("Flash", Enum.AnimationPriority.Action2)
			self:Delay(self.Stats.Attributes.FlashbangAnimationDelay, function()
				if flashbangSequenceId == self._flashbangSequenceId then
					self:_throwFlashbangTo(vector3, p, p2, worldPosition, clone, clone2)

					if weaponConfigValue.Parent then
						weaponConfigValue.Transparency = 1
					end
				else
					clone:Destroy()
					clone2:Destroy()
				end
			end)
		end,
		SWATVan = function()
			self:_playAnimation("Radio", Enum.AnimationPriority.Action2)
			EmitterManager.manualEmit(self.Model.RadioVFX)
			self:_playSound("CallSWATVan")
		end,
		Reload = function()
			self:_playAnimation("Reload", Enum.AnimationPriority.Action)
			self:_playSound("ReloadAuto")
		end,
		HelicopterReposition = function(instance, dropoffPos: Vector3)
			self:_playAnimation("Radio", Enum.AnimationPriority.Action2)
			EmitterManager.manualEmit(self.Model.RadioVFX)
			self:_playSound("CallSWATVan")

			EnforcerAbilityAnimation.new({
				pickupPos = instance:GetPivot().Position,
				dropoffPos = dropoffPos,
				towerModel = instance,
				helicopterSpeed = self.Stats.Attributes.HelicopterSpeed,
				transportSpeedMultiplier = self.Stats.Attributes.HelicopterTransportSpeedMultiplier,
				hoverDuration = self.Stats.Attributes.HelicopterHoverDuration,
				minTransportDuration = self.Stats.Attributes.HelicopterMinTransportDuration,
				approachDistance = self.Stats.Attributes.HelicopterApproachDistance,
				exitDistance = self.Stats.Attributes.HelicopterExitDistance,
				skinName = self.Model.Name
			}):play()
		end
	}

	self.AbilityCallbacks = {
		["Helicopter Reposition"] = function()
			if not self:_tryBeginHelicopterSelection() then
				return false
			end

			local success, result = pcall(function()
				local towerToReposition = self:_getTowerToReposition()

				if not towerToReposition then
					return false
				end

				flag = false

				task.defer(function()
					flag = true
				end)

				cleanPlacementPreview()

				local boundarySize = towerToReposition.Asset.Properties.BoundarySize or 2
				self.crossHair = HackerAssets.TowerCloningPlacement:Clone()
				self.crossHair.Parent = workspace.Terrain

				local currentPosition = nil
				local total = 0
				local total2 = 0
				v:Mark(RunService.Heartbeat:Connect(function(dt)
					local v2 = dt / TimescaleUtilities.GetScaledTime(1)
					total2 += v2
					currentPosition = PathPlacementCursorController.CurrentPosition
					total += 90 * v2

					self.crossHair.CFrame = CFrame.new(
						currentPosition,
						(Vector3.new(currentPosition.X, 0, currentPosition.Z))
					) * CFrame.Angles(1.5707963267948966, math.rad(total), 0) * CFrame.new(0, math.sin(total2) + 3.5, 0)

					ClientAtoms.cloneTowerRangeRing({
						position = currentPosition,
						enabled = true,
						range = towerToReposition.Range,
						towerBoundary = boundarySize,
						color = PathPlacementCursorController.CantPlace and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(255, 255, 255)
					})
				end))

				self:ToggleReposition({
					enabled = true,
					range = boundarySize,
					towerData = towerToReposition,
					ignoredTower = towerToReposition
				})

				local v2 = SharedControllerFunctions.getPlacement():await()

				if flag then
					cleanPlacementPreview()
				end

				if not v2 or PathPlacementCursorController.CantPlace then
					return false
				end

				if towerToReposition.Model and towerToReposition.Model.Parent then
					return { towerModel = towerToReposition.Model, position = currentPosition }
				end

				Notification.Create({
					Text = "That tower is no longer available.",
					Color = Color3.fromRGB(236, 0, 0)
				})

				return false
			end)

			self:_endHelicopterSelection()

			cloneTowerAtom(function(p)
				if p.blockOtherAbilities ~= true then
					return p
				end

				local clone = table.clone(p)
				clone.blockOtherAbilities = false
				return clone
			end)

			if success then
				return result
			end

			warn("[EvolvedEnforcer.Animator] Helicopter reposition selection failed", result)
			return false
		end
	}
end

return Animator