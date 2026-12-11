local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local random = Random.new()
local channel = NewNetwork.Channel("Map")

local function onWaveChange(p)
	local tweenInfo = TweenInfo.new(20)

	if p == 10 then
		TweenService:Create(Lighting, tweenInfo, { ClockTime = 23 }):Play()
	end
end

return function(instance, object)
	local godCubeRig = instance:WaitForChild("Environment"):WaitForChild("SuperComputer"):WaitForChild("GodCubeRig")

	local total = 0
	local cframe = CFrame.Angles(0, 0, 0)
	object:Mark(RunService.PostSimulation:Connect(function(dt)
		total += dt * GameState.TimeScale

		if random:NextNumber() < 0.4 then
			cframe = CFrame.Angles(
				math.rad((random:NextNumber(-10, 10))),
				math.rad((random:NextNumber(-10, 10))),
				(math.rad((random:NextNumber(-10, 10))))
			)
		end

		godCubeRig:PivotTo(CFrame.new(godCubeRig.WorldPivot.Position) * CFrame.Angles(0, math.rad(total * 90), 0) * cframe)
	end))

	object:Mark(channel:onEvent("TransitionScene", onWaveChange))
end