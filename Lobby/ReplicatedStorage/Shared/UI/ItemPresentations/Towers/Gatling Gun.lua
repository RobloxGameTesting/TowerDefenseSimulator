local RunService = game:GetService("RunService")

return {
	Init = function(data, p, _)
		if data.Weapon:FindFirstChild("Goal") then
			data.Weapon.Goal:Destroy()
		end

		if p and p.Offset then
			p.Offset += Vector3.new(-0.3, -0.2, -0.5)
			data.fakeCharacter:Destroy()
		end

		task.defer(function()
			if not data.Weapon:FindFirstChild("Tilt") then
				return
			end

			local pivot = data.Weapon.Main:GetPivot()
			local pivot2 = data.Weapon.Tilt:GetPivot()

			local heartbeatConnection = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function(_)
				if not data.Parent then
					heartbeatConnection:Disconnect()
					return
				end

				local v = math.sin((tick())) * 0.09
				local v2 = math.cos((tick())) * 0.2

				data.Weapon.Tilt:PivotTo(pivot2 * CFrame.Angles(0, 0, -v2))

				data.Weapon.Main:PivotTo(pivot * CFrame.Angles(v, v2, 0))
			end)
		end)
	end
}