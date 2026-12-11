local PetModel = {}

local function connectedParts(folder, p)
	local v = {}

	for _, descendant in folder:GetDescendants() do
		if not (descendant:IsA("JointInstance") or descendant:IsA("WeldConstraint")) then
			continue
		end

		local part0 = descendant.Part0
		local part1 = descendant.Part1

		if not (part0 and part1 and part0:IsDescendantOf(folder) and part1:IsDescendantOf(folder)) then
			continue
		end

		v[part0] = v[part0] or {}
		v[part1] = v[part1] or {}
		table.insert(v[part0], part1)
		table.insert(v[part1], part0)
	end

	local result = { [p] = true }
	local v2 = { p }

	for _, v3 in v2 do
		for _, v4 in v[v3] or {} do
			if result[v4] then
				continue
			end

			result[v4] = true
			table.insert(v2, v4)
		end
	end

	return result
end

function PetModel.keepBaseUpgrade(instance)
	local upgrades = instance:FindFirstChild("Upgrades")

	if upgrades then
		for _, child in upgrades:GetChildren() do
			if child.Name ~= "0" then
				child:Destroy()
			end
		end
	end
end

function PetModel:isolateAssembly(primaryPart)
	assert(primaryPart:IsDescendantOf(self), "Pet root must belong to its model")
	local v = connectedParts(self, primaryPart)
	self.PrimaryPart = primaryPart

	for _, part in self:GetDescendants() do
		if not part:IsA("BasePart") or v[part] then
			continue
		end

		part:Destroy()
	end
end

function PetModel.prepareAircraft(instance)
	local weapon = instance:FindFirstChild("Weapon")
	local heli = weapon and weapon:FindFirstChild("Heli")
	local part

	if heli and heli:IsA("Model") then
		part = heli.PrimaryPart
	else
		part = instance:FindFirstChild("RootPart")
	end

	assert(part and part:IsA("BasePart"), "Pursuit pet requires an aircraft root")
	PetModel.keepBaseUpgrade(instance)
	PetModel.isolateAssembly(instance, part)

	local configuration = heli and heli:FindFirstChild("Configuration")
	local bones = configuration and configuration:FindFirstChild("Bones")
	local result = {}

	for _, childName in { "TopRotor", "TailRotor" } do
		local objectValue = bones and bones:FindFirstChild(childName)
		local value = objectValue and objectValue:IsA("ObjectValue") and objectValue.Value

		if value and value:IsA("Bone") and value:IsDescendantOf(part) then
			result[childName] = value
		end
	end

	local animations = instance:FindFirstChild("Animations")
	return animations and animations:FindFirstChild("Fly") and "Fly" or "Idle", result
end

function PetModel.prepareAnchors(folder, p)
	local v = connectedParts(folder, p)

	p.Anchored = true
	local result = {}

	for _, part in folder:GetDescendants() do
		if not (part:IsA("BasePart") and part ~= p) then
			continue
		end

		if v[part] then
			part.Anchored = false
		elseif part.Anchored then
			table.insert(result, {
				Part = part,
				Offset = p.CFrame:ToObjectSpace(part.CFrame)
			})
		end
	end

	return result
end

function PetModel.appendAnchors(items, cframe: CFrame, parts, list)
	for _, item in items do
		if not item.Part.Parent then
			continue
		end

		table.insert(parts, item.Part)
		table.insert(list, cframe * item.Offset)
	end
end

return PetModel