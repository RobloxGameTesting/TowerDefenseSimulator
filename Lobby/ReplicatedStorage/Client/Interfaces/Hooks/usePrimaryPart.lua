local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local useEffect = React.useEffect
local useEvent = require(script.Parent.useEvent)

local v = Signal.new()

return function(instance, p)
	local useState = React.useState
	local v2 = if instance then instance.PrimaryPart else p
	local state, setState = useState(v2)
	local v3

	if instance then
		v3 = instance:GetPropertyChangedSignal("PrimaryPart")
	else
		v3 = v
	end

	useEvent(v3, function()
		if instance then
			setState(instance.PrimaryPart)
		end
	end, { instance })

	useEffect(function()
		local v4 = if instance then instance.PrimaryPart else p
		setState(v4)
	end, { instance })

	return state
end