local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Fusion = require(Shared.UI.Fusion)
local New = Fusion.New
local value = Fusion.Value
local Computed = Fusion.Computed
local Children = Fusion.Children
local OnChange = Fusion.OnChange

Controllers = script.Parent.Parent.Parent.Controllers
local Icons2 = require(script.Parent.Parent.Parent.Icons)
Icons = Icons2
local Comma2 = require(Shared.UI.Comma)
Comma = Comma2

local StoreController2 = require(Controllers.StoreController)
StoreController = StoreController2
local ViewController2 = require(Controllers.ViewController)
ViewController = ViewController2
local ItemController2 = require(Controllers.ItemController)
ItemController = ItemController2

Components = script.Parent.Parent.Components
local DailyEmotes2 = require(Components.DailyEmotes)
DailyEmotes = DailyEmotes2

local function promptPurchase(callback)
	return function(p)
		local info = p.info
		local purchaseType = ItemController:getPurchaseType(p)

		ViewController:prompt({
			Icon = Icons.Shop,
			Override = false,
			Subject = "Confirm Purchase?",
			Description = string.format(
				"Are you sure you want to purchase <b>%q</b> for <b>%s %s</b>?",
				p.name,
				Comma(info.Price.Value),
				purchaseType
			),
			Buttons = {
				{
					Text = "Confirm",
					Color = Color3.fromRGB(10, 220, 80),
					Clicked = function()
						ViewController:closePrompt()
						callback(p.name, purchaseType == "Robux")
					end
				},
				{
					Text = "Cancel",
					Color = Color3.fromRGB(39, 39, 39),
					Clicked = function()
						ViewController:closePrompt()
					end
				}
			}
		})
	end
end

return function(props)
	local visible = props.Visible or value(true)
	local rotation = StoreController:getRotation("Emotes")
	local nextRotation = StoreController:getNextRotation()

	local function fn(name, p)
		local purchaseDaily, v = StoreController:purchaseDaily("Emote", name, p)

		if not purchaseDaily then
			local v2 = v or "Unknown error occured while purchasing " .. name
			ViewController:notifyError(v2)
		end
	end

	local function fn2(p)
		local info = p.info
		local purchaseType = ItemController:getPurchaseType(p)

		ViewController:prompt({
			Icon = Icons.Shop,
			Override = false,
			Subject = "Confirm Purchase?",
			Description = string.format(
				"Are you sure you want to purchase <b>%q</b> for <b>%s %s</b>?",
				p.name,
				Comma(info.Price.Value),
				purchaseType
			),
			Buttons = {
				{
					Text = "Confirm",
					Color = Color3.fromRGB(10, 220, 80),
					Clicked = function()
						ViewController:closePrompt()
						fn(p.name, purchaseType == "Robux")
					end
				},
				{
					Text = "Cancel",
					Color = Color3.fromRGB(39, 39, 39),
					Clicked = function()
						ViewController:closePrompt()
					end
				}
			}
		})
	end

	return New("Frame")({
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 40),
		Size = UDim2.new(0, 0, 0, 0),
		LayoutOrder = props.LayoutOrder,
		Visible = props.Delayed,
		[OnChange("AbsoluteSize")] = props.OnSize,
		[Children] = {
			props[Children],
			DailyEmotes({
				Visible = visible,
				Emotes = rotation,
				Expires = nextRotation,
				OnPurchase = fn2
			})
		}
	})
end