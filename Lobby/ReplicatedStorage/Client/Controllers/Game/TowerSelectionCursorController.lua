local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local HighlightUtil = require(ReplicatedStorage.Shared.Modules.HighlightUtil)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local TagObserver = require(ReplicatedStorage.Shared.Modules.TagObserver)

local ToolTipKeybindStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ToolTipKeybindStore)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local v = nil
local mouse = Players.LocalPlayer:GetMouse()
local UserId = Players.LocalPlayer.UserId
local currentSelection = nil

HighlightUtil.registerGroups({
	{
		name = "towerSelection",
		fillColor = Color3.fromRGB(153, 153, 153),
		strokeColor = Color3.fromRGB(255, 255, 255),
		fillTransparency = 1,
		strokeTransparency = 0
	},
	{
		name = "towerSelected",
		fillColor = Color3.fromRGB(255, 255, 255),
		strokeColor = Color3.fromRGB(255, 255, 255),
		fillTransparency = 0.5,
		strokeTransparency = 0
	}
})

local function getNewPlacement() -- 2 equivalent calls inferred from this helper
	return require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)
end

local function toggleMouseIcon(flag: boolean) -- 3 equivalent calls inferred from this helper
	if flag then
		mouse.Icon = "rbxasset://textures/Cursors/KeyboardMouse/ArrowCursor.png"
	else
		mouse.Icon = ""
	end
end

local function getSelectBinds(selectActionText: string)
	if UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 then
		return {
			["Select Tower"] = {
				Key = Enum.KeyCode.ButtonR2,
				ActionText = selectActionText,
				Layout = 1,
				ScaleMultiplier = 0.4
			},
			["Cancel Selection"] = {
				Key = Enum.KeyCode.ButtonB,
				ActionText = "Cancel",
				Layout = 2,
				ScaleMultiplier = 0.4
			}
		}
	end

	local v2 = {}

	if UserInputService.MouseEnabled then
		v2["Select Tower"] = {
			Key = Enum.UserInputType.MouseButton1,
			ActionText = selectActionText,
			Layout = 1,
			ScaleMultiplier = 0.4,
			Icon = "LMB",
			IconSize = 1.35
		}
	end

	if UserInputService.KeyboardEnabled then
		v2["Cancel Selection"] = {
			Key = Enum.KeyCode.Q,
			ActionText = "Cancel",
			Layout = 2,
			ScaleMultiplier = 0.4
		}
	end

	return v2
end

local function clearSelections()
	getNewPlacement():Stop() -- inferred equivalent call
	PathPlacementCursorController:Stop()

	for _, childName in { "Hover", "Selection", "Target" } do
		local child = workspace.Camera:FindFirstChild(childName)

		if child then
			child.Adornee = nil
		end
	end
end

local function getTowerOwnerId(instance) -- 2 equivalent calls inferred from this helper
	local owner = instance:FindFirstChild("Owner")

	if owner and owner:IsA("NumberValue") then
		return owner.Value
	end

	return nil
end

local function getTowerModelFromReference(instance)
	if instance:IsA("Model") then
		return instance
	end

	if instance:IsA("Folder") and instance.Parent and instance.Parent:IsA("Model") then
		return instance.Parent
	end

	local parent = instance.Parent

	while parent do
		if parent:IsA("Model") and getTowerOwnerId(parent) ~= nil then -- inferred equivalent call
			return parent
		end

		parent = parent.Parent
	end

	return instance:FindFirstAncestorOfClass("Model")
end

local function stopCursor() -- 2 equivalent calls inferred from this helper
	if v then
		v:cancel()
	end

	currentSelection = nil
	v = nil
end

local function startCursor(data)
	if not data then
		error("TowerSelectionCursor.start requires data")
	end

	stopCursor() -- inferred equivalent call
	clearSelections()

	local ownedTowersOnly = data.ownedTowersOnly == true
	local filter = data.filter
	local selectActionText = data.selectActionText or "Select Tower"

	local set = {}

	local groupModel = HighlightUtil.getGroupModel("towerSelected")
	local groupModel2 = HighlightUtil.getGroupModel("towerSelection")
	local highlight = HighlightUtil.createHighlight({
		fillColor = Color3.fromRGB(255, 0, 0),
		strokeColor = Color3.fromRGB(255, 0, 0),
		fillTransparency = 0.5,
		strokeTransparency = 0
	})

	highlight.Adornee = workspace.Towers
	highlight.Parent = workspace
	groupModel2.Parent = workspace
	groupModel.Parent = workspace

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { groupModel, groupModel2 }

	local function isSelectableTower(instance) -- 2 equivalent calls inferred from this helper
		local towerOwnerId = getTowerOwnerId(instance) -- inferred equivalent call
		local v2 = towerOwnerId ~= nil

		if v2 and ownedTowersOnly then
			v2 = towerOwnerId == UserId
		end

		if v2 and filter then
			return (filter(instance))
		end

		return v2
	end

	local function addSelectableTower(p)
		if not (p and p.Parent) then
			return
		end

		if set[p] or p.Parent == groupModel or p.Parent == groupModel2 then
			return
		end

		if isSelectableTower(p) then -- inferred equivalent call
			set[p] = true
			p.Parent = groupModel2
		end
	end

	local function getRaycastSelectedTower(ray: Ray?)
		local v2 = ray or mouse.UnitRay

		local raycastResult = workspace:Raycast(v2.Origin, v2.Direction * 1000, raycastParams)

		if not raycastResult then
			return nil
		end

		local model = raycastResult.Instance

		while model do
			if model:IsA("Model") and set[model] then
				return model
			end

			model = model.Parent
		end

		return nil
	end

	local function getTapRay(vector2: Vector2)
		local currentCamera = workspace.CurrentCamera

		if currentCamera then
			return currentCamera:ViewportPointToRay(vector2.X, vector2.Y)
		end

		return nil
	end

	ClientAtoms.hideTowerRings(true)

	local v2 = TypedPromise.new(function(callback, callback2, callback3)
		local v2 = Maid.new()
		local flag = false

		local function finish(fn) -- 3 equivalent calls inferred from this helper
			if flag then
				return
			end

			flag = true

			task.defer(function()
				v2:Sweep()
				fn()
			end)
		end

		v2:Mark(function()
			toggleMouseIcon(false) -- inferred equivalent call
			ToolTipKeybindStore.reset()
			ClientAtoms.hideTowerRings(false)

			if highlight.Parent then
				highlight:Destroy()
			end

			for _, child in groupModel:GetChildren() do
				child.Parent = workspace.Towers
			end

			for _, child in groupModel2:GetChildren() do
				child.Parent = workspace.Towers
			end

			groupModel2.Parent = nil
			groupModel.Parent = nil
			v = nil
		end)

		ToolTipKeybindStore.addBinds(getSelectBinds(selectActionText))

		callback3(function()
			v2:Sweep()
		end)

		v2:Mark(TagObserver("Tower", function(p)
			local towerModelFromReference = getTowerModelFromReference(p)

			if
				towerModelFromReference
				and towerModelFromReference.Parent
				and not set[towerModelFromReference]
				and towerModelFromReference.Parent ~= groupModel
				and towerModelFromReference.Parent ~= groupModel2
				and isSelectableTower(towerModelFromReference) -- inferred equivalent call
			then
				set[towerModelFromReference] = true
				towerModelFromReference.Parent = groupModel2
			end

			return function() end
		end, { workspace }))

		v2:Mark(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if flag or gameProcessed then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
				local v3 = currentSelection or getRaycastSelectedTower()
				local function fn()
					if v3 then
						callback(v3)
					else
						callback2("Selection cancelled")
					end
				end

				finish(fn) -- inferred equivalent call
			elseif
				input.KeyCode == Enum.KeyCode.Q
				or input.KeyCode == Enum.KeyCode.Escape
				or input.KeyCode == Enum.KeyCode.ButtonB
			then
				local function fn()
					callback2("Selection cancelled")
				end

				finish(fn) -- inferred equivalent call
			end
		end))

		v2:Mark(UserInputService.TouchTapInWorld:Connect(function(vector2: Vector2, flag2: boolean)
			if flag or flag2 then
				return
			end

			local v3 = currentSelection or getRaycastSelectedTower(getTapRay(vector2))
			local function fn()
				if v3 then
					callback(v3)
				else
					callback2("Selection cancelled")
				end
			end

			finish(fn) -- inferred equivalent call
		end))

		v2:Mark(Scheduler.add("TowerSelectionCursor", RunService.Heartbeat, function(_: number)
			if flag then
				return
			end

			if not PathPlacementCursorController.active and not getNewPlacement().Active then -- inferred equivalent call
				local raycastSelectedTower = getRaycastSelectedTower()

				if raycastSelectedTower then
					if raycastSelectedTower == currentSelection then
						return
					end

					if currentSelection then
						currentSelection.Parent = groupModel2
						currentSelection = nil
					end

					currentSelection = raycastSelectedTower
					raycastSelectedTower.Parent = groupModel
					toggleMouseIcon(true) -- inferred equivalent call
				elseif currentSelection then
					currentSelection.Parent = groupModel2
					currentSelection = nil
					toggleMouseIcon(false) -- inferred equivalent call
				end

				return
			end

			stopCursor() -- inferred equivalent call
		end))
	end)

	v = v2

	v2:finally(function()
		if v == v2 then
			v = nil
			ClientAtoms.hideTowerRings(false)
		end
	end):catch(function() end)

	return v2
end

local TowerSelectionCursorController = {}

function TowerSelectionCursorController.isActive(): boolean
	return v ~= nil
end

function TowerSelectionCursorController.getCurrentSelection()
	return currentSelection
end

TowerSelectionCursorController.start = startCursor
TowerSelectionCursorController.stop = stopCursor
return TowerSelectionCursorController