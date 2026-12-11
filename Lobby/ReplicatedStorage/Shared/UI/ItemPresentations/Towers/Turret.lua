return {
	Init = function(instance, p, p2)
		if p2 then
			p.Offset = Vector3.new(-0.1, -1.6, -20)
			p.Rotation = CFrame.Angles(0.08726646259971647, 0.6108652381980153, 0)
		else
			local heightOffset = instance:FindFirstChild("HeightOffset", true)

			if heightOffset then
				heightOffset.WorldCFrame *= CFrame.new(0, -0.1, -4.5)
			end

			p.Offset = Vector3.new(0, 0, -4)
			p.Rotation = CFrame.Angles(0, -0.5235987755982988, 0)
			p.ShadowRadius = 2.3
		end

		p.Rotation *= CFrame.Angles(0, 3.141592653589793, 0)

		return instance
	end
}