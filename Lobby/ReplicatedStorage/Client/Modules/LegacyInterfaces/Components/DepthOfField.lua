local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local DepthOfField = {}
DepthOfField.Effect = Lighting:WaitForChild("DepthOfField")

DepthOfField.Defaults = {
	FarIntensity = 0,
	FocusDistance = 0,
	InFocusRadius = 0,
	NearIntensity = 0
}

function DepthOfField.Enable(p, tweenInfo, goal)
	p.Effect.Enabled = true

	TweenService:Create(p.Effect, tweenInfo, goal):Play()
end

function DepthOfField.Disable(p, tweenInfo, p2)
	local tween = TweenService:Create(p.Effect, tweenInfo, p2 or p.Defaults)

	local completedConnection = nil

	completedConnection = tween.Completed:Connect(function()
		completedConnection:Disconnect()

		p.Effect.Enabled = false
	end)

	tween:Play()
end

return DepthOfField