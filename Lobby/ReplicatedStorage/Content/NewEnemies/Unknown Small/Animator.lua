local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator.Initialize(object)
	object.OnDestroy:Connect(function(_: number)
		local unknownExplosion = ReplicatedStorage.Assets.Effects.Mob:FindFirstChild("UnknownExplosion")

		if unknownExplosion then
			local clone = unknownExplosion:Clone()
			clone.Parent = workspace.Trash
			clone.CFrame = object.Model.PrimaryPart.Node.WorldCFrame
			EmitterManager.manualEmit(clone)
			object:Delay(0.5, function()
				local surfaceGui = clone:FindFirstChildWhichIsA("SurfaceGui", true)

				if surfaceGui then
					for _, image in surfaceGui:GetDescendants() do
						if image:IsA("ImageLabel") then
							TweenService:Create(image, TweenInfo.new(0.5), { ImageTransparency = 1 }):Play()
						end
					end

					object:Wait(0.5)
				end

				if clone and clone.Parent then
					clone:Destroy()
				end
			end)
		end
	end)
end

return Animator