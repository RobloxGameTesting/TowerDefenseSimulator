local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect

return function(instance, propertyName: string)
	local useState = React.useState
	local v

	if instance then
		v = instance[propertyName]
	end

	local state, setState = useState(v)

	useEffect(function()
		if not instance then
			return
		end

		local connection = instance:GetPropertyChangedSignal(propertyName):Connect(function()
			setState(instance[propertyName])
		end)

		return function()
			connection:Disconnect()
		end
	end, { instance, propertyName })

	return state
end