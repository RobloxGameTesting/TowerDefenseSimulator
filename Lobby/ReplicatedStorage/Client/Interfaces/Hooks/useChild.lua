local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local useEvent = require(script.Parent.useEvent)

local v = Signal.new()

return function(instance, childName: string, p)
	local useState = React.useState
	local v2

	if instance then
		v2 = instance:FindFirstChild(childName)
	else
		v2 = p
	end

	local state, setState = useState(v2)

	local v3 = if instance then instance.ChildAdded else v
	useEvent(v3, function(p2)
		if p2.Name == childName then
			setState(p2)
		end
	end, { instance, childName })

	local v4 = if instance then instance.ChildRemoved else v
	useEvent(v4, function(p2)
		if p2.Name == childName then
			setState(p)
		end
	end, { instance, childName })

	React.useEffect(function()
		local v5

		if instance then
			v5 = instance:FindFirstChild(childName)
		else
			v5 = p
		end

		setState(v5)
	end, { instance, childName })

	return state
end