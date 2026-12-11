return {
	IsBlocked = function(instance, vector3: Vector3): boolean
		if not instance then
			return false
		end

		for _, child in instance:GetChildren() do
			if not (child:GetAttribute("Collapsing") or child:GetAttribute("Destroyed")) then
				continue
			end

			local highlight = child:FindFirstChild("Highlight")

			if not highlight then
				continue
			end

			for _, part in highlight:GetDescendants() do
				if not part:IsA("BasePart") then
					continue
				end

				local pointToObjectSpace = part.CFrame:PointToObjectSpace(vector3)

				if
					math.abs(pointToObjectSpace.X) <= part.Size.X / 2
					and math.abs(pointToObjectSpace.Z) <= part.Size.Z / 2
				then
					return true
				end
			end
		end

		return false
	end
}