local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Assets = ReplicatedStorage:WaitForChild("Assets")
local LocalPlayer = Players.LocalPlayer

local Charm = require(ReplicatedStorage.Packages.Charm)

local Character = Assets.Templates:WaitForChild("Character")
local signal, v = Charm.signal(Character)

task.spawn(function()
	if not RunService:IsRunning() then
		return
	end

	local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
	character:WaitForChild("Humanoid")
	character:WaitForChild("HumanoidRootPart")

	character.Archivable = true

	local clone = character:Clone()
	clone.Archivable = true
	clone:PivotTo(CFrame.new())

	local humanoid = clone:FindFirstChildOfClass("Humanoid")
	local animate = clone:FindFirstChild("Animate")

	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end

	if animate then
		animate:Destroy()
	end

	v(clone)
end)
return { getCharacter = signal }