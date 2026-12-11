local RunService = game:GetService("RunService")

local Concur = require(script.Parent.Concur)
local Loader = require(script.Parent.Loader)

return function(p, p2: string, p3)
	local descendants = Loader.LoadDescendants(p, function(p4)
		if not (p3 and p3.modulePredicate) then
			return Loader.MatchesName(p2)(p4)
		end

		return p3.modulePredicate(p4) == true and Loader.MatchesName(p2)(p4)
	end)

	local all = Loader.SpawnAll(descendants, "onStart")

	if Concur.all(all):Await(5) == Concur.Errors.Timeout then
		error("Modules failed to start within 5 seconds. Please check your onStart functions.")
	end

	for k, descendant in descendants do
		if not (typeof(descendant) == "table" and descendant.onUpdate) then
			continue
		end

		local v = not descendant.stepType and "Heartbeat" or descendant.stepType

		if descendant.stepType == "Stepped" then
			RunService.Stepped:Connect(function(_, dt)
				debug.profilebegin(k .. "_SteppedUpdate")
				descendant.onUpdate(dt)
				debug.profileend()
			end)
		elseif descendant.stepType == "RenderStepped" and descendant.priority and RunService:IsClient() then
			RunService:BindToRenderStep(k .. "Update", descendant.priority, function(p4)
				debug.profilebegin(k .. "_RenderSteppedUpdate")
				descendant.onUpdate(p4)
				debug.profileend()
			end)
		else
			RunService[v]:Connect(function(p4)
				debug.profilebegin(k .. "_HeartbeatUpdate")
				descendant.onUpdate(p4)
				debug.profileend()
			end)
		end
	end

	Loader.SpawnAll(descendants, "onLoaded")
end