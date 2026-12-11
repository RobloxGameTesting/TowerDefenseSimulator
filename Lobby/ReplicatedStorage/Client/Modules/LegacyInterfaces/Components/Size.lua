local function ParseDescendants(part, p, ...)
	local children = part:GetChildren()
	local v = { ... }

	for i = 1, #children do
		local part2 = children[i]

		if part2:IsA("BasePart") then
			if p.Part then
				p.Part[#p.Part + 1] = part2
			else
				p.Part = { part2 }
			end
		else
			for j = 1, #v do
				local v2 = v[j]

				if part2.ClassName ~= v2 then
					continue
				end

				if p[v2] then
					p[v2][#p[v2] + 1] = part2
				else
					p[v2] = { part2 }
				end
			end
		end

		ParseDescendants(part2, p, ...)
	end

	return p
end

local function Resize(part, p)
	local parseDescendants = ParseDescendants(
		part,
		{},
		"SpecialMesh",
		"Weld",
		"WeldConstraint",
		"Motor6D",
		"Attachment"
	)

	local v = p - 1
	local position = nil

	if part.ClassName == "Model" then
		if typeof(part.PrimaryPart) == "Instance" and part.PrimaryPart:IsA("BasePart") then
			position = part.PrimaryPart.Position
		else
			position = part:GetPivot().Position
		end
	elseif part:IsA("BasePart") then
		position = part.Position
	end

	local weldConstraint = parseDescendants.WeldConstraint

	if weldConstraint then
		for i = 1, #weldConstraint do
			local object = weldConstraint[i]

			local v2 = { ["Object"] = object, Part0 = object.Part0, Part1 = object.Part1 }

			object.Part1 = nil
			object.Part0 = nil

			weldConstraint[i] = v2
		end
	end

	local weld = parseDescendants.Weld

	if weld then
		for i = 1, #weld do
			local v2 = weld[i]

			local v3 = {
				["Parent"] = v2.Parent,
				Part0 = v2.Part0,
				Part1 = v2.Part1,
				C0 = v2.C0 + v2.C0.p * v,
				C1 = v2.C1 + v2.C1.p * v
			}

			v2.Part1 = nil
			v2.Part0 = nil
			v2:Destroy()
			weld[i] = v3
		end
	end

	local specialMesh = parseDescendants.SpecialMesh

	if specialMesh then
		for i = 1, #specialMesh do
			local v2 = specialMesh[i]

			if v2.MeshType ~= Enum.MeshType.FileMesh then
				continue
			end

			v2.Scale *= p
			v2.Offset *= p
		end
	end

	local attachment = parseDescendants.Attachment

	if attachment then
		for i = 1, #attachment do
			attachment[i].Position *= p
		end
	end

	local anchoreds = {}
	local part2 = parseDescendants.Part

	if part2 then
		for i = 1, #part2 do
			local v2 = part2[i]

			anchoreds[v2] = v2.Anchored

			v2.Anchored = true
			v2.Size *= p
		end
	end

	local motor6D = parseDescendants.Motor6D

	if motor6D then
		for i = 1, #motor6D do
			local v2 = motor6D[i]

			v2.C0 += v2.C0.p * v
			v2.C1 += v2.C1.p * v
		end
	end

	if part2 then
		for i = 1, #part2 do
			local v2 = part2[i]

			v2.CFrame += (v2.Position - position) * v
			v2.Anchored = false
			v2.Anchored = anchoreds[v2]
		end
	end

	local weld2 = parseDescendants.Weld

	if weld2 then
		for i = 1, #weld2 do
			local v2 = weld2[i]

			local weld3 = Instance.new("Weld")
			weld3.Parent = v2.Parent
			weld3.Part0 = v2.Part0
			weld3.Part1 = v2.Part1
			weld3.C0 = v2.C0
			weld3.C1 = v2.C1
		end
	end

	local weldConstraint2 = parseDescendants.WeldConstraint

	if weldConstraint2 then
		for i = 1, #weldConstraint2 do
			local v2 = weldConstraint2[i]

			local object = v2.Object
			object.Part0 = v2.Part0
			object.Part1 = v2.Part1
		end
	end
end

return Resize