local RunService = game:GetService("RunService")

return {
	function(p, folder, _)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, part)
			if part:IsA("BasePart") then
				part.Transparency = 0
			end
		end)

		folder.Laptop.Parent = p.Weapon.Booth
	end,
	function(p, folder, _)
		if not RunService:IsClient() then
			return
		end

		p.Upgrades["0"].Headphones:Destroy()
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

		folder.Speakers.Parent = p.Weapon
	end,
	function(p, folder, object)
		if not RunService:IsClient() then
			return
		end

		table.foreach(folder:GetDescendants(), function(_, instance)
			if instance:IsA("BasePart") then
				instance.Transparency = 0
			elseif instance:IsA("Beam") then
				instance.Enabled = true
			end
		end)

		p.Weapon.Booth:Destroy()

		if p.Name ~= "Neko" and p.Name ~= "Ghost" and p.Name ~= "Plushie" then
			object:CreateVisualizer(folder.Booth.Screen, 10)
		end

		folder.Booth.Parent = p.Weapon
	end,
	function(folder, folder2, object)
		if RunService:IsClient() then
			table.foreach(folder2:GetDescendants(), function(_, instance)
				if instance:IsA("BasePart") then
					instance.Transparency = 0
				elseif instance:IsA("Beam") then
					instance.Enabled = true
				end
			end)

			folder.Weapon.Speakers:Destroy()
			folder.Upgrades["4"].Jacket:Destroy()
			folder.Upgrades["2"].Cap:Destroy()
			folder.Upgrades["0"].Colors:Destroy()

			if folder.Name == "Plushie" then
				folder.Weapon.Booth:Destroy()
			end

			if folder.Name == "Neko" then
				folder.Weapon:ClearAllChildren()

				object:CreateVisualizer(folder2.Booth.Screen.Screen1, 10)
				object:CreateVisualizer(folder2.Booth.Screen.Screen2, 4)
				object:CreateVisualizer(folder2.Booth.Screen.Screen3, 4)

				for _, child in pairs(folder2.Booth:GetChildren()) do
					if child.Name ~= "Light" then
						continue
					end

					child.Root.Transparency = 1
					child.Light.Transparency = 1

					child.AnimationController:LoadAnimation(folder.Animations.Lights):Play()
				end
			elseif folder.Name == "Ghost" then
				folder2.Stage.Fog.Emitter.Enabled = true
				folder2.FireMachine.Parent = folder.Weapon
			end

			folder2.Booth.Parent = folder.Weapon

			if folder.Name == "Neon Rave" then
				for _, part in pairs(folder:GetDescendants()) do
					if (part.Name == "Neon" or part.Name == "Screen") and part:IsA("BasePart") then
						table.insert(object.NeonParts, part)
					end
				end
			end
		end
	end
}