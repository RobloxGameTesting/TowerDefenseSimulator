require(script.Parent.Types)
local Rig = {}

function Rig.Index(folder, p)
	local v = { Joints = {}, Parents = {}, Diagnostics = {} }
	local primaryPart = folder.PrimaryPart

	if not primaryPart then
		table.insert(v.Diagnostics, {
			Severity = "Error",
			Code = "MissingPrimaryPart",
			Message = `Rig {folder:GetFullName()} has no PrimaryPart`
		})

		return v
	end

	local v2 = {}
	local v3 = p == "Moon34000"
	local v4 = v3 and primaryPart:FindFirstChildOfClass("Bone") ~= nil
	local function add(p2, descendant) -- 4 equivalent calls inferred from this helper
		local v5 = v2[p2]

		if not v5 then
			v5 = {}
			v2[p2] = v5
		end

		table.insert(v5, descendant)
	end

	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("Bone") and descendant.Parent then
			add(descendant.Parent, descendant) -- inferred equivalent call
		elseif descendant:IsA("Motor6D") and descendant.Part0 and descendant.Part1 then
			if v3 then
				if
					not v4
					and not descendant.Name:find("_GeoMotor6D", 1, true)
					and descendant.Part0.Parent
					and descendant.Part1.Parent
				then
					add(descendant.Part0, descendant) -- inferred equivalent call
				end
			elseif descendant.Active then
				add(descendant.Part0, descendant) -- inferred equivalent call
				add(descendant.Part1, descendant) -- inferred equivalent call
			end
		end
	end

	local partSet = {}
	local v5 = {}
	local set = {}
	local function visit(part, p2, p3: string)
		if v5[part] or partSet[part] then
			table.insert(v.Diagnostics, {
				Severity = "Error",
				Code = "CyclicRig",
				Message = `Rig {folder:GetFullName()} has a cycle or multiple parents at {part.Name}`
			})

			return
		end

		v5[part] = true
		partSet[part] = true

		for _, instance in v2[part] or {} do
			local part2

			if instance:IsA("Bone") then
				part2 = instance
			elseif v3 or instance.Part0 == part then
				part2 = instance.Part1
			else
				part2 = instance.Part0
			end

			if not (part2 and part2 ~= p2) then
				continue
			end

			local v6

			if p3 == "" then
				v6 = part2.Name
			else
				v6 = `{p3}.{part2.Name}`
			end

			if v.Joints[v6] or set[v6] then
				v.Joints[v6] = nil
				set[v6] = true
				table.insert(v.Diagnostics, {
					Severity = "Error",
					Code = "AmbiguousJointPath",
					Message = `Rig {folder:GetFullName()} contains duplicate joint path {v6}`
				})
			else
				v.Joints[v6] = instance
			end

			if instance:IsA("Motor6D") and part:IsA("BasePart") and part2:IsA("BasePart") then
				v.Parents[part2] = { Parent = part, Joint = instance }
			end

			visit(part2, part, v6)
		end

		v5[part] = nil
	end
	visit(primaryPart, nil, "")
	return v
end

function Rig.WorldPose(p, p2)
	local identity = CFrame.identity
	local v = p
	local set = {}

	while p2[v] do
		if set[v] then
			return p.CFrame
		end

		set[v] = true
		local v2 = p2[v]
		local joint = v2.Joint
		local cframe = joint.C0 * joint.Transform * joint.C1:Inverse()

		if joint.Part1 == v2.Parent then
			cframe = cframe:Inverse()
		end

		identity = cframe * identity
		v = v2.Parent
	end

	return v.CFrame * identity
end

return Rig