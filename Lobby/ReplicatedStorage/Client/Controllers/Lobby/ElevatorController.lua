local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VRService = game:GetService("VRService")

local Charm = require(ReplicatedStorage.Packages.Charm)
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Render = require(ReplicatedStorage.Shared.Modules.Render)

local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local cframe = CFrame.Angles(Math.rad(12), 0, 0)

local channel = NewNetwork.Channel("Elevators")
local LocalPlayer = Players.LocalPlayer

local v = nil

local CharacterAdded = LocalPlayer.CharacterAdded

local function updateCharacter(p)
	v = p
end

CharacterAdded:Connect(updateCharacter)
v = LocalPlayer.Character or CharacterAdded:Wait()

local elevators = {}

local function _createElevator(instance)
	local elevator = { model = instance }

	local touch = instance:WaitForChild("Touch")
	local walls = instance:FindFirstChild("Walls")
	local screen = instance:FindFirstChild("Screen")
	local exitPart = instance:FindFirstChild("ExitPart", true)
	local canCollide = touch.CanCollide
	local canTouch = touch.CanTouch

	elevator.Connections = Maid.new()

	elevator.Touched = touch.Touched
	elevator.Screen = screen

	elevator.Platform = instance:WaitForChild("Platform")

	elevator.Center = elevator.Platform:GetPivot().Position + Vector3.new(0, 1, 0)

	local pivot = elevator.Platform:GetPivot()
	local pivot2 = pivot - Vector3.new(0, 16, 0)

	local exit = screen and screen:FindFirstChild("Exit")
	local view = instance:FindFirstChild("View", true)

	if not (exitPart and exitPart:IsA("BasePart")) then
		exitPart = nil
	end

	elevator.ExitPart = exitPart
	elevator.ExitCFrame = exit and exit.WorldCFrame
	elevator.ViewPosition = view and view.WorldPosition

	function elevator:CanEnter()
		return (elevator.Platform:GetPivot().Position:FuzzyEq(pivot.Position, 0.1))
	end

	function elevator:Lower()
		spr.target(elevator.Platform, 0.9, 0.4, { Pivot = pivot2 })
	end

	function elevator:Raise()
		spr.target(elevator.Platform, 0.9, 0.3, { Pivot = pivot })
	end

	function elevator:ToggleCollision(p: string)
		if p == "enable" then
			touch.CanCollide = canCollide
			touch.CanTouch = canTouch
		else
			touch.CanCollide = false
			touch.CanTouch = false
		end

		if walls then
			for _, part in pairs(walls:GetChildren()) do
				if part:IsA("BasePart") then
					part.CanCollide = p ~= "enable"
				end
			end
		end
	end

	function elevator:Enter()
		elevator.EntryCFrame = v:GetPivot()

		v:SetPrimaryPartCFrame(CFrame.new(pivot.Position) + Vector3.new(0, 5, 0))

		Sound("ElevatorEnter"):Play(true)

		elevator:ToggleCollision("disable")
	end

	function elevator:Leave()
		local entryCFrame = elevator.EntryCFrame
		local v2

		if elevator.ExitPart then
			v2 = elevator.ExitPart.CFrame
		else
			v2 = elevator.ExitCFrame
		end

		if not v2 and entryCFrame then
			local v3 = entryCFrame.Position - touch.Position
			local vector3 = Vector3.new(v3.X, 0, v3.Z)

			if vector3.Magnitude > 0 then
				v2 = entryCFrame + vector3.Unit * 4
			else
				v2 = entryCFrame
			end
		end

		if v2 then
			v:SetPrimaryPartCFrame(v2)
		end

		elevator.EntryCFrame = nil

		Sound("ElevatorExit"):Play(true)

		elevator:ToggleCollision("enable")
	end

	elevator:ToggleCollision("enable")

	local function updateActive()
		if instance:GetAttribute("Active") then
			elevator:Lower()
		else
			elevator:Raise()
		end
	end

	instance:GetAttributeChangedSignal("Active"):Connect(updateActive)

	return elevator
end

local connection = nil
local v2 = nil

local v3 = nil

local function leaveElevator(p)
	if not v3 then
		return
	end

	ClientAtoms.elevatorAtom(nil)

	if p then
		v3:Leave()
	end

	v3:ToggleCollision("enable")

	if v2 then
		Render:Remove(v2)

		local currentCamera = workspace.currentCamera
		currentCamera.CameraType = Enum.CameraType.Custom
		currentCamera.CameraSubject = game.Players.LocalPlayer.Character

		spr.stop(currentCamera)
	end

	v3 = nil
end

local function enterElevator(object)
	v3 = object

	ClientAtoms.elevatorAtom(object.model)

	if connection then
		connection:Disconnect()
		connection = nil
	end

	if v2 then
		Render:Remove(v2)
	end

	local humanoidRootPart = v:WaitForChild("HumanoidRootPart")
	local currentCamera = workspace.currentCamera

	if object.ViewPosition and not VRService.VREnabled then
		currentCamera.CameraType = Enum.CameraType.Custom

		local v4 = {
			value = CFrame.new(object.ViewPosition, object.Center:Lerp(humanoidRootPart.Position, 0.25)) * cframe
		}

		v2 = Render:Add(nil, nil, function()
			local v5 = CFrame.new(object.ViewPosition, object.Center:Lerp(humanoidRootPart.Position, 0.25)) * cframe

			spr.target(v4, 1, 2, { value = v5 })

			currentCamera.CFrame = CFrame.new(object.ViewPosition) * v4.value.Rotation
		end)
	end

	object:Enter()
end

channel:onEvent("SetElevator", function(p)
	if v3 then
		leaveElevator(true)
	end

	ClientAtoms.elevatorAtom(p)
	local v4

	if p then
		v4 = elevators[p]
	end

	if v4 then
		enterElevator(v4)
	end
end)

channel:onEvent("Error", function()
	leaveElevator(true)
end)

local v4 = nil

task.spawn(function()
	local function createElevator(model)
		local elevator = _createElevator(model)

		elevator.Touched:Connect(function(otherPart)
			local now = tick()

			if v4 and now - v4 < 0.2 then
				return
			end

			if
				otherPart.Name ~= "HumanoidRootPart"
				or not v
				or otherPart.Parent ~= v
				or v3
				or not elevator:CanEnter()
			then
				return
			end

			v4 = now

			local v5, v6 = channel:invokeServer("Enter", elevator.model)

			if not v5 and v6 then
				ViewController:notifyError(v6)
			end
		end)

		elevators[model] = elevator
	end

	for _, v5 in CollectionService:GetTagged("Elevator") do
		task.spawn(createElevator, v5)
	end

	CollectionService:GetInstanceAddedSignal("Elevator"):Connect(createElevator)
end)

channel:onEvent("Teleport", function()
	Players.LocalPlayer:SetAttribute("Teleporting", true)
end)

local ElevatorController = {}

function ElevatorController.leave()
	channel:invokeServer("Leave")
end

LocalPlayer.CharacterRemoving:Connect(ElevatorController.leave)

function ElevatorController.create(p: number)
	channel:invokeServer("SetSize", p)
end

function ElevatorController.configureStoryMission(p: number, p2: number, p3: number): boolean
	local v5, v6 = channel:invokeServer("ConfigureStoryMission", p, p2, p3)

	if not v5 and v6 then
		ViewController:notifyError(v6)
	end

	return v5 == true
end

local atom = Charm.atom(false)

local function getReady() -- 1 equivalent call inferred from this helper
	return atom()
end

local function setReadySignal(flag: boolean) -- 2 equivalent calls inferred from this helper
	atom(flag)
end

local function getErrorMessage(p) -- 1 equivalent call inferred from this helper
	if type(p) == "table" and type(p.message) == "string" then
		return p.message
	end

	return (tostring(p))
end

local function setReady(flag: boolean) -- 1 equivalent call inferred from this helper
	local v5 = channel:invokeServer("SetReady", flag)

	if type(v5) == "boolean" then
		setReadySignal(v5) -- inferred equivalent call
	elseif v5 ~= nil then
		ViewController:notifyError(getErrorMessage(v5)) -- inferred equivalent call
	end
end

function ElevatorController.selectReady()
	return getReady()
end

function ElevatorController.getSizes()
	return channel:invokeServer("GetSizes")
end

Charm.subscribe(ClientAtoms.elevatorAtom, function()
	setReadySignal(false) -- inferred equivalent call
end)

function ElevatorController.toggleReady()
	setReady(not getReady()) -- inferred equivalent call
end

return ElevatorController