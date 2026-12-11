local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local v = Maid.new()

return function(instance)
	local cframe = CFrame.new()

	v:Mark(RunService.Stepped:Connect(function(_, dt)
		if not instance.Parent then
			return
		end

		cframe *= CFrame.Angles(0, 0, (math.rad(1800 * dt)))

		local weapon = instance:FindFirstChild("Weapon")
		local propeller = weapon and weapon:FindFirstChild("Propeller")
		local motor = propeller and propeller:FindFirstChild("Motor")

		if motor then
			motor.Transform = cframe
		end
	end))

	return function()
		v:Sweep()
	end
end