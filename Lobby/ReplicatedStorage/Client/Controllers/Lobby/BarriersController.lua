local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local function getElevatorLabel(instance) -- 2 equivalent calls inferred from this helper
	local display = instance:FindFirstChild("Display")
	local timer = display and display:FindFirstChild("Timer")
	local textLabel = timer and timer:FindFirstChild("TextLabel")

	if textLabel and textLabel:IsA("TextLabel") then
		return textLabel
	end

	return nil
end

local function getElevatorStatusText(instance)
	local timer = instance:GetAttribute("Timer")

	if typeof(timer) == "number" and timer >= 0 then
		return (tostring(timer))
	end

	return `{instance:GetAttribute("Players") or 0}/{instance:GetAttribute("Capacity") or 0}`
end

task.spawn(function()
	local level = Players.LocalPlayer:WaitForChild("Level")
	local barriers = workspace:WaitForChild("Lobby"):WaitForChild("Barriers")

	local hardcoreDoors = workspace:WaitForChild("Lobby"):WaitForChild("HardcoreDoors")
	local doorLeft = hardcoreDoors:WaitForChild("DoorLeft")
	local doorRight = hardcoreDoors:WaitForChild("DoorRight")

	local v = {
		left = {
			open = doorLeft:GetPivot(),
			close = doorLeft:GetPivot() * CFrame.new(0, 0, 12)
		},
		right = {
			open = doorRight:GetPivot(),
			close = doorRight:GetPivot() * CFrame.new(0, 0, 12)
		}
	}

	local v2 = {}

	local function updateElevatorDisplay(instance) -- 2 equivalent calls inferred from this helper
		local level2 = instance:GetAttribute("Level") or 0
		local elevatorLabel = getElevatorLabel(instance) -- inferred equivalent call

		if not elevatorLabel then
			return
		end

		local text

		if level.Value < level2 then
			text = `Unlocks at Level {level2}`
		else
			text = getElevatorStatusText(instance)
		end

		if elevatorLabel.Text ~= text then
			elevatorLabel.Text = text
		end
	end

	local function watchElevator(instance)
		if v2[instance] then
			return
		end

		local elevatorLabel = getElevatorLabel(instance) -- inferred equivalent call

		if not elevatorLabel then
			return
		end

		v2[instance] = elevatorLabel:GetPropertyChangedSignal("Text"):Connect(function()
			task.defer(updateElevatorDisplay, instance)
		end)
		updateElevatorDisplay(instance) -- inferred equivalent call
	end

	local function unwatchElevator(p)
		local connection = v2[p]

		if connection then
			connection:Disconnect()
			v2[p] = nil
		end
	end

	local function updateElevatorDisplays()
		for _, v3 in CollectionService:GetTagged("Elevator") do
			watchElevator(v3)
			updateElevatorDisplay(v3) -- inferred equivalent call
		end
	end

	local function updateBarriers()
		for _, part in pairs(barriers:GetChildren()) do
			local level2 = part:GetAttribute("Level") or 0
			local v3 = level.Value < level2

			if part:GetAttribute("type") == "Hardcore" then
				local v4 = not v3
				spr.target(doorLeft, 1, 0.2, {
					Pivot = v.left[v4 and "open" or "close"]
				})

				spr.target(doorRight, 0.5, 0.2, {
					Pivot = v.right[v4 and "open" or "close"]
				})
			end

			if v3 then
				local textLabel = part:FindFirstChild("TextLabel", true)

				if textLabel then
					textLabel.Text = `LEVEL {level2}+`
				end
			elseif part:IsA("BasePart") then
				part:Destroy()
			end
		end
	end

	updateBarriers()
	updateElevatorDisplays()
	CollectionService:GetInstanceAddedSignal("LevelBarrier"):Connect(updateBarriers)
	CollectionService:GetInstanceAddedSignal("Elevator"):Connect(watchElevator)
	CollectionService:GetInstanceRemovedSignal("Elevator"):Connect(unwatchElevator)

	level.Changed:Connect(function()
		updateBarriers()
		updateElevatorDisplays()
	end)
end)

return true