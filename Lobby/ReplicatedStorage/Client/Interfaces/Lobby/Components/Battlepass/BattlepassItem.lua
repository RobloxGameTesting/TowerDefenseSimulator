local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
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

local v3 = memo(function(props)
	return createElement("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Text = props.text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 18,
		TextScaled = true,
		TextTransparency = props.Transparency,
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = props.position or UDim2.new(0.5, 0, 1, -4),
		Size = props.size or UDim2.fromScale(1, 0.2),
		TextYAlignment = props.textYAlignment,
		ZIndex = 2
	}, {
		uIStroke1 = createElement("UIStroke", { Transparency = props.Transparency, Thickness = 4 })
	})
end)

local function BattlepassItem(props)
	local transparency = props.Transparency or useBinding(0)

	local playing = props.playing
	local kind = props.type
	local selection = props.selection == true

	local icon2 = not selection and props.icon ~= false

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
		local v5 = {
			Size = size + (selection and UDim2.fromScale(0.4, 0.4) or UDim2.fromScale(0.1, 0.1)),
			Position = position + (selection and UDim2.fromScale(0.1, -0.2) or UDim2.fromScale(0, 0)),
			AnchorPoint = anchorPoint,
			ZIndex = zIndex,
			ImageTransparency = transparency,
			tower = props.tower,
			skin = props.skin or "Default",
			icon = icon2
		}

		local v6 = {
			children = createElement(Fragment, nil, props.children),
			textLabel = 0
		}
		local textLabel

		if not selection then
			if props.amount then
				textLabel = createElement(v3, {
					text = `+{props.amount} XP`,
					Transparency = transparency
				})
			elseif props.label then
				textLabel = createElement(v3, { text = props.label, Transparency = transparency })
			end
		end

		v6.textLabel = textLabel
		return (createElement(TowerPreview, v5, v6))
	elseif kind == "crate" then
		local amount = props.amount

		position = selection and position + UDim2.fromScale(-0.01, -0.1) or position
		return (createElement(CratePreview, {
			Size = size,
			Position = position,
			AnchorPoint = anchorPoint,
			ZIndex = zIndex,
			ImageTransparency = transparency,
			name = props.name,
			icon = props.useIcon,
			flat = props.flat
		}, {
			children = createElement(Fragment, nil, props.children),
			textLabel = amount and createElement(v3, {
				text = `x{amount}`,
				Transparency = transparency
			}) or nil
		}))
	else
		if kind == "charm" then
			return (createElement(CharmPreview, {
				Size = size,
				Position = position,
				AnchorPoint = anchorPoint,
				ZIndex = zIndex,
				ImageTransparency = transparency,
				name = props.name,
				playing = props.playing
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
			local showPlayer = props.showPlayer == true

			position = selection and position + UDim2.fromScale(0, -0.1) or position
			local v5 = {
				Size = size,
				Position = position,
				AnchorPoint = anchorPoint,
				ZIndex = zIndex,
				ImageTransparency = transparency,
				playing = playing,
				name = props.name,
				showPlayer = props.showPlayer,
				tagAnchorPoint = 0,
				tagPosition = 0,
				tagSize = 0
			}
			local tagAnchorPoint

			if not showPlayer then
				tagAnchorPoint = Vector2.new(0.5, 0.5)
			end

			v5.tagAnchorPoint = tagAnchorPoint
			local tagPosition

			if not showPlayer then
				tagPosition = UDim2.fromScale(0.5, 0.5)
			end

			v5.tagPosition = tagPosition
			local tagSize

			if not showPlayer then
				tagSize = UDim2.fromScale(1, 0.15)
			end

			v5.tagSize = tagSize
			return (createElement(TagPreview, v5, props.children))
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
		elseif kind == "modifier" then
			local asset = Asset("Modifiers", props.name)

			if not asset then
				return v4
			end

			local icon = asset.icon or 0
			local displayName = asset.displayName or props.name
			local showText = props.showText ~= false

			position = selection and position + UDim2.fromScale(0, -0.05) or position
			local v5 = {
				Size = size,
				Position = position,
				AnchorPoint = anchorPoint,
				ZIndex = zIndex,
				BackgroundTransparency = 1,
				Image = icon,
				ImageTransparency = transparency,
				ScaleType = Enum.ScaleType.Fit
			}
			local v6 = {
				children = createElement(Fragment, nil, props.children),
				textLabel = 0
			}
			local textLabel

			if not (selection or not showText) then
				textLabel = createElement(v3, {
					size = UDim2.fromScale(1, 0.4),
					position = UDim2.new(0.5, 0, 1, -6),
					text = `{displayName}`,
					textYAlignment = Enum.TextYAlignment.Bottom,
					Transparency = transparency
				}) or nil
			end

			v6.textLabel = textLabel
			return (createElement(ImageLabel, v5, v6))
		elseif kind == "stat" then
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
				Size = size,
				Position = position,
				AnchorPoint = anchorPoint,
				ZIndex = zIndex,
				BackgroundTransparency = 1,
				Image = image,
				ImageTransparency = transparency,
				ScaleType = Enum.ScaleType.Fit
			}
			local v9 = {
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

			v9.textLabel = textLabel
			return (createElement(ImageLabel, v8, v9))
		else
			if kind ~= "icon" then
				return v4
			end

			position = selection and position + UDim2.fromScale(0, -0.05) or position
			local v5 = {
				Size = size,
				Position = position,
				AnchorPoint = anchorPoint,
				ZIndex = zIndex,
				BackgroundTransparency = 1,
				Image = props.icon or 0,
				ImageTransparency = transparency,
				ScaleType = Enum.ScaleType.Fit
			}
			local v6 = {
				children = createElement(Fragment, nil, props.children),
				textLabel = 0
			}
			local textLabel

			if not selection then
				textLabel = createElement(v3, {
					size = UDim2.fromScale(1, 0.4),
					position = UDim2.new(0.5, 0, 1, -6),
					text = `{props.label or props.name}`,
					textYAlignment = Enum.TextYAlignment.Bottom,
					Transparency = transparency
				}) or nil
			end

			v6.textLabel = textLabel
			return (createElement(ImageLabel, v5, v6))
		end
	end
end

return memo(BattlepassItem)