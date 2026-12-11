local BadgeService = game:GetService("BadgeService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)

local useState = React.useState
local useEffect = React.useEffect
local LocalPlayer = Players.LocalPlayer
local v = {}

local function hasBadges(options)
	local function getOwnedBadgeIds()
		local ownedBadgeIds = {}

		for _, item in options do
			if v[item] == true then
				table.insert(ownedBadgeIds, item)
			end
		end

		return ownedBadgeIds
	end

	local v2 = {}

	for _, item in options do
		if v[item] == nil then
			table.insert(v2, item)
		end
	end

	if #v2 == 0 then
		return TypedPromise.resolve(getOwnedBadgeIds())
	end

	if #v2 == 1 then
		return TypedPromise.new(function(callback, callback2)
			local success, result = pcall(function()
				return BadgeService:UserHasBadgeAsync(LocalPlayer.UserId, v2[1])
			end)

			if not success then
				callback2(result)
				return
			end

			v[v2[1]] = result

			callback(getOwnedBadgeIds())
		end)
	end

	return TypedPromise.new(function(callback, callback2)
		local success, result = pcall(function()
			return BadgeService:CheckUserBadgesAsync(LocalPlayer.UserId, v2)
		end)

		if not success then
			callback2(result)
			return
		end

		for _, v3 in v2 do
			v[v3] = false
		end

		for _, v3 in result do
			v[v3] = true
		end

		callback(getOwnedBadgeIds())
	end)
end

local function useBadges(options, flag: boolean?)
	local state, setState

	if flag then
		state, setState = useReactBinding({})
	else
		state, setState = useState({})
	end

	useEffect(function()
		setState({})

		local v2 = hasBadges(options):andThen(function(items)
			for _, item in items do
				if flag then
					local clone = table.clone(state:getValue())
					clone[item] = true
					setState(clone)
				else
					setState(function(p)
						local clone = table.clone(p)
						clone[item] = true
						return clone
					end)
				end
			end
		end):catch(function(p)
			warn("Failed to get badges", p)
		end)

		return function()
			v2:cancel()
		end
	end, options or {})

	return state
end

return useBadges