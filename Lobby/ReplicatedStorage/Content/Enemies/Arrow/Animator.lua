local RunService = game:GetService("RunService")

local Animator = {}
Animator.__index = Animator

local function getPath(data) -- 1 equivalent call inferred from this helper
	if data.ForcePosition then
		return nil
	end

	if data.IntroPath and not data.IntroDone then
		return data.IntroPath
	end

	return data.Path
end

local function updateArrows(items, pathDistance: number, dt: number, data)
	for k, item in items do
		local v = k.Name == "End" and 1 or -1
		local _, _, v2, v3 = data.path:GetScalar(pathDistance + v)

		if not (v2 and v3) then
			continue
		end

		local v4

		if data.reverse then
			v4 = CFrame.lookAt(v3, v2)
		else
			v4 = CFrame.lookAt(v2, v3)
		end

		local v5 = v4 * CFrame.Angles(0, 3.141592653589793, 0)

		local lerped = (item:GetAttribute("Transform") or CFrame.identity):Lerp(v5.Rotation, dt * data.speed)

		item:SetAttribute("Transform", lerped)
		item.Transform = (item.Part1.CFrame * item.C1):ToObjectSpace(lerped).Rotation:Inverse()
	end
end

function Animator:Initialize()
	self.PathOffset = 0

	self.Model:WaitForChild("Head"):WaitForChild("Spawn"):Play()

	local arrows = self.Model:WaitForChild("Arrows")
	local middle = arrows:WaitForChild("Middle")

	local v = {
		[arrows:WaitForChild("Start")] = middle:WaitForChild("Start"),
		[arrows:WaitForChild("End")] = middle:WaitForChild("End")
	}

	local steppedConnection = RunService.Stepped:Connect(function(_, dt: number)
		local path = getPath(self) -- inferred equivalent call

		if path then
			updateArrows(v, self.PathDistance, dt, {
				path = path,
				speed = self.Speed,
				reverse = self.Reverse
			})
		end
	end)

	local onDestroyConnection = nil
	onDestroyConnection = self.OnDestroy:Connect(function()
		onDestroyConnection:Disconnect()

		if steppedConnection then
			steppedConnection:Disconnect()
			steppedConnection = nil
		end
	end)
end

return Animator