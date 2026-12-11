local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local useEvent = require(script.Parent.useEvent)

local v = Signal.new()

return function(instance)
	local state, setState = React.useState(not instance and {} or instance:GetChildren())

	local v2 = if instance then instance.ChildAdded else v
	useEvent(v2, function(_)
		setState(not instance and {} or instance:GetChildren())
	end, { instance })

	local v3 = if instance then instance.ChildRemoved else v
	useEvent(v3, function(_)
		setState(not instance and {} or instance:GetChildren())
	end, { instance })

	React.useEffect(function()
		setState(not instance and {} or instance:GetChildren())
	end, { instance })

	return state
end