local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Modules.TagReplicator)

local React = require(ReplicatedStorage.Shared.UI.React)
local useBinding = React.useBinding
local useEffect = React.useEffect

local function getValue(object, p: string, p2) -- 2 equivalent calls inferred from this helper
	local selected

	if object then
		selected = object:Get(p)
	end

	return if selected == nil then p2 else selected
end

local function useReplicatorBinding(object, p: string, p2)
	local v, v2 = useBinding(getValue(object, p, p2)) -- inferred equivalent call

	useEffect(function()
		if not object then
			return
		end

		local value = getValue(object, p, p2) -- inferred equivalent call

		if object and object.Maid then
			local connection = object:GetStateChangedSignal(p):Connect(function(p3)
				if p3 == nil then
					p3 = p2
				end

				v2(p3)
			end)

			v2(value)

			return function()
				connection:Disconnect()
			end
		end
	end, { object, p })

	return v, React.useCallback(function(p3)
		if object then
			object:Set(p, p3)
		end
	end, { object, p })
end

return useReplicatorBinding