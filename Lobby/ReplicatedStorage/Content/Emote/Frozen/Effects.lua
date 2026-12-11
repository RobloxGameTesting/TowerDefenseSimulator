local TweenService = game:GetService("TweenService")

return {
	Freeze = function(_, instance)
		local ice = instance:WaitForChild("Ice")
		local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
		local humanoid = instance:WaitForChild("Humanoid")

		if ice and humanoidRootPart and humanoid then
			local expanded = ice:WaitForChild("Expanded")
			local handle = ice:WaitForChild("Handle")

			handle.CollisionGroup = "Players"

			humanoid:ChangeState(Enum.HumanoidStateType.FallingDown)

			if expanded and expanded.Value == false and handle then
				expanded.Value = true

				local _, v = instance:GetBoundingBox()

				handle.CanCollide = false
				handle.Size = Vector3.new(0, 0, 0)

				TweenService:Create(handle, TweenInfo.new(0.1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Size = v * 1.1
				}):Play()

				handle.Sound:Play()
				handle.Emitter:Emit(25)
				handle.WaistRigAttachment.Wave:Emit(1)
			end
		end
	end
}