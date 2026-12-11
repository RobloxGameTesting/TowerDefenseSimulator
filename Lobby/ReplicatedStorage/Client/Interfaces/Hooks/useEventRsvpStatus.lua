local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local React = require(ReplicatedStorage.Shared.UI.React)

local function useEventRsvpStatus(p: string)
	local state, setState = React.useState(Enum.RsvpStatus.None)

	React.useEffect(function()
		local success, result = pcall(function()
			return SocialService:GetEventRsvpStatusAsync(p)
		end)

		if not success then
			return
		end

		setState(result)
	end, { p })

	return state
end

return useEventRsvpStatus