local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local InstancePool = require(ReplicatedStorage.Shared.Modules.InstancePool)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)

local RangeRing = {}
RangeRing.__index = RangeRing

RangeRing.DefaultLineSize = Vector3.new(0.8, 0, 0.1)
RangeRing.DefaultLineOffset = 1

local v = {}
local v2 = 0
local v3 = {}
local v4 = {}
local v5 = nil

local function countLinesOnCircumference(radius: number, x: number, lineOffset: number) -- 2 equivalent calls inferred from this helper
	local v6 = 6.283185307179586 * radius

	if x <= 0 or lineOffset < 0 then
		return 0
	end

	return (math.floor(v6 / (x + lineOffset)))
end

local function configureWorldPart(p) -- 4 equivalent calls inferred from this helper
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
end

local function createCirclePart()
	local rangeCircle = Instance.new("Part")
	rangeCircle.Name = "RangeCircle"
	rangeCircle.Transparency = 0.85
	rangeCircle.Material = Enum.Material.Neon
	configureWorldPart(rangeCircle) -- inferred equivalent call
	local mesh = Instance.new("SpecialMesh")
	mesh.Name = "Mesh"
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = "rbxassetid://3746001467"
	mesh.Parent = rangeCircle

	return rangeCircle
end

local function createLinePart() -- 1 equivalent call inferred from this helper
	local rangeLine = Instance.new("Part")
	rangeLine.Name = "RangeLine"
	rangeLine.Transparency = 0
	configureWorldPart(rangeLine) -- inferred equivalent call
	local mesh = Instance.new("SpecialMesh")
	mesh.Name = "Mesh"
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = "rbxassetid://17118103950"
	mesh.Parent = rangeLine

	return rangeLine
end

local v6 = InstancePool.new(createCirclePart())
local v7 = InstancePool.new(createLinePart()) -- inferred equivalent call

local function getWorldPartsParent() -- 1 equivalent call inferred from this helper
	return workspace.CurrentCamera or workspace
end

local function setPartSize(instance, vector3: Vector3) -- 4 equivalent calls inferred from this helper
	instance.Size = vector3

	local mesh = instance:FindFirstChild("Mesh")

	if mesh and mesh:IsA("SpecialMesh") then
		mesh.Scale = vector3
	end
end

local function acquireCirclePart(range) -- 1 equivalent call inferred from this helper
	local circlePart = v6:Get()
	configureWorldPart(circlePart) -- inferred equivalent call
	circlePart.Parent = range
	return circlePart
end

local function acquireLinePart(lineContainer) -- 1 equivalent call inferred from this helper
	local linePart = v7:Get()
	configureWorldPart(linePart) -- inferred equivalent call
	linePart.Parent = lineContainer
	return linePart
end

local function releaseCirclePart(circle) -- 1 equivalent call inferred from this helper
	if not circle then
		return
	end

	v6:Return(circle)
	circle.Parent = nil
end

local function releaseLinePart(p) -- 2 equivalent calls inferred from this helper
	if not p then
		return
	end

	v7:Return(p)
	p.Parent = nil
end

local function applyFillState(object) -- 1 equivalent call inferred from this helper
	object.circle.Transparency = object.disableFill and 1 or object.fillTransparency
end

local function applyColorState(state) -- 2 equivalent calls inferred from this helper
	state.circle.Color = state.color
	state.highlight.FillColor = state.color
	state.highlight.OutlineColor = state.color

	for _, line in state.lines do
		line.Color = state.color
	end

	state.lastColor = state.color
end

local function syncLineCount(state, p: number, lineSize: Vector3)
	local lines = state.lines

	while #lines < p do
		local linePart = acquireLinePart(state.lineContainer) -- inferred equivalent call
		linePart.Color = state.color
		linePart.Transparency = state.lineTransparency
		setPartSize(linePart, lineSize) -- inferred equivalent call
		table.insert(lines, linePart)
		state.dirty = true
	end

	while p < #lines do
		releaseLinePart(table.remove(lines)) -- inferred equivalent call

		state.dirty = true
	end

	if state.lineSize ~= lineSize then
		for _, line in lines do
			setPartSize(line, lineSize) -- inferred equivalent call
		end

		state.lineSize = lineSize
	end
end

local function updateRangeRings()
	if v2 == 0 then
		return
	end

	table.clear(v3)
	table.clear(v4)
	local v8 = 1

	for k in v do
		local current = k.parentRef.current

		if not current then
			continue
		end

		local radius = k.radius
		local lastBaseCFrame = current.CFrame * CFrame.new(k.offset)
		local dirty = k.dirty or k.lastBaseCFrame ~= lastBaseCFrame or k.lastRadius ~= radius

		if k.lastColor ~= k.color then
			applyColorState(k) -- inferred equivalent call
		end

		if not dirty then
			continue
		end

		local vector3 = Vector3.new(radius * 2, 0, radius * 2)
		setPartSize(k.circle, vector3) -- inferred equivalent call

		v3[v8] = k.circle
		v4[v8] = lastBaseCFrame
		v8 += 1

		local v9 = #k.lines

		for k2, line in k.lines do
			local v10 = 6.283185307179586 / v9 * k2
			local v11 = lastBaseCFrame * CFrame.Angles(0, v10, 0) * CFrame.new(0, 0, -radius)

			v3[v8] = line
			v4[v8] = v11
			v8 += 1
		end

		k.lastBaseCFrame = lastBaseCFrame
		k.lastRadius = radius
		k.dirty = false
	end

	if v8 > 1 then
		workspace:BulkMoveTo(v3, v4, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local function startRangeRingUpdater() -- 1 equivalent call inferred from this helper
	if v5 then
		return
	end

	v5 = Scheduler.add("SegmentedRangeRingParts", RunService.RenderStepped, updateRangeRings)
end

local function stopRangeRingUpdater()
	if v2 > 0 or not v5 then
		return
	end

	v5()
	v5 = nil
end

function RangeRing:SetRadius(radius: number)
	if self.destroyed then
		return
	end

	self.radius = radius
	syncLineCount(self, countLinesOnCircumference(radius, self.lineSize.X, self.lineOffset), self.lineSize) -- inferred equivalent call

	self.dirty = true
end

function RangeRing:SetColor(color: Color3)
	if self.destroyed then
		return
	end

	self.color = color
end

function RangeRing:Destroy()
	if self.destroyed then
		return
	end

	self.destroyed = true

	if v[self] then
		v[self] = nil
		v2 -= 1
	end

	releaseCirclePart(self.circle) -- inferred equivalent call

	for _, line in self.lines do
		releaseLinePart(line) -- inferred equivalent call
	end

	table.clear(self.lines)
	self.container:Destroy()

	if not (v2 > 0) then
		if not v5 then
			return
		end

		v5()
		v5 = nil
	end
end

function RangeRing.new(data)
	local lineSize = data.LineSize or Vector3.new(0.8, 0, 0.1)
	local lineOffset = data.LineOffset or 1
	local color = data.Color
	local radius = data.Radius
	local disableFill = data.DisableFill == true
	local fillTransparency = data.FillTransparency or 0.85
	local lineTransparency = data.LineTransparency or 0

	local range = Instance.new("Model")
	range.Name = "Range"
	range.Parent = getWorldPartsParent() -- inferred equivalent call

	local lines = Instance.new("Model")
	lines.Name = "Lines"
	lines.Parent = range

	local highlight = Instance.new("Highlight")
	highlight.OutlineColor = color
	highlight.FillColor = color
	highlight.OutlineTransparency = 1
	highlight.FillTransparency = 0.6
	highlight.Parent = lines

	local v8 = {
		circle = acquireCirclePart(range), -- inferred equivalent call
		color = color,
		container = range,
		disableFill = disableFill,
		dirty = true,
		destroyed = false,
		fillTransparency = fillTransparency,
		highlight = highlight,
		lastBaseCFrame = nil,
		lastColor = nil,
		lastRadius = nil,
		lineTransparency = lineTransparency,
		lineContainer = lines,
		lineOffset = lineOffset,
		lineSize = lineSize,
		lines = {},
		offset = data.Offset or Vector3.new(0, 0, 0),
		parentRef = data.ParentRef,
		radius = radius
	}
	local object = setmetatable(v8, RangeRing)

	v[object] = true
	v2 += 1
	startRangeRingUpdater() -- inferred equivalent call
	applyFillState(object) -- inferred equivalent call
	applyColorState(object) -- inferred equivalent call
	setPartSize(object.circle, Vector3.new(radius * 2, 0, radius * 2)) -- inferred equivalent call
	syncLineCount(object, countLinesOnCircumference(radius, lineSize.X, lineOffset), lineSize) -- inferred equivalent call

	return object
end

return RangeRing