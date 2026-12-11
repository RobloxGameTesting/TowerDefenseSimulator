local RunService = game:GetService("RunService")

return {
	function(_, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
	end,
	function(_, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
	end,
	function(p, folder, p2)
		if not RunService:IsClient() then
			p2.Lead = true

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		p.Weapon:ClearAllChildren()
		folder.Gun.Parent = p.Weapon
	end,
	function(p, folder, p2)
		if not RunService:IsClient() then
			p2.Lead = true

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		p.Weapon:ClearAllChildren()
		folder.Gun.Parent = p.Weapon
	end
}