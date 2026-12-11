local AssetService = game:GetService("AssetService")

require(script.Parent.StrikeField)

local StrikeGeometry = {}
StrikeGeometry.__index = StrikeGeometry

local function addQuad(editableMesh, p: number, p2: number, p3: number, p4: number, flag: boolean)
	if flag then
		editableMesh:AddTriangle(p, p3, p2)
		editableMesh:AddTriangle(p, p4, p3)
	else
		editableMesh:AddTriangle(p, p2, p3)
		editableMesh:AddTriangle(p, p3, p4)
	end
end

local function sphereMesh(flag: boolean)
	local editableMesh = AssetService:CreateEditableMesh({})
	local v = {}

	for i = 0, 24 do
		local v2 = 3.141592653589793 * i / 24
		local v3 = {}

		for j = 0, 47 do
			local v4 = 6.283185307179586 * j / 48
			v3[j] = editableMesh:AddVertex(Vector3.new(
				math.sin(v2) * math.cos(v4),
				math.cos(v2),
				math.sin(v2) * math.sin(v4)
			) * 0.5)
		end

		v[i] = v3
	end

	for i = 0, 23 do
		for j = 0, 47 do
			local v2 = (j + 1) % 48
			addQuad(editableMesh, v[i][j], v[i][v2], v[i + 1][v2], v[i + 1][j], flag)
		end
	end

	return editableMesh
end

local function cylinderMesh(flag: boolean)
	local editableMesh = AssetService:CreateEditableMesh({})
	local v = {}
	local v2 = {}

	for i = 0, 47 do
		local v3 = 6.283185307179586 * i / 48
		local v4 = math.cos(v3) * 0.5
		local v5 = math.sin(v3) * 0.5
		v[i] = editableMesh:AddVertex((Vector3.new(v4, 0.5, v5)))
		v2[i] = editableMesh:AddVertex((Vector3.new(v4, -0.5, v5)))
	end

	for i = 0, 47 do
		local v3 = (i + 1) % 48
		addQuad(editableMesh, v[i], v[v3], v2[v3], v2[i], flag)
	end

	return editableMesh
end

local function meshPart(callback, flag: boolean, shape, name: string)
	local success, result = pcall(function()
		return AssetService:CreateMeshPartAsync(Content.fromObject(callback(flag)), {
			CollisionFidelity = Enum.CollisionFidelity.Box
		})
	end)

	if success then
		result.Name = name
		return result
	end

	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	return part
end

local function setup(p, orbitalStrikeBeam) -- 4 equivalent calls inferred from this helper
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Parent = orbitalStrikeBeam
end

function StrikeGeometry.new(parent)
	local orbitalStrikeBeam = Instance.new("Model")
	orbitalStrikeBeam.Name = "OrbitalStrikeBeam"

	local highlight = Instance.new("Highlight")
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Adornee = orbitalStrikeBeam
	highlight.Parent = orbitalStrikeBeam

	local sphereMesh2 = sphereMesh
	local ball = Enum.PartType.Ball
	local v = false
	local success, result = pcall(function()
		return AssetService:CreateMeshPartAsync(Content.fromObject(sphereMesh2(v)), {
			CollisionFidelity = Enum.CollisionFidelity.Box
		})
	end)

	if success then
		result.Name = "ShellOuter"
	else
		result = Instance.new("Part")
		result.Name = "ShellOuter"
		result.Shape = ball
	end

	local sphereMesh3 = sphereMesh
	local ball2 = Enum.PartType.Ball
	local v2 = true
	local success2, result2 = pcall(function()
		return AssetService:CreateMeshPartAsync(Content.fromObject(sphereMesh3(v2)), {
			CollisionFidelity = Enum.CollisionFidelity.Box
		})
	end)

	if success2 then
		result2.Name = "ShellInner"
	else
		result2 = Instance.new("Part")
		result2.Name = "ShellInner"
		result2.Shape = ball2
	end

	local cylinderMesh2 = cylinderMesh
	local block = Enum.PartType.Block
	local v3 = false
	local success3, result3 = pcall(function()
		return AssetService:CreateMeshPartAsync(Content.fromObject(cylinderMesh2(v3)), {
			CollisionFidelity = Enum.CollisionFidelity.Box
		})
	end)

	if success3 then
		result3.Name = "ColumnOuter"
	else
		result3 = Instance.new("Part")
		result3.Name = "ColumnOuter"
		result3.Shape = block
	end

	local cylinderMesh3 = cylinderMesh
	local block2 = Enum.PartType.Block
	local v4 = true
	local success4, result4 = pcall(function()
		return AssetService:CreateMeshPartAsync(Content.fromObject(cylinderMesh3(v4)), {
			CollisionFidelity = Enum.CollisionFidelity.Box
		})
	end)

	if success4 then
		result4.Name = "ColumnInner"
	else
		result4 = Instance.new("Part")
		result4.Name = "ColumnInner"
		result4.Shape = block2
	end

	local self = setmetatable({
		model = orbitalStrikeBeam,
		highlight = highlight,
		parent = parent,
		outer = result,
		inner = result2,
		columnOuter = result3,
		columnInner = result4,
		spheres = {},
		beams = {}
	}, StrikeGeometry)

	for _, v5 in { self.outer, self.inner, self.columnOuter, self.columnInner } do
		setup(v5, orbitalStrikeBeam) -- inferred equivalent call
	end

	for i = 1, 6 do
		local part = Instance.new("Part")
		part.Name = `Orb{i}`
		part.Shape = Enum.PartType.Ball
		setup(part, orbitalStrikeBeam) -- inferred equivalent call
		self.spheres[i] = part

		local part2 = Instance.new("Part")
		part2.Name = `Beam{i}`
		part2.Shape = Enum.PartType.Cylinder
		setup(part2, orbitalStrikeBeam) -- inferred equivalent call
		local part3 = Instance.new("Part")
		part3.Name = `Beam{i}Top`
		part3.Shape = Enum.PartType.Ball
		setup(part3, orbitalStrikeBeam) -- inferred equivalent call
		local clone = part3:Clone()
		clone.Name = `Beam{i}Bottom`
		clone.Parent = orbitalStrikeBeam
		self.beams[i] = { body = part2, top = part3, bottom = clone }
	end

	self:hide()
	return self
end

local cframe = CFrame.new(0, -100000, 0)

function StrikeGeometry:hide()
	if self.model.Parent then
		self.model.Parent = nil
	end
end

function StrikeGeometry.destroy(p)
	p.model:Destroy()
end

local function place(p, cframe2: CFrame, vector3: Vector3, fill: Color3, transparency: number) -- 1 equivalent call inferred from this helper
	p.Size = Vector3.new(math.max(vector3.X, 0.001), math.max(vector3.Y, 0.001), (math.max(vector3.Z, 0.001)))
	p.CFrame = cframe2
	p.Color = fill
	p.Transparency = transparency
end

function StrikeGeometry:update(data, vector3: Vector3, p: number, p2: number, p3: number)
	if not data.visible or p3 <= 0 then
		self:hide()
		return
	end

	local v = 1 - data.alpha * p3
	local highlight = self.highlight
	highlight.FillColor = data.fill
	highlight.OutlineColor = data.rim
	highlight.FillTransparency = v
	highlight.OutlineTransparency = v

	local v2 = vector3 * p
	local function show(p4, cframe2: CFrame, vector3_2: Vector3) -- 8 equivalent calls inferred from this helper
		place(p4, cframe2, vector3_2, data.fill, v) -- inferred equivalent call
	end
	local function stash(p4) -- 8 equivalent calls inferred from this helper
		p4.CFrame = cframe
		p4.Transparency = 1
	end

	if data.outerRadius then
		show(self.outer, CFrame.new(v2), Vector3.new(1, 1, 1) * data.outerRadius * 2 * p) -- inferred equivalent call
	else
		stash(self.outer) -- inferred equivalent call
	end

	if data.innerRadius then
		show(self.inner, CFrame.new(v2), Vector3.new(1, 1, 1) * data.innerRadius * 2 * p) -- inferred equivalent call
	else
		stash(self.inner) -- inferred equivalent call
	end

	if data.column then
		local v3 = math.min(p2 * 2 * p, 2048)
		local vector3_2 = Vector3.new(data.column * 2 * p, v3, data.column * 2 * p)
		show(self.columnOuter, CFrame.new(v2), vector3_2) -- inferred equivalent call
		show(self.columnInner, CFrame.new(v2), vector3_2) -- inferred equivalent call
	else
		stash(self.columnOuter) -- inferred equivalent call
		stash(self.columnInner) -- inferred equivalent call
	end

	for i = 1, 6 do
		local sphere = data.spheres[i]

		if sphere then
			show( -- inferred equivalent call
				self.spheres[i],
				CFrame.new(v2 + Vector3.new(sphere.x, 0, sphere.z) * p),
				Vector3.new(1, 1, 1) * sphere.radius * 2 * p
			)
		else
			stash(self.spheres[i]) -- inferred equivalent call
		end

		local beam = data.beams[i]
		local beam2 = self.beams[i]

		if beam then
			local v3 = v2.X + beam.x * p
			local v4 = v2.Z + beam.z * p
			local v5 = v2.Y + beam.bottom * p
			local v6 = math.min(v2.Y + beam.top * p, v5 + 2040)
			local v7 = beam.radius * 2 * p

			show( -- inferred equivalent call
				beam2.body,
				CFrame.new(v3, (v6 + v5) / 2, v4) * CFrame.Angles(0, 0, 1.5707963267948966),
				Vector3.new(v6 - v5, v7, v7)
			)

			show(beam2.top, CFrame.new(v3, v6, v4), Vector3.new(1, 1, 1) * v7) -- inferred equivalent call
			show(beam2.bottom, CFrame.new(v3, v5, v4), Vector3.new(1, 1, 1) * v7) -- inferred equivalent call
		else
			stash(beam2.body) -- inferred equivalent call
			stash(beam2.top) -- inferred equivalent call
			stash(beam2.bottom) -- inferred equivalent call
		end
	end

	if self.model.Parent ~= self.parent then
		self.model.Parent = self.parent
	end
end

return StrikeGeometry