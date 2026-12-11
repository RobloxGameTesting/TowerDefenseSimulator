return {
	Init = function(instance, p, p2)
		if p2 then
			p.Offset = Vector3.new(0, -3, -40)
			p.Rotation = CFrame.Angles(0.3490658503988659, 0.6981317007977318, 0)
		else
			local cframe = CFrame.Angles(0.3490658503988659, 0.6981317007977318, 0)
			local heightOffset = instance:FindFirstChild("HeightOffset", true)

			if heightOffset then
				heightOffset.WorldCFrame *= cframe * CFrame.new(3.8, -1.9, -4.5)
			end

			p.ShadowRadius = 3
			p.Offset = Vector3.new(0, 0.2, -5)
			p.Rotation = cframe
		end

		p.Rotation *= CFrame.Angles(0, 3.141592653589793, 0)

		return instance
	end
}