local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Workspace = game:GetService("Workspace")

local Terrain = Workspace.Terrain

local color = Color3.new(1, 0, 0)

local Draw = {}
Draw._defaultColor = color

function Draw.setColor(defaultColor)
	Draw._defaultColor = defaultColor
end

function Draw.resetColor()
	Draw._defaultColor = color
end

function Draw.setRandomColor()
	Draw.setColor(Color3.fromHSV(math.random(), 0.5 + 0.5 * math.random(), 1))
end

function Draw.ray(p, p2, p3, value, value2)
	assert(typeof(p) == "Ray", "Bad typeof(ray) for Ray")

	local color2 = p2 or Draw._defaultColor
	local parent = p3 or Draw.getDefaultParent()
	value = value or 0.2
	value2 = value2 or 0.2

	local v = p.Origin + p.Direction / 2

	local debugRay = Instance.new("Part")
	debugRay.Material = Enum.Material.ForceField
	debugRay.Anchored = true
	debugRay.Archivable = false
	debugRay.CanCollide = false
	debugRay.CastShadow = false
	debugRay.CFrame = CFrame.new(v, p.Origin + p.Direction) * CFrame.Angles(1.5707963267948966, 0, 0)
	debugRay.Color = color2
	debugRay.Name = "DebugRay"
	debugRay.Shape = Enum.PartType.Cylinder
	debugRay.Size = Vector3.new(value2, p.Direction.Magnitude, value2)
	debugRay.TopSurface = Enum.SurfaceType.Smooth
	debugRay.Transparency = 0.5

	local part = Instance.new("Part")
	part.Anchored = true
	part.Archivable = false
	part.CanCollide = false
	part.CastShadow = false
	part.CFrame = CFrame.new(p.Origin, p.Origin + p.Direction)
	part.Transparency = 1
	part.Size = Vector3.new(1, 1, 1)
	part.Parent = debugRay

	local lineHandleAdornment = Instance.new("LineHandleAdornment")
	lineHandleAdornment.Length = p.Direction.Magnitude
	lineHandleAdornment.Thickness = 5 * value2
	lineHandleAdornment.ZIndex = 3
	lineHandleAdornment.Color3 = color2
	lineHandleAdornment.AlwaysOnTop = true
	lineHandleAdornment.Transparency = 0
	lineHandleAdornment.Adornee = part
	lineHandleAdornment.Parent = part

	local specialMesh = Instance.new("SpecialMesh")
	specialMesh.Scale = Vector3.new(0, 1, 0) + Vector3.new(value, 0, value) / value2
	specialMesh.Parent = debugRay

	debugRay.Parent = parent

	return debugRay
end

function Draw.text(worldPosition, p, p2)
	if typeof(worldPosition) == "Vector3" then
		local debugTextAttachment = Instance.new("Attachment")
		debugTextAttachment.WorldPosition = worldPosition
		debugTextAttachment.Parent = Terrain
		debugTextAttachment.Name = "DebugTextAttachment"

		Draw._textOnAdornee(debugTextAttachment, p, p2)

		return debugTextAttachment
	end

	if typeof(worldPosition) == "Instance" then
		return Draw._textOnAdornee(worldPosition, p, p2)
	end

	error("Bad adornee")
end

function Draw._textOnAdornee(p, p2, p3)
	local debugBillboardGui = Instance.new("BillboardGui")
	debugBillboardGui.Name = "DebugBillboardGui"
	debugBillboardGui.SizeOffset = Vector2.new(0, 0.5)
	debugBillboardGui.ExtentsOffset = Vector3.new(0, 1, 0)
	debugBillboardGui.AlwaysOnTop = true
	debugBillboardGui.Adornee = p
	debugBillboardGui.StudsOffset = Vector3.new(0, 0, 0.01)

	local background = Instance.new("Frame")
	background.Name = "Background"
	background.Size = UDim2.new(1, 0, 1, 0)
	background.Position = UDim2.new(0.5, 0, 1, 0)
	background.AnchorPoint = Vector2.new(0.5, 1)
	background.BackgroundTransparency = 0.3
	background.BorderSizePixel = 0
	background.BackgroundColor3 = p3 or Draw._defaultColor
	background.Parent = debugBillboardGui

	local textLabel = Instance.new("TextLabel")
	textLabel.Text = tostring(p2)
	textLabel.TextScaled = true
	textLabel.TextSize = 32
	textLabel.BackgroundTransparency = 1
	textLabel.BorderSizePixel = 0
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.Parent = background

	if tonumber(p2) then
		textLabel.Font = Enum.Font.Code
	else
		textLabel.Font = Enum.Font.GothamSemibold
	end

	local textSize = TextService:GetTextSize(
		textLabel.Text,
		textLabel.TextSize,
		textLabel.Font,
		Vector2.new(1024, 1000000)
	)

	local v = textSize.y / textLabel.TextSize

	local v2 = textLabel.TextSize * 0.5
	local v3 = textSize.y + 2 * v2
	local v4 = textSize.x + 2 * v2
	local aspectRatio = v4 / v3

	local uiAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uiAspectRatioConstraint.AspectRatio = aspectRatio
	uiAspectRatioConstraint.Parent = background

	local uiPadding = Instance.new("UIPadding")
	uiPadding.PaddingBottom = UDim.new(v2 / v3, 0)
	uiPadding.PaddingTop = UDim.new(v2 / v3, 0)
	uiPadding.PaddingLeft = UDim.new(v2 / v4, 0)
	uiPadding.PaddingRight = UDim.new(v2 / v4, 0)
	uiPadding.Parent = background

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(v2 / v3 / 2, 0)
	uiCorner.Parent = background

	local v5 = v * 2 * 2 * 0.5

	debugBillboardGui.Size = UDim2.new(v5 * aspectRatio, 0, v5, 0)
	debugBillboardGui.Parent = p

	return debugBillboardGui
end

function Draw.point(position, p, p2, value)
	assert(typeof(position) == "Vector3", "Vector3 not")

	if typeof(position) == "CFrame" then
		position = position.p
	end

	local color2 = p or Draw._defaultColor
	local parent = p2 or Draw.getDefaultParent()
	value = value or 1

	local debugPoint = Instance.new("Part")
	debugPoint.Material = Enum.Material.ForceField
	debugPoint.Anchored = true
	debugPoint.Archivable = false
	debugPoint.BottomSurface = Enum.SurfaceType.Smooth
	debugPoint.CanCollide = false
	debugPoint.CastShadow = false
	debugPoint.CFrame = CFrame.new(position)
	debugPoint.Color = color2
	debugPoint.Name = "DebugPoint"
	debugPoint.Shape = Enum.PartType.Ball
	debugPoint.Size = Vector3.new(value, value, value)
	debugPoint.TopSurface = Enum.SurfaceType.Smooth
	debugPoint.Transparency = 0.5

	local sphereHandleAdornment = Instance.new("SphereHandleAdornment")
	sphereHandleAdornment.Archivable = false
	sphereHandleAdornment.Radius = value / 4
	sphereHandleAdornment.Color3 = color2
	sphereHandleAdornment.AlwaysOnTop = true
	sphereHandleAdornment.Adornee = debugPoint
	sphereHandleAdornment.ZIndex = 2
	sphereHandleAdornment.Parent = debugPoint

	debugPoint.Parent = parent

	return debugPoint
end

function Draw.cframe(data)
	local debugCFrame = Instance.new("Model")
	debugCFrame.Name = "DebugCFrame"

	local position = data.Position
	Draw.point(position, nil, debugCFrame, 0.1)

	local ray = Draw.ray(Ray.new(position, data.XVector), Color3.new(0.75, 0.25, 0.25), debugCFrame, 0.1)
	ray.Name = "XVector"

	local ray_2 = Draw.ray(Ray.new(position, data.YVector), Color3.new(0.25, 0.75, 0.25), debugCFrame, 0.1)
	ray_2.Name = "YVector"

	local ray_3 = Draw.ray(Ray.new(position, data.ZVector), Color3.new(0.25, 0.25, 0.75), debugCFrame, 0.1)
	ray_3.Name = "ZVector"

	debugCFrame.Parent = Draw.getDefaultParent()

	return debugCFrame
end

function Draw.box(cframe, size, p)
	assert(typeof(size) == "Vector3", "not Vector3")

	local color2 = p or Draw._defaultColor
	cframe = typeof(cframe) == "Vector3" and CFrame.new(cframe) or cframe

	local debugPart = Instance.new("Part")
	debugPart.Color = color2
	debugPart.Material = Enum.Material.ForceField
	debugPart.Name = "DebugPart"
	debugPart.Anchored = true
	debugPart.CanCollide = false
	debugPart.CastShadow = false
	debugPart.Archivable = false
	debugPart.BottomSurface = Enum.SurfaceType.Smooth
	debugPart.TopSurface = Enum.SurfaceType.Smooth
	debugPart.Transparency = 0.75
	debugPart.Size = size
	debugPart.CFrame = cframe

	local boxHandleAdornment = Instance.new("BoxHandleAdornment")
	boxHandleAdornment.Adornee = debugPart
	boxHandleAdornment.Size = size
	boxHandleAdornment.Color3 = color2
	boxHandleAdornment.AlwaysOnTop = true
	boxHandleAdornment.Transparency = 0.75
	boxHandleAdornment.ZIndex = 1
	boxHandleAdornment.Parent = debugPart

	debugPart.Parent = Draw.getDefaultParent()

	return debugPart
end

function Draw.region3(instance, p)
	return Draw.box(instance.CFrame, instance.Size, p)
end

function Draw.terrainCell(p, p2)
	local worldToCell = Terrain:WorldToCell(p)
	local cellCenterToWorld = Terrain:CellCenterToWorld(worldToCell.x, worldToCell.y, worldToCell.z)

	local debugTerrainCell = Draw.box(CFrame.new(cellCenterToWorld), Vector3.new(4, 4, 4), p2)
	debugTerrainCell.Name = "DebugTerrainCell"

	return debugTerrainCell
end

function Draw.line(p, p2, p3, p4, p5)
	return Draw.ray(Ray.new(p, p2 - p), p3, p4, nil, p5)
end

function Draw.vector(p, p2, p3, p4, p5)
	return Draw.ray(Ray.new(p, p2), p3, p4, p5)
end

function Draw.getDefaultParent()
	if RunService:IsRunning() then
		return RunService:IsServer() and Workspace or Workspace.CurrentCamera
	end

	return Workspace.CurrentCamera
end

return Draw