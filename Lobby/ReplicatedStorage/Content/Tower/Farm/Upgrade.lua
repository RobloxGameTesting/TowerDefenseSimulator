local RunService = game:GetService("RunService")

return {
	function(_, folder, p)
		if not RunService:IsClient() then
			p.Income = 100

			return
		end

		folder.Parent["0"]:ClearAllChildren()
		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
	end,
	function(_, folder, p)
		if not RunService:IsClient() then
			p.Income = 250

			return
		end

		folder.Parent["1"]:ClearAllChildren()
		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
	end,
	function(_, folder, p)
		if not RunService:IsClient() then
			p.Income = 500

			return
		end

		folder.Parent["2"]:ClearAllChildren()
		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
	end,
	function(_, folder, p)
		if not RunService:IsClient() then
			p.Income = 750

			return
		end

		folder.Parent["3"]:ClearAllChildren()
		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
	end,
	function(p, folder, p2)
		if not RunService:IsClient() then
			p2.Income = 1500

			return
		end

		if p.Name ~= "Xmas" then
			folder.Parent["4"]:ClearAllChildren()
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
	end
}