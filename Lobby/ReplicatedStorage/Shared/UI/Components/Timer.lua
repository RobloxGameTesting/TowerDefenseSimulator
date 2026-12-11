local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")

local Fusion = require(Shared.UI.Fusion)
local Computed = Fusion.Computed
local value = Fusion.Value

local function getCurrentTime()
	return workspace:GetServerTimeNow()
end

local v = value(getCurrentTime())

task.spawn(function()
	while task.wait(1) do
		v:set(getCurrentTime())
	end
end)

return function(object)
	if typeof(object) == "DateTime" then
		object = value(object)
	end

	return Computed(function()
		return (math.max(0, object:get().UnixTimestamp - v:get()))
	end)
end