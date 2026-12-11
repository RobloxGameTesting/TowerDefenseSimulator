local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local InstancePool = require(ReplicatedStorage.Shared.Modules.InstancePool)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)

local DJRangeRing = {}
DJRangeRing.__index = DJRangeRing

local Hz60 = Enum.StepFrequency.Hz60

local v = {}
local v2 = {}

local function configureWorldPart(p) -- 3 equivalent calls inferred from this helper
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
end

local function createVisualizerPart() -- 1 equivalent call inferred from this helper
	local visualizerBar = Instance.new("Part")
	visualizerBar.Name = "VisualizerBar"
	visualizerBar.Material = Enum.Material.Neon
	visualizerBar.Transparency = 0
	visualizerBar.Size = Vector3.new(0.5, 0.001, 0.05)
	configureWorldPart(visualizerBar) -- inferred equivalent call
	return visualizerBar
end

local function createFillCirclePart()
	local djRangeFill = Instance.new("Part")
	djRangeFill.Name = "DJRangeFill"
	djRangeFill.Material = Enum.Material.Neon
	djRangeFill.Transparency = 0.85
	djRangeFill.Size = Vector3.new(0.001, 0, 0.001)
	configureWorldPart(djRangeFill) -- inferred equivalent call
	local mesh = Instance.new("SpecialMesh")
	mesh.Name = "Mesh"
	mesh.MeshType = Enum.MeshType.FileMesh
	mesh.MeshId = "rbxassetid://3746001467"
	mesh.Scale = djRangeFill.Size
	mesh.Parent = djRangeFill

	return djRangeFill
end

local v3 = InstancePool.new(createVisualizerPart()) -- inferred equivalent call

local function getWorldPartsParent() -- 1 equivalent call inferred from this helper
	return workspace.CurrentCamera or workspace
end

local function setPartSize(fillCircle, desiredFillSize: Vector3) -- 1 equivalent call inferred from this helper
	fillCircle.Size = desiredFillSize

	local mesh = fillCircle:FindFirstChild("Mesh")

	if mesh and mesh:IsA("SpecialMesh") then
		mesh.Scale = desiredFillSize
	end
end

local function acquireVisualizerPart(container) -- 1 equivalent call inferred from this helper
	local visualizerPart = v3:Get()
	configureWorldPart(visualizerPart) -- inferred equivalent call
	visualizerPart.Parent = container
	return visualizerPart
end

local function releaseVisualizerPart(p) -- 2 equivalent calls inferred from this helper
	if not p then
		return
	end

	v3:Return(p)
	p.Parent = nil
end

local function lerp(p: number, p2: number, p3: number) -- 2 equivalent calls inferred from this helper
	return p2 * p3 + p * (1 - p3)
end

local function getMappedBins(audioAnalyzer, audioPlayer, p: number)
	local spectrum = audioAnalyzer:GetSpectrum()

	if spectrum and #spectrum ~= 0 then
		local result = {}

		for i = 1, p do
			local v4 = math.pow(#spectrum, i / p)
			local v5 = math.max(1, (math.floor(v4)))
			local v6 = math.min(#spectrum, (math.ceil(v4)))
			local v7 = v4 - math.floor(v4)
			result[i] = math.pow(math.clamp(math.sqrt(lerp(spectrum[v5], spectrum[v6], v7)) * 2, 0, 10), 2 / 3) + math.sin(i * 1 + audioPlayer.TimePosition) * 0.05 -- inferred equivalent call
		end

		return result
	else
		local result = {}

		for i = 1, p do
			result[i] = 0
		end

		return result
	end
end

local function syncVisualizerPartCount(object, maxBars: number)
	while #object.parts < maxBars do
		local visualizerPart = acquireVisualizerPart(object.container) -- inferred equivalent call
		table.insert(object.parts, visualizerPart)
	end

	while maxBars < #object.parts do
		releaseVisualizerPart(table.remove(object.parts)) -- inferred equivalent call
	end
end

local function updateTrackColor(state, p: number) -- 1 equivalent call inferred from this helper
	local v4 = state.trackColors[state.track:getValue()]

	if not v4 then
		return
	end

	v4 = state.lastColor ~= nil and state.lastColor:lerp(v4, p * 5) or v4

	state.lastColor = v4
	state.pendingRangeColor = v4

	return v4
end

local function getThrottledAudioBins(state, p: number, p2: number)
	state.audioAnalyzerDt += p

	if not state.audioBins or state.audioAnalyzerDt >= 1 / 15 then
		state.audioAnalyzerDt %= 1 / 15

		if state.audioAnalyzer and state.audioPlayer then
			state.audioBins = getMappedBins(state.audioAnalyzer, state.audioPlayer, p2)
		else
			state.audioBins = {}
		end
	end

	return state.audioBins
end

local function stepVisualizer(state, pendingStepDt: number)
	local v4 = updateTrackColor(state, pendingStepDt) -- inferred equivalent call
	local current = state.rangeRef.current

	if not current then
		return
	end

	local desiredFillColor = v4 or state.rangeColor:getValue()
	local v5 = state.range:getValue() * state.rangeAnimation:getValue()
	local cframe = current.CFrame

	state.desiredFillColor = desiredFillColor
	state.desiredFillCFrame = cframe
	state.desiredFillSize = Vector3.new(v5 * 2, 0, v5 * 2)
	state.needsApply = true

	local maxBars = state.maxBars

	if maxBars <= 0 then
		return
	end

	local throttledAudioBins = getThrottledAudioBins(state, pendingStepDt, math.ceil(maxBars / 2))
	local v6 = 6.283185307179586 / maxBars
	state.angleOffset = (state.angleOffset + 6.283185307179586 * pendingStepDt * 0.025) % 6.283185307179586

	local lerped = desiredFillColor:lerp(Color3.new(), 0.7)
	local lerped2 = desiredFillColor:lerp(Color3.new(1, 1, 1), 0.25)

	for i = 1, maxBars do
		local v7

		if (maxBars + 1) / 2 < i then
			v7 = maxBars - i + 1
		else
			v7 = i
		end

		local throttledAudioBin = throttledAudioBins[v7]
		local v8 = throttledAudioBin and throttledAudioBin * 1.5 or 0

		local v9 = 3 * v8
		local v10 = lerp(state.heights[i] or 0, v9, pendingStepDt * 10) -- inferred equivalent call
		local v11 = math.max(v10, 0.001)
		state.heights[i] = v10

		local color = state.colors[i]
		local v12 = lerped:lerp(lerped2, (math.clamp(v8, 0, 1)))
		v12 = color and color:lerp(v12, pendingStepDt * 10) or v12
		state.colors[i] = v12

		local v13 = (i - 1) * v6 + state.angleOffset

		local v14 = cframe * CFrame.Angles(0, v13, 0) * CFrame.new(0, v10 / 2, v5)

		state.desiredHeights[i] = v11
		state.desiredColors[i] = v12
		state.desiredCFrames[i] = v14
	end
end

local function applyVisualizer(object)
	if object.destroyed then
		return
	end

	local pendingStepDt = object.pendingStepDt

	if pendingStepDt and pendingStepDt > 0 then
		object.pendingStepDt = 0
		stepVisualizer(object, pendingStepDt)
	end

	if object.pendingRangeColor then
		object.setRangeColor(object.pendingRangeColor)
		object.highlight.OutlineColor = object.pendingRangeColor
		object.pendingRangeColor = nil
	end

	if not object.needsApply then
		return
	end

	table.clear(v)
	table.clear(v2)

	local v4 = 1

	if object.fillCircle and object.desiredFillSize and object.desiredFillCFrame then
		setPartSize(object.fillCircle, object.desiredFillSize) -- inferred equivalent call
		object.fillCircle.Color = object.desiredFillColor

		v[v4] = object.fillCircle
		v2[v4] = object.desiredFillCFrame
		v4 += 1
	end

	for k, part in object.parts do
		local desiredHeight = object.desiredHeights[k]
		local desiredColor = object.desiredColors[k]
		local desiredCFrame = object.desiredCFrames[k]

		if not (desiredHeight and desiredColor and desiredCFrame) then
			continue
		end

		part.Size = Vector3.new(0.5, desiredHeight, 0.05)
		part.Color = desiredColor

		v[v4] = part
		v2[v4] = desiredCFrame
		v4 += 1
	end

	if v4 > 1 then
		workspace:BulkMoveTo(v, v2, Enum.BulkMoveMode.FireCFrameChanged)
	end

	object.needsApply = false
end

local function queueVisualizerStep(object, p: number) -- 1 equivalent call inferred from this helper
	if object.destroyed then
		return
	end

	object.pendingStepDt = (object.pendingStepDt or 0) + p
end

function DJRangeRing:Destroy()
	if self.destroyed then
		return
	end

	self.destroyed = true
	self.simulationDisconnect()
	self.renderDisconnect()

	for _, part in self.parts do
		releaseVisualizerPart(part) -- inferred equivalent call
	end

	table.clear(self.parts)
	table.clear(self.heights)
	table.clear(self.colors)
	table.clear(self.desiredHeights)
	table.clear(self.desiredColors)
	table.clear(self.desiredCFrames)
	self.container:Destroy()
end

function DJRangeRing.new(data)
	local v4 = data.TrackColors[data.Track:getValue()] or data.RangeColor:getValue()

	local visualizers = Instance.new("Model")
	visualizers.Name = "Visualizers"
	visualizers.Parent = getWorldPartsParent() -- inferred equivalent call

	local highlight = Instance.new("Highlight")
	highlight.FillTransparency = 1
	highlight.OutlineColor = v4
	highlight.OutlineTransparency = 0.5
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = visualizers

	local fillCirclePart = createFillCirclePart()
	fillCirclePart.Color = v4
	fillCirclePart.Parent = visualizers

	local audioPlayer = data.Model.PrimaryPart and data.Model.PrimaryPart:FindFirstChild("AudioPlayer")
	local audioAnalyzer

	if audioPlayer then
		audioAnalyzer = audioPlayer:FindFirstChild("AudioAnalyzer") or nil
	end

	local object = setmetatable({
		angleOffset = 0,
		audioAnalyzerDt = 1 / 15,
		audioAnalyzer = audioAnalyzer,
		audioBins = nil,
		audioPlayer = audioPlayer,
		colors = {},
		container = visualizers,
		desiredCFrames = {},
		desiredColors = {},
		desiredFillCFrame = nil,
		desiredFillColor = v4,
		desiredFillSize = nil,
		desiredHeights = {},
		destroyed = false,
		fillCircle = fillCirclePart,
		heights = {},
		highlight = highlight,
		lastColor = v4,
		maxBars = data.MaxBars,
		needsApply = false,
		pendingRangeColor = nil,
		pendingStepDt = 0,
		parts = {},
		range = data.Range,
		rangeAnimation = data.RangeAnimation,
		rangeColor = data.RangeColor,
		rangeRef = data.RangeRef,
		renderDisconnect = nil,
		setRangeColor = data.SetRangeColor,
		simulationDisconnect = nil,
		track = data.Track,
		trackColors = data.TrackColors
	}, DJRangeRing)

	syncVisualizerPartCount(object, data.MaxBars)

	object.simulationDisconnect = Scheduler.bindToSimulationDynamic("DJRangeVisualizer", function(p)
		queueVisualizerStep(object, p) -- inferred equivalent call
	end, Hz60)

	object.renderDisconnect = Scheduler.addDynamic("DJRangeVisualizerRender", RunService.Heartbeat, function()
		applyVisualizer(object)
	end)

	return object
end

return DJRangeRing