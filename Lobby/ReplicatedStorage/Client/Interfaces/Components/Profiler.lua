local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local ProfilerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ProfilerStore)

local function abbreviateSeconds(p: number)
	if p < 1e-6 then
		return ("%dns"):format(p * 1000000000)
	end

	if p < 0.001 then
		return ("%dus"):format(p * 1000000)
	end

	if p < 1 then
		return ("%dms"):format(p * 1000)
	end

	return ("%ds"):format(p)
end

local function abbreviateMiliseconds(p: number) -- 3 equivalent calls inferred from this helper
	if p < 0.001 then
		return ("%dns"):format(p * 1000000)
	end

	if p < 1 then
		return ("%dus"):format(p * 1000)
	end

	if p < 1000 then
		return ("%dms"):format(p)
	end

	return ("%ds"):format(p / 1000)
end

if _G.__PROFILE__ then
	return function(p)
		local id = p.Id

		if id then
			return createElement(60114, {
				id = id,
				onRender = function(_, p2, p3, p4, p5, p6)
					local v = abbreviateMiliseconds(p3) -- inferred equivalent call
					local v2 = abbreviateMiliseconds(p4) -- inferred equivalent call
					local v3 = abbreviateMiliseconds(p6 - p5) -- inferred equivalent call

					ProfilerStore.update(id, { p2, v, v2, v3 })
				end
			}, p.children or {})
		end
	end
end

return function(p)
	return React.createElement(React.Fragment, {}, p.children or {})
end