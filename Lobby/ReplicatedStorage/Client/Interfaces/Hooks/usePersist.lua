local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PersistController = require(ReplicatedStorage.Client.Controllers.Shared.PersistController)

local React = require(ReplicatedStorage.Shared.UI.React)

local useCallback = React.useCallback
local useState = React.useState
local useEffect = React.useEffect

local function usePersist(list, p)
	local state, setState = useState(p)
	local state2, setState2 = useState(false)

	local v = useCallback(function()
		if not PersistController.update(list) then
			warn(`failed to update value for query: ${unpack(list)}`)
		end

		setState2(true)
	end, list)

	useEffect(function()
		setState(p)
		setState2(false)

		local v2, v3 = PersistController.get(list)

		if not v2 then
			warn(`failed to get value for query: {unpack(list)}`)

			return
		end

		if v3 == nil then
			v3 = p
		end

		setState(v3)
	end, list)

	useEffect(function()
		if state2 then
			setState(p)
			PersistController.update(list)
		end
	end, { state2, p })

	return state, v
end

return usePersist