local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local ac130 = ReplicatedStorage.Assets.Effects.Misc:WaitForChild("AC130")

local function flyOver()
	local cframe = CFrame.Angles(0, math.random() * 3.141592653589793 * 2, 0)

	local v = CFrame.new(Vector3.new(-0.084, 312.741, -0.067)) * cframe * CFrame.new(0, 200, -1000)
	local v2 = CFrame.new(Vector3.new(-0.084, 312.741, -0.067)) * cframe * CFrame.new(0, 200, 1000)
	local v3 = v:Lerp(v2, 0.5) + Vector3.new(0, -200, 0)

	local v4 = CatRom.new({ v.Position, v3.Position, v2.Position })
	local v5 = v4:SolveLength() / 500

	local clone = ac130:Clone()
	clone.Root.Passby.SoundGroup = SoundService.Ambience
	clone.Root.Passby.Playing = true
	clone.Root.Passby.Looped = true

	for _, descendant in clone:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
		elseif descendant:IsA("Trail") then
			descendant.Lifetime = 0.5
			descendant.Enabled = true
		end
	end

	clone:ScaleTo(6)

	local total = 0
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		total += dt

		local v6 = math.clamp(total / v5, 0, 1)
		clone:PivotTo(v4:SolveUniformCFrame(v6) * CFrame.Angles(0, 3.141592653589793, 0))

		if v6 == 1 then
			heartbeatConnection:Disconnect()
			clone:Destroy()
		end
	end)

	clone.Parent = workspace

	return function()
		if heartbeatConnection.Connected then
			heartbeatConnection:Disconnect()
		end

		if clone.Parent == workspace then
			clone:Destroy()
		end
	end
end

NewNetwork.Channel("FlyOver"):onEvent("Fly", function()
	flyOver()
end)

return { flyOver = flyOver }