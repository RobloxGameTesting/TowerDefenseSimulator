local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local HighlightArea = {}

local v = {}

local channel = Network.Channel("HighlightArea")

local Trash = workspace:WaitForChild("Trash")
local PointerArrow = ReplicatedStorage.Assets.Models.PointerArrow

local color = Color3.fromRGB(233, 218, 137)
local color2 = Color3.fromRGB(255, 248, 99)

local cframe = CFrame.Angles(-1.5707963267948966, 0, 0)

function HighlightArea.CreateAt(position: Vector3, value: number?, color3: Color3?, vector3: Vector3?)
	local color4 = color3 or Color3.fromRGB(255, 255, 255)
	local radius = value or 5

	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Transparency = 1
	part.Position = position
	part.Color = color4
	part.Size = Vector3.new(0, 0, 0)

	local gui = Instance.new("SurfaceGui")
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.Name = "GUI"
	gui.Face = Enum.NormalId.Top

	local base = Instance.new("Frame")
	base.Name = "Base"
	base.BackgroundTransparency = 1
	base.Size = UDim2.fromScale(0.95, 0.95)
	base.AnchorPoint = Vector2.new(0.5, 0.5)
	base.Position = UDim2.fromScale(0.5, 0.5)

	local uiStroke = Instance.new("UIStroke")
	uiStroke.Transparency = 1
	uiStroke.Color = color
	uiStroke.Thickness = 10
	uiStroke.Parent = base

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(1, 0)
	uiCorner.Parent = base

	base.Parent = gui

	local inside = Instance.new("Decal")
	inside.Name = "Inside"
	inside.Texture = "rbxassetid://16442967399"
	inside.Face = Enum.NormalId.Top
	inside.Transparency = 1
	inside.Color3 = color
	inside.Parent = part

	gui.Parent = part

	local clone = PointerArrow:Clone()
	clone.Transparency = 1
	clone.Color = color4
	clone.Size = Vector3.new(0, 0, 0)
	clone:SetAttribute("Offset", vector3 or Vector3.new(0, 0, 0))

	part.Parent = Trash
	clone.Parent = Trash

	local part2 = Instance.new("Part")
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanTouch = false
	part2.CanQuery = false
	part2.Transparency = 1
	part2.Size = Vector3.new(1, 1, 1)
	part2.Position = position
	part2.Parent = Trash

	local attachment = Instance.new("Attachment")
	attachment.Parent = part2

	local beam = Instance.new("Beam")
	beam.Name = "Beam"
	beam.Brightness = 2.5
	beam.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 30, 30)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 204, 76))
	})

	beam.FaceCamera = true
	beam.Segments = 1
	beam.Texture = "rbxassetid://12338397670"
	beam.TextureLength = 1.5
	beam.TextureMode = Enum.TextureMode.Static
	beam.TextureSpeed = 2
	beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0) })

	beam.Width0 = 2
	beam.Width1 = 2
	beam.Attachment1 = attachment
	beam.Parent = part2

	v[position] = {
		ringPart = part,
		arrow = clone,
		radius = radius,
		beam = beam,
		beamAnchor = part2,
		beamAttachment0 = nil
	}

	spr.target(clone, 0.5, 1, { Size = PointerArrow.Size, Transparency = 0.5 })

	spr.target(part, 1, 1, { Size = Vector3.new(radius, 0, radius) })

	spr.target(inside, 1, 1, { Transparency = 0.5 })

	spr.target(part.GUI.Base.UIStroke, 1, 3, { Transparency = 0 })

	local currentCamera = workspace.CurrentCamera
	local character = Players.LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if currentCamera and humanoidRootPart then
		local position2 = humanoidRootPart.Position
		local v2 = currentCamera.CFrame.Position - position2
		local magnitude = v2.Magnitude
		local y = v2.Y

		local v3 = (position - position2) * Vector3.new(1, 0, 1)

		if v3.Magnitude > 0.01 then
			local v4 = position2 - v3.Unit * magnitude + Vector3.new(0, y + 5, 0)
			local cframe2 = CFrame.lookAt(v4, position2)

			currentCamera.CameraType = Enum.CameraType.Scriptable
			local tween = TweenService:Create(
				currentCamera,
				TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
				{ CFrame = cframe2 }
			)

			tween:Play()
			tween.Completed:Once(function()
				currentCamera.CameraType = Enum.CameraType.Custom
			end)
		end
	end

	return function()
		HighlightArea.clear(position)
	end
end

function HighlightArea.clear(vector3: Vector3)
	local v2 = v[vector3]
	v[vector3] = nil

	if v2 then
		spr.target(v2.arrow, 1, 3, { Size = Vector3.new(0, 0, 0), Transparency = 1 })

		spr.target(v2.ringPart, 1, 3, { Size = Vector3.new(0, 0, 0) })

		spr.target(v2.ringPart.GUI.Base.UIStroke, 1, 3, { Transparency = 1 })

		spr.target(v2.ringPart.Inside, 1, 3, { Transparency = 1 })

		if v2.beamAttachment0 then
			v2.beamAttachment0:Destroy()
		end

		if v2.beamAnchor then
			v2.beamAnchor:Destroy()
		end

		spr.completed(v2.arrow, function()
			v2.arrow:Destroy()
		end)

		spr.completed(v2.ringPart, function()
			v2.ringPart:Destroy()
		end)
	end
end

function HighlightArea.clearAll()
	for k, _ in pairs(v) do
		HighlightArea.clear(k)
	end
end

RunService.Heartbeat:Connect(function()
	local currentCamera = workspace.CurrentCamera

	if not currentCamera then
		return
	end

	local position = currentCamera.CFrame.Position

	local now = tick()
	local v2 = math.sin(now)
	local v3 = (math.sin(now * 2) + 1) * 0.5

	local lerped = color:Lerp(color2, v3)
	local vector3 = Vector3.new(0, math.abs(v2) + 2, 0)

	local character = Players.LocalPlayer.Character
	local primaryPart = character and character.PrimaryPart

	for position2, v4 in pairs(v) do
		local ringPart = v4.ringPart
		local arrow = v4.arrow

		ringPart.CFrame = CFrame.new(position2) * CFrame.Angles(0, now, 0)

		ringPart.GUI.Base.UIStroke.Color = lerped
		ringPart.Inside.Color3 = lerped
		arrow.Color = lerped

		ringPart.GUI.Base.UIStroke.Thickness = v3 * 3 + 10

		local v5 = position2 + vector3
		local offset = arrow:GetAttribute("Offset")

		arrow.CFrame = CFrame.lookAt(v5, (Vector3.new(position.X, position2.Y, position.Z))) * cframe + offset

		if not (v4.beam and primaryPart and (not v4.beamAttachment0 or v4.beamAttachment0.Parent ~= primaryPart)) then
			continue
		end

		if v4.beamAttachment0 then
			v4.beamAttachment0:Destroy()
		end

		local attachment = Instance.new("Attachment")
		attachment.Parent = primaryPart
		v4.beam.Attachment0 = attachment
		v4.beamAttachment0 = attachment
	end
end)

channel:On("CreateAt", HighlightArea.CreateAt)
channel:On("Clear", HighlightArea.clear)
channel:On("ClearAll", HighlightArea.clearAll)

return HighlightArea