local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local ProductInfoCache = require(ReplicatedStorage.Shared.Modules.ProductInfoCache)
local Purchasables = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Shop.Purchasables)
local React = require(ReplicatedStorage.Shared.UI.React)
local TowerExpUtil = require(ReplicatedStorage.Shared.Modules.TowerExpUtil)

local useCache = require(script.Parent.useCache)
local useTowers = require(script.Parent.useTowers)

local useEffect = React.useEffect

local function useTowerPurchaseData(p: string?, flag: boolean?)
	local state, setState = React.useState({})
	local state2, setState2 = React.useState(false)

	local v = useTowers()
	local v2 = p and v[p]
	local towerExp = useCache("TowerExp", {}, flag)

	useEffect(function()
		if v2 then
			setState({})
			setState2(true)

			local thread = task.spawn(function()
				local v3 = {}

				local price = v2.Properties.Price
				local v4 = v2.Properties.Gamepass

				local evolutionLevel = v2.Properties.EvolutionLevel
				local eligible2

				if evolutionLevel then
					local v5 = nil

					for k, v6 in v do
						if v6.Properties.EvolvedTo == p then
							v5 = k
							break
						end
					end

					if v5 then
						eligible2 = evolutionLevel <= TowerExpUtil.getLevel({ TowerExp = towerExp }, v5)
					else
						eligible2 = false
					end
				else
					eligible2 = true
				end

				if not v4 then
					for _, tower in Purchasables.Towers do
						if tower.Name == p then
							v4 = { Id = tower.GamepassId, GiftId = tower.GamepassGiftId }
							break
						end
					end
				end

				if price then
					local v5

					if price[1] == nil then
						v5 = false
					else
						v5 = typeof(price[1]) == "table"
					end

					if v5 then
						for _, v6 in price do
							table.insert(v3, {
								Type = v6.Type,
								Value = v6.Value,
								Eligible = eligible2
							})
						end
					else
						local kind = price.Type
						local v6 = price.Value
						local eligible = price.Eligible

						if kind == Enum2.CurrencyType.Robux and price.Id then
							v6 = ProductInfoCache.getProductInfo(price.Id, Enum.InfoType.GamePass):expect().PriceInRobux
						end

						if kind ~= Enum2.CurrencyType.Free or eligible then
							table.insert(v3, {
								Type = kind,
								Value = v6,
								Eligible = not eligible or eligible(Players.LocalPlayer),
								Id = price.Id
							})
						end
					end
				end

				if v4 and v4.Id then
					local expect = ProductInfoCache.getProductInfo(v4.Id, Enum.InfoType.GamePass):expect()

					if expect.IsForSale then
						table.insert(v3, {
							Type = Enum2.CurrencyType.Robux,
							Value = expect.PriceInRobux,
							Eligible = true,
							Id = v4.Id,
							GiftId = v4.GiftId
						})
					end
				end

				setState(v3)
				setState2(false)
			end)

			return function()
				task.cancel(thread)
			end
		end

		setState({})
		setState2(true)
	end, { v2, towerExp })

	return state, state2
end

return useTowerPurchaseData