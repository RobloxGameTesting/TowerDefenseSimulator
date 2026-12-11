return {
	Init = function(instance, p, p2)
		p.Rotation = CFrame.Angles(0, 2.705260340591211, 0)

		if p2 then
			p.Offset = Vector3.new(0, 0.25, 0)

			return instance
		end

		local heightOffset = instance:FindFirstChild("HeightOffset", true)

		if heightOffset then
			heightOffset.WorldCFrame *= CFrame.new(0, 0.3, 0)
		end

		p.Offset = Vector3.new(0, 0.3, 0)
		p.ShadowRadius = 1
		return instance
	end
}