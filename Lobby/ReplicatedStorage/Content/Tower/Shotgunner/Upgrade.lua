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
	function(p, folder, p2)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)

			local gun = folder.Gun
			p.Weapon.Gun:Destroy()
			gun.Parent = p.Weapon
		else
			p2.ShotSize = 8
			p2.Spread = 60
		end
	end,
	function(p, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		if p.Name == "Vigilante" then
			p.Upgrades["0"].Outfit.Sleeves:Destroy()
		else
			p.Upgrades["0"].Vest:Destroy()
		end
	end,
	function(data, folder, p)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)

			data.Upgrades["0"].Cap:Destroy()

			if data.Name == "Vigilante" then
				data.Upgrades["0"].Mask:Destroy()
			end

			local gun = folder.Gun
			data.Weapon.Gun:Destroy()
			gun.Parent = data.Weapon
		else
			p.Spread = 50
			p.ShotSize = 12
		end
	end
}