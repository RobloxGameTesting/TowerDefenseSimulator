local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator

function Animator.Initialize(player)
	local trophy = player.Character.Instance:WaitForChild("Trophy")
	player:OnTrackPlayed("rbxassetid://103366023065159", function(p)
		local function play()
			local basePart = trophy:FindFirstChildWhichIsA("BasePart")

			if basePart and basePart:IsDescendantOf(workspace) then
				local function doTween(transparency, p2)
					local tween = TweenService:Create(basePart, TweenInfo.new(2), {
						Transparency = transparency
					})

					tween:Play()
					tween.Completed:Once(function()
						EmitterManager.toggle(basePart, p2)
					end)
				end
				basePart.Transparency = 1
				doTween(0, true)
				task.delay(6, function()
					if basePart and basePart:IsDescendantOf(workspace) then
						doTween(1, false)
					end
				end)
			end
		end
		play()
		local didLoopConnection = p.DidLoop:Connect(play)
		p.Stopped:Once(function()
			didLoopConnection:Disconnect()
		end)
	end)
end

return Animator