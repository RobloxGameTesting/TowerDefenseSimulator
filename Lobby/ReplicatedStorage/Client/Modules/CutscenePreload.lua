local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

return function(callback, p: number)
	return Promise.new(function(callback2, callback3, callback4)
		local thread = task.defer(function()
			local success, result = pcall(callback)

			if success then
				callback2(result)
			else
				callback3(result)
			end
		end)
		callback4(function()
			if coroutine.status(thread) ~= "dead" then
				task.cancel(thread)
			end
		end)
	end):timeout(p, "Cutscene assets did not finish loading. Retry this scene.")
end