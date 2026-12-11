local RunService = game:GetService("RunService")

return {
	function(p, folder, _)
		if RunService:IsClient() then
			return table.foreach(folder:GetDescendants(), function(_, part)
				if part:IsA("BasePart") then
					if p.Name == "Ghost" then
						part.Transparency = 0.6
					else
						part.Transparency = 0
					end
				end
			end)
		end
	end,
	function(p, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				if p.Name == "Ghost" then
					part.Transparency = 0.6
				else
					part.Transparency = 0
				end
			end
		end)
	end,
	function(p, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				if p.Name == "Ghost" then
					part.Transparency = 0.6
				else
					part.Transparency = 0
				end
			end
		end)
	end,
	function(p, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				if p.Name == "Ghost" then
					part.Transparency = 0.6
				else
					part.Transparency = 0
				end
			end
		end)
		p.Weapon:ClearAllChildren()
		local gun = folder.Gun
		gun.Parent = p.Weapon

		for _, emitter in pairs(gun.Handle:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = true
			end
		end
	end,
	function(p, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				if p.Name == "Ghost" then
					part.Transparency = 0.6
				else
					part.Transparency = 0
				end
			end
		end)

		if folder:FindFirstChild("Outfit") then
			p.Upgrades["0"].Outfit:Destroy()
		end

		p.Upgrades["0"].Hat:Destroy()
		p.Upgrades["3"].Armor:Destroy()
		p.Upgrades["2"].Headset:Destroy()
		p.Upgrades["1"].Goggles:Destroy()
	end
}