local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local v = { HeightOffset = true, Pivot = true }

local v2 = { "ParticleEmitter", "Trail", "Beam" }

local function isVFX(descendant): boolean -- 2 equivalent calls inferred from this helper
	return table.find(v2, descendant.ClassName) ~= nil
end

local function containsVFX(folder): boolean -- 1 equivalent call inferred from this helper
	for _, descendant in folder:GetDescendants() do
		if isVFX(descendant) then -- inferred equivalent call
			return true
		end
	end

	return false
end

local function mapBonesToParts(folder)
	local result = {}
	local create = Create("Folder", { Name = "BoneTree" })

	result[folder] = create

	for _, bone in folder:GetDescendants() do
		if not bone:IsA("Bone") or result[bone] then
			continue
		end

		local parent = result[bone.Parent]

		if not parent or parent:FindFirstChild(bone.Name) then
			continue
		end

		local parent2 = Create("Part", {
			Name = bone.Name,
			Size = Vector3.new(0.25, 0.25, 0.25),
			Locked = true,
			CanCollide = false,
			CanTouch = false,
			CanQuery = false,
			CastShadow = false,
			Transparency = 1,
			Color = Color3.new(1, 0, 0),
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Ball,
			Anchored = false,
			(Create("Attachment", { Name = "_BoneAttachment", CFrame = CFrame.identity }))
		})

		Create("RigidConstraint", {
			Name = "_BoneConstraint",
			Attachment0 = parent2._BoneAttachment,
			Attachment1 = bone,
			Parent = parent2
		})

		result[bone] = parent2
		parent2.Parent = parent
	end

	return create, result
end

local function getParentWorldCF(p) -- 2 equivalent calls inferred from this helper
	if p.Parent and p.Parent:IsA("Bone") then
		return p.Parent.WorldCFrame
	end

	return p.Parent.CFrame
end

local function FaceWorldPosition_LocalCFrame(p, vector3: Vector3, vector3_2: Vector3?, cframe: CFrame?)
	local v3 = cframe or CFrame.identity
	local parentWorldCF = getParentWorldCF(p) -- inferred equivalent call
	local pointToObjectSpace = parentWorldCF:PointToObjectSpace(vector3)
	local position = p.CFrame.Position

	if (pointToObjectSpace - position).Magnitude < 1e-6 then
		return
	end

	local unit = parentWorldCF:VectorToObjectSpace(vector3_2 or Vector3.new(0, 1, 0)).Unit
	return CFrame.lookAt(position, pointToObjectSpace, unit) * v3
end

local function FaceWorldPosition_LockAxis(p, vector3: Vector3, vector3_2: Vector3, cframe: CFrame?)
	local v3 = cframe or CFrame.identity
	local parentWorldCF = getParentWorldCF(p) -- inferred equivalent call
	local position = p.CFrame.Position
	local pointToObjectSpace = parentWorldCF:PointToObjectSpace(vector3)

	local unit = vector3_2.Unit
	local vector = pointToObjectSpace - position

	if vector.Magnitude < 1e-6 then
		return
	end

	local v4 = vector - unit * vector:Dot(unit)

	if v4.Magnitude < 1e-6 then
		return
	end

	local unit2 = v4.Unit

	return CFrame.lookAt(position, position + unit2, unit) * v3
end

return {
	mapBonesToParts = mapBonesToParts,
	mapBoneVFXToParts = function(p, flag: boolean?)
		local v3, v4 = mapBonesToParts(p)
		local set = {}
		set[v3] = true

		for parent, parent2 in v4 do
			local flag2 = false

			for _, clone in parent:GetChildren() do
				if v[clone.Name] or clone:IsA("Bone") then
					continue
				end

				if not isVFX(clone) then -- inferred equivalent call
					if not clone:IsA("Attachment") or clone:IsA("Attachment") and not containsVFX(clone) then -- inferred equivalent call
						continue
					end
				end

				if clone.Parent == p then
					continue
				end

				if not flag then
					clone = clone:Clone()
				end

				clone.Parent = parent2

				if clone:IsA("Beam") or clone:IsA("Trail") then
					if clone.Attachment0 and clone.Attachment0.Parent == parent then
						if flag then
							clone.Attachment0.Parent = parent2
						else
							local clone2 = clone.Attachment0:Clone()
							clone2.Parent = parent2
							clone.Attachment0 = clone2
						end
					end

					if clone.Attachment1 and clone.Attachment1.Parent == parent then
						if flag then
							clone.Attachment1.Parent = parent2
						else
							local clone2 = clone.Attachment1:Clone()
							clone2.Parent = parent2
							clone.Attachment1 = clone2
						end
					end
				end

				flag2 = true
			end

			if not flag2 then
				continue
			end

			repeat
				set[parent] = true
				parent = parent.Parent
			until not parent
		end

		for k, v5 in v4 do
			if set[k] or v5 == v3 then
				continue
			end

			v5:Destroy()
		end

		return v3
	end,
	faceWorldPositionLocal = FaceWorldPosition_LocalCFrame,
	faceWorldPositionLockAxis = FaceWorldPosition_LockAxis
}