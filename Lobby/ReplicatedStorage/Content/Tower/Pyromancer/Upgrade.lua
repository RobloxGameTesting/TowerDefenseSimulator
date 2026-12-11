local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local function showUpgradeParts(p, folder)
	local transparency = p.Name == "Ghost" and 0.6 or 0

	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			part.Transparency = transparency
		end
	end
end

local function replaceFireAnimation(instance, p)
	local fireAnim = p.FireAnim
	local v = fireAnim and fireAnim.IsPlaying == true

	if not v and type(fireAnim) == "table" and fireAnim.Controller then
		v = fireAnim.Controller.IsPlaying == true
	end

	if fireAnim then
		fireAnim:Stop()
	end

	local animations = instance:FindFirstChild("Animations")
	local fire = animations and animations:FindFirstChild("Fire")
	local _5 = fire and fire:FindFirstChild("5")

	if not (_5 and _5:IsA("Animation")) then
		p.FireAnim = nil
		return
	end

	p.FireAnim = Animation.new({ Track = _5, Target = instance.AnimationController })

	if v then
		p.FireAnim:Play()
	end
end

local function removeSupersededMask(p, instance)
	local _1 = p.Upgrades:FindFirstChild("1")
	local mask = _1 and _1:FindFirstChild("Mask")
	local mask2 = instance:FindFirstChild("Mask")

	if mask and mask2 and mask:FindFirstChild("Hood", true) and mask2:FindFirstChild("Hood", true) then
		mask:Destroy()
	end
end

return {
	function(p, p2, p3)
		if RunService:IsClient() then
			showUpgradeParts(p, p2)
		else
			p3.Width = 1.5
		end
	end,
	function(p, p2, p3)
		if RunService:IsClient() then
			showUpgradeParts(p, p2)
		else
			p3.DefenseMelt = 5
		end
	end,
	function(p, p2, p3)
		if RunService:IsClient() then
			showUpgradeParts(p, p2)
			return
		end

		p3.BurnTime = 5
		p3.BurnDamage = 2
	end,
	function(p, p2, p3)
		if RunService:IsClient() then
			showUpgradeParts(p, p2)
			p.Upgrades["0"].Pack:Destroy()
		else
			if p3.GoldenPerks then
				p3.BurnDamage = 4
			else
				p3.BurnDamage = 3
			end

			p3.BurnTime = 6
			p3.BurnTick = 0.5
		end

		p3.Width = 1.75
	end,
	function(p, instance, p2)
		if RunService:IsClient() then
			local enabled = p.Weapon.Handle.Start.Fire.Enabled

			showUpgradeParts(p, instance)

			if instance:FindFirstChild("Handle") then
				instance.Handle.Start.Flame.Enabled = true
				instance.Handle.Start.Fire.Enabled = enabled
				p.Weapon:ClearAllChildren()
				instance.Handle.Parent = p.Weapon
			else
				instance.Handle2.Start.Flame.Enabled = true
				instance.Handle2.Start.Fire.Enabled = enabled
				instance.Handle2.Parent = p.Weapon
			end

			replaceFireAnimation(p, p2)

			removeSupersededMask(p, instance)
			p.Upgrades["2"].Mask:Destroy()
			p2.Width = 2.5
		else
			if p2.GoldenPerks then
				p2.BurnDamage = 10
			else
				p2.BurnDamage = 8
			end

			p2.BurnTime = 8
			p2.Width = 2.5
			p2.DefenseMelt = 10
		end
	end
}