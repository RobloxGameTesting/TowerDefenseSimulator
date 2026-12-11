return {
	new = function(_, value, value2, value3, value4)
		local v = {
			Target = Vector3.new(),
			Position = Vector3.new(),
			Velocity = Vector3.new(),
			Mass = value or 5,
			Force = value2 or 50,
			Damping = value3 or 4,
			Speed = value4 or 4
		}

		function v:shove(data)
			local x = data.X
			local y = data.Y
			local z = data.Z
			local v2 = (x ~= x or x == 1e999 or x == -1e999) and 0 or x
			local v3 = (y ~= y or y == 1e999 or y == -1e999) and 0 or y
			local v4 = (z ~= z or z == 1e999 or z == -1e999) and 0 or z
			self.Velocity += Vector3.new(v2, v3, v4)
		end

		function v:update(p)
			local v2 = math.min(math.min(p, 0.3) * self.Speed / 8, 0.3)

			for _ = 1, 8 do
				local v3 = (self.Target - self.Position) * self.Force / self.Mass - self.Velocity * self.Damping

				self.Velocity += v3 * v2
				self.Position += self.Velocity * v2
			end

			return self.Position
		end

		return v
	end
}