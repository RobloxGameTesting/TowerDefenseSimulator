local cframe = CFrame.Angles(0, 3.141592653589793, 0)

local LegIK = {}
LegIK.__index = LegIK

local function normalizeName(name: string) -- 1 equivalent call inferred from this helper
	return (string.lower(name):gsub("[^a-z]", ""))
end

local function findLegBone(folder, value: string)
	local v = string.lower(value)

	local v2 = {
		["def" .. v .. "upperleg"] = 1,
		[v .. "upperleg"] = 1,
		["def" .. v .. "leg"] = 2,
		[v .. "leg"] = 2
	}

	if value == "Left" or value == "Right" then
		local v3 = v:sub(1, 1)
		v2["defupperleg" .. v3] = 1
		v2["upperleg" .. v3] = 1
		v2["upleg" .. v3] = 1
		v2["defleg" .. v3] = 2
		v2["leg" .. v3] = 2
		v2[v3 .. "leg"] = 2
	end

	local v3 = 1e999
	local v4 = nil

	for _, descendant in folder:GetDescendants() do
		local v5 = v2[normalizeName(descendant.Name)] -- inferred equivalent call

		if not v5 then
			continue
		end

		if descendant:IsA("ObjectValue") and descendant.Parent.Name == "Bones" then
			local value2 = descendant.Value

			if value2 and value2:IsA("Bone") and value2:IsDescendantOf(folder) then
				return value2
			end
		elseif descendant:IsA("Bone") and (v5 < v3 or v5 == v3 and v4:IsDescendantOf(descendant)) then
			v4 = descendant
			v3 = v5
		end
	end

	return v4
end

function LegIK.new(instance, p: string, p2: number?)
	local primaryPart = instance.PrimaryPart or instance:FindFirstChild("HumanoidRootPart")

	if not (primaryPart and primaryPart:IsA("BasePart")) then
		return nil
	end

	local object = setmetatable({ _RootPart = primaryPart }, LegIK)

	local torso = instance:FindFirstChild("Torso")

	if torso and torso:IsA("BasePart") then
		local motor6D = torso:FindFirstChild(p .. " Hip")
			or torso:FindFirstChild(p .. " Leg")
			or primaryPart:FindFirstChild(p .. " Leg")
			or primaryPart:FindFirstChild(p .. " Hip")

		if motor6D and motor6D:IsA("Motor6D") and motor6D.Part0 and motor6D.Part1 then
			object._Hip = motor6D
			object._RestCFrame = motor6D.C0
			object._LegLength = motor6D.Part1.Size.Y
			return object
		end
	end

	local legBone = findLegBone(instance, p)

	if not legBone then
		return nil
	end

	object._Bone = legBone
	object._RestCFrame = legBone.Transform
	object._RestDirection = (legBone.WorldCFrame * legBone.Transform):VectorToObjectSpace(-primaryPart.CFrame.UpVector)

	object._LegLength = math.max(
		(p2 or primaryPart.Size.Y / 2) + primaryPart.CFrame:PointToObjectSpace(legBone.WorldPosition).Y,
		0.1
	)
	local foot = nil
	local v = nil

	for _, bone in legBone:GetDescendants() do
		if not bone:IsA("Bone") then
			continue
		end

		object._LegLength = math.max(object._LegLength, (bone.WorldPosition - legBone.WorldPosition).Magnitude)

		local y = primaryPart.CFrame:PointToObjectSpace(bone.TransformedWorldCFrame.Position).Y

		if not (not foot or y < v) then
			continue
		end

		v = y
		foot = bone
	end

	local parent = foot and foot.Parent

	if not parent or not parent:IsA("Bone") or parent.Parent ~= legBone then
		return object
	end

	local position = legBone.TransformedWorldCFrame.Position
	local position2 = parent.TransformedWorldCFrame.Position
	local magnitude = (position2 - position).Magnitude
	local magnitude2 = (foot.TransformedWorldCFrame.Position - position2).Magnitude

	if not (magnitude > 0.01 and magnitude2 > 0.01) then
		return object
	end

	object._Knee = parent
	object._Foot = foot
	object._KneeRest = parent.Transform
	object._FootRest = foot.Transform
	object._FootPose = primaryPart.CFrame:ToObjectSpace(foot.TransformedWorldCFrame)
	object._KneePole = primaryPart.CFrame:VectorToObjectSpace(position2 - position)
	object._UpperLength = magnitude
	object._LowerLength = magnitude2

	return object
end

local function turn(unit: Vector3, unit2: Vector3)
	local cross = unit:Cross(unit2)
	local v = math.acos((math.clamp(unit:Dot(unit2), -1, 1)))

	if cross.Magnitude >= 0.00001 then
		return CFrame.fromAxisAngle(cross.Unit, v)
	end

	if v < 0.00001 then
		return CFrame.identity
	end

	local v2 = unit:Cross(Vector3.new(1, 0, 0))

	if v2.Magnitude < 0.00001 then
		v2 = unit:Cross(Vector3.new(0, 1, 0))
	end

	return CFrame.fromAxisAngle(v2.Unit, v)
end

local function aim(cframe2: CFrame, cframe3: CFrame, p, vector3: Vector3) -- 2 equivalent calls inferred from this helper
	local unit = (cframe2 * cframe3):VectorToWorldSpace(p.CFrame.Position).Unit
	return cframe2.Rotation:Inverse() * turn(unit, vector3.Unit) * cframe2.Rotation * cframe3
end

function LegIK:GetHipCFrame()
	if self._Hip then
		return self._Hip.Part0.CFrame * self._RestCFrame
	end

	local bone = self._Bone
	local parent = bone.Parent
	local v

	if parent:IsA("Bone") then
		v = parent.TransformedWorldCFrame
	else
		v = parent.CFrame
	end

	return v * bone.CFrame
end

function LegIK:GetLegLength()
	return self._LegLength
end

function LegIK:GetFootTarget(vector3: Vector3, p: number, p2: number)
	local v = self:GetHipCFrame().Position - self._RootPart.CFrame.UpVector * math.max(p2, self._LegLength + 0.01)
	return (CFrame.lookAt(v, v + vector3) * CFrame.Angles(-p, 0, 0) * CFrame.new(0, 0, -self._LegLength)).Position
end

function LegIK:GetFootRest()
	local footPose = self._FootPose
	return footPose and (self._RootPart.CFrame * footPose).Position
end

function LegIK:Reach(vector3: Vector3)
	local bone = self._Bone
	local knee = self._Knee
	local foot = self._Foot

	if not (bone and knee and foot) then
		self:Solve(vector3)
		return
	end

	local upperLength = self._UpperLength
	local lowerLength = self._LowerLength
	local hipCFrame = self:GetHipCFrame()
	local v = vector3 - hipCFrame.Position

	if v.Magnitude < 0.00001 then
		return
	end

	self._Reached = true
	local unit = v.Unit

	local v2 = math.clamp(v.Magnitude, math.abs(upperLength - lowerLength) + 0.001, upperLength + lowerLength - 0.001)

	local vector = self._RootPart.CFrame:VectorToWorldSpace(self._KneePole)
	local v3 = vector - unit * vector:Dot(unit)

	if v3.Magnitude < 0.00001 then
		local lookVector = self._RootPart.CFrame.LookVector
		v3 = lookVector - unit * lookVector:Dot(unit)
	end

	local v4 = math.clamp(
		(upperLength * upperLength + v2 * v2 - lowerLength * lowerLength) / (upperLength * 2 * v2),
		-1,
		1
	)

	local v5 = unit * (upperLength * v4) + v3.Unit * (upperLength * math.sqrt(1 - v4 * v4))

	bone.Transform = aim(hipCFrame, self._RestCFrame, knee, v5) -- inferred equivalent call
	knee.Transform = aim(bone.TransformedWorldCFrame * knee.CFrame, self._KneeRest, foot, unit * v2 - v5) -- inferred equivalent call

	foot.Transform = (knee.TransformedWorldCFrame * foot.CFrame).Rotation:Inverse() * (self._RootPart.CFrame * self._FootPose).Rotation
end

function LegIK:Reset(p: number)
	local v = math.clamp(p * 10, 0, 1)

	if self._Hip then
		self._Hip.C0 = self._Hip.C0:Lerp(self._RestCFrame, v)
	elseif self._Bone then
		self._Bone.Transform = self._Bone.Transform:Lerp(self._RestCFrame, v)

		if self._Reached then
			local knee = self._Knee
			local foot = self._Foot
			knee.Transform = knee.Transform:Lerp(self._KneeRest, v)
			foot.Transform = foot.Transform:Lerp(self._FootRest, v)
		end
	end
end

function LegIK:Solve(vector3: Vector3)
	if self._Hip then
		local objectSpace = self._Hip.Part0.CFrame:ToObjectSpace(self._RootPart.CFrame)
		local pointToObjectSpace = (self._RootPart.CFrame * self._RestCFrame):PointToObjectSpace(vector3)
		local v = math.atan2(pointToObjectSpace.Z, pointToObjectSpace.Y)
		local v2 = math.atan2(pointToObjectSpace.X, pointToObjectSpace.Y)
		self._Hip.C0 = self._RestCFrame * CFrame.Angles(v, 0, v2) * cframe * objectSpace.Rotation:Inverse()
	else
		local hipCFrame = self:GetHipCFrame()
		local v = vector3 - hipCFrame.Position

		if v.Magnitude < 0.00001 then
			return
		end

		local vector = (hipCFrame * self._RestCFrame):VectorToWorldSpace(self._RestDirection)
		local unit = v.Unit
		local v2 = math.acos((math.clamp(vector:Dot(unit), -1, 1)))
		local v3 = vector:Cross(unit)

		if v3.Magnitude < 0.00001 then
			if v2 < 0.00001 then
				self._Bone.Transform = self._RestCFrame
				return
			end

			v3 = vector:Cross(self._RootPart.CFrame.RightVector)

			if v3.Magnitude < 0.00001 then
				v3 = vector:Cross(self._RootPart.CFrame.LookVector)
			end
		end

		local cframe2 = CFrame.fromAxisAngle(v3.Unit, v2)

		self._Bone.Transform = hipCFrame.Rotation:Inverse() * cframe2 * hipCFrame.Rotation * self._RestCFrame
	end
end

function LegIK:Destroy()
	self:Reset(1)
end

return LegIK