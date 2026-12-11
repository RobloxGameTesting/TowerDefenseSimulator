local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.UI.React)
local useEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.useEvent)
local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)

return function(instance, propertyName: string)
	local v, v2 = useReactBinding(instance[propertyName])

	useEvent(instance:GetPropertyChangedSignal(propertyName), function()
		v2(instance[propertyName])
	end)

	return v
end