local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local GlobalBus = require(ReplicatedStorage.Shared.Modules.GlobalBus)
require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local v = TagReplicator._new(ReplicatedStorage.StateReplicators:WaitForChild("NarratorMapReplicator"))

local function hideTowers()
	for _, model in workspace:WaitForChild("Towers"):GetChildren() do
		if not model:IsA("Model") then
			continue
		end

		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 1
			end
		end
	end
end

local function unHideTowers()
	for _, model in workspace:WaitForChild("Towers"):GetChildren() do
		if not model:IsA("Model") then
			continue
		end

		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = 0
			end
		end
	end
end

local function hideCharacters()
	for _, v2 in Players:GetPlayers() do
		local character = v2.Character

		if not character then
			continue
		end

		character.PrimaryPart.Anchored = true
		character:SetAttribute("OGPivot", character:GetPivot())
		character:PivotTo(CFrame.new(0, 5000, 0))
	end
end

local function unHideCharacters()
	for _, v2 in Players:GetPlayers() do
		local character = v2.Character

		if not character then
			continue
		end

		character.PrimaryPart.Anchored = false
		local ogPivot = character:GetAttribute("OGPivot")

		if ogPivot then
			character:PivotTo(ogPivot)
		end
	end
end

return function(instance, object)
	local Main = require(instance:WaitForChild("AnimatorCode"):WaitForChild("Main"))
	local main = Main()

	object:Mark(GlobalBus.Connect("ToggleMapLights", function(flag: boolean)
		main.toggleLights(flag)
	end))

	main.setShaker(Shaker)

	main.makePhaseInvisible(1)
	main.makePhaseInvisible(2)
	main.makePhaseInvisible(3)

	for _, light in main.lights do
		light:Dance()
	end

	GameState.Replicator:GetStateChangedSignal("Wave"):Connect(function(p: number)
		main.toggleCardboardCutOut(p)
	end)

	v:GetStateChangedSignal("Phase"):Connect(function(p: number)
		local previousPhase = v:Get("PreviousPhase")
		main.followSpline()
		main.transitionMapPhase(previousPhase, p)

		task.delay(5, function()
			local tagged = CollectionService:GetTagged("Cloud")

			for _, v2 in tagged do
				v2:SetAttribute("Height", v2:GetAttribute("Height") + 4)
			end
		end)

		if p == 3 then
			task.delay(4, function()
				for _, mainGear in main.mainGears do
					mainGear:Spin()
				end
			end)

			task.wait(10)
			main.desturctionPhase()
		end
	end)

	v:GetStateChangedSignal("HideTowers"):Connect(function(flag: boolean)
		if flag then
			hideCharacters()
			hideTowers()
		else
			main.cancelSpline()
			unHideTowers()
			unHideCharacters()
		end
	end)

	main.toggleCardboardCutOut(GameState.Replicator:WaitForState("Wave"))
	object:Mark(function()
		main.Destroy()
	end)
end