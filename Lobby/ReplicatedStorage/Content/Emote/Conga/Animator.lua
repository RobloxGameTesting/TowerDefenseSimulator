local RunService = game:GetService("RunService")
local Animator = {}

function Animator.Initialize(player)
	local character = player.Character

	local root = character.Root
	local humanoid = character.Humanoid

	local target = player.Target
	local character2 = target and target.Character

	if character2 then
		character2:SetAttribute("EmoteInteractable", false)

		player.emoteChanged = character2:GetAttributeChangedSignal("Emoting"):Connect(function()
			if character2:GetAttribute("Emoting") == true then
				return
			end

			if player.emoteChanged then
				player.emoteChanged:Disconnect()
				player.emoteChanged = nil
			end

			target = nil
			character2 = nil
			player.Target = nil
		end)
	end

	if player.Local and not player.Preview then
		player.walkToPoint = RunService.Heartbeat:Connect(function()
			if not target then
				humanoid:MoveTo(root.Position + root.CFrame.LookVector * 10)

				return
			end

			local primaryPart = character2 and character2.PrimaryPart

			if not primaryPart then
				target = nil
				return
			end

			local v = primaryPart.CFrame * CFrame.new(0, 0, 2)

			local lookVector = CFrame.lookAt(root.Position, v.Position).LookVector

			humanoid:MoveTo(root.Position + lookVector * 10)
		end)
	end
end

function Animator.Destroy(player)
	if player.Local then
		player.Character.Humanoid:MoveTo(player.Character.Root.Position)
	end

	if player.emoteChanged then
		player.emoteChanged:Disconnect()
		player.emoteChanged = nil
	end

	if player.walkToPoint then
		player.walkToPoint:Disconnect()
		player.walkToPoint = nil
	end
end

return Animator