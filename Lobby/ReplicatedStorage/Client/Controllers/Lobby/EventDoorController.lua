local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SoundService = game:GetService("SoundService")

local FFlagController = require(ReplicatedStorage.Client.Controllers.Shared.FFlagController)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local EventDoorController = {}

local thread = nil
local v = nil
FFlagController.get("event.active", false)

local function playDoorSound(stone, soundId: string)
	if v then
		v:Destroy()
		v = nil
	end

	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = 1
	sound.SoundGroup = SoundService:FindFirstChild("Ambience")
	sound.Parent = stone

	sound.Ended:Connect(function()
		sound:Destroy()
	end)

	sound:Play()
	v = sound
end

local function openDoor(data)
	playDoorSound(data.stone, "rbxassetid://80380698692499")
	thread = task.delay(0.5, function()
		spr.target(data.upper, 0.8, 1, {
			Pivot = data.upperStartCFrame * CFrame.new(0, 16, 0)
		})
		spr.target(data.lower, 0.8, 1, {
			Pivot = data.lowerStartCFrame * CFrame.new(0, -18, 0)
		})
	end)
	spr.target(data.stone, 0.8, 1, {
		CFrame = data.stoneStartCFrame * CFrame.new(0, -32.5, 0)
	})
end

local function closeDoor(data)
	playDoorSound(data.stone, "rbxassetid://97308089869488")
	thread = task.delay(0.5, function()
		spr.target(data.upper, 0.8, 0.7, { Pivot = data.upperStartCFrame })
		spr.target(data.lower, 0.8, 0.7, { Pivot = data.lowerStartCFrame })
	end)
	spr.target(data.stone, 1, 1, { CFrame = data.stoneStartCFrame })
end

local function toggleDoor(data, flag: boolean)
	spr.stop(data.upper, "Pivot")
	spr.stop(data.lower, "Pivot")
	spr.stop(data.stone, "CFrame")

	if thread then
		task.cancel(thread)
		thread = nil
	end

	for _, folder in { data.lower, data.upper } do
		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				part.CanCollide = not flag
			end
		end
	end

	if flag then
		openDoor(data)
	else
		closeDoor(data)
	end
end

function EventDoorController.init() end

task.spawn(EventDoorController.init)
return EventDoorController