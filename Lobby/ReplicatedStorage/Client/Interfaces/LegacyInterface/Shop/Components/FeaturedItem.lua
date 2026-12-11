local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local New = Fusion.New
local Hydrate = Fusion.Hydrate
local OnEvent = Fusion.OnEvent
local Children = Fusion.Children
local Computed = Fusion.Computed
local Cleanup = Fusion.Cleanup
local value = Fusion.Value
local Spring = Fusion.Spring

local featuredItem = Elements.FeaturedItem
local parent = script.Parent.Parent.Parent

local Icons2 = require(parent.Icons)
Icons = Icons2
local Button2 = require(parent.Components.Button)
Button = Button2
local ItemPreview2 = require(parent.Components.ItemPreview)
ItemPreview = ItemPreview2

return function(data)
	local clone = featuredItem:Clone()

	local item = data.Item

	local v = value(false)
	local v2 = value(false)

	local v3 = nil

	local hydrate = Hydrate(clone)
	local v4 = {
		[Cleanup] = function()
			if v3 then
				v3:Destroy()
				v3 = nil
			end
		end,
		[OnEvent("Activated")] = data.Clicked,
		[OnEvent("MouseEnter")] = function()
			v:set(true)
		end,
		[OnEvent("MouseLeave")] = function()
			v:set(false)
		end,
		[OnEvent("MouseButton1Down")] = function()
			v2:set(true)
		end,
		[OnEvent("MouseButton1Up")] = function()
			v2:set(false)
		end
	}

	local v5 = New("UIScale")({
		Scale = Spring(Computed(function(): number
			if v2:get() then
				return 0.95
			end

			return if v:get() then 1.1 else 1
		end), 50, 0.8)
	})

	local v6 = Hydrate(clone.Background)({ ImageColor3 = data.RarityColor })

	local v7 = Hydrate(clone.Icon)({ Image = data.Icon, Size = data.IconSize, Visible = false })
	local v8

	if item.type == "tower" or item.type == "skin" or item.type == "crate" then
		v8 = New("ImageLabel")({
			BackgroundTransparency = 1,
			Size = item.type == "crate" and UDim2.fromScale(0.9, 0.9) or UDim2.fromScale(1.1, 1.1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Image = Computed(function()
				local icon

				if item.tower then
					icon = item.info.Icon
				else
					icon = item.info.Preview.Icon
				end

				return type(icon) == "number" and `rbxassetid://{icon}` or icon or ""
			end)
		})
	else
		v8 = ItemPreview({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(4, 4),
			Position = UDim2.fromScale(0.5, 0.5),
			ZIndex = 5,
			Flat = true,
			PauseAnimation = true,
			IgnoreAnimation = true,
			IgnoreShadow = true,
			CameraOffset = value(CFrame.new(0, 3.6, 40)),
			IsPreview = value(false),
			HidePreviewText = true,
			Visible = Computed(function(): boolean
				return item ~= nil
			end),
			Preview = Computed(function()
				local info = item.tower and item.tower.info or item.info
				return {
					Type = ({ emote = "Emotes", crate = "Crates", tag = "Tags" })[item.type],
					Item = item.tower and item.tower.name or item.name,
					Skin = item.tower and item.name or "Default",
					Preview = info.Preview
				}
			end)
		})
	end

	v4[Children] = { v5, v6, v7, v8 }
	return hydrate(v4)
end