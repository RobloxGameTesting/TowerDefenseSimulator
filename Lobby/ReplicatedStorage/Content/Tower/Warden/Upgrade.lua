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
	function(p, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		local baton = folder.Baton
		p.Weapon.Baton:Destroy()
		baton.Parent = p.Weapon
	end,
	function(p, folder, p2)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					part.Transparency = 0
				end
			end)

			local hat = p.Upgrades["0"]:FindFirstChild("Hat")
			local equipment = p.Upgrades["1"]:FindFirstChild("Equipment")

			if hat then
				hat:Destroy()
			end

			if equipment then
				equipment:Destroy()
			end

			local baton = folder.Baton
			p.Weapon.Baton:Destroy()
			baton.Parent = p.Weapon
		else
			p2.canStun = true
			p2.Lead = true
			p2.stunLength = 1.5
		end
	end,
	function(p, folder, p2)
		if RunService:IsClient() then
			table.foreach(folder:GetDescendants(), function(_, instance)
				if instance:IsA("BasePart") then
					instance.Transparency = 0
				elseif instance:IsA("ParticleEmitter") then
					instance.Enabled = true
				end
			end)

			local shirt = p.Upgrades["0"]:FindFirstChild("Shirt")
			local armor = p.Upgrades["2"]:FindFirstChild("Armor")
			local helmet = p.Upgrades["3"]:FindFirstChild("Helmet")

			if helmet then
				helmet:Destroy()
			end

			if folder:FindFirstChild("Shirt") and shirt then
				shirt:Destroy()
			end

			if armor then
				armor:Destroy()
			end

			local baton = folder.Baton
			p.Weapon.Baton:Destroy()
			baton.Parent = p.Weapon

			folder.Shield.Parent = p.Weapon
		else
			p2.canBlock = true
			p2.stunLength = 2
			p2.animNumber = 4
		end
	end
}