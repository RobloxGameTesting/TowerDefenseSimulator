return {
	Init = function(p, p2, p3)
		if p3 then
			p2.Offset = Vector3.new(0, -0.1, -5)
			return p
		end

		p2.Offset = Vector3.new(0, 0.2, 0)

		return p
	end
}