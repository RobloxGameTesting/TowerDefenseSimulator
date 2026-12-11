local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local v = nil
local mouse = Players.LocalPlayer:GetMouse()
local currentSelection = nil

local function getModelRootFromInstance(model)
	while not (model:IsA("Model") and model:FindFirstChild("RootPointer")) do
		model = model.Parent

		if not model then
			return nil
		end
	end

	return model
end

local function castEnemyRay(npcs, ray: Ray?)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = {}

	local v2 = ray or mouse.UnitRay

	while true do
		local raycastResult = workspace:Raycast(v2.Origin, v2.Direction * 500, raycastParams)

		if raycastResult then
			local instance = raycastResult.Instance
			local v3 = instance.Name == "Hitbox"

			if instance:IsA("BasePart") and instance.Transparency == 1 or v3 then
				raycastParams:AddToFilter(instance)
			else
				local v4 = instance:IsDescendantOf(npcs) and getModelRootFromInstance(instance)

				if v4 then
					return v4
				end

				raycastParams:AddToFilter(instance)
			end
		end

		if not raycastResult then
			return nil
		end
	end
end

local function getTapRay(vector2: Vector2)
	local currentCamera = workspace.CurrentCamera

	if currentCamera then
		return currentCamera:ViewportPointToRay(vector2.X, vector2.Y)
	end

	return nil
end

local function stopCursor() -- 1 equivalent call inferred from this helper
	if v then
		v:cancel()
	end

	currentSelection = nil
	v = nil
end

local function startCursor(callback)
	stopCursor() -- inferred equivalent call
	local npcs = workspace:FindFirstChild("NPCs")

	if not npcs then
		return TypedPromise.reject("No NPCs folder found")
	end

	local v2 = TypedPromise.new(function(callback2, callback3, callback4)
		local v2 = Maid.new()
		local v3 = false
		local v4 = 0

		local function confirmSelection()
			if not currentSelection then
				return
			end

			local rootPointer = currentSelection:FindFirstChild("RootPointer")

			if not (rootPointer and rootPointer.Value) then
				return
			end

			local value = rootPointer.Value

			if callback and not callback(currentSelection, value) then
				return
			end

			v2:Sweep()
			callback2(value)
		end

		v2:Mark(function()
			currentSelection = nil
			v = nil
		end)

		callback4(function()
			v2:Sweep()
		end)

		v2:Mark(UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then
				return
			end

			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				confirmSelection()
			elseif input.KeyCode == Enum.KeyCode.Escape then
				v2:Sweep()
				callback3("Selection cancelled")
			end
		end))

		v2:Mark(UserInputService.TouchTapInWorld:Connect(function(p, p2)
			if p2 then
				return
			end

			local v5 = castEnemyRay(npcs, getTapRay(p))
			currentSelection = v5
			v3 = true

			if not v5 then
				v4 = 0
				return
			end

			local now = tick()
			local v6 = now - v4 < 0.4
			v4 = now

			if v6 then
				confirmSelection()
			end
		end))

		v2:Mark(Scheduler.add("EnemySelectionCursor", RunService.Heartbeat, function()
			local v5 = castEnemyRay(npcs)

			if v5 then
				currentSelection = v5
				v3 = false
			elseif not v3 then
				currentSelection = nil
			end
		end))
	end)

	v = v2
	return v2
end

local EnemySelectionCursorController = {}

function EnemySelectionCursorController.isActive(): boolean
	return v ~= nil
end

function EnemySelectionCursorController.getCurrentSelection()
	return currentSelection
end

EnemySelectionCursorController.start = startCursor
EnemySelectionCursorController.stop = stopCursor
return EnemySelectionCursorController