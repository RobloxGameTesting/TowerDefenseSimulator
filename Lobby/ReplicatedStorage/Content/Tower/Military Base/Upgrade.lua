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
			p.UnitToSend = "Humvee"
		end
	end,
	function(_, folder, p)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)
		else
			p.UnitToSend = "Humvee 2"
		end
	end,
	function(_, folder, p)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)
		else
			p.UnitToSend = "Humvee 3"
		end
	end,
	function(_, folder, p)
		if not RunService:IsClient() then
			p.UnitToSend = "Tank"

			return
		end

		folder.Parent["0"]:ClearAllChildren()
		folder.Parent["1"]:ClearAllChildren()
		folder.Parent["2"]:ClearAllChildren()
		folder.Parent["3"]:ClearAllChildren()

		table.foreach(folder:GetDescendants(), function(_, instance)
			if
				(instance:IsA("BasePart") or instance:IsA("Texture"))
				and not instance:FindFirstChildWhichIsA("Texture")
			then
				instance.Transparency = 0
			end
		end)
	end,
	function(_, folder, p)
		if not RunService:IsClient() then
			p.UnitToSend = "Railgun Tank"

			return
		end

		folder.Parent["4"]:ClearAllChildren()

		table.foreach(folder:GetDescendants(), function(_, instance)
			if
				(instance:IsA("BasePart") or instance:IsA("Texture"))
				and not instance:FindFirstChildWhichIsA("Texture")
			then
				instance.Transparency = 0
			end
		end)
	end
}