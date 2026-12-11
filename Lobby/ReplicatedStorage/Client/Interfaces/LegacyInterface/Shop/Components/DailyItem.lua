local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Scale = require(game.ReplicatedStorage.Shared.UI.Components.Scale)
local Hydrate = Fusion.Hydrate
local OnEvent = Fusion.OnEvent
local Children = Fusion.Children
local value = Fusion.Value
local Computed = Fusion.Computed
local Spring = Fusion.Spring
local New = Fusion.New

local DailyCrate = Elements.DailyCrate
local parent = script.Parent.Parent.Parent

local Icons2 = require(parent.Icons)
Icons = Icons2
local Button2 = require(parent.Components.Button)
Button = Button2
local ItemPreview2 = require(parent.Components.ItemPreview)
ItemPreview = ItemPreview2
local ItemController2 = require(parent.Controllers.ItemController)
ItemController = ItemController2

return function(data)
	local clone = DailyCrate:Clone()

	local _name = data.Name

	local clicking = value(false)
	local hovering = value(false)

	local v = value(false)
	local v2 = value(false)

	local function createPurchaseButton(p, layoutOrder)
		local v3 = p or data

		return Button({
			Size = v3.Size or UDim2.fromScale(0.8, 0.225),
			Position = v3.Position or UDim2.fromScale(0.5, 0.971),
			AnchorPoint = v3.AnchorPoint or Vector2.new(0.5, 1),
			LayoutOrder = layoutOrder,
			Color = v3.PurchaseColor,
			Text = Computed(function()
				local v4 = (v3.Currency and v3.Currency:get()) ~= "Robux" and "" or utf8.char(57346)

				local amount = v3.Amount

				if typeof(amount) == "table" then
					amount = amount:get()
				end

				if v4 == "" then
					return amount
				end

				return v4 .. " " .. tostring(amount)
			end),
			Clicked = v3.Clicked,
			Icon = Computed(function()
				local v4 = v3.Currency and v3.Currency:get()

				if v4 and v4 ~= "Robux" then
					return Icons[v4 or "Coins"]
				end

				return ""
			end),
			Clicking = clicking,
			Hovering = hovering,
			Animate = false
		})
	end

	local v3 = {}

	if data.PriceButtons then
		for k, priceButton in data.PriceButtons do
			v3[`price_{k}`] = createPurchaseButton(priceButton, k)
		end
	else
		v3.default = createPurchaseButton(nil, 1)
	end

	local clone2 = table.clone(v3)
	clone2.layout = New("UIListLayout")({
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0.035, 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center
	})

	local computed = Computed(function()
		return hovering:get() or v2:get()
	end)

	local computed2 = Computed(function()
		return clicking:get() or v:get()
	end)

	ItemController:init()

	local new = New("Frame")
	local v4 = {
		["Size"] = nil,
		Size = data.Size or clone.Size,
		Position = data.Position or clone.Position,
		AnchorPoint = data.AnchorPoint or clone.AnchorPoint,
		BackgroundTransparency = 1
	}

	local scale = Scale({
		Scale = Spring(Computed(function(): number
			if computed2:get() then
				return 0.95
			end

			return if computed:get() then 1.05 else 1
		end), 50, 0.8)
	})

	local hydrate = Hydrate(clone)
	local v5 = {
		["Size"] = nil,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		[OnEvent("Activated")] = data.Clicked,
		[OnEvent("MouseEnter")] = function()
			v2:set(true)
		end,
		[OnEvent("MouseLeave")] = function()
			v2:set(false)
		end,
		[OnEvent("MouseButton1Down")] = function()
			v:set(true)
		end,
		[OnEvent("MouseButton1Up")] = function()
			v:set(false)

			if data.Clicked then
				data.Clicked()
			end
		end
	}

	local v6 = Hydrate(clone.Background)({ ImageColor3 = data.RarityColor })

	local v7 = Hydrate(clone.Icon)({
		ImageTransparency = data.Icon and 0 or 1,
		BackgroundTransparency = 1,
		Image = data.Icon
	})
	local v8

	if not data.Icon then
		v8 = ItemPreview({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = data.PreviewSize or UDim2.fromScale(4, 4),
			Flat = true,
			PauseAnimation = true,
			IgnoreAnimation = true,
			IgnoreShadow = true,
			CameraOffset = data.CameraOffset or value(CFrame.new(0, 3.6, 40)),
			Visible = value(true),
			HidePreviewText = true,
			IsPreview = value(false),
			Preview = data.Preview
		})
	end

	local v9 = Hydrate(clone.TextLabel)({ Text = data.Name })
	local v10

	if data.PriceButtons then
		v10 = New("Frame")({
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.971),
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromScale(0.86, 0.225),
			[Children] = clone2
		})
	else
		v10 = v3.default
	end

	v5[Children] = { v6, v7, v8, v9, v10 }
	v4[Children] = { scale, hydrate(v5) }
	return new(v4)
end