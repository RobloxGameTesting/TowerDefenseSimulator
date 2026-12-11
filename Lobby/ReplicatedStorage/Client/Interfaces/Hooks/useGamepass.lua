local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useEffect = React.useEffect
local useState = React.useState

local set = {}
local v = {}

local function onGamepassPurchase(value: number, fn)
	local v2 = v[value] ~= nil
	local v3 = v[value] or {}
	table.insert(v3, fn)

	local function fn2()
		if not v[value] then
			return
		end

		local index = table.find(v[value], fn)

		if index then
			table.remove(v3, index)
		end
	end

	if v2 then
		return fn2
	end

	v[value] = v3

	local promptGamePassPurchaseFinishedConnection = nil

	local function resolve() -- 2 equivalent calls inferred from this helper
		if promptGamePassPurchaseFinishedConnection then
			promptGamePassPurchaseFinishedConnection:Disconnect()
			promptGamePassPurchaseFinishedConnection = nil
		end

		set[value] = true
		v[value] = nil

		for _, v4 in ipairs(v3) do
			v4()
		end
	end

	promptGamePassPurchaseFinishedConnection = MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p, p2, p3)
		if p ~= Players.LocalPlayer or p2 ~= value or not p3 then
			return
		end

		resolve() -- inferred equivalent call
	end)

	task.spawn(function()
		local success, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(Players.LocalPlayer.UserId, value)
		end)

		if success and result then
			resolve() -- inferred equivalent call
		end
	end)

	return fn2
end

local function useGamepass(value: number)
	assert(type(value) == "number", "gamepassId must be a number")

	local state, setState = useState(set[value])

	useEffect(function()
		if not set[value] then
			return onGamepassPurchase(value, function()
				setState(true)
			end)
		end

		setState(set[value])
	end, { value })

	return state == true, function()
		MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, value)
	end
end

return useGamepass