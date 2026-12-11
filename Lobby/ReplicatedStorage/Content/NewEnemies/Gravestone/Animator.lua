local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator.Initialize(p)
	local cframe = p.Model.PrimaryPart.CFrame
	p.Model:PivotTo(cframe - Vector3.new(0, 10, 0))
	local scaledTime = TimescaleUtilities.GetScaledTime(2)
	local clone = p.Model.PrimaryPart:Clone()
	p.Maid:Mark(clone:GetPropertyChangedSignal("CFrame"):Connect(function()
		p.Model:PivotTo(clone.CFrame)
	end))

	TweenService:Create(clone, TweenInfo.new(scaledTime, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = cframe
	}):Play()
	EmitterManager.toggle(p.Model, true)
	TimescaleUtilities.Wait(scaledTime)
	clone:Destroy()
	EmitterManager.toggle(p.Model, false)
end

return Animator