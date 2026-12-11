local AdService = game:GetService("AdService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local module = require("./useFFlag")
local module2 = require("./useNewNetworkEvent")

local useEffect = React.useEffect
local useState = React.useState

local function useCheckAdAvailability(p, enabled: boolean)
	local state, setState = useState(false)
	local state2, setState2 = useState(0)
	local v = module("ads.enabled", true, { enabled = enabled })

	module2("RobloxAds", "RecheckAdAvailability", function()
		setState2(function(p2)
			return p2 + 1
		end)
	end)

	useEffect(function()
		if enabled and v then
			local flag = true
			local thread = task.delay(60, function()
				local adAvailabilityNowAsync = AdService:GetAdAvailabilityNowAsync(p)

				if flag then
					setState(adAvailabilityNowAsync.AdAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable)
				end
			end)

			return function()
				flag = false

				if coroutine.status(thread) ~= "dead" then
					task.cancel(thread)
				end
			end
		end

		setState(false)
	end, { p, enabled, v, state2 })

	return state
end

return useCheckAdAvailability