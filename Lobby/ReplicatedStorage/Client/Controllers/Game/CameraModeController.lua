local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Modules = ReplicatedStorage.Shared.Modules

local Enum2 = require(Modules.Enum)
local MapManager = require(Modules.MapManager)
local SharedUniversalFunctions = require(Modules.SharedUniversalFunctions)

local cframe = CFrame.Angles(-1.5707963267948966, 0, 0)

local CameraMode = Enum2.CameraMode
local CAMERA_HEIGHT = ReplicatedStorage:GetAttribute("CAMERA_HEIGHT") or 70

local v = false

local CameraModeController = {}

CameraModeController._players = {}
CameraModeController._spectate = 1
CameraModeController._camera = nil
CameraModeController._cameraMode = CameraMode.Default
CameraModeController._movementDirection = Vector3.new(0, 0, 0)
CameraModeController._offset = Vector3.new(0, 0, 0)
CameraModeController._mapBounds = nil

local function getCurrentCharacter() -- 1 equivalent call inferred from this helper
	return Players.LocalPlayer.Character
end

local function getCameraSubject(instance) -- 2 equivalent calls inferred from this helper
	return instance:FindFirstChild("Humanoid")
end

local function getMapBounds(instance)
	if not instance then
		return nil
	end

	local paths = instance:WaitForChild("Paths")
	local magnitude = workspace:FindFirstChild("Ground"):GetExtentsSize().Magnitude
	local position = SharedUniversalFunctions.getBoundingBox(paths, nil, true).Position

	return Region3.new(
		position - Vector3.new(magnitude / 2, 0, magnitude / 2),
		position + Vector3.new(magnitude / 2, 0, magnitude / 2)
	)
end

function CameraModeController.getCurrentCamera()
	return CameraModeController._camera
end

function CameraModeController.getCameraMode()
	return CameraModeController._cameraMode
end

function CameraModeController.updateCameraMode(cameraMode)
	local cameraMode2 = CameraModeController.getCameraMode()
	local currentCamera = CameraModeController.getCurrentCamera()

	if cameraMode2 == cameraMode then
		return
	end

	CameraModeController._cameraMode = cameraMode

	if cameraMode == CameraMode.Spectate then
		CameraModeController._spectate = 1
	elseif cameraMode == CameraMode.Default and currentCamera then
		currentCamera.CameraType = Enum.CameraType.Custom
	end
end

function CameraModeController.nextSpectatePlayer()
	CameraModeController._spectate += 1

	if CameraModeController._spectate > #CameraModeController._players then
		CameraModeController._spectate = 1
	end
end

function CameraModeController.previousSpectatePlayer()
	CameraModeController._spectate -= 1

	if CameraModeController._spectate < 1 then
		CameraModeController._spectate = #CameraModeController._players
	end
end

function CameraModeController.toggleMode(p)
	if CameraModeController.getCameraMode() == p then
		CameraModeController.updateCameraMode(CameraMode.Default)
	else
		CameraModeController.updateCameraMode(p)
	end
end

function CameraModeController._init()
	assert(not v, "CameraModeController is already initialized")

	v = true
	CameraModeController._camera = workspace.CurrentCamera

	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		CameraModeController._camera = workspace.CurrentCamera
	end)

	task.spawn(function()
		CameraModeController._mapBounds = getMapBounds(MapManager.GetLoadedMapRaw())
	end)

	MapManager.MapChanged:Connect(function(p)
		CameraModeController._mapBounds = getMapBounds(p)
	end)

	for _, v2 in ipairs(Players:GetPlayers()) do
		if v2 ~= Players.LocalPlayer then
			table.insert(CameraModeController._players, v2)
		end
	end

	Players.PlayerAdded:Connect(function(player)
		table.insert(CameraModeController._players, player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		local index = table.find(CameraModeController._players, player)

		if index then
			table.remove(CameraModeController._players, index)
		end
	end)

	UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseWheel then
			local v2 = input.Position.Z > 0 and -1 or 1
			CameraModeController._offset += Vector3.new(0, 0, v2)
		end
	end)

	UserInputService.TouchPinch:Connect(function(_, _, p, _, p2)
		if p2 then
			return
		end

		local v2 = p > 0 and -1 or 1
		CameraModeController._offset += Vector3.new(0, 0, v2)
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		local cameraMode = CameraModeController.getCameraMode()
		local currentCamera = CameraModeController.getCurrentCamera()

		if not currentCamera then
			return
		end

		local currentCharacter = getCurrentCharacter() -- inferred equivalent call
		local humanoid = currentCharacter and currentCharacter:FindFirstChildOfClass("Humanoid")

		if cameraMode == CameraMode.BirdsEye then
			if humanoid and not currentCharacter:GetAttribute("MovementLocked") then
				currentCharacter:SetAttribute("MovementLocked", true)
			end
		elseif humanoid and currentCharacter:GetAttribute("MovementLocked") then
			currentCharacter:SetAttribute("MovementLocked", false)
		end

		if cameraMode == CameraMode.Default then
			local cameraSubject = currentCharacter and getCameraSubject(currentCharacter) -- inferred equivalent call

			if cameraSubject and currentCamera.CameraSubject ~= cameraSubject then
				currentCamera.CameraSubject = cameraSubject
			end
		elseif cameraMode == CameraMode.BirdsEye then
			if currentCamera.CameraType ~= Enum.CameraType.Scriptable then
				currentCamera.CameraType = Enum.CameraType.Scriptable
			end

			local mapBounds = CameraModeController._mapBounds
			local offset = CameraModeController._offset

			if not mapBounds then
				return
			end

			local v2 = (humanoid and humanoid.MoveDirection or Vector3.new(0, 0, 0)) * 100 * dt
			local v3 = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)

			local offset2 = offset + Vector3.new(v2.X, v2.Z, 0) * (v3 and 0.5 or 1)
			CameraModeController._offset = offset2

			local v4 = CAMERA_HEIGHT + offset2.Z
			local position = mapBounds.CFrame.Position

			local vector3 = Vector3.new(position.X + offset2.X, position.Y + v4, position.Z + offset2.Y)

			currentCamera.CFrame = CFrame.new(vector3) * cframe
		elseif cameraMode == CameraMode.Spectate then
			local player = CameraModeController._players[CameraModeController._spectate]

			if currentCamera.CameraType ~= Enum.CameraType.Scriptable then
				currentCamera.CameraType = Enum.CameraType.Scriptable
			end

			if player then
				currentCamera.CameraSubject = player.Character and getCameraSubject(player.Character) or nil -- inferred equivalent call
			else
				CameraModeController._spectate = 1
			end
		end
	end)
end

task.spawn(function()
	CameraModeController._init()
end)

return CameraModeController