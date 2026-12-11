local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local v = nil

local v2 = {
	["Floss Dance"] = "http://www.roblox.com/asset/?id=10714340543",
	Monkey = "http://www.roblox.com/asset/?id=10714388352",
	["Olivia Rodrigo Head Bop"] = "http://www.roblox.com/asset/?id=15517864808",
	["Old Town Road Dance - Lil Nas X (LNX)"] = "http://www.roblox.com/asset/?id=10714391240",
	Confused = "http://www.roblox.com/asset/?id=4940561610",
	["High Wave"] = "http://www.roblox.com/asset/?id=10714362852",
	Bored = "http://www.roblox.com/asset/?id=10713992055",
	["Jumping Wave"] = "http://www.roblox.com/asset/?id=10714378156"
}

local v3 = {
	"http://www.roblox.com/asset/?id=182436842",
	"http://www.roblox.com/asset/?id=182491248",
	"http://www.roblox.com/asset/?id=182491277",
	"http://www.roblox.com/asset/?id=182435998",
	"http://www.roblox.com/asset/?id=182491037",
	"http://www.roblox.com/asset/?id=182491065",
	"http://www.roblox.com/asset/?id=182491423"
}

return function(p, _)
	v = p

	local blimps = v:WaitForChild("Environment"):WaitForChild("ManMade"):WaitForChild("Blimps")

	RunService.Heartbeat:Connect(function(dt: number)
		blimps:PivotTo(blimps:GetPivot() * CFrame.Angles(0, math.rad(dt * 20), 0))
	end)

	local friendsOnline = Players.LocalPlayer:GetFriendsOnline(50)

	local v4 = #friendsOnline <= 0 and {
		{ VisitorId = 19004289 },
		{ VisitorId = 8073216 },
		{ VisitorId = 11643 },
		{ VisitorId = 83066639 },
		{ VisitorId = 49601674 },
		{ VisitorId = 6542620 },
		{ VisitorId = 4545223 },
		{ VisitorId = 6757996 },
		{ VisitorId = 20391411 },
		{ VisitorId = 17914141 }
	} or friendsOnline
	local function getModel(visitorId: number)
		local success, result = pcall(function()
			return Players:CreateHumanoidModelFromUserId(visitorId)
		end)

		if success then
			return result
		end

		task.wait(3)
		return getModel(visitorId)
	end

	for _, child in v.Environment.ManMade.Details:GetChildren() do
		if child.Name ~= "Booth" then
			continue
		end

		local visitorId = v4[math.random(1, #v4)].VisitorId
		local success, result = pcall(function()
			return Players:CreateHumanoidModelFromUserId(visitorId)
		end)

		if not success then
			task.wait(3)
			result = getModel(visitorId)
		end

		result:ScaleTo(0.5)
		result:PivotTo(child.CFrame * CFrame.new(0, 0, -1.25) * CFrame.Angles(0, 3.141592653589793, 0))

		for _, part in result:GetDescendants() do
			if not part:IsA("BasePart") then
				continue
			end

			part.CanCollide = false
			part.CollisionGroup = "FakePlayers"
		end

		result.Parent = workspace

		local tracks = {}
		local v5 = nil

		for _, animationId in result.Humanoid.RigType == Enum.HumanoidRigType.R15 and v2 or v3 do
			local animation = Instance.new("Animation")
			animation.AnimationId = animationId
			table.insert(tracks, (result.Humanoid.Animator:LoadAnimation(animation)))
		end

		task.spawn(function()
			while true do
				if v5 then
					v5:Stop()
				end

				v5 = tracks[math.random(1, #tracks)]
				v5:Play()

				task.wait(math.random(10, 20))
			end
		end)
	end
end