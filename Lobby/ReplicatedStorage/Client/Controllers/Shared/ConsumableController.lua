local ConsumableController = {}
local class = {}
class.__index = class

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Consumables = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Consumables)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local InventoryController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.InventoryController)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local PathCursorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.PathCursorStore)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local v = {}
local LocalPlayer = Players.LocalPlayer
local channel = Network.Channel("Consumables")
local v2 = nil
local v3 = FFlagController.get("consumables.disabled", false)
local v4 = workspace:WaitForChild("Type").Value == "Game"
local GameRules

if v4 then
	GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
else
	GameRules = nil
end

local function usePlacementCursor(object, consumable) -- 1 equivalent call inferred from this helper
	return TypedPromise.new(function(callback, callback2, callback3)
		local onClickedConnection = nil
		local canceledConnection = nil

		local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)

		callback3(function()
			PathPlacementCursorController:Stop()

			if canceledConnection then
				canceledConnection:Disconnect()
			end

			if onClickedConnection then
				onClickedConnection:Disconnect()
			end
		end)

		local v5 = PlayerReplicator.GetLocalPlayerRaw().Team

		if consumable.PVP then
			if not consumable.PVPUsedOnOwnTeam then
				if v5 == Enum2.Team.Blue then
					v5 = Enum2.Team.Red
				else
					v5 = Enum2.Team.Blue
				end
			end
		else
			v5 = nil
		end

		PathPlacementCursorController:Start({
			constrainToPath = consumable.LockedToPath or false,
			constrainToGround = consumable.ConstrainToGround or false,
			uiEnabled = not consumable.RequiresClick,
			team = consumable.team or v5,
			placementRadius = consumable.PlacementRadius or false
		})

		if consumable.CursorSize then
			PathCursorStore.setSize(consumable.CursorSize)
		end

		onClickedConnection = PathPlacementCursorController.OnClicked:Connect(function(pathName, pathToEnd, position)
			if object.State == Enum2.ConsumableState.Ready then
				onClickedConnection:Disconnect()
				canceledConnection:Disconnect()

				onClickedConnection = nil
				canceledConnection = nil

				callback({
					pathName = pathName,
					position = position,
					pathToEnd = pathToEnd,
					team = consumable.team
				})
			else
				Notification.Create({
					Text = "Consumable is not ready to be placed.",
					Color = Color3.fromRGB(255, 0, 0)
				})

				PathPlacementCursorController:Start({
					constrainToPath = consumable.LockedToPath or false
				})
			end
		end)

		canceledConnection = PathPlacementCursorController.Canceled:Connect(function()
			canceledConnection:Disconnect()
			onClickedConnection:Disconnect()

			onClickedConnection = nil
			canceledConnection = nil

			callback2("Cancelled")
		end)
	end)
end

local function consumablesDisabled() -- 3 equivalent calls inferred from this helper
	return GameState.ConsumablesDisabled or v3()
end

local function consumableIsDisabled(kind: string) -- 2 equivalent calls inferred from this helper
	local consumables = Consumables(kind)
	return consumables and consumables.Disabled
end

local function consumableHasCooldown(value: string): number
	if GameRules and GameRules.Has("InfiniteConsumables") then
		return 0
	end

	if not v2 then
		return 1
	end

	local v5 = value:gsub(" ", "")
	local state = v2.State

	local v6 = state[v5] or state[`{LocalPlayer.UserId}_{v5}`]

	if typeof(v6) == "number" then
		return 2
	end

	return if v6 then 3 else 0
end

local function canAffordConsumable(kind: string): boolean
	local consumables = Consumables(kind)

	local cost = consumables and consumables.Cost or 0
	local costCalculation = consumables and consumables.CostCalculation

	local expect = PlayerReplicator.GetLocalPlayer():expect()
	local v5 = (expect.Replicator:Get("Consumables") or {})[kind] or 0

	if cost and costCalculation then
		cost = costCalculation(v5, cost)
	end

	return not (cost > 0) or cost <= (expect.Cash or 0)
end

local function canUseConsumable(p: string, _: string?, flag: boolean?): boolean
	local v5 = consumableHasCooldown(p)

	if v5 == 0 then
		return true
	end

	local v6 = {
		"Error checking for consumable",
		`Consumable "{p}" is on cooldown!`,
		`Please wait for "{p}" to finish!`
	}

	if flag ~= false then
		Notification.Create({ Color = Color3.fromRGB(255, 0, 0), Text = v6[v5] })
	end

	return false
end

function class.fromReplicator(replicator)
	local v5 = v[replicator:WaitForState("Id")]

	if v5 then
		if not v5.Replicator then
			v5.Replicator = replicator
			replicator:Hook(v5)
		end

		return v5
	else
		local playerId = replicator:WaitForState("PlayerId")
		local self = setmetatable({}, class)
		self.Replicator = replicator
		replicator:Hook(self)

		self.Consumable = Consumables(self.Type)
		self.Animator = self.Consumable.Animator
		self.Executor = Players:GetPlayerByUserId(playerId)
		self.Local = self.Executor == LocalPlayer

		self:init()
		return self
	end
end

function class.fromLocal(p: string, id: string)
	local self = setmetatable({}, class)

	self.Id = id
	self.Type = p
	self.State = Enum2.ConsumableState.Ready
	self.Changed = workspace:GetServerTimeNow()
	self.PlayerId = LocalPlayer.UserId
	self.Equipped = true
	self.Context = {}

	self.Local = true
	self.Consumable = Consumables(p)
	self.Animator = self.Consumable.Animator
	self.Executor = LocalPlayer

	self:init()

	return self
end

function class.Destroy(p)
	p.Maid:Sweep()
end

function class:init()
	self.Maid = Maid.new()

	self.Consumable = Consumables(self.Type)

	self.Maid:Mark(function()
		v[self.Id] = nil

		if self._consume then
			self._consume:cancel()
			self._consume = nil
		end

		if self._equip then
			self._equip:cancel()
			self._equip = nil
		end

		if self._placementPromise then
			self._placementPromise:cancel()
			self._placementPromise = nil
		end

		if self.Equipped and self.Animator and self.Animator.OnUnequip then
			self.Animator.OnUnequip(self)
		end
	end)

	if self.Equipped and self.Animator and self.Animator.OnEquip then
		if self.Local then
			SandboxStore.setDisabledModifier("consumables", true)
		end

		self._equip = self.Animator.OnEquip(self)
		self._equip:catch(warn)

		self._equip:finally(function()
			self._equip = nil
		end)
	end

	v[self.Id] = self
end

function class:Consume()
	if self._consume then
		self._consume:cancel()
		self._consume = nil
	end

	task.defer(function()
		if self.Animator and self.Animator.OnUse then
			self._consume = self.Animator.OnUse(self)

			self._consume:catch(warn)
			self._consume:finally(function()
				self._consume = nil
			end)
		end

		self:Unequip():andThen(function()
			if self.Local then
				self:Requip()
			end
		end)
	end)
end

function class:Start()
	if not self.Local or self._readyWaiting then
		return
	end

	if self._equip then
		self._equip:await()
	end

	local consumable = self.Consumable

	if consumable.RequiresCursor or consumable.RequiresClick then
		self._readyWaiting = true

		self._placementPromise = usePlacementCursor(self, consumable) -- inferred equivalent call
		local v5, v6 = self._placementPromise:awaitStatus()

		self._placementPromise = nil
		self._readyWaiting = false

		if consumablesDisabled() then -- inferred equivalent call
			Notification.Create({
				Text = "Consumables are disabled!",
				Color = Color3.fromRGB(255, 0, 0)
			})

			self:Unequip()
		elseif consumableIsDisabled(self.Type) then -- inferred equivalent call
			Notification.Create({
				Text = "This consumable is disabled!",
				Color = Color3.fromRGB(255, 0, 0)
			})

			self:Unequip()
		elseif not canUseConsumable(self.Type, self.Id) then
			self:Unequip()
		elseif v5 == TypedPromise.Status.Resolved then
			if canAffordConsumable(self.Type) then
				channel:FireServer("Consume", self.Type, {
					pathName = v6.pathName,
					position = v6.position,
					pathToEnd = v6.pathToEnd,
					direction = CFrame.lookAt(workspace.CurrentCamera.CFrame.Position, v6.position).LookVector
				})
				return
			end

			Notification.Create({
				Text = "You cannot afford this consumable!",
				Color = Color3.fromRGB(255, 0, 0)
			})

			self:Unequip()
		else
			self:Unequip()

			if v5 ~= TypedPromise.Status.Cancelled and v6 ~= "Cancelled" then
				error(`Placement: {v6}`)
			end
		end
	elseif consumablesDisabled() then -- inferred equivalent call
		Notification.Create({
			Text = "Consumables are disabled!",
			Color = Color3.fromRGB(255, 0, 0)
		})

		self:Unequip()
	elseif consumableIsDisabled(self.Type) then -- inferred equivalent call
		Notification.Create({
			Text = "This consumable is disabled!",
			Color = Color3.fromRGB(255, 0, 0)
		})

		self:Unequip()
	elseif canAffordConsumable(self.Type) then
		if canUseConsumable(self.Type, self.Id) then
			channel:FireServer("Consume", self.Type, {})
		else
			self:Unequip()
		end
	else
		Notification.Create({
			Text = "You cannot afford this consumable!",
			Color = Color3.fromRGB(255, 0, 0)
		})

		self:Unequip()
	end
end

function class:Unequip()
	if not self.Equipped then
		return TypedPromise.resolve()
	end

	if self._unequipPromise then
		return self._unequipPromise
	end

	self.Equipped = false

	if self.Local then
		SandboxStore.setDisabledModifier("consumables", false)

		channel:FireServer("Unequip", self.Id)
	end

	if not (self.Animator and self.Animator.OnUnequip) then
		return TypedPromise.resolve()
	end

	local unequipPromise = self.Animator.OnUnequip(self)
	unequipPromise:finally(function()
		if self._unequipPromise == unequipPromise then
			self._unequipPromise = nil
		end
	end)

	self._unequipPromise = unequipPromise
	return unequipPromise
end

function class:Requip()
	if
		not self.Consumable.RequiresCursor
		or GameState.ConsumablesDisabled
		or not (GameRules and GameRules.Has("NoConsumableCooldowns"))
	then
		return
	end

	local v5, v6 = PlayerReplicator.GetLocalPlayer():await()

	if not v5 then
		return
	end

	if self.State == Enum2.ConsumableState.Ready then
		repeat
			task.wait()
		until self.State ~= Enum2.ConsumableState.Ready
	end

	local consumables = InventoryController:getConsumables()
	local consumables2 = v6.Consumables or {}

	local _ = consumables[self.Type] or 0
	local v7 = consumables2[self.Type] or 0

	if self.Consumable.SingleUse or self.Consumable.MaxUses and self.Consumable.MaxUses <= v7 then
		return
	end

	ConsumableController.Equip(self.Type, false)
end

function ConsumableController.GetEquippedConsumable()
	for _, v5 in v do
		if v5.Executor == LocalPlayer and v5.Equipped == true then
			return v5
		end
	end

	return nil
end

function ConsumableController.Equip(p: string, flag: boolean?)
	local equippedConsumable = ConsumableController.GetEquippedConsumable()

	if equippedConsumable then
		if equippedConsumable.Type == p then
			return
		end

		equippedConsumable:Unequip():await()
	end

	if consumablesDisabled() then -- inferred equivalent call
		Notification.Create({
			Text = "Consumables are disabled!",
			Color = Color3.fromRGB(255, 0, 0)
		})

		return
	end

	if not canUseConsumable(p, nil, flag) then
		return
	end

	local guid = HttpService:GenerateGUID(false)
	assert(Asset("Consumables", p), `Consumable "{p}" does not exist.`)

	local v5 = class.fromLocal(p, guid)
	channel:FireServer("Equip", p, guid)

	v5:Start()
end

function ConsumableController.Unequip()
	for _, v5 in v do
		if v5.Executor == LocalPlayer and v5.Equipped then
			v5:Unequip()
		end
	end
end

channel:On("RequestEquip", function(p: string)
	ConsumableController.Equip(p, false)
end)

if v4 then
	v2 = TagReplicator.getReplicatorEntityFromFolder(ReplicatedStorage.StateReplicators:WaitForChild("ConsumableCooldownReplicator"))
end

TagReplicator.hook("Consumable", function(_, object)
	local v5 = class.fromReplicator(object)
	local maid = v5.Maid

	maid:Mark(object:GetStateChangedSignal("State"):Connect(function(p)
		if p == Enum2.ConsumableState.Consuming then
			v5:Consume()
		elseif p == Enum2.ConsumableState.Ready then
			v5:Start()
		end
	end))

	maid:Mark(object:GetStateChangedSignal("Equipped"):Connect(function(p)
		if not p then
			v5:Unequip()
		end
	end))

	task.spawn(function()
		if object:Get("State") == Enum2.ConsumableState.Consuming then
			v5:Consume()
		end
	end)

	return v5
end)

return ConsumableController