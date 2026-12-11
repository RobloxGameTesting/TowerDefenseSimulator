local RunService = game:GetService("RunService")
local Pursuit = {}

function Pursuit.Init(instance, p, p2)
	local name = instance.Name
	local heli = instance:WaitForChild("Weapon"):WaitForChild("Heli")
	local primaryPart

	if heli:IsA("Folder") then
		primaryPart = instance.RootPart
	else
		primaryPart = heli.PrimaryPart
	end

	local basePad

	if name == "Dragon" then
		basePad = instance:WaitForChild("BasePad")
		instance:ScaleTo(0.8)
	else
		basePad = instance:WaitForChild("Upgrades"):WaitForChild("0"):WaitForChild("BasePad")
	end

	basePad:Destroy()

	local configuration = heli:WaitForChild("Configuration")
	local value = configuration.Bones:FindFirstChild("TailRotor") and configuration.Bones.TailRotor.Value
	local value2 = configuration.Bones:FindFirstChild("TopRotor") and configuration.Bones.TopRotor.Value

	instance.PrimaryPart = primaryPart

	if value or value2 then
		local renderSteppedConnection = nil
		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
			if not instance.Parent then
				renderSteppedConnection:Disconnect()
				return
			end

			if value2 then
				value2.Transform *= CFrame.Angles(0, dt * 17.453292519943297, 0)
			end

			if value then
				value.Transform *= CFrame.Angles(0, dt * 17.453292519943297 * 1.5, 0)
			end
		end)
	end

	if p2 then
		p.Offset = Vector3.new(-0.3, -0.9, -10)
		p.Rotation = CFrame.Angles(0, 3.490658503988659, -0.3490658503988659)
	else
		p.Offset = Vector3.new(-0.5, 0.1, -2)
		p.Rotation = CFrame.Angles(0, 3.490658503988659, 0)
	end

	p.ShadowRadius = 1.5
end

function Pursuit.Animation(instance)
	if instance:FindFirstChild("Animations") and instance.Animations:FindFirstChild("Fly") then
		return instance.Animations.Fly["0"]
	end

	return nil
end

return Pursuit