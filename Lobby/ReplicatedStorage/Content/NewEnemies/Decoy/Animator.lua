local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator.Initialize(data)
	local v = EasySound.Create({
		id = "rbxassetid://100708395084912",
		parent = data.Model.PrimaryPart,
		volume = 0.5,
		audioGroup = "Enemies"
	})

	data.OnDestroy:Connect(function()
		local clone = data.Model.Explosion:Clone()

		clone.Parent = workspace.Trash
		clone:ScaleTo(data.Stats.ExplosionRadius)
		clone:PivotTo(data.Model.HumanoidRootPart.CFrame)

		v:Play()
		EmitterManager.manualEmit(clone)

		TimescaleUtilities.Delay(5, function()
			clone:Destroy()
		end)
	end)
end

return Animator