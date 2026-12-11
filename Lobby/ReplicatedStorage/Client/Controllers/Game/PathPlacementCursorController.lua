local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local HotKey = require(ReplicatedStorage.Client.Modules.HotKey)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MapManager = require(ReplicatedStorage.Shared.Modules.MapManager)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local PathCursorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.PathCursorStore)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)

local ToolTipKeybindStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ToolTipKeybindStore)

local PathPlacementCursorController = {
	active = false,
	["Place"] = Signal.new(),
	Canceled = Signal.new(),
	OnClicked = Signal.new(),
	CantPlace = false,
	CurrentPosition = Vector3.new(0, 0, 0),
	CurrentPathToEnd = 0,
	CurrentPath = nil,
	SIZE = 4
}

local v = Maid.new()
local currentPosition = Vector3.new(0, 0, 0)
local currentPathToEnd = 0
local closetPath = nil
local closestPathName = nil

local v2 = {
	["Place Tower"] = {
		Key = Enum2.UserInputType.MouseButton1,
		ActionText = "Place",
		Layout = 1,
		ScaleMultiplier = 0.4,
		Icon = "LMB",
		IconSize = 1.35
	},
	["Cancel Placement"] = {
		Key = Enum2.KeyCode.Q,
		ActionText = "Cancel",
		Layout = 2,
		ScaleMultiplier = 0.4
	}
}

local v3 = {
	["Place Tower"] = {
		Key = Enum2.KeyCode.ButtonR2,
		ActionText = "Place",
		Layout = 1,
		ScaleMultiplier = 0.4
	},
	["Cancel Placement"] = {
		Key = Enum2.KeyCode.ButtonB,
		ActionText = "Cancel",
		Layout = 5,
		ScaleMultiplier = 0.4
	}
}

local function listenForCharacterAdded(player, raycastParams) -- 2 equivalent calls inferred from this helper
	if player.Character then
		raycastParams:AddToFilter(player.Character)
	end

	v:Mark(player.CharacterAdded:Connect(function(character)
		raycastParams:AddToFilter(character)
	end))
end

local function getPointOnPath(position: Vector3, team)
	local v4 = team or PlayerReplicator.GetLocalPlayerRaw().Team
	local closestDistance = 1e999
	local closetPath2 = nil
	local closestPosition = nil
	local closestPathToEnd = nil
	local closestPathName2 = nil

	for k, v5 in GameState.Paths[v4] do
		if not tonumber(k) then
			continue
		end

		local closestPoint, v6 = v5:GetClosestPoint(position)
		local magnitude = (closestPoint - position).Magnitude

		if not (magnitude < closestDistance) then
			continue
		end

		closestPathName2 = k
		closestPathToEnd = v6
		closestPosition = closestPoint
		closetPath2 = v5
		closestDistance = magnitude
	end

	if closetPath2 then
		return {
			closetPath = closetPath2,
			closestDistance = closestDistance,
			closestPosition = closestPosition,
			closestPathToEnd = closestPathToEnd,
			closestPathName = closestPathName2
		}
	end

	return nil
end

function PathPlacementCursorController:Stop()
	local NewPlacementController = require(ReplicatedStorage.Client.Controllers.Game.NewPlacementController)

	NewPlacementController:Stop()
	v:Sweep()
end

function PathPlacementCursorController.Start(_, options)
	local v4 = options or {}

	if not v4.reposition then
		PathPlacementCursorController.CantPlace = false
	end

	PathPlacementCursorController:Stop()

	local mouse = Players.LocalPlayer:GetMouse()
	local constrainToPath = v4.constrainToPath ~= false
	local v5 = SpringClass.new(Vector3.new(0, 0, 0), 0.8, 200)
	local filterDescendantsInstances

	if v4.constrainToGround then
		filterDescendantsInstances = { workspace:WaitForChild("Ground"), workspace:WaitForChild("Cliff") }
	else
		filterDescendantsInstances = {
			workspace:WaitForChild("ClientUnits"),
			workspace:WaitForChild("Towers"),
			workspace:WaitForChild("NPCs"),
			workspace.CurrentCamera
		}
	end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	local filterType

	if v4.constrainToGround then
		filterType = Enum2.RaycastFilterType.Include
	else
		filterType = Enum2.RaycastFilterType.Exclude
	end

	raycastParams.FilterType = filterType

	local raycastResult = workspace:Raycast(mouse.UnitRay.Origin, mouse.UnitRay.Direction * 1000, raycastParams)

	if v4.reposition then
		local loadedMapRaw = MapManager.GetLoadedMapRaw()
		local _child = v4.team and loadedMapRaw.Parent:FindFirstChild(Enum2.Team.ToString(v4.team))
	end

	if raycastResult then
		v5.init(raycastResult.Position, Vector3.new(0, 0, 0))
	end

	if not v4.constrainToGround then
		for _, v6 in Players:GetPlayers() do
			listenForCharacterAdded(v6, raycastParams) -- inferred equivalent call
		end

		v:Mark(Players.PlayerAdded:Connect(function(player)
			listenForCharacterAdded(player, raycastParams) -- inferred equivalent call
		end))
	end

	local flag = true
	local v6 = false
	local v7 = false

	local addBinds = ToolTipKeybindStore.addBinds
	local v8

	if UserInputService.GamepadEnabled and UserInputService:GetLastInputType() == Enum2.UserInputType.Gamepad1 then
		v8 = v3
	else
		v8 = v2
	end

	addBinds(v8)

	v:Mark(function()
		ToolTipKeybindStore.reset()
	end)

	PathCursorStore.setSize(PathPlacementCursorController.SIZE)

	PathCursorStore.setVisible(v4.uiEnabled == nil or v4.uiEnabled)

	v:Mark(function()
		PathCursorStore.setVisible(false)
	end)

	v:Mark(Scheduler.add("PlacementCursor", RunService.Heartbeat, function()
		local raycastResult2 = workspace:Raycast(mouse.UnitRay.Origin, mouse.UnitRay.Direction * 1000, raycastParams)

		if raycastResult2 then
			if constrainToPath then
				local pointOnPath = getPointOnPath(raycastResult2.Position, v4.team)

				if pointOnPath then
					v7 = true

					if v4.placementRadius then
						if
							pointOnPath.closestPosition
							and (pointOnPath.closestPosition - Players.LocalPlayer.Character.PrimaryPart.Position).Magnitude > v4.placementRadius
						then
							PathPlacementCursorController.CantPlace = true
						else
							PathPlacementCursorController.CantPlace = false
						end
					else
						PathPlacementCursorController.CantPlace = false
					end

					closestPathName = pointOnPath.closestPathName
					currentPosition = pointOnPath.closestPosition
					closetPath = pointOnPath.closetPath
					currentPathToEnd = pointOnPath.closestPathToEnd
				else
					v7 = false
					PathPlacementCursorController.CantPlace = true
					return
				end
			else
				v7 = true
				PathPlacementCursorController.CantPlace = false
				currentPosition = raycastResult2.Position
			end

			if flag then
				flag = false
				v5.init(currentPosition, Vector3.new(0, 0, 0))
			else
				v5.t = currentPosition
			end

			PathPlacementCursorController.CurrentPosition = currentPosition
			PathPlacementCursorController.CurrentPathToEnd = currentPathToEnd
			PathPlacementCursorController.CurrentPath = closetPath

			PathCursorStore.setPosition(currentPosition)
		else
			v7 = false
			PathPlacementCursorController.CantPlace = true
		end
	end))

	if not UserInputService.TouchEnabled then
		local cancelPlacement = HotKey.new("Cancel Placement", Enum2.KeyCode.ButtonB)

		cancelPlacement.Pressed:Connect(function(p)
			if p and PathPlacementCursorController.active then
				Sound("Trash"):Play()
				PathPlacementCursorController:Stop()
				PathPlacementCursorController.Canceled:Fire()
			end
		end)

		v:Mark(cancelPlacement)
	end

	v:Mark(function()
		currentPosition = Vector3.new(0, 0, 0)
		closetPath = nil
		currentPathToEnd = 0
		closestPathName = nil

		PathPlacementCursorController.CurrentPosition = Vector3.new(0, 0, 0)
		PathPlacementCursorController.CurrentPathToEnd = 0
		PathPlacementCursorController.CurrentPath = nil
		PathPlacementCursorController.active = false

		if not v6 then
			PathPlacementCursorController.Canceled:Fire()
		end
	end)

	v:Mark(PathPlacementCursorController.Place:Connect(function()
		if PathPlacementCursorController.CantPlace or not v7 then
			Sound("Error"):Play(true)

			Notification.Create({
				Text = "You cannot place here!",
				Color = Color3.fromRGB(236, 0, 0)
			})
		else
			local v9 = currentPosition

			v6 = v9 ~= nil

			task.defer(function()
				PathPlacementCursorController:Stop()
			end)

			if not v9 then
				return
			end

			if constrainToPath then
				PathPlacementCursorController.OnClicked:Fire(closestPathName, currentPathToEnd, v9)
			else
				PathPlacementCursorController.OnClicked:Fire(nil, nil, v9)
			end
		end
	end))

	PathPlacementCursorController.active = true
end

return PathPlacementCursorController