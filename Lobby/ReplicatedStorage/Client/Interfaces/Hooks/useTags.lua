local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local NewTags = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewTags)
local useChild = require(script.Parent.useChild)

local isRunning = RunService:IsRunning()

return function()
	local v = useChild(isRunning and ReplicatedStorage or ServerStorage, "Content")
	local folder = useChild(v, "Nametag")

	return React.useMemo(function()
		local result = {}

		for _, moduleScript in folder:GetDescendants() do
			if moduleScript:IsA("ModuleScript") == false then
				continue
			end

			local newTags = NewTags(moduleScript.Name)

			if newTags then
				result[moduleScript.Name] = newTags
			end
		end

		return result
	end, { v, folder })
end