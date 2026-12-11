local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local Animator = {}
Animator.__index = Animator

local _ = { intro = 138247928917028, loop = 79435343450313 }

function Animator.Initialize(player)
	local rightHand = player.Character.Instance:WaitForChild("RightHand")
	local bunnyMesh = player.Character.Instance:WaitForChild("BunnyMesh"):WaitForChild("BunnyMesh")
	local bunnyMesh_2 = bunnyMesh:WaitForChild("BunnyMesh")
	bunnyMesh_2.Part0 = rightHand

	if not player.Preview then
		local v = EasySound.Create({
			id = 138247928917028,
			parent = bunnyMesh,
			audioGroup = "Emotes",
			timeScaled = false,
			destroyOnEnd = true,
			volume = 0.5
		})

		local v2 = EasySound.Create({
			id = 79435343450313,
			parent = bunnyMesh,
			audioGroup = "Emotes",
			timeScaled = false,
			looped = true,
			volume = 0.5
		})

		v:Play()
		player.Maid:Mark(function()
			v:Destroy()
			v2:Destroy()
		end)
		player.Maid:Mark(v.Ended:Once(function()
			if bunnyMesh:IsDescendantOf(workspace) then
				v2:Play()
			end
		end))

		if player.Local then
			local character = player.Character
			local root = character.Root
			local humanoid = character.Humanoid
			player.Maid:Mark(RunService.Heartbeat:Connect(function()
				humanoid:MoveTo(root.Position + root.CFrame.LookVector * 10)
			end))
		end
	end
end

function Animator:Destroy()
	if self.Local then
		self.Character.Humanoid:MoveTo(self.Character.Root.Position)
	end
end

return Animator