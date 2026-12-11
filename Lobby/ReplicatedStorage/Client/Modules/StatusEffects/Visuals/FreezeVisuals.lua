local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local effects = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects")
local FreezeVisuals = {}

function FreezeVisuals.onAdded(instance, _)
	local part = instance.Part or instance.PrimaryPart

	if not part then
		return nil
	end

	local iceModels = effects:FindFirstChild("Misc") and effects.Misc:FindFirstChild("IceModels")

	if not iceModels then
		return nil
	end

	local children = iceModels:GetChildren()

	if #children == 0 then
		return nil
	end

	local welds = {}
	local clones = {}

	local hitbox = instance.Hitbox or part

	if not hitbox.Parent then
		return nil
	end

	for _, motor6D in hitbox.Parent:GetDescendants() do
		if not motor6D:IsA("Motor6D") then
			continue
		end

		local part1 = motor6D.Part1

		if not part1 then
			continue
		end

		local weldConstraint = Instance.new("WeldConstraint")
		weldConstraint.Name = `{part1.Name}_ICE_WELD`
		weldConstraint.Part0 = part
		weldConstraint.Part1 = part1
		weldConstraint.Parent = hitbox
		table.insert(welds, weldConstraint)

		local clone = children[math.random(#children)]:Clone()
		local size = part1.Size
		clone.Size = Vector3.new(0, 0, 0)
		clone.Transparency = 0
		clone.CFrame = part1.CFrame
		clone.CanCollide = false
		clone.Anchored = false
		clone.Parent = part1

		local weldConstraint2 = Instance.new("WeldConstraint")
		weldConstraint2.Part0 = part1
		weldConstraint2.Part1 = clone
		weldConstraint2.Parent = clone

		table.insert(clones, clone)

		local size2 = size + Vector3.new(0.25, 0.25, 0.25)
		TweenService:Create(
			clone,
			TweenInfo.new(math.random(10, 25) / 100, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = size2 }
		):Play()
	end

	return { welds = welds, ices = clones }
end

function FreezeVisuals.onRemoved(_, _, p)
	if not p then
		return
	end

	if p.ices then
		for _, instance in p.ices do
			TweenService:Create(instance, TweenInfo.new(0.2), { Transparency = 1 }):Play()
		end

		task.delay(0.25, function()
			for _, ice in p.ices do
				ice:Destroy()
			end
		end)
	end

	if p.welds then
		for _, weld in p.welds do
			weld:Destroy()
		end
	end
end

return FreezeVisuals