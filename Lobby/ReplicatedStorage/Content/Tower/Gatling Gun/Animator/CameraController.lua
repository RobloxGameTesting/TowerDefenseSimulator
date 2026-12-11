local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CameraSpring = require(script.Parent.CameraSpring)
local ControlModule = require(Players.LocalPlayer.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local v = Vector2.new(1, 0.77) * 0.008726646259971648

local CameraController = {
	enabled = {},
	previousPositions = {},
	x = 0,
	y = 0,
	position = Vector3.new(),
	springShove = CameraSpring:new(10, 80, 4, 4.2),
	RollValue = Vector3.new()
}

local CurrentCamera = workspace.CurrentCamera
local v2 = Maid.new()

local v3 = CameraSpring:new()

function CameraController.recoil(p: number)
	v3:shove((Vector3.new(Random.new():NextNumber(-0.03, 0.03), -0.05, p)))
end

local function togglePlayers(flag: boolean)
	for _, v4 in Players:GetPlayers() do
		if not v4.Character then
			continue
		end

		for _, descendant in v4.Character:GetDescendants() do
			if descendant:IsA("BasePart") then
				descendant.LocalTransparencyModifier = flag and 0 or 1
			end

			if descendant:IsA("Decal") then
				descendant.Transparency = flag and 0 or 1
			end
		end
	end

	for _, folder in CollectionService:GetTagged("EmoteCharacterClone") do
		for _, descendant in folder:GetDescendants() do
			if descendant:IsA("BasePart") or descendant:IsA("Decal") then
				descendant.LocalTransparencyModifier = flag and 0 or 1
			end
		end
	end
end

function CameraController.toggle(data, flag: boolean, object)
	data.enabled[object] = flag

	if not data.previousPositions[object] then
		data.previousPositions[object] = { x = data.x, y = data.y, endPosition = Vector3.new() }
	end

	data.previousPositions[object].x = data.x
	data.previousPositions[object].y = data.y

	togglePlayers(not flag)

	ControlModule:Enable()

	Players.LocalPlayer.CameraMinZoomDistance = 1
	task.defer(function()
		Players.LocalPlayer.CameraMinZoomDistance = 0
	end)

	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	CameraController.RollValue = Vector3.new()
	UserInputService.MouseIconEnabled = true

	RunService:UnbindFromRenderStep("GATLING_GUN_CAMERA")
	v2:Sweep()
	object:_replicatePosition(data.previousPositions[object].endPosition)
	object:_aim(data.previousPositions[object].endPosition)

	if flag == false then
		return
	end

	ControlModule:Disable()

	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	UserInputService.MouseIconEnabled = false

	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	local v4, v5

	if data.previousPositions[object] then
		v4 = data.previousPositions[object].x
		v5 = data.previousPositions[object].y
	else
		v4 = 0
		v5 = 0
	end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = { workspace.Ground, workspace.Cliff }
	raycastParams.FilterType = Enum.RaycastFilterType.Include

	local cframe = workspace.CurrentCamera.CFrame
	local v6 = { value = 0 }

	spr.target(v6, 0.9, 2, { value = 1 })

	local total = 0
	RunService:BindToRenderStep("GATLING_GUN_CAMERA", Enum.RenderPriority.Camera.Value, function(p)
		CameraController.RollValue = CameraController.springShove:update(p)

		local cameraOffset = object.Model.Weapon.Main:GetAttribute("CameraOffset") or Vector3.new()

		total += p

		local v7 = CFrame.Angles(0, v4, 0) * CFrame.Angles(v5, 0, 0)

		local v8 = v3:update(p)

		CurrentCamera.CFrame = cframe:Lerp(
			object.Model.PrimaryPart.CFrame * v7 * CFrame.new(v8) * CFrame.Angles(v8.Z, -v8.X, 0) * CFrame.new(Vector3.new(0, 1.6, 2.2)) * CFrame.new(cameraOffset) * CFrame.Angles(
				0,
				0,
				-math.rad(CameraController.RollValue.X / 5)
			),
			v6.value
		)

		local raycastResult = workspace:Raycast(
			CurrentCamera.CFrame.Position,
			CurrentCamera.CFrame.LookVector * 100,
			raycastParams
		)

		local _ = CurrentCamera.CFrame.Position + CurrentCamera.CFrame.LookVector * 100
		local v9

		if raycastResult then
			if raycastResult.Instance.Transparency == 1 then
				raycastParams:AddToFilter({ raycastResult.Instance })
			end

			v9 = raycastResult.Position
		else
			v9 = CurrentCamera.CFrame.Position + CurrentCamera.CFrame.LookVector * 100
		end

		CameraController.position = v9
		CameraController.result = raycastResult

		if v6.value > 0.98 then
			object:_aim(v9)
		end

		if total > 0.05 then
			total = 0
			object:_replicatePosition(v9)
		end

		data.previousPositions[object].endPosition = v9

		for _, v10 in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
			if v10.KeyCode == Enum.KeyCode.Thumbstick1 then
				local position = v10.Position

				if not (position.Magnitude > 0.1) then
					break
				end

				local v11 = math.exp(position.Magnitude)
				local cameraYInvertValue = UserSettings().GameSettings:GetCameraYInvertValue()
				local gamepadCameraSensitivity = UserSettings().GameSettings.GamepadCameraSensitivity

				v4 = (v4 - position.X * gamepadCameraSensitivity * p * v11) % 6.283185307179586

				v5 = math.clamp(
					v5 + position.Y * gamepadCameraSensitivity * p * cameraYInvertValue * v11,
					-0.6981317007977318,
					0.5235987755982988
				)
				break
			end
		end
	end)

	v2:Mark(UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if
			not gameProcessed
			and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
		then
			CameraController.springShove:shove((Vector3.new(input.Delta.X * 0.3, 0, 0)))

			v4 = (v4 - input.Delta.X * v.X) % 6.283185307179586
			v5 = math.clamp(v5 - input.Delta.Y * v.Y, -0.6981317007977318, 0.5235987755982988)

			CameraController.x = v4
			CameraController.y = v5
		end
	end))
end

return CameraController