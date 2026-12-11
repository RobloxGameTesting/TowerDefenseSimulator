local RunService = game:GetService("RunService")

return {
	function(_, folder, p)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)
		else
			p.UnitToSend = "Mark1Rocket"
		end
	end,
	function(p, folder, p2)
		if not RunService:IsClient() then
			p2.UnitToSend = "Mark2"

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
		p.Upgrades["0"].Mech1:Destroy()
		folder.Parent["0"]:ClearAllChildren()
		folder.Parent["1"]:ClearAllChildren()
	end,
	function(_, folder, p)
		if not RunService:IsClient() then
			p.UnitToSend = "Mark3"

			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
		folder.Parent["2"]:ClearAllChildren()
	end,
	function(_, folder, p)
		if not RunService:IsClient() then
			p.UnitToSend = "Mark4"

			return
		end

		folder.Parent["3"]:ClearAllChildren()
		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
	end,
	function(_, folder, p)
		if not RunService:IsClient() then
			p.UnitToSend = "Mark5"

			return
		end

		folder.Parent["4"]:ClearAllChildren()
		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)
	end
}