local RunService = game:GetService("RunService")
return {
	Init = function(instance, state, _)
		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")

		if humanoidRootPart then
			humanoidRootPart:Destroy()
		end

		instance.PrimaryPart = instance.Weapon.Main
		instance:PivotTo(CFrame.new(0, 0, 0))
		state.Offset = Vector3.new(-0.5, 0, -2.5)
		state.Rotation = CFrame.Angles(0, -0.3490658503988659, 3.141592653589793)
		state.ShadowRadius = 1.5

		local cframe = CFrame.new()
		local renderSteppedConnection = nil
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			local v = math.sin(tick() * 2) * 0.09
			local v2 = math.cos(tick() * 2) * 0.09

			if not instance.Parent then
				renderSteppedConnection:Disconnect()
				return
			end

			local v3 = CFrame.new(state.Offset) * state.Rotation * CFrame.new(v, v2, 0) * CFrame.Angles(v / 4, 0, v2 / 4)

			if instance.Weapon:FindFirstChild("Propeller") then
				cframe *= CFrame.Angles(0, 0, (math.rad(1800 * dt)))
				instance.Weapon.Propeller.Motor.C1 = cframe
			end

			instance:PivotTo(v3)
		end)
	end
}