local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Profiler = require(ReplicatedStorage.Client.Interfaces.Components.Profiler)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

if _G.__PROFILE__ then
	return function(id: string, p)
		return createElement(Profiler, { Id = id }, { [id] = p })
	end
end

return function(_: string, p)
	return p
end