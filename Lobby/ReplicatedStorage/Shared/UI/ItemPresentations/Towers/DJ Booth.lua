local v = { "Neko" }

return {
	Init = function(instance, p, p2)
		if p2 then
			p.Offset = Vector3.new(-0.25, 0, 0)
		elseif table.find(v, instance.Name) then
			p.Offset = Vector3.new(0, 0, 0)
		else
			local heightOffset = instance:FindFirstChild("HeightOffset", true)

			if heightOffset then
				heightOffset.WorldCFrame *= CFrame.new(0.25, 0, 0)
			end

			p.Offset = Vector3.new(-0.25, 0, -0.25)
		end

		if (instance:GetAttribute("Level") or 0) > 4 then
			if p2 then
				p.Offset += Vector3.new(0.25, -2.5, -15)
			else
				p.Offset += Vector3.new(0, -1.2, -3)
			end
		end

		p.ShadowRadius = 1.2
	end
}