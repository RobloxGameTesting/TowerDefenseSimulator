local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local function projectCamera(renderCFrame: CFrame, position: Vector3, y: number, y2: number)
	local pointToObjectSpace = renderCFrame:PointToObjectSpace(position)
	local v = -pointToObjectSpace.Z

	if v <= 0.001 or y <= 0 or y2 <= 0 then
		return nil
	end

	local v2 = y / y2
	local v3 = v2 * pointToObjectSpace.X / v
	local v4 = v2 * pointToObjectSpace.Y / v
	local v5 = math.max(1, v2, math.abs(v3), (math.abs(v4)))

	return renderCFrame * CFrame.new(0, 0, 0, v2 / v5, 0, 0, 0, v2 / v5, 0, v3 / v5, v4 / v5, 1 / v5)
end

local function setup(instance)
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local root = instance:WaitForChild("Root")
	local exoViewportBillboardGui = root:WaitForChild("BillboardGui")
	local viewportFrame = exoViewportBillboardGui:WaitForChild("ViewportFrame")

	local currentCamera = viewportFrame.CurrentCamera or viewportFrame:WaitForChild("ViewportCamera")

	local worldModel = viewportFrame:FindFirstChild("WorldModel") or instance:WaitForChild("WorldModel")

	local rig = worldModel:WaitForChild("Rig")
	local humanoid = rig:WaitForChild("Humanoid")
	local animator = humanoid:WaitForChild("Animator")
	local animation = rig:WaitForChild("Animation")

	local face = rig:WaitForChild("Face")
	local faceParticles = instance:WaitForChild("FaceParticles")

	for _, emitter in faceParticles:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = true
		end
	end

	viewportFrame.CurrentCamera = currentCamera
	worldModel.Parent = viewportFrame

	exoViewportBillboardGui.Adornee = root
	exoViewportBillboardGui.ResetOnSpawn = false
	exoViewportBillboardGui.Parent = playerGui
	exoViewportBillboardGui.Name = "ExoViewportBillboardGui"

	humanoid.EvaluateStateMachine = false

	local v = false
	local destroyingConnection = instance.Destroying:Connect(function()
		v = true
		exoViewportBillboardGui:Destroy()
	end)

	local v2 = Animation.new({
		Track = animation,
		Target = animator,
		IgnorePriority = true,
		Entity = { TimeScaled = true },
		Properties = { Looped = true }
	})

	local function updateCamera() -- 2 equivalent calls inferred from this helper
		local currentCamera2 = workspace.CurrentCamera

		local cframe = currentCamera2
			and projectCamera(
				currentCamera2:GetRenderCFrame(),
				root.Position,
				currentCamera2.ViewportSize.Y,
				viewportFrame.AbsoluteSize.Y
			)

		if cframe then
			currentCamera.CFrame = cframe
			currentCamera.FieldOfView = currentCamera2.FieldOfView
		end
	end

	local function updateFaceParticles() -- 1 equivalent call inferred from this helper
		faceParticles.CFrame = face.CFrame
	end

	updateCamera() -- inferred equivalent call
	local renderSteppedConnection = RunService.RenderStepped:Connect(function()
		updateCamera() -- inferred equivalent call
		updateFaceParticles() -- inferred equivalent call
	end)

	local success, result = pcall(v2.Play, v2)

	if not success then
		warn(`ExoViewport: could not play animation: {result}`)
	end

	return function()
		renderSteppedConnection:Disconnect()
		destroyingConnection:Disconnect()

		if not v then
			v2:Stop(0)
			exoViewportBillboardGui.Parent = root
		end
	end
end

return setup