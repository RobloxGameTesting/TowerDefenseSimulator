local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Modules = Shared.Modules
local ui = Shared.UI

local Enum2 = require(Modules.Enum)
local PurchasePrompt = require(script.Parent.PurchasePrompt)
local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local createElement = React.createElement

local function Story(p)
	return createElement(PurchasePrompt, {
		render = function(callback)
			return createElement("TextButton", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(85, 178, 255),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(200, 50),
				Text = "click meee",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 18,
				[React.Event.Activated] = function()
					local priceData

					if p.controls.singleRobux then
						priceData = { Type = Enum2.CurrencyType.Robux, Value = 1500, Id = 9735384 }
					elseif p.controls.combinedCost then
						priceData = {
							{ Type = Enum2.CurrencyType.Coins, Value = 15000 },
							{ Type = Enum2.CurrencyType.Gems, Value = 4500 }
						}
					else
						priceData = {
							{ Type = Enum2.CurrencyType.Coins, Value = 15000 },
							{ Type = Enum2.CurrencyType.Robux, Value = 1500, Id = 9735384 }
						}
					end

					callback({
						selectedItem = "Pursuit",
						displayName = "Pursuit",
						type = "Tower",
						priceData = priceData,
						priceDataMode = (p.controls.combinedCost or p.controls.singleRobux) and "Combined" or "Options",
						canPreview = p.controls.canPreview,
						onPurchase = function() end
					})
				end
			}, {
				corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) })
			})
		end
	})
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = { combinedCost = false, canPreview = false, singleRobux = false },
	story = Story
}