local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local Computed = Fusion.Computed
local OnEvent = Fusion.OnEvent
local value = Fusion.Value
local Tween = Fusion.Tween
local computed = Fusion.Computed

local BigShopButton = Elements.BigShopButton
local SmallShopButton = Elements.SmallShopButton

return function(data)
	local clone = (data.Type == "Small" and SmallShopButton or BigShopButton):Clone()
	local thumbnail = clone.Thumbnail

	local v = value(false)

	local text = computed(function()
		local v2 = data.Extra and data.Extra:get() or 0

		if v2 > 0 then
			return string.format("%d%% EXTRA!", v2)
		end

		return ""
	end)

	return Hydrate(clone)({
		[OnEvent("MouseEnter")] = function()
			v:set(true)
		end,
		[OnEvent("MouseLeave")] = function()
			v:set(false)
		end,
		[Children] = {
			Hydrate(clone.Price)({
				[Children] = { Hydrate(clone.Price.Value)({ Text = data.Robux }) }
			}),
			Hydrate(thumbnail)({
				[Children] = {
					Hydrate(thumbnail.Icon)({
						Image = data.CurrencyImage,
						Size = data.CurrencyImageSize,
						Position = data.CurrencyImagePosition
					}),
					Hydrate(thumbnail.Extra)({
						Text = text,
						Visible = computed(function(): boolean
							return text:get() ~= ""
						end)
					}),
					Hydrate(thumbnail.PassType)({ Text = data.PassType }),
					Hydrate(thumbnail.Title)({ Text = data.Title }),
					Hydrate(thumbnail.Background)({
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = Tween(computed(function()
							if v:get() then
								return (UDim2.fromScale(1, 1))
							end

							return (UDim2.fromScale(1.2, 1.2))
						end), TweenInfo.new(0.3, Enum.EasingStyle.Linear))
					}),
					Hydrate(thumbnail.Shine)({
						Position = Tween(computed(function()
							if v:get() then
								return (UDim2.fromScale(1.5, 0))
							end

							return (UDim2.fromScale(0, 0))
						end), TweenInfo.new(0.2, Enum.EasingStyle.Linear))
					})
				}
			})
		}
	})
end