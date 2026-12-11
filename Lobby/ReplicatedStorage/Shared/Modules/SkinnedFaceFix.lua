local function defaultIsSkinned(p)
	return p.HasSkinnedMesh
end

local function hasBoneAncestor(bone, p): boolean
	while bone and bone ~= p do
		if bone:IsA("Bone") then
			return true
		end

		bone = bone.Parent
	end

	return false
end

local function nearestModel(parent) -- 1 equivalent call inferred from this helper
	return parent:FindFirstAncestorWhichIsA("Model")
end

local function findBoneLinkedFace(rigidConstraint, folder, isSkinned)
	local attachment0 = rigidConstraint.Attachment0
	local attachment1 = rigidConstraint.Attachment1

	if not (attachment0 and attachment1) then
		return nil
	end

	for _, v in {
		{ attachment0, attachment1 },
		{ attachment1, attachment0 }
	} do
		local v2 = v[1]
		local bone = v[2]
		local parent = v2.Parent

		if not (parent and parent:IsA("MeshPart") and string.sub(parent.Name, 1, 4) == "Face" and nearestModel(parent) == folder) then -- inferred equivalent call
			continue
		end

		if not bone:IsDescendantOf(folder) then
			continue
		end

		local v3

		while true do
			if not bone or bone == folder then
				v3 = false
				break
			end

			if bone:IsA("Bone") then
				v3 = true
				break
			end

			bone = bone.Parent
		end

		if v3 and isSkinned(parent) then
			return parent
		end
	end

	return nil
end

return {
	apply = function(folder, p)
		local isSkinned = p and p.isSkinned or defaultIsSkinned

		local boneLinkedFaceSet = {}
		local boneLinkedFaces = {}

		for _, rigidConstraint in folder:GetDescendants() do
			if not rigidConstraint:IsA("RigidConstraint") then
				continue
			end

			local boneLinkedFace = findBoneLinkedFace(rigidConstraint, folder, isSkinned)

			if not boneLinkedFace or boneLinkedFaceSet[boneLinkedFace] then
				continue
			end

			boneLinkedFaceSet[boneLinkedFace] = true
			table.insert(boneLinkedFaces, boneLinkedFace)
		end

		for _, v in boneLinkedFaces do
			local model = Instance.new("Model")
			model.Name = v.Name
			model.Parent = v.Parent
			v.Parent = model
		end

		return boneLinkedFaces
	end
}