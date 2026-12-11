local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Packages = ReplicatedStorage.Packages
local Modules = ReplicatedStorage.Shared.Modules

local FractalitySpring = require(Packages.FractalitySpring)
local Maid = require(Modules.Maid)
local Promise = require(Packages.Promise)

local v = Enum.RenderPriority.Camera.Value + 2

local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

local PreviewCamera = {}
PreviewCamera.__index = PreviewCamera

local function applyStickDeadzone(vector2: Vector2) -- 1 equivalent call inferred from this helper
	local magnitude = vector2.Magnitude

	if magnitude <= 0.15 then
		return Vector2.zero
	end

	local v2 = math.clamp((magnitude - 0.15) / 0.85, 0, 1)
	return vector2.Unit * v2
end

local function applyTriggerDeadzone(z: number) -- 2 equivalent calls inferred from this helper
	return (math.clamp((z - 0.1) / 0.9, 0, 1))
end

local function getGamepadInput()
	if not UserInputService.GamepadEnabled then
		return Vector3.new(0, 0, 0)
	end

	local v2 = Vector3.new(0, 0, 0)

	for _, v3 in UserInputService:GetGamepadState(Enum.UserInputType.Gamepad1) do
		if v3.KeyCode == Enum.KeyCode.Thumbstick2 then
			local v4 = applyStickDeadzone(Vector2.new(v3.Position.X, v3.Position.Y)) -- inferred equivalent call
			v2 = Vector3.new(v4.X, v4.Y, v2.Z)
		elseif v3.KeyCode == Enum.KeyCode.ButtonR2 then
			v2 -= Vector3.new(0, 0, applyTriggerDeadzone(v3.Position.Z)) -- inferred equivalent call
		elseif v3.KeyCode == Enum.KeyCode.ButtonL2 then
			v2 += Vector3.new(0, 0, applyTriggerDeadzone(v3.Position.Z)) -- inferred equivalent call
		end
	end

	return v2
end

local function getCameraAnchor() -- 1 equivalent call inferred from this helper
	local lobby = workspace:FindFirstChild("Lobby")
	local cameraFolder = lobby and lobby:FindFirstChild("CameraFolder")
	local shopFocusCamera = cameraFolder and cameraFolder:FindFirstChild("ShopFocusCamera")

	if shopFocusCamera and shopFocusCamera:IsA("BasePart") then
		return shopFocusCamera
	end

	return nil
end

local function getModelBounds(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return nil, nil, nil
	end

	local boundingBox, v2 = instance:GetBoundingBox()
	return primaryPart.Position, boundingBox, v2
end

local function calculateInitialDistance(camera, position: Vector3, boundingBox: CFrame, vector3: Vector3)
	local viewportSize = camera.ViewportSize
	local v2 = math.min(
		0.3490658503988659,
		(math.atan(0.36397023426620234 * (not (viewportSize.X > 0 and viewportSize.Y > 0) and 1 or viewportSize.X / viewportSize.Y)))
	)
	local magnitude = (boundingBox.Position - position).Magnitude
	return math.clamp(vector3.Magnitude / 2 + magnitude, 2, 6) / math.sin(v2) * 1.1
end

local function getYaw(vector3: Vector3) -- 1 equivalent call inferred from this helper
	return (math.atan2(vector3.X, vector3.Z))
end

local function getOrbitAngles(p: number, goalPitch: number) -- 2 equivalent calls inferred from this helper
	return CFrame.Angles(0, p, 0) * CFrame.Angles(-goalPitch, 0, 0)
end

local function getOrbitCFrame(focus: Vector3, cframe: CFrame, p: number) -- 1 equivalent call inferred from this helper
	return CFrame.new(focus) * cframe * CFrame.new(0, 0, p)
end

function PreviewCamera.new()
	local v2 = CFrame.Angles(0, 0, 0) * CFrame.Angles(-0.17453292519943295, 0, 0)

	return (setmetatable({
		maid = Maid.new(),
		anglesSpring = FractalitySpring.new(1, 10, v2, v2),
		distanceSpring = FractalitySpring.new(1, 4, 6, 6),
		camera = nil,
		model = nil,
		focus = nil,
		enabled = false,
		destroyed = false,
		goalYaw = 0,
		goalPitch = 0.17453292519943295,
		cameraInput = Vector3.new(0, 0, 0),
		maxZoomDistance = 20,
		previousCameraType = nil,
		previousCameraSubject = nil,
		previousFieldOfView = nil,
		restoringFieldOfView = nil,
		fieldOfViewTween = nil,
		depthOfField = nil,
		createdDepthOfField = false,
		previousDepthOfField = nil
	}, PreviewCamera))
end

function PreviewCamera:_tweenFieldOfView(fieldOfView: number)
	local camera = self.camera

	if not camera then
		return
	end

	local fieldOfViewTween = self.fieldOfViewTween

	if fieldOfViewTween then
		fieldOfViewTween:Cancel()
	end

	local tween = TweenService:Create(camera, tweenInfo, { FieldOfView = fieldOfView })
	self.fieldOfViewTween = tween
	tween:Play()
end

function PreviewCamera:_setAnglesGoal(goalYaw: number, value: number)
	self.goalYaw = goalYaw
	self.goalPitch = math.clamp(value, -0.3490658503988659, 1.5707963267948966)
	self.anglesSpring:setGoal(getOrbitAngles(self.goalYaw, self.goalPitch)) -- inferred equivalent call
end

function PreviewCamera:_setDistanceGoal(value: number)
	self.distanceSpring:setGoal((math.clamp(value, 6, self.maxZoomDistance)))
end

function PreviewCamera:_orbit(vector2: Vector2)
	self.cameraInput += Vector3.new(-vector2.X * 0.006108652381980153, vector2.Y * 0.006108652381980153, 0)
end

function PreviewCamera:_zoom(p: number)
	self.cameraInput += Vector3.new(0, 0, p)
end

function PreviewCamera.GetZoomInScalar(p)
	local v2 = p.maxZoomDistance - 6

	if v2 <= 0 then
		return 1
	end

	return 1 - math.clamp((p.distanceSpring:getPosition() - 6) / v2, 0, 1)
end

function PreviewCamera:_enableDepthOfField()
	local shopFocusDepthOfField = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
	local createdDepthOfField

	if shopFocusDepthOfField then
		createdDepthOfField = false
	else
		shopFocusDepthOfField = Instance.new("DepthOfFieldEffect")
		shopFocusDepthOfField.Name = "ShopFocusDepthOfField"
		shopFocusDepthOfField.Parent = Lighting
		createdDepthOfField = true
	end

	self.depthOfField = shopFocusDepthOfField
	self.createdDepthOfField = createdDepthOfField
	self.previousDepthOfField = {
		Enabled = shopFocusDepthOfField.Enabled,
		FarIntensity = shopFocusDepthOfField.FarIntensity,
		FocusDistance = shopFocusDepthOfField.FocusDistance,
		InFocusRadius = shopFocusDepthOfField.InFocusRadius,
		NearIntensity = shopFocusDepthOfField.NearIntensity
	}

	shopFocusDepthOfField.Enabled = true
	shopFocusDepthOfField.FarIntensity = 1
	shopFocusDepthOfField.FocusDistance = self.distanceSpring:getPosition()
	shopFocusDepthOfField.InFocusRadius = 0
	shopFocusDepthOfField.NearIntensity = 0
end

function PreviewCamera:_disableDepthOfField()
	local depthOfField = self.depthOfField

	if not depthOfField then
		return
	end

	if self.createdDepthOfField then
		depthOfField:Destroy()
	else
		local previousDepthOfField = self.previousDepthOfField

		if previousDepthOfField then
			depthOfField.Enabled = previousDepthOfField.Enabled
			depthOfField.FarIntensity = previousDepthOfField.FarIntensity
			depthOfField.FocusDistance = previousDepthOfField.FocusDistance
			depthOfField.InFocusRadius = previousDepthOfField.InFocusRadius
			depthOfField.NearIntensity = previousDepthOfField.NearIntensity
		end
	end

	self.depthOfField = nil
	self.createdDepthOfField = false
	self.previousDepthOfField = nil
end

function PreviewCamera:_update(p: number)
	local cameraInput = self.cameraInput
	self.cameraInput = Vector3.new(0, 0, 0)

	local camera = self.camera
	local model = self.model
	local focus = self.focus

	if not (self.enabled and camera and model and focus) then
		return
	end

	local gamepadInput = getGamepadInput()
	local v2 = cameraInput + Vector3.new(
		-gamepadInput.X * 2.0943951023931953 * p,
		-gamepadInput.Y * 2.0943951023931953 * p,
		gamepadInput.Z * 12 * p
	)

	if v2.X ~= 0 or v2.Y ~= 0 then
		self:_setAnglesGoal(self.goalYaw + v2.X, self.goalPitch + v2.Y)
	end

	if v2.Z ~= 0 then
		self:_setDistanceGoal(self.distanceSpring:getGoal() + v2.Z)
	end

	local v3 = self.anglesSpring:step(p)
	local focusDistance = self.distanceSpring:step(p)
	camera.CFrame = getOrbitCFrame(focus, v3, focusDistance) -- inferred equivalent call

	if self.depthOfField then
		self.depthOfField.FocusDistance = focusDistance
	end
end

function PreviewCamera:_bindInput()
	local flag = false
	local v2 = nil
	local v3 = 1
	local v4 = false
	self.cameraInput = Vector3.new(0, 0, 0)

	self.maid:Mark(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			flag = true
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		end
	end))

	self.maid:Mark(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			flag = false
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	end))

	self.maid:Mark(UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseWheel then
			self:_zoom(-input.Position.Z * 1.5)
		elseif input.UserInputType == Enum.UserInputType.MouseMovement and flag then
			self:_orbit(Vector2.new(input.Delta.X, input.Delta.Y))
		end
	end))

	self.maid:Mark(UserInputService.TouchPan:Connect(function(list, _, _, p, p2)
		if p == Enum.UserInputState.End or p == Enum.UserInputState.Cancel then
			v2 = nil
			return
		end

		if p2 or v4 then
			return
		end

		local item = list[1]

		if p == Enum.UserInputState.Begin then
			v2 = item
		elseif p == Enum.UserInputState.Change and item then
			if v2 then
				self:_orbit(item - v2)
			end

			v2 = item
		end
	end))

	self.maid:Mark(UserInputService.TouchPinch:Connect(function(_, p, _, p2, p3)
		if p2 == Enum.UserInputState.End or p2 == Enum.UserInputState.Cancel then
			v4 = false
			v3 = 1
		else
			if p3 then
				return
			end

			if p2 == Enum.UserInputState.Begin then
				v4 = true
				v3 = p
				v2 = nil
			elseif p2 == Enum.UserInputState.Change then
				if v3 > 0 and p > 0 then
					local v5 = self.distanceSpring:getGoal() + self.cameraInput.Z
					self:_zoom(v5 * (v3 / p) - v5)
				end

				v3 = p
			end
		end
	end))

	local camera = self.camera

	if camera then
		self.maid:Mark(camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			local model = self.model

			if model then
				self:SetSubject(model, true)
			end
		end))
	end

	RunService:BindToRenderStep("ShopPreviewCamera", v, function(p)
		self:_update(p)
	end)
	self.maid:Mark(function()
		RunService:UnbindFromRenderStep("ShopPreviewCamera")
		self.cameraInput = Vector3.new(0, 0, 0)

		if flag then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	end)
end

function PreviewCamera:Enable()
	return Promise.new(function(callback, callback2)
		if self.destroyed then
			callback2("Cannot enable a destroyed PreviewCamera")
			return
		end

		local currentCamera = workspace.CurrentCamera

		if not currentCamera then
			callback2("CurrentCamera not found for ShopFocus")
			return
		end

		local cameraAnchor = getCameraAnchor() -- inferred equivalent call

		if not cameraAnchor then
			callback2("ShopFocusCamera not found in workspace.Lobby.CameraFolder")
			return
		end

		if not self.enabled then
			if self.restoringFieldOfView then
				local fieldOfViewTween = self.fieldOfViewTween

				if fieldOfViewTween then
					fieldOfViewTween:Cancel()
				end

				currentCamera.FieldOfView = self.restoringFieldOfView
				self.restoringFieldOfView = nil
			end

			self.camera = currentCamera
			self.previousCameraType = currentCamera.CameraType
			self.previousCameraSubject = currentCamera.CameraSubject
			self.previousFieldOfView = currentCamera.FieldOfView
			self.enabled = true
			self:_enableDepthOfField()
			self:_bindInput()
		end

		self.model = nil
		self.focus = nil
		currentCamera.CameraType = Enum.CameraType.Scriptable
		currentCamera.CFrame = cameraAnchor.CFrame
		self:_tweenFieldOfView(40)
		callback()
	end)
end

function PreviewCamera:SetSubject(model, flag: boolean?)
	if self.destroyed then
		return
	end

	local camera = self.camera

	if not camera then
		return
	end

	local primaryPart = model.PrimaryPart
	local boundingBox, v2, position

	if primaryPart then
		boundingBox, v2 = model:GetBoundingBox()
		position = primaryPart.Position
	end

	if not (position and boundingBox and v2) then
		return
	end

	local v3 = calculateInitialDistance(camera, position, boundingBox, v2)

	self.model = model
	self.focus = position

	if flag then
		local goal = self.distanceSpring:getGoal()
		self.maxZoomDistance = math.max(20, v3 * 1.5, goal)

		if goal < v3 then
			self:_setDistanceGoal(v3)
		end
	else
		local v4 = camera.CFrame.Position - position
		local v5 = v4.Magnitude

		if v5 < 0.001 then
			v4 = Vector3.new(0, 0, 6)
			v5 = 6
		end

		local yaw = getYaw(v4) -- inferred equivalent call
		local orbitAngles = getOrbitAngles(yaw, 0.17453292519943295) -- inferred equivalent call
		self.goalYaw = yaw
		self.goalPitch = 0.17453292519943295
		local v6 = math.max(v5, v3)
		self.maxZoomDistance = math.max(20, v3 * 1.5, v6)
		local v7 = math.max(v6, 6)
		self.anglesSpring:setPosition(orbitAngles)
		self.anglesSpring:setGoal(orbitAngles)
		self.distanceSpring:setPosition(v7)
		self.distanceSpring:setGoal(v7)
		self:_update(0)
	end
end

function PreviewCamera:ClearSubject()
	self.model = nil
	self.focus = nil
end

function PreviewCamera:Disable()
	return Promise.new(function(callback)
		if not self.enabled then
			callback()
			return
		end

		self.enabled = false
		self.model = nil
		self.focus = nil
		self.maid:Sweep()
		self:_disableDepthOfField()

		local camera = self.camera

		if camera then
			if self.previousCameraSubject then
				camera.CameraSubject = self.previousCameraSubject
			end

			camera.CameraType = self.previousCameraType or Enum.CameraType.Custom
			self.restoringFieldOfView = self.previousFieldOfView or 70
			self:_tweenFieldOfView(self.restoringFieldOfView)
		end

		self.previousCameraType = nil
		self.previousCameraSubject = nil
		self.previousFieldOfView = nil
		callback()
	end)
end

function PreviewCamera:Destroy()
	if self.destroyed then
		return
	end

	local camera = self.camera
	self:Disable()

	local restoringFieldOfView = self.restoringFieldOfView
	local fieldOfViewTween = self.fieldOfViewTween

	if fieldOfViewTween then
		fieldOfViewTween:Cancel()
		self.fieldOfViewTween = nil
	end

	if camera and restoringFieldOfView then
		camera.FieldOfView = restoringFieldOfView
	end

	self.maid:Sweep()
	self.camera = nil
	self.restoringFieldOfView = nil
	self.destroyed = true
end

return PreviewCamera