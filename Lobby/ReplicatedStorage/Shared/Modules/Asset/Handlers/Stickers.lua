local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local content = Content("Sticker")

local v = {}

return function(childName: string)
	if v[childName] then
		return v[childName]
	end

	local Animator = nil

	local moduleScript = content:WaitForChild(childName)
	local v2

	if moduleScript:IsA("ModuleScript") then
		v2 = require(moduleScript)
	else
		v2 = require(moduleScript.Data)

		if RunService:IsClient() and moduleScript:FindFirstChild("Animator") then
			Animator = require(moduleScript.Animator)
		end
	end

	if v2 then
		v2.Animator = Animator
	end

	v[childName] = v2

	return v2
end