local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local effects = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects")

return function(text, parent)
	local settings = LocalPlayer:FindFirstChild("Settings")

	if settings then
		local indicators = settings:FindFirstChild("Indicators")

		if indicators and indicators.Value then
			local clone = effects.DamageIndicator:Clone()
			local size = clone.Size

			clone.Size = UDim2.new(0, 0, 0, 0)
			clone.Parent = parent
			clone.Damage.Text = text
			clone.Enabled = true

			local extentsSize = parent.Parent:GetExtentsSize()

			local vector3 = Vector3.new(
				Random.new():NextNumber(-extentsSize.X / 2, extentsSize.X / 2),
				Random.new():NextNumber(-extentsSize.Y / 2, extentsSize.Y / 2),
				Random.new():NextNumber(-extentsSize.Z / 2, extentsSize.Z / 2)
			)

			TweenService:Create(
				clone,
				TweenInfo.new(2 / 3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = size }
			):Play()
			TweenService:Create(
				clone,
				TweenInfo.new(2 / 3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0),
				{ StudsOffsetWorldSpace = vector3 }
			):Play()
			game.Debris:AddItem(clone, 2)

			return clone
		end
	end
end