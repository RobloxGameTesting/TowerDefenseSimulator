local VectorMap = {}
VectorMap.__index = VectorMap

function VectorMap.new(value: number?)
	return (setmetatable({
		_voxelSize = value or 50,
		_voxels = {}
	}, VectorMap))
end

function VectorMap:_debugDrawVoxel(vector3: Vector3)
	local part = Instance.new("Part")
	part.Name = tostring(vector3)
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 1, 1) * self._voxelSize
	part.Position = vector3 * self._voxelSize + Vector3.new(1, 1, 1) * (self._voxelSize / 2)
	part.Parent = workspace

	local selectionBox = Instance.new("SelectionBox")
	selectionBox.Color3 = Color3.new(0, 0, 1)
	selectionBox.Adornee = part
	selectionBox.Parent = part

	task.delay(1 / 30, part.Destroy, part)
end

function VectorMap:AddObject(vector3: Vector3, instance)
	local className = instance.ClassName

	local voxelSize = self._voxelSize
	local vector3_2 = Vector3.new(
		math.floor(vector3.X / voxelSize),
		math.floor(vector3.Y / voxelSize),
		(math.floor(vector3.Z / voxelSize))
	)

	local voxel = self._voxels[vector3_2]

	if voxel == nil then
		self._voxels[vector3_2] = {
			[className] = { instance }
		}
		return vector3_2
	end

	if voxel[className] == nil then
		voxel[className] = { instance }
		return vector3_2
	end

	table.insert(voxel[className], instance)

	return vector3_2
end

function VectorMap:RemoveObject(vector3: Vector3, instance)
	local voxel = self._voxels[vector3]

	if voxel == nil then
		return
	end

	local className = instance.ClassName

	if voxel[className] == nil then
		return
	end

	local v = voxel[className]

	for k, v2 in v do
		if v2 == instance then
			local count = #v
			v[k] = v[count]
			v[count] = nil
			break
		end
	end

	if #v == 0 then
		voxel[className] = nil

		if next(voxel) == nil then
			self._voxels[vector3] = nil
		end
	end
end

function VectorMap:GetVoxel(vector3: Vector3)
	return self._voxels[vector3]
end

function VectorMap:ForEachObjectInRegion(vector3: Vector3, vector3_2: Vector3, callback)
	local voxelSize = self._voxelSize

	local v = math.min(vector3_2.X, vector3.X)
	local v2 = math.min(vector3_2.Y, vector3.Y)
	local v3 = math.min(vector3_2.Z, vector3.Z)

	local v4 = math.max(vector3_2.X, vector3.X)
	local v5 = math.max(vector3_2.Y, vector3.Y)
	local v6 = math.max(vector3_2.Z, vector3.Z)

	for i = math.floor(v / voxelSize), math.floor(v4 / voxelSize) do
		for j = math.floor(v3 / voxelSize), math.floor(v6 / voxelSize) do
			for k = math.floor(v2 / voxelSize), math.floor(v5 / voxelSize) do
				local voxel = self._voxels[Vector3.new(i, k, j)]

				if not voxel then
					continue
				end

				for k2, v7 in voxel do
					for _, v8 in v7 do
						callback(k2, v8)
					end
				end
			end
		end
	end
end

function VectorMap:ForEachObjectInView(data, p: number, callback)
	local voxelSize = self._voxelSize
	local cframe = data.CFrame
	local position = cframe.Position
	local rightVector = cframe.RightVector
	local upVector = cframe.UpVector

	local v = p / 2
	local v2 = math.tan((math.rad((data.FieldOfView + 5) / 2))) * p
	local v3 = v2 * (data.ViewportSize.X / data.ViewportSize.Y)
	local v4 = cframe * CFrame.new(0, 0, -p)
	local v5 = v4 * Vector3.new(-v3, v2, 0)
	local v6 = v4 * Vector3.new(v3, v2, 0)
	local v7 = v4 * Vector3.new(-v3, -v2, 0)
	local v8 = v4 * Vector3.new(v3, -v2, 0)

	local inverse = (cframe * CFrame.new(0, 0, -v)):Inverse()

	local unit = upVector:Cross(v8 - position).Unit
	local unit2 = upVector:Cross(v7 - position).Unit
	local unit3 = rightVector:Cross(position - v6).Unit
	local unit4 = rightVector:Cross(position - v8).Unit

	local min = position:Min(v5):Min(v6):Min(v7):Min(v8)

	local max = position:Max(v5):Max(v6):Max(v7):Max(v8)

	local vector3 = Vector3.new(
		math.floor(min.X / voxelSize),
		math.floor(min.Y / voxelSize),
		(math.floor(min.Z / voxelSize))
	)

	local vector3_2 = Vector3.new(
		math.floor(max.X / voxelSize),
		math.floor(max.Y / voxelSize),
		(math.floor(max.Z / voxelSize))
	)

	local function isPointInView(vector3_3: Vector3): boolean
		local v9 = inverse * vector3_3

		if v3 < v9.X or v9.X < -v3 then
			return false
		end

		if not (v2 < v9.Y or v9.Y < -v2) and not (v < v9.Z or v9.Z < -v) then
			local v10 = vector3_3 - position

			return not (unit:Dot(v10) < 0 or unit2:Dot(v10) > 0 or unit3:Dot(v10) < 0 or unit4:Dot(v10) > 0)
		end

		return false
	end

	for i = vector3.X, vector3_2.X do
		local v9 = i * voxelSize
		local v10 = v9 + voxelSize
		local v11 = math.clamp(v4.X, v9, v10)

		for j = vector3.Y, vector3_2.Y do
			local v12 = j * voxelSize
			local v13 = v12 + voxelSize
			local v14 = math.clamp(v4.Y, v12, v13)

			for k = vector3.Z, vector3_2.Z do
				local v15 = k * voxelSize
				local v16 = v15 + voxelSize

				if isPointInView(Vector3.new(v11, v14, (math.clamp(v4.Z, v15, v16)))) then
					local v17 = vector3.Z - 1

					local v18 = vector3_2.Z
					local v19 = k

					while k <= v18 do
						local v20 = math.floor((k + v18) / 2)

						if isPointInView(Vector3.new(
							v11,
							v14,
							(math.clamp(v4.Z, v20 * voxelSize, v20 * voxelSize + voxelSize))
						)) then
							k = v20 + 1
							v17 = v20
						else
							v18 = v20 - 1
						end
					end

					for i2 = v19, v17 do
						local voxel = self._voxels[Vector3.new(i, j, i2)]

						if not voxel then
							continue
						end

						for k2, v20 in voxel do
							for _, v21 in v20 do
								callback(k2, v21)
							end
						end
					end

					break
				end
			end
		end
	end
end

function VectorMap:ClearAll()
	self._voxels = {}
end

return VectorMap