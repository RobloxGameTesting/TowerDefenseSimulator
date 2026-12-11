local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local useAsyncEffect = require(script.Parent.useAsyncEffect)

local channel = NewNetwork.Channel("EnemyStats")

return function(p: string)
	local state, setState = React.useState(nil)

	useAsyncEffect(function()
		return TypedPromise.new(function(callback)
			setState(channel:invokeServer("Get", p))
			callback()
		end)
	end, { p })

	return state
end