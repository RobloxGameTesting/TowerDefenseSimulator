local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Animator = {}
Animator.__index = Animator

function Animator.Initialize(player)
	local rightHand = player.Character.Instance:WaitForChild("RightHand")
	local basket = player.Character.Instance:WaitForChild("Basket")
	local basketMotor = basket:WaitForChild("BasketMotor")
	basketMotor.Part0 = rightHand

	if not player.Preview then
		player:OnTrackPlayed("rbxassetid://77612755835022", function(object)
			object:GetMarkerReachedSignal("Confetti"):Connect(function()
				EmitterManager.manualEmit(basket)
			end)
		end)
	end

	if player.Local then
		local character = player.Character
		local root = character.Root
		local humanoid = character.Humanoid
		player.Maid:Mark(RunService.Heartbeat:Connect(function()
			humanoid:MoveTo(root.Position + root.CFrame.LookVector * 10)
		end))
	end
end

function Animator.Destroy(player)
	if player.Local then
		player.Character.Humanoid:MoveTo(player.Character.Root.Position)
	end
end

return Animator