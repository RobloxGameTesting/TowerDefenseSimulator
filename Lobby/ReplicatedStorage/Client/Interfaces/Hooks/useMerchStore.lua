local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StateReplicators = ReplicatedStorage.StateReplicators

local CommerceProductInfo = require(ReplicatedStorage.Shared.Modules.CommerceProductInfo)
local React = require(ReplicatedStorage.Shared.UI.React)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local useMemo = React.useMemo
local useState = React.useState
local useEffect = React.useEffect
local useCallback = React.useCallback

local function useMerchStore(flag: boolean)
	local state, setState = useState(false)

	local state2, setState2 = useState(true)
	local state3, setState3 = useState(true)

	local state4, setState4 = useState({})
	local state5, setState5 = useState({})
	local state6, setState6 = useState({})

	local state7, setState7 = useState(false)

	local products = useMemo(function()
		local clone = table.clone(state6)

		table.sort(clone, function(a, b): boolean
			local index = table.find(state5, a.id)
			local index2 = table.find(state5, b.id)

			if index and not index2 then
				return true
			end

			if index2 and not index then
				return false
			end

			if index and index2 then
				return index < index2
			end

			local v = a.items and #a.items or 0
			local v2 = b.items and #b.items or 0

			if v == v2 then
				return a.items[1].text < b.items[1].text
			end

			return v2 < v
		end)

		for k, v in clone do
			local clone2 = table.clone(v)
			clone2.featured = table.find(state5, v.id) ~= nil
			clone[k] = clone2
		end

		return clone
	end, { state5, state6 })

	useEffect(function()
		if next(state4) == nil or not state then
			setState6({})
			setState3(false)
		else
			setState3(true)

			local v = CommerceProductInfo.fetchProductsInfo(state4):andThen(function(p)
				setState6(p)
			end):finally(function()
				setState3(false)
			end)

			return function()
				v:cancel()
			end
		end
	end, { state4, state })

	useEffect(function()
		if flag then
			local changedConnection = nil
			local v = nil

			local thread = task.spawn(function()
				local merchStoreReplicator = StateReplicators:WaitForChild("MerchStoreReplicator")

				v = TagReplicator.getReplicatorEntityFromFolder(merchStoreReplicator)
				changedConnection = v.Changed:Connect(function()
					local loading = v:Get("loading") or false

					setState2(loading)
					setState7(v:Get("enabled") or false)

					setState4(loading and {} or v:Get("items") or {})

					setState5(loading and {} or v:Get("featured") or {})
				end)

				local loading = v:Get("loading") or false

				setState2(loading)
				setState7(v:Get("enabled") or false)

				setState4(loading and {} or v:Get("items") or {})
				setState5(loading and {} or v:Get("featured") or {})
			end)

			return function()
				task.cancel(thread)

				if changedConnection then
					changedConnection:Disconnect()
				end

				if v then
					v:Destroy()
				end
			end
		end

		setState4({})
		setState7(false)
	end, { flag })

	return flag and state7, {
		loading = state2 or state3,
		products = products,
		fetch = useCallback(function()
			if state then
				return
			end

			setState(true)
		end, { state })
	}
end

return useMerchStore