local RunService = game:GetService("RunService")

local function reveal(p, folder, p2) -- 1 equivalent call inferred from this helper
	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Transparency = p.Name == "Ghost" and 0.6 or 0
		elseif p2 and (descendant:IsA("Beam") or descendant.Name == "Laser" and descendant:IsA("ParticleEmitter")) then
			descendant.Enabled = true
		end
	end
end

local function swapGun(data, instance) -- 2 equivalent calls inferred from this helper
	local gun = instance:FindFirstChild("Gun")

	if gun then
		data.Weapon:ClearAllChildren()
		gun.Parent = data.Weapon
	end
end

return {
	function(p, p2)
		if not RunService:IsClient() then
			return
		end

		reveal(p, p2, true)

		if p.Name == "Arsenal" then
			p.HumanoidRootPart.UpgradeSound:Play()
		end
	end,
	function(data, p)
		if not RunService:IsClient() then
			return
		end

		reveal(data, p, false) -- inferred equivalent call

		if data.Name == "Arsenal" then
			data.Head.face.Transparency = 1
			data.Head.face2.Transparency = 0
			data.HumanoidRootPart.UpgradeSound:Play()
		end

		swapGun(data, p) -- inferred equivalent call
	end,
	function(data, p)
		if not RunService:IsClient() then
			return
		end

		reveal(data, p, true)

		if data.Name == "Arsenal" then
			data.Upgrades["0"].Hat:Destroy()
			data.Upgrades["2"].Mask:Destroy()
			data.Head.face2.Transparency = 1
			data.Head.face3.Transparency = 0
			data.HumanoidRootPart.UpgradeSound:Play()
		end

		if data.Name == "Arsenal" and not data.Weapon:FindFirstChild("Gun") then
			return
		end

		local gun = data.Weapon.Gun
		gun.Mag.Transparency = 1

		p.Attachments.Parent = gun
	end,
	function(data, instance)
		if not RunService:IsClient() then
			return
		end

		reveal(data, instance, true)

		if data.Name == "Arsenal" and not data.Weapon:FindFirstChild("Gun") then
			data.Weapon.Handle.Transparency = 1
		else
			data.Upgrades["0"].Colors:Destroy()
			data.Upgrades["0"].Armor:Destroy()
		end

		if data.Name == "Arsenal" then
			data.HumanoidRootPart.UpgradeSound:Play()
		end

		swapGun(data, instance) -- inferred equivalent call
	end
}