local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local channel = NewNetwork.Channel("Map")

local function arrowBunny()
	for _, child in workspace.Map.Sentrys:GetChildren() do
		local clone = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Models"):WaitForChild("PointerArrow"):Clone()

		clone.Parent = workspace.Trash
		local highlight = Instance.new("Highlight")
		highlight.Parent = child
		highlight.FillTransparency = 1
		highlight.OutlineTransparency = 1
		highlight.FillColor = Color3.fromRGB(0, 255, 55)
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255)

		local v = child:GetPivot().Position + Vector3.new(0, 3, 0)

		local position = Players.LocalPlayer.Character:GetPivot().Position

		local total = 0
		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			total += dt

			local v2 = v + Vector3.new(0, 1, 0) * (math.sin(total * GameState.TimeScale * 2) + 4)
			local v3 = workspace.CurrentCamera.CFrame.Position - v2
			local vector3 = Vector3.new(v3.X, 0, v3.Z)

			position = position:Lerp(v, dt * 2)

			local v4 = position + Vector3.new(0, math.sin(total * GameState.TimeScale * 2) + 4, 0)
			local cframe = CFrame.lookAt(v4, v4 + vector3) * CFrame.Angles(-1.5707963267948966, 0, 0)

			highlight.FillTransparency = 1 - math.sin(total * GameState.TimeScale * 4)
			highlight.OutlineTransparency = 1 - math.sin(total * GameState.TimeScale * 4)

			clone.CFrame = cframe
		end)

		TimescaleUtilities.Delay(10, function()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()

				TweenService:Create(highlight, TweenInfo.new(1), {
					FillTransparency = 1,
					OutlineTransparency = 1
				}):Play()

				TweenService:Create(clone, TweenInfo.new(1), { Transparency = 1 }):Play()

				TimescaleUtilities.Delay(1, function()
					if clone then
						clone:Destroy()
					end

					if highlight then
						highlight:Destroy()
					end
				end)
			end
		end)
	end
end

return function(_, object)
	object:Mark(channel:onEvent("Arrow", arrowBunny))
end