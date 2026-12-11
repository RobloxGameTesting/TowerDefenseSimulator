local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local fallenBlood = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Misc"):WaitForChild("FallenBlood")

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	self.Executables = {
		CreatePuddle = function(vector3: Vector3, p: number)
			local clone = fallenBlood[math.random(1, #fallenBlood:GetChildren())]:Clone()

			clone.CFrame = CFrame.new(vector3 + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, math.rad((math.random(0, 360))), 0)

			clone.Parent = workspace.Terrain

			local size = clone.Size
			clone.Size = Vector3.new(0, 0, 0)
			TweenService:Create(clone, TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				Size = size
			}):Play()

			TimescaleUtilities.Delay(p, function()
				local tween = TweenService:Create(clone, TweenInfo.new(1), {
					Size = size * 0.5,
					Transparency = 1
				})

				tween:Play()
				tween.Completed:Connect(function()
					clone:Destroy()
				end)
			end)
		end
	}
end

return Animator