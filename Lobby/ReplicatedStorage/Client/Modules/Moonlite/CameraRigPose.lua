return {
	Resolve = function(p, p2, p3)
		local identity = CFrame.identity
		local v = p
		local set = {}

		while p2 and p2[v] do
			if set[v] then
				return p.CFrame
			end

			set[v] = true

			local v2 = p2[v]
			local joint = v2.Joint
			local part = v2.Part

			if (joint.Part0 ~= part or joint.Part1 ~= v) and (joint.Part1 ~= part or joint.Part0 ~= v) then
				return p.CFrame
			end

			local v3

			if p3 and p3[joint] then
				v3 = p3[joint]
			else
				v3 = joint.Transform
			end

			local cframe = joint.C0 * v3 * joint.C1:Inverse()

			if joint.Part1 == part then
				cframe = cframe:Inverse()
			end

			identity = cframe * identity
			v = part
		end

		return v.CFrame * identity
	end
}