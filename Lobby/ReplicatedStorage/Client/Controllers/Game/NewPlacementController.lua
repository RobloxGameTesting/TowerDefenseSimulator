local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local CrosshairStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.CrosshairStore)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)

local ToolTipKeybindStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ToolTipKeybindStore)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)

local NewPlacementController = {}

local LocalPlayer = Players.LocalPlayer

local ExtraRangeRings = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewTowerRange.ExtraRangeRings)
local GameRules = require(ReplicatedStorage.Shared.Modules.GameRules)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local HumanoidUtil = require(ReplicatedStorage.Shared.Modules.HumanoidUtil)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local TowerRangeRules = require(ReplicatedStorage.Shared.Modules.TowerRangeRules)
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local HotKey = require(ReplicatedStorage.Client.Modules.HotKey)
local Hotbar = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Elements.Hotbar)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local MapManager = require(ReplicatedStorage.Shared.Modules.MapManager)
local Mobile = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Mobile)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local Quaternion = require(ReplicatedStorage.Shared.Modules.Standalone.Quaternion)
local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
local SharedGameFunctions = require(ReplicatedStorage.Shared.Modules.SharedGameFunctions)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)
local upgradeHandler = require(ReplicatedStorage.Client.Controllers.Game.LegacyGameInterfaceController.Upgrade.upgradeHandler)

local v = {
	["Place Tower"] = {
		Key = Enum.UserInputType.MouseButton1,
		ActionText = "Place",
		Layout = 1,
		ScaleMultiplier = 0.4,
		Icon = "LMB",
		IconSize = 1.35
	},
	["Rotate Tower"] = {
		Key = Enum.KeyCode.R,
		ActionText = "Rotate",
		Layout = 2,
		ScaleMultiplier = 0.4
	},
	["Cancel Placement"] = {
		Key = Enum.KeyCode.Q,
		ActionText = "Cancel",
		Layout = 3,
		ScaleMultiplier = 0.4
	},
	["Quick Placement"] = {
		Key = Enum.KeyCode.LeftShift,
		ActionText = "Quick Place",
		Layout = 4,
		ScaleMultiplier = 0.4
	}
}

local function getPCPlacementBinds(flag: boolean)
	if flag then
		return v
	end

	local clone = table.clone(v)
	clone["Quick Placement"] = nil

	return clone
end

local v2 = {
	["Place Tower"] = {
		Key = Enum.KeyCode.ButtonR2,
		ActionText = "Place",
		Layout = 1,
		ScaleMultiplier = 0.4
	},
	["Cancel Placement"] = {
		Key = Enum.KeyCode.ButtonB,
		ActionText = "Cancel",
		Layout = 5,
		ScaleMultiplier = 0.4
	},
	["Rotate Tower"] = {
		Key = Enum.KeyCode.ButtonL2,
		ActionText = "Rotate",
		Layout = 2,
		ScaleMultiplier = 0.4
	},
	["Cycle Right"] = {
		Key = Enum.KeyCode.ButtonR1,
		ActionText = "Cycle Right",
		Layout = 3,
		ScaleMultiplier = 0.4
	},
	["Cycle Left"] = {
		Key = Enum.KeyCode.ButtonL1,
		ActionText = "Cycle Left",
		Layout = 4,
		ScaleMultiplier = 0.4
	}
}

local channel = Network.Channel("Troops")

NewPlacementController.Place = Signal.new()
NewPlacementController.Rotate = Signal.new()
NewPlacementController.Finished = Signal.new()

local maid = Maid.new()

local cliff = Instance.new("Model")
cliff.Name = "Cliff"
cliff.Parent = workspace

local blankHumanoid = HumanoidUtil.createBlankHumanoid()
blankHumanoid.Parent = cliff

local ground = Instance.new("Model")
ground.Name = "Ground"
ground.Parent = workspace

local v3 = Maid.new()
local clones = {}

local v4 = {}
local v5 = {}
local v6 = false

local v7 = nil
local highlight = nil

local function addHighlight(p, list)
	local highlight2 = Instance.new("Highlight")
	highlight2.OutlineTransparency = 1
	highlight2.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight2.FillColor = Color3.fromRGB(119, 255, 149)
	highlight2.OutlineColor = Color3.new(1, 1, 1)
	highlight2.Adornee = p
	highlight2.FillTransparency = 1
	highlight2.Parent = p

	table.insert(list, highlight2)
end

local function makeHighlightable(part) -- 2 equivalent calls inferred from this helper
	if part:IsA("BasePart") and part.Transparency >= 1 then
		part.Transparency = 0.99
	end
end

local function addToCliffModel(folder) -- 2 equivalent calls inferred from this helper
	folder.Parent = cliff
	makeHighlightable(folder) -- inferred equivalent call

	for _, descendant in folder:GetDescendants() do
		makeHighlightable(descendant) -- inferred equivalent call
	end
end

local function clearCliffModel() -- 1 equivalent call inferred from this helper
	for _, child in cliff:GetChildren() do
		if child ~= blankHumanoid then
			child:Destroy()
		end
	end
end

local v8 = nil

local function refreshMap(instance)
	v6 = true

	if instance == v8 then
		return
	end

	v8 = instance
	clearCliffModel() -- inferred equivalent call
	ground:ClearAllChildren()

	v3:Sweep()
	clones = {}

	local boundaries = instance:WaitForChild("Boundaries")
	local boundaries2 = Instance.new("Model")
	boundaries2.Name = "Boundaries"

	local function _addBoundary(child) -- 2 equivalent calls inferred from this helper
		local clone = child:Clone()

		clone.Anchored = true
		clone.CanCollide = false
		clone.CanTouch = false
		clone.CanQuery = false
		clone.Transparency = 0.99
		clone.Parent = boundaries2

		table.insert(clones, clone)
	end

	for _, child in boundaries:GetChildren() do
		if child:IsA("BasePart") then
			_addBoundary(child) -- inferred equivalent call
		elseif child:IsA("Model") or child:IsA("Folder") then
			for _, child2 in pairs(child:GetChildren()) do
				_addBoundary(child2) -- inferred equivalent call
			end
		end
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.Parent = boundaries2

	highlight = Instance.new("Highlight")
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.FillColor = Color3.fromRGB(255, 119, 119)
	highlight.OutlineColor = Color3.fromRGB(255, 157, 157)
	highlight.Adornee = boundaries2
	highlight.FillTransparency = 1
	highlight.OutlineTransparency = 1
	highlight.Parent = boundaries2

	v3:Mark(boundaries2)
	v3:Mark(function()
		clones = {}
		highlight = nil
	end)
	boundaries2.Parent = workspace

	v4 = {}
	v5 = {}

	local v9 = GameState.GameMode == "PVP"

	local name = instance.Name

	local child = instance.Parent:FindFirstChild(name == "Red" and "Blue" or "Red")

	if v9 then
		v7 = child and child:FindFirstChildOfClass("Highlight")

		if not v7 then
			v7 = Instance.new("Highlight")
			v7.FillTransparency = 1
			v7.OutlineTransparency = 1
			v7.DepthMode = Enum.HighlightDepthMode.Occluded
			v7.Adornee = child
			v7.Parent = child
		end
	end

	local cliff2 = instance:WaitForChild("Cliff")
	local ground2 = instance:WaitForChild("Ground")

	for _, child2 in pairs(ground2:GetChildren()) do
		child2.Parent = ground
	end

	ground2.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then
			task.defer(function()
				part.Parent = ground
			end)
		end
	end)

	for _, child2 in pairs(cliff2:GetChildren()) do
		addToCliffModel(child2) -- inferred equivalent call
	end

	cliff2.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then
			task.defer(function()
				addToCliffModel(part) -- inferred equivalent call
			end)
		end
	end)

	addHighlight(cliff, v4)
	addHighlight(ground, v5)
end

MapManager.GetLoadedMap():andThen(function(p)
	refreshMap(p)
	MapManager.MapChanged:Connect(refreshMap)
end)

NewPlacementController.Active = false
NewPlacementController.QuickPlacing = false

function NewPlacementController:Stop()
	maid:Sweep()
	Mobile.Enable(1)
end

function NewPlacementController.Enable(_)
	v6 = true
end

function NewPlacementController.Disable(_)
	v6 = false
	NewPlacementController:Stop()
end

Mobile.Signals.Trash:Connect(function()
	NewPlacementController:Stop()
end)

Mobile.Signals.Rotate:Connect(function()
	NewPlacementController.Rotate:Fire()
end)

local function cleanHighlights()
	if highlight then
		TweenService:Create(highlight, TweenInfo.new(0.3), {
			FillTransparency = 1,
			OutlineTransparency = 1
		}):Play()
	end

	for _, instance in v4 do
		TweenService:Create(instance, TweenInfo.new(0.3), {
			FillTransparency = 1,
			OutlineTransparency = 1
		}):Play()
	end
end

local function showGroundHighlights()
	if highlight then
		TweenService:Create(highlight, TweenInfo.new(0.3), {
			FillTransparency = 0.2,
			OutlineTransparency = 0
		}):Play()
	end
end

local function showCliffHighlights()
	for _, instance in v4 do
		TweenService:Create(instance, TweenInfo.new(0.3), {
			FillTransparency = 0.6,
			OutlineTransparency = 0.3
		}):Play()
	end
end

function NewPlacementController:GroundHighlights()
	showGroundHighlights()
end

function NewPlacementController:CliffHighlights()
	showCliffHighlights()
end

function NewPlacementController.CleanHighlights(_)
	cleanHighlights()
end

function NewPlacementController:ShowHighlights(p)
	if p == Enum2.TowerType.Both then
		NewPlacementController:GroundHighlights()
		NewPlacementController:CliffHighlights()
	end

	if p == Enum2.TowerType.Cliff then
		NewPlacementController:CliffHighlights()
	else
		NewPlacementController:GroundHighlights()
	end
end

function NewPlacementController:Start(data)
	NewPlacementController:Stop()

	if not v6 then
		return
	end

	local flag = true

	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	local clone = data.Model and data.Model:Clone()
	clone.Parent = currentCamera

	for _, part in pairs(clone:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end

	if clone.PrimaryPart:FindFirstChild("HeightOffset") then
		local v9 = clone.PrimaryPart.PivotOffset - clone.PrimaryPart.PivotOffset.Position
		clone.PrimaryPart.PivotOffset = v9 + clone.PrimaryPart.HeightOffset.Position
	end

	local loadedMapRaw = MapManager.GetLoadedMapRaw()

	if not loadedMapRaw then
		return
	end

	NewPlacementController.Active = true

	loadedMapRaw:WaitForChild("Paths")

	local name = data.Name
	local class = data.Class
	local quickPlaceEnabled = data.QuickPlaceEnabled ~= false

	local total = 0
	local v9 = 0

	if GameState.GameMode == "PVP" and v7 then
		TweenService:Create(v7, TweenInfo.new(0.3), {
			FillTransparency = 0.5,
			OutlineTransparency = 0.3
		}):Play()

		task.defer(function()
			maid:Mark(function()
				TweenService:Create(v7, TweenInfo.new(0.3), {
					FillTransparency = 1,
					OutlineTransparency = 1
				}):Play()
			end)
		end)
	end

	NewPlacementController:ShowHighlights(class)

	task.defer(function()
		maid:Mark(cleanHighlights)
	end)

	local mouse = Players.LocalPlayer:GetMouse()

	local v10 = false
	local position = Vector3.new(0, 0, 0)
	local cframe = CFrame.Angles(0, 0, 0)

	local v11 = SpringClass.new(Vector3.new(), 0.65, 16)
	local v12 = SpringClass.new(Vector3.new(), 0.8, 200)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { cliff, ground }

	local raycastResult = workspace:Raycast(mouse.UnitRay.Origin, mouse.UnitRay.Direction * 1000, raycastParams)

	if raycastResult then
		v12.init(raycastResult.Position, Vector3.new(0, 0, 0))
	end

	PathPlacementCursorController:Stop(true)
	NewPlacementController.Active = true

	local animationController = clone:FindFirstChild("AnimationController")

	SandboxStore.setDisabledModifier("tower_placement", true)

	maid:Mark(function()
		SandboxStore.setDisabledModifier("tower_placement", false)
	end)

	local idle = animationController and clone:WaitForChild("Animations"):FindFirstChild("Idle")

	if idle then
		local new = Animation.new
		local v13 = {
			Target = animationController,
			Properties = { Looped = true },
			Track = 0
		}

		if not idle:IsA("Animation") then
			idle = idle:FindFirstChild(0)
		end

		v13.Track = idle
		new(v13):Play()
	end

	local team = PlayerReplicator.GetLocalPlayerRaw().Team

	maid:Mark(Scheduler.add("TowerPlacement", RunService.Heartbeat, function(p)
		local raycastResult2 = workspace:Raycast(mouse.UnitRay.Origin, mouse.UnitRay.Direction * 1000, raycastParams)

		if raycastResult2 then
			local v13, v14 = SharedGameFunctions.CheckTowerCollisions(data.Name, raycastResult2.Position, team)

			if v10 ~= v13 then
				v10 = v13
				UpgradesStore.updateValid(clone, v10)
			end

			if v13 then
				position = v14.Position
			end

			if flag then
				flag = false
				v12.init(raycastResult2.Position, Vector3.new(0, 0, 0))
			else
				v12.t = raycastResult2.Position
			end

			v9 = math.lerp(v9, total, (math.min(p * 10, 1)))

			local v15 = CFrame.new(v12.p) * CFrame.Angles(0, math.rad(v9), 0)

			if animationController and class ~= Enum2.TowerType.Flying then
				v11.t = v15.p
				local v16 = Quaternion(raycastResult2.Normal, raycastResult2.Normal + -0.01 * v11.v) + v11.p

				v15 *= v16 - v16.p
			end

			clone:PivotTo(CFrame.new(v15.X, raycastResult2.Position.Y, v15.Z) * CFrame.Angles(v15:toEulerAnglesXYZ()))
		elseif v10 then
			v10 = false
			UpgradesStore.updateValid(clone, false)
		end
	end))

	maid:Mark(clone)

	maid:Mark(NewPlacementController.Rotate:Connect(function()
		cframe *= CFrame.Angles(0, 0.7853981633974483, 0)
		total += 45

		Sound("Rotate"):Play(true)
	end))

	local flightPos = clone:FindFirstChild("FlightPos")
	local primaryPart = clone.PrimaryPart
		or clone:FindFirstChild("HumanoidRootPart")
		or clone:FindFirstChild("RootPart")
	local range = data.Range or 0
	local deadzone = data.Deadzone or 0
	local buildzone = data.Buildzone or 0
	local extraRings = ExtraRangeRings.forPlacement(name, data.Asset)
	local boostImmune = TowerRangeRules.isBoostImmune(data.Asset)
	local magnitude = nil
	local v13

	if primaryPart:FindFirstChild("HeightOffset") then
		v13 = primaryPart.HeightOffset.WorldPosition
	else
		local boundingBox, v14 = clone:GetBoundingBox()
		v13 = boundingBox.Position - Vector3.new(0, v14.Y * 0.5, 0)
	end

	local function getRangeSize() -- 2 equivalent calls inferred from this helper
		return TowerRangeRules.applyGlobalMultipliers(
			range,
			GameState.IsModifierEnabled("Fog"),
			GameRules.Get("TowerRangeMultiplier") or 1,
			boostImmune
		)
	end

	local range2 = getRangeSize() -- inferred equivalent call

	if flightPos then
		magnitude = (flightPos.Position * Vector3.new(1, 0, 1) - v13 * Vector3.new(1, 0, 1)).Magnitude
	end

	if data.Asset.Animator.PreviewPlacement then
		task.defer(function()
			local v14 = {
				model = clone,
				maid = maid,
				range = magnitude or range2,
				data = data.Asset
			}

			data.Asset.Animator:PreviewPlacement(v14)
		end)
	end

	UpgradesStore.updateTower({
		enabled = false,
		showBoundaries = true,
		valid = self.Authorized,
		model = clone,
		tower = name,
		range = range2,
		flightRange = magnitude,
		extraRings = extraRings,
		boundary = (data.Asset.Properties.BoundarySize or SharedGameConstants.DEFAULT_BOUNDARY_SIZE) * 2,
		deadzone = deadzone,
		buildzone = buildzone
	})

	local function refreshRange()
		range2 = getRangeSize() -- inferred equivalent call
		UpgradesStore.updateZone({
			range = range2,
			flightRange = magnitude,
			extraRings = extraRings,
			deadzone = deadzone,
			buildzone = buildzone
		})
	end

	maid:Mark(GameRules.GetRuleChangedEvent("TowerRangeMultiplier"):Connect(refreshRange))
	maid:Mark(GameState.Replicator:GetStateChangedSignal("GlobalModifiersEnabled"):Connect(refreshRange))

	maid:Mark(function()
		NewPlacementController.Active = false

		UpgradesStore.updateTower({
			enabled = false,
			showBoundaries = false,
			valid = false,
			model = nil,
			flightRange = nil,
			extraRings = {},
			range = 0,
			boundary = 0,
			deadzone = 0,
			buildzone = 0
		})
	end)

	maid:Mark(NewPlacementController.Place:Connect(function()
		if v10 then
			NewPlacementController.Finished:Fire()

			if data.OnPlace then
				data.OnPlace(position, cframe)
				Sound("Place"):Play(true)
			else
				local model = channel:InvokeServer("Place", {
					Position = position,
					Rotation = cframe
				}, name)

				if model and typeof(model) == "Instance" then
					Sound("Place"):Play(true)

					if data.Asset.Animator.Placed and model:IsA("Model") then
						task.defer(function()
							data.Asset.Animator:Placed({
								model = model,
								position = position,
								rotation = cframe,
								data = data.Asset
							})
						end)
					end

					TowerReplicator.waitForTowerByModel(model)
					task.delay(0.2, function()
						if UpgradesStore.getState().disabled or NewPlacementController.Active then
							return
						end

						upgradeHandler:selectTroop(model)
					end)
				else
					Sound("Error"):Play(true)

					Notification.Create({ Text = model, Color = Color3.fromRGB(236, 0, 0) })
				end
			end
		else
			Sound("Error"):Play(true)

			Notification.Create({
				Text = "You cannot place here!",
				Color = Color3.fromRGB(236, 0, 0)
			})
		end
	end))

	if UserInputService.TouchEnabled then
		Mobile.Enable(2)
	else
		local rotateTower = HotKey.new("Rotate Tower")
		local cancelPlacement = HotKey.new("Cancel Placement")
		local quickPlacement

		if quickPlaceEnabled then
			quickPlacement = HotKey.new("Quick Placement")
		else
			quickPlacement = nil
		end

		if quickPlacement then
			quickPlacement.Pressed:Connect(function(quickPlacing)
				NewPlacementController.QuickPlacing = quickPlacing
			end)
		end

		rotateTower.Pressed:Connect(function(p)
			local rotate = NewPlacementController.Rotate

			if p and rotate then
				rotate:Fire()
			end
		end)

		cancelPlacement.Pressed:Connect(function(p)
			if p and NewPlacementController.Active then
				Sound("Trash"):Play()
				NewPlacementController:Stop()
			end
		end)

		maid:Mark(function()
			rotateTower:Destroy()
			cancelPlacement:Destroy()

			if quickPlacement then
				quickPlacement:Destroy()
			end

			NewPlacementController.QuickPlacing = false

			ToolTipKeybindStore.reset()
		end)

		local function update() -- 1 equivalent call inferred from this helper
			local addBinds = ToolTipKeybindStore.addBinds
			local v14

			if
				UserInputService.GamepadEnabled
				and UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1
			then
				v14 = v2
			elseif quickPlaceEnabled then
				v14 = v
			else
				v14 = table.clone(v)
				v14["Quick Placement"] = nil
			end

			addBinds(v14)
		end

		update() -- inferred equivalent call
		maid:Mark(UserInputService.LastInputTypeChanged:Connect(update))
		maid:Mark(UserInputService.GamepadConnected:Connect(update))
		maid:Mark(UserInputService.GamepadDisconnected:Connect(update))
	end

	maid:Mark(NewPlacementController.Finished:Connect(function()
		if not NewPlacementController.QuickPlacing then
			NewPlacementController:Stop()
		end
	end))

	return true
end

Hotbar.Clicked:Connect(function(name, p, p2)
	if CrosshairStore.getState().enabled then
		return
	end

	local asset = Asset("Troops", name)

	local model = asset and Asset("TroopsModel", name, p)

	if not model then
		return
	end

	local defaults = (p2 and asset.Stats.Golden and asset.Stats.Golden or asset.Stats.Default).Defaults

	return NewPlacementController:Start({
		Name = name,
		Class = asset.Properties.Class,
		Asset = asset,
		Model = model,
		Range = defaults.Range,
		Deadzone = defaults.Attributes and defaults.Attributes.Deadzone or 0,
		Buildzone = defaults.Attributes and defaults.Attributes.Buildzone or 0
	})
end)

return NewPlacementController