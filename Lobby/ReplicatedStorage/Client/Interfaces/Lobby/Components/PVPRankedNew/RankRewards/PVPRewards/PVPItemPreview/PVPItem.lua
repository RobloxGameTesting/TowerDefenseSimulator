local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)

local Components = ReplicatedStorage.Client.Interfaces.Components
local Previews = Components.Previews

local CharmPreview = require(Previews.CharmPreview)
local ConsumablePreview = require(Previews.ConsumablePreview)
local CratePreview = require(Previews.CratePreview)
local EmotePreview = require(Previews.EmotePreview)
local FlairPreview = require(Previews.FlairPreview)
local ImageLabel = require(Components.ImageLabel)
local StickerPreview = require(Previews.StickerPreview)
local TagPreview = require(Previews.TagPreview)
local TowerPreview = require(Previews.TowerPreview)

local Fragment = React.Fragment
local useBinding = React.useBinding
local createElement = React.createElement
local memo = React.memo

local v = { SpinTickets = true, ReviveTickets = true, TimescaleTickets = true }

local v2 = {
	Coins = { Icons.CoinsTiny, Icons.CoinsSmall, Icons.CoinsChest, Icons.CoinsChestBig },
	Gems = { Icons.GemsTiny, Icons.GemsSmall, Icons.GemsChest, Icons.GemsChestBig },
	Experience = Icons.Experience,
	TimescaleTickets = Icons.Timescale,
	SpinTickets = Icons.Spin,
	ReviveTickets = Icons.Revive
}

local function mapRewardType(p: string, value: number)
	local v3 = v2[p]

	if not v3 then
		return
	end

	if not v3 or typeof(v3) ~= "table" then
		return v3
	end

	local v4 = v3[1]

	if typeof(value) ~= "number" then
		return v4
	end

	if value >= 1000 then
		return v3[4]
	end

	if value >= 100 then
		return v3[3]
	end

	return if value >= 10 then v3[2] else v4
end

local v3 = memo(function(p)
	return createElement("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Text = p.text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 18,
		TextScaled = true,
		TextTransparency = p.Transparency,
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 1, -4),
		Size = UDim2.fromScale(1, 0.2),
		ZIndex = 2
	}, {
		uIStroke1 = createElement("UIStroke", { Transparency = p.Transparency, Thickness = 2 })
	})
end)

local function PVPItem(props)
	local transparency = props.Transparency or useBinding(0)

	local playing = props.playing
	local kind = props.type
	local selection = props.selection == true

	local icon = not selection and props.icon ~= false

	local size = props.Size
	local anchorPoint = props.AnchorPoint
	local position = props.Position
	local zIndex = props.ZIndex

	local v4 = nil

	if kind == "emote" then
		return (createElement(EmotePreview, {
			Size = size + (selection and UDim2.fromScale(0.2, 0.2) or UDim2.fromScale(0.3, 0.3)),
			Position = position + (selection and UDim2.fromScale(0.1, -0.25) or UDim2.fromScale(0, 0.01)),
			AnchorPoint = anchorPoint,
			ZIndex = zIndex,
			ImageTransparency = transparency,
			playing = playing,
			name = props.name
		}, props.children))
	end

	if kind == "tower" or kind == "skin" then
		return (createElement(TowerPreview, {
			Size = size + (selection and UDim2.fromScale(0.4, 0.4) or UDim2.fromScale(0.1, 0.1)),
			Position = position + (selection and UDim2.fromScale(0.1, -0.2) or UDim2.fromScale(0, 0)),
			AnchorPoint = anchorPoint,
			ZIndex = zIndex,
			ImageTransparency = transparency,
			tower = props.tower,
			skin = props.skin or "Default",
			icon = icon
		}, props.children))
	end

	if kind == "crate" then
		local amount = props.amount

		position = selection and position + UDim2.fromScale(-0.01, -0.1) or position
		return (createElement(CratePreview, {
			Size = size,
			Position = position,
			AnchorPoint = anchorPoint,
			ZIndex = zIndex,
			ImageTransparency = transparency,
			name = props.name
		}, {
			children = createElement(Fragment, nil, props.children),
			textLabel = amount and createElement(v3, {
				text = `x{amount}`,
				Transparency = transparency
			}) or nil
		}))
	end

	if kind == "charm" then
		return (createElement(CharmPreview, {
			Size = size,
			Position = position,
			AnchorPoint = anchorPoint,
			ZIndex = zIndex,
			ImageTransparency = transparency,
			name = props.name
		}, props.children))
	elseif kind == "sticker" then
		return (createElement(StickerPreview, {
			Size = size,
			Position = position,
			AnchorPoint = anchorPoint,
			ZIndex = zIndex,
			ImageTransparency = transparency,
			name = props.name
		}, props.children))
	elseif kind == "consumable" then
		local amount = props.amount

		return (createElement(ConsumablePreview, {
			Size = size,
			Position = position,
			AnchorPoint = anchorPoint,
			ZIndex = zIndex,
			ImageTransparency = transparency,
			name = props.name
		}, {
			children = createElement(Fragment, nil, props.children),
			textLabel = amount and createElement(v3, {
				text = `x{amount}`,
				Transparency = transparency
			}) or nil
		}))
	end

	if kind == "nametag" then
		position = selection and position + UDim2.fromScale(0, -0.1) or position
		return (createElement(TagPreview, {
			Size = size,
			Position = position,
			AnchorPoint = anchorPoint,
			ZIndex = zIndex,
			ImageTransparency = transparency,
			playing = playing,
			name = props.name
		}, props.children))
	elseif kind == "flair" then
		position = selection and position + UDim2.fromScale(0, -0.05) or position
		return (createElement(FlairPreview, {
			Size = size,
			Position = position,
			AnchorPoint = anchorPoint,
			ZIndex = zIndex,
			name = props.name
		}, {
			children = createElement(Fragment, nil, props.children)
		}))
	else
		if kind ~= "stat" then
			return v4
		end

		local v5 = props.stat
		local amount = props.amount
		local v6 = v2[v5]
		local image

		if v6 then
			if v6 and typeof(v6) == "table" then
				image = v6[1]

				if typeof(amount) == "number" then
					if amount >= 1000 then
						image = v6[4]
					elseif amount >= 100 then
						image = v6[3]
					elseif amount >= 10 then
						image = v6[2]
					end
				end
			else
				image = v6
			end
		end

		if not image then
			return v4
		end

		local v7 = ""

		if v5 == "Experience" then
			v5 = "XP"
		elseif v[v5] then
			v7 = "x"
			v5 = ""
		end

		position = selection and position + UDim2.fromScale(0, -0.05) or position

		local v8 = {
			children = createElement(Fragment, nil, props.children),
			textLabel = 0
		}
		local textLabel

		if not selection then
			textLabel = createElement(v3, {
				text = `{v7}{props.amount} {v5}`,
				Transparency = transparency
			}) or nil
		end

		v8.textLabel = textLabel
		return (createElement(ImageLabel, {
			Size = size,
			Position = position,
			AnchorPoint = anchorPoint,
			ZIndex = zIndex,
			BackgroundTransparency = 1,
			Image = image,
			ImageTransparency = transparency
		}, v8))
	end
end

return memo(PVPItem)