local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Flairs = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Flairs)
local React = require(ReplicatedStorage.Shared.UI.React)
local useChild = require(script.Parent.useChild)

local isRunning = RunService:IsRunning()

return function()
	local v = useChild(isRunning and ReplicatedStorage or ServerStorage, "Content")
	local folder = useChild(v, "Flair")

	return React.useMemo(function()
		local result = {}

		for _, moduleScript in folder:GetDescendants() do
			if not moduleScript:IsA("ModuleScript") then
				continue
			end

			local flairs = Flairs(moduleScript.Name)

			if flairs then
				result[moduleScript.Name] = flairs
			end
		end

		return result
	end, { v, folder })
end