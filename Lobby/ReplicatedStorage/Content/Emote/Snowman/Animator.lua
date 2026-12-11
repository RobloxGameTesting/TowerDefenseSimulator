local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self._spawnTime = workspace:GetServerTimeNow()
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	if workspace:GetServerTimeNow() - self._spawnTime < 4 then
		return
	end

	local instance = self.Character.Instance
	local root = self.Character.Root
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local scale = instance:GetScale()
	local v

	if humanoid then
		v = humanoid.HipHeight + root.Size.Y / 2
	else
		v = 3 * scale
	end

	local clone = self.Replicator.Accessories[1]:Clone()
	clone.PrimaryPart.Anchored = true
	clone:ScaleTo(scale)
	clone.Parent = workspace
	clone:PivotTo(root.CFrame * CFrame.new(0, 0, -3 * scale) + Vector3.new(0, 3 * scale - v, 0))

	task.delay(20, function()
		clone:Destroy()
	end)
end

return Animator