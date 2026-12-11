local TweenService = game:GetService("TweenService")

local function explode(position)
	local v = game:GetService("Players")
	game:GetService("TweenService")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")

	v = v.LocalPlayer.Character

	local v2 = {
		Color3.fromRGB(255, 255, 255),
		Color3.fromRGB(255, 0, 0),
		Color3.fromRGB(0, 0, 255),
		Color3.fromRGB(0, 255, 255),
		Color3.fromRGB(255, 89, 89)
	}

	function createDeb(instance)
		local clone = instance:Clone()
		clone.CFrame = instance.CFrame
		clone.Parent = workspace.CurrentCamera
		clone.Anchored = false
		clone.Velocity = Vector3.new(math.random(-75, 75), math.random(-75, 75), math.random(-75, 75))
		clone.CanCollide = false

		delay(1, function()
			clone.Anchored = true
		end)

		game.Debris:AddItem(clone, 3)

		return clone
	end

	function createFirework(position2)
		local clone = ReplicatedStorage.Assets.Effects.Client.Firework:Clone()
		clone.CFrame = CFrame.new(position2)
		clone.Parent = workspace.CurrentCamera
		local v3 = v2[math.random(1, #v2)]
		clone.Trail.Color = ColorSequence.new(v3)
		clone.Flash.Color = ColorSequence.new(v3)
		local _ = clone.CFrame * CFrame.new(0, math.random(80, 200), 0)

		clone.Boom:Play()
		clone.Flash:Emit(1)
		math.random()

		for _ = 1, math.random(10, 18) do
			createDeb(clone)
		end

		game.Debris:AddItem(clone, 5)
	end

	for _ = 1, 3 do
		spawn(function()
			createFirework(position)
		end)
	end
end

return {
	Place = function(_, instance, _)
		local firework = instance:FindFirstChild("Firework")
		local lighter = instance:FindFirstChild("Lighter")

		local clone = firework and lighter and firework:FindFirstChild("Handle") and firework.Handle:Clone()

		if clone then
			local handle = firework:WaitForChild("Handle")
			handle.Transparency = 1

			clone:WaitForChild("AccessoryWeld"):Destroy()

			clone.Anchored = true
			clone.CanCollide = false
			clone.Parent = workspace.CurrentCamera

			lighter.Handle.Click:Play()
			lighter.Handle.Fire.Emitter.Enabled = true

			delay(0.75, function()
				if not lighter:IsDescendantOf(workspace) then
					return clone:Destroy()
				end

				lighter.Handle.Fire.Emitter.Enabled = false
				local trail = clone:WaitForChild("Trail")
				trail.Enabled = false
				clone:WaitForChild("Launch"):Play()

				local trail_2 = clone:WaitForChild("Trail")
				trail_2.Enabled = true

				local tween = TweenService:Create(
					clone,
					TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{
						CFrame = clone.CFrame * CFrame.new(0, 0, -50)
					}
				)

				tween.Completed:Connect(function()
					explode(clone.Position)

					local trail = clone:WaitForChild("Trail")
					trail.Enabled = false

					clone.Transparency = 1

					delay(1, function()
						clone:Destroy()
					end)
				end)

				tween:Play()
			end)
		end
	end
}