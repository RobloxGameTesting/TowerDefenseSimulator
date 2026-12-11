local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Shared.UI.Fusion)
local Observer = Fusion.Observer

return function(object, callback)
	callback(object:get(false))

	return Observer(object):onChange(function()
		callback(object:get(false))
	end)
end