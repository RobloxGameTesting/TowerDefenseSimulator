local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local UsernameFromId = require(ReplicatedStorage.Shared.Modules.UsernameFromId)

local useState = React.useState
local useEffect = React.useEffect

local function useUsernameFromId(p: number?)
	local state, setState = useState(nil)

	useEffect(function()
		if not p then
			setState(nil)
			return
		end

		setState(nil)

		local thread = nil
		thread = task.spawn(function()
			local usernameFromId = UsernameFromId(p)
			thread = nil

			if usernameFromId and usernameFromId ~= "" then
				setState(usernameFromId)
			end
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { p })

	return state
end

return useUsernameFromId