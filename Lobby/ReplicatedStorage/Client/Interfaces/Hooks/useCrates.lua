local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ContentAssets = require(ReplicatedStorage.Shared.Modules.ContentAssets)
local NewCrates = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewCrates)
local Network = require(ReplicatedStorage.Shared.UI.Network)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Packages.Sift)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local useChildren = require(script.Parent.useChildren)
local useFFlag = require(script.Parent.useFFlag)
local useState = React.useState
local useEffect = React.useEffect

local contentAssets = ContentAssets("Crates")
local channel = Network.Channel("Shop")

local v = {}
local v2 = Signal.new()

channel:On("Update", function(options)
	v = options or {}
	v2:Fire()
end)

task.spawn(function()
	v = channel:InvokeServer("GetCrates") or {}
	v2:Fire()
end)

return function(enabled: boolean?)
	local v3 = useChildren(contentAssets)

	local state, setState = useState(v)

	local v4 = useFFlag("disabled_crates", {}, enabled ~= nil and { enabled = enabled } or nil)

	useEffect(function()
		local connection = v2:Connect(function()
			setState(tbl.clone(v))
		end)

		return function()
			connection:Disconnect()
		end
	end, {})

	return React.useMemo(function()
		local set = {}
		local clonesByName = {}

		for _, v5 in v4 do
			set[v5] = true
		end

		for _, v5 in v3 do
			if set[v5.Name] then
				continue
			end

			local clone = NewCrates(v5.Name)

			if not clone then
				continue
			end

			local v6 = state[v5.Name]

			if not (not clone.Remote or v6) then
				continue
			end

			if v6 then
				clone = tbl.deepClone(clone)

				clone.Contents = v6.Contents or clone.Contents
				clone.Daily = v6.Daily or clone.Daily
				local dailyOnly

				if v6.DailyOnly == nil then
					dailyOnly = clone.DailyOnly
				else
					dailyOnly = v6.DailyOnly
				end

				clone.DailyOnly = dailyOnly
				local price

				if v6.Price ~= false then
					price = v6.Price or clone.Price
				end

				clone.Price = price
			end

			clonesByName[v5.Name] = clone
		end

		return clonesByName
	end, { v3, state, v4 })
end