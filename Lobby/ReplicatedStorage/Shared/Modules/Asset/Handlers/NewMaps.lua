local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local content = Content("Maps")

local v = {}

return function(childName, p)
	if v[childName] then
		if p and not v[childName].Gamemodes[p] then
			return
		end

		return v[childName]
	else
		if not content:FindFirstChild(childName) then
			return
		end

		local module = nil
		local Animator = nil
		local v2

		if content[childName]:IsA("ModuleScript") then
			v2 = require(content[childName])
		else
			local v3 = content[childName]
			v2 = require(v3.Data)

			if RunService:IsServer() then
				local child = ServerStorage.Animators.Maps:FindFirstChild(childName)

				if child then
					module = require(child)
				end
			elseif v3:FindFirstChild("Animator") then
				Animator = require(v3.Animator)
			end
		end

		if v2 then
			v2.Animator = Animator
			v2.Controller = module
		end

		if p and not v2.Gamemodes[p] then
			return
		end

		v[childName] = v2

		return v2
	end
end