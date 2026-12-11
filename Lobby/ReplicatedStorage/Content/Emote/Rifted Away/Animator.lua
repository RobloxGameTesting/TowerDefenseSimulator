local Animator = {}
Animator.__index = Animator

local _ = { start = "rbxassetid://86820667532755", loop = "rbxassetid://73312005074588" }

function Animator.Initialize(player)
	local instance = player.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local portal = instance:WaitForChild("Portal")
	local smoke = portal:WaitForChild("Smoke")

	if portal and humanoidRootPart then
		portal:PivotTo(humanoidRootPart.CFrame * CFrame.new(0, 2, 6))
		portal:PivotTo(portal:GetPivot() * CFrame.Angles(1.3962634015954636, 1.5707963267948966, 0))
		smoke.CFrame = CFrame.new(humanoidRootPart.Position, portal:GetPivot().Position) * CFrame.Angles(0, 3.141592653589793, 0)
		smoke.Position -= Vector3.new(0, 2, 0)
	end

	player:PreloadTrack("rbxassetid://73312005074588")
	player:OnTrackPlayed("rbxassetid://86820667532755", function(object)
		task.wait(0.4)
		object:Stop()
		player:PlayTrack("rbxassetid://73312005074588")
	end)
end

return Animator