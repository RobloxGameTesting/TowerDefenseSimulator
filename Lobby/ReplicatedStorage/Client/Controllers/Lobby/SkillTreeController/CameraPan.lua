--!native
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Charm = require(ReplicatedStorage.Packages.Charm)
local BhristtSpring = require(ReplicatedStorage.Shared.Modules.BhristtSpring)

local WorldCursor = require(ReplicatedStorage.Client.Controllers.Lobby.SkillTreeController.WorldCursor)

local CurrentCamera = workspace.CurrentCamera
local atom = Charm.atom
local untracked = Charm.untracked

local v = { MinX = -20, MaxX = 20, MinZ = -20, MaxZ = 10 }

local v2 = false
local v3 = false
local v4 = nil

local v5 = BhristtSpring.new(1, 100, 1000)
local v6 = BhristtSpring.new(1, 100, 1000)

local v7 = 0
local v8 = 0

local CameraPan = {
	Enabled = false,
	Connections = {},
	Atoms = {
		CameraZoomOffset = atom(150),
		LastDragTick = atom(tick()),
		DownInputTick = atom(tick()),
		UpInputTick = atom(tick())
	},
	CurrentCFrame = CFrame.new(),
	Constants = { CAM_BOUNDS = v, MIN_ZOOM = 100, MAX_ZOOM = 200, STARTING_ZOOM = 150 }
}

function CameraPan:Enable()
	if self.Enabled then
		return
	end

	self.Enabled = true
	self.CurrentCFrame = CurrentCamera.CFrame
	local v9 = Vector2.zero

	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	CurrentCamera.CFrame = CFrame.new(0, -1000, 0) * CFrame.Angles(-1.5707963267948966, 0, 0)
	v7 = 0
	v8 = 0
	self.Atoms.CameraZoomOffset(150)

	TweenService:Create(CurrentCamera, TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		FieldOfView = 10
	}):Play()

	local function enableDragging(vector2: Vector2) -- 2 equivalent calls inferred from this helper
		v4 = Vector2.new(vector2.X, vector2.Y)

		self.Atoms.LastDragTick(tick())
		self.Atoms.DownInputTick(tick())
	end

	local function disableDragging() -- 2 equivalent calls inferred from this helper
		v4 = nil

		if not WorldCursor.OverridenByUI then
			WorldCursor:ResumeInput()
		end

		self.Atoms.UpInputTick(tick())
	end

	local function processInputMovement(position)
		if typeof(position) == "Vector3" then
			position = Vector2.new(position.X, position.Y)
		end

		local v10 = position - v4
		v4 = position

		local v11 = 25 + 15 * ((untracked(self.Atoms.CameraZoomOffset) - 100) / 100)

		if UserInputService.TouchEnabled then
			v11 *= 3
		end

		v5:AddVelocity(-v10.X * v11)
		v6:AddVelocity(-v10.Y * v11)
	end

	self.Connections.InputBegan = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseButton2
			or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			enableDragging(input.Position) -- inferred equivalent call
		end
	end)

	self.Connections.InputEnded = UserInputService.InputEnded:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton2
			or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			disableDragging() -- inferred equivalent call
		end
	end)

	self.Connections.InputChanged = UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.Thumbstick2 then
			v9 = input.Position
		end

		if gameProcessed then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseWheel then
			self.Atoms.CameraZoomOffset((math.clamp(
				untracked(self.Atoms.CameraZoomOffset) - input.Position.Z * 10,
				100,
				200
			)))
		elseif input.UserInputType == Enum.UserInputType.MouseMovement then
			local vector2 = Vector2.new(input.Position.X, input.Position.Y)

			if v4 then
				local v10 = tick() - untracked(self.Atoms.LastDragTick)

				v2 = (v4 - vector2).Magnitude >= 1 or v10 > 2
			end

			if v2 and v4 then
				processInputMovement(input.Position)
			end
		end
	end)

	self.Connections.TouchPan = UserInputService.TouchPan:Connect(function(list, _, _, p, p2)
		if p2 then
			return
		end

		if p == Enum.UserInputState.Begin then
			local item = list[1]

			if item then
				enableDragging(item) -- inferred equivalent call
			end
		elseif p == Enum.UserInputState.End then
			disableDragging() -- inferred equivalent call
		end
	end)

	local v10 = 0
	self.Connections.TouchPinch = UserInputService.TouchPinch:Connect(function(_, p, _, p2, p3)
		if p3 then
			return
		end

		if p2 == Enum.UserInputState.Change and v10 ~= p then
			local v11 = (1 - p) * 10
			self.Atoms.CameraZoomOffset((math.clamp(untracked(self.Atoms.CameraZoomOffset) + v11, 100, 200)))

			v10 = p
		elseif p2 == Enum.UserInputState.Begin then
			v3 = true
			WorldCursor:PauseInput()
		elseif p2 == Enum.UserInputState.End then
			v3 = false
			WorldCursor:ResumeInput()
		end
	end)

	self.Connections.TouchMoved = UserInputService.TouchMoved:Connect(function(p, p2)
		if p2 or v3 then
			return
		end

		if v4 then
			processInputMovement(p.Position)
		end
	end)

	self.Connections.RenderStepped = RunService.RenderStepped:Connect(function(dt)
		if math.abs(v9.X) > 0.1 or math.abs(v9.Y) > 0.1 then
			v5:AddVelocity(v9.X * 75)
			v6:AddVelocity(-v9.Y * 75)
		end

		v7 += v5.Offset * dt
		v8 += v6.Offset * dt

		v7 = math.clamp(v7, v.MinX, v.MaxX)
		v8 = math.clamp(v8, v.MinZ, v.MaxZ)

		local v11 = -1000 + untracked(self.Atoms.CameraZoomOffset)
		CurrentCamera.CFrame = CFrame.new(v7, v11, v8) * CFrame.Angles(-1.5707963267948966, 0, 0)
	end)
end

function CameraPan:Disable()
	if not self.Enabled then
		return
	end

	self.Enabled = false

	TweenService:Create(CurrentCamera, TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		FieldOfView = 70
	}):Play()

	for _, connection in self.Connections do
		connection:Disconnect()
	end

	CurrentCamera.CameraType = Enum.CameraType.Custom
	CurrentCamera.CFrame = self.CurrentCFrame
end

return CameraPan