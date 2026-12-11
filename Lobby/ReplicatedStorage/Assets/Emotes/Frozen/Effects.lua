local TweenService = game:GetService("TweenService")

return {
	Freeze = function(_, instance)
		local ice = instance:WaitForChild("Ice")
		local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
		local humanoid = instance:WaitForChild("Humanoid")

		if ice and humanoidRootPart and humanoid then
			local expanded = ice:WaitForChild("Expanded")
			local handle = ice:WaitForChild("Handle")

			humanoid:ChangeState(Enum.HumanoidStateType.FallingDown)

			if expanded and expanded.Value == false and handle then
				expanded.Value = true

				local vector3 = Vector3.new(5, instance.Humanoid.HipHeight * 2 + 4, 6)

				handle.Size = Vector3.new(0, 0, 0)
				handle.CFrame = humanoidRootPart.CFrame
				handle.CanCollide = true

				TweenService:Create(handle, TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Size = Vector3.new(vector3.X, vector3.Y, vector3.Z / 1.5)
				}):Play()

				handle.Sound:Play()
				handle.Emitter:Emit(25)
				handle.WaistRigAttachment.Wave:Emit(1)
			end
		end
	end
}