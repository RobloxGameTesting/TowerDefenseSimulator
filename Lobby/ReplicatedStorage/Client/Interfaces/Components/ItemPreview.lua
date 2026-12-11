local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Previews = ReplicatedStorage.Client.Interfaces.Components.Previews

local CharmPreview = require(Previews.CharmPreview)
local ConsumablePreview = require(Previews.ConsumablePreview)
local CratePreview = require(Previews.CratePreview)
local EmotePreview = require(Previews.EmotePreview)
local FlairPreview = require(Previews.FlairPreview)
local React = require(ReplicatedStorage.Shared.UI.React)
local StickerPreview = require(Previews.StickerPreview)
local TagPreview = require(Previews.TagPreview)
local TowerPreview = require(Previews.TowerPreview)

local createElement = React.createElement
local __subscribeToBinding = React.__subscribeToBinding
local useEffect = React.useEffect
local useState = React.useState

local LocalPlayer = Players.LocalPlayer

local function isBinding(object): boolean -- 3 equivalent calls inferred from this helper
	return typeof(object) == "table" and object["$$typeof"] == 60132
end

local function useBindingValue(object, p)
	local binding = isBinding(object) -- inferred equivalent call
	local v

	if binding then
		v = object:getValue()
	else
		v = if object == nil then p else object
	end

	local state, setState = useState(v)

	useEffect(function()
		if not isBinding(object) then -- inferred equivalent call
			return
		end

		setState(object:getValue())

		return (__subscribeToBinding(object, function(p2)
			setState(p2)
		end))
	end, { object })

	if isBinding(object) then -- inferred equivalent call
		return state
	end

	return if object == nil then p else object
end

local function getPreviewType(p) -- 1 equivalent call inferred from this helper
	local kind = p and p.Type
	return if typeof(kind) == "string" then kind else nil
end

local function getPreviewItem(p) -- 1 equivalent call inferred from this helper
	local item = p and (p.Item or p.Name)

	if item == nil then
		return nil
	end

	return (tostring(item))
end

local function getPreviewSkin(p) -- 1 equivalent call inferred from this helper
	local skin = p and p.Skin

	if skin == nil then
		return "Default"
	end

	return (tostring(skin))
end

local function frameProps(props)
	return {
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = props.BackgroundColor3 or Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = props.BackgroundTransparency or 1,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = props.Size,
		Visible = props.Visible,
		ZIndex = props.ZIndex
	}
end

return function(props)
	local v = useBindingValue(props.Preview, nil)
	local v2 = useBindingValue(props.IsPreview, false)
	local previewType = getPreviewType(v) -- inferred equivalent call
	local v3 = getPreviewItem(v) -- inferred equivalent call
	local imageTransparency = props.ImageTransparency == nil and 0 or props.ImageTransparency
	local playing = props.PauseAnimation ~= true
	local preview

	if v2 == true then
		preview = props.HidePreviewText ~= true
	else
		preview = false
	end

	local shadow = props.IgnoreShadow ~= true

	local preview2 = nil

	if previewType == "Towers" or previewType == "Troops" or previewType == "Skins" then
		if v3 then
			preview2 = createElement(TowerPreview, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Visible = props.Visible,
				ZIndex = props.ZIndex,
				ImageTransparency = imageTransparency,
				ClipsDescendants = props.ClipsDescendants,
				tower = v3,
				skin = getPreviewSkin(v), -- inferred equivalent call
				level = v and v.Level,
				path = v and v.Path,
				icon = false,
				flat = props.Flat == true,
				pause = props.PauseAnimation == true,
				animate = props.IgnoreAnimation ~= true,
				cameraOffset = props.CameraOffset,
				preview = preview,
				shadow = shadow
			})
		end
	elseif previewType == "Crates" or previewType == "Crate" then
		if v3 then
			preview2 = createElement(CratePreview, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Visible = props.Visible,
				ZIndex = props.ZIndex,
				ImageTransparency = imageTransparency,
				ClipsDescendants = props.ClipsDescendants,
				name = v3,
				icon = props.Icon
			})
		end
	elseif previewType == "Emotes" or previewType == "Emote" then
		if v3 then
			preview2 = createElement(EmotePreview, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Visible = props.Visible,
				ZIndex = props.ZIndex,
				ImageTransparency = imageTransparency,
				ClipsDescendants = props.ClipsDescendants,
				name = v3,
				cameraOffset = props.CameraOffset,
				playing = playing,
				shadow = shadow
			})
		end
	elseif previewType == "Charms" or previewType == "Totems" then
		if v3 then
			preview2 = createElement(CharmPreview, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Visible = props.Visible,
				ZIndex = props.ZIndex,
				ImageTransparency = imageTransparency,
				ClipsDescendants = props.ClipsDescendants,
				name = v3,
				flat = props.Flat ~= false,
				cameraOffset = props.CameraOffset,
				preview = preview,
				shadow = shadow,
				playing = playing
			})
		end
	elseif previewType == "Tags" or previewType == "Tag" or previewType == "Nametags" then
		if v3 then
			if v and v.Flair then
				v3 = v.Preview and v.Preview.Name or v3
				preview2 = createElement(FlairPreview, {
					AnchorPoint = v.AnchorPoint or props.Flat and Vector2.new(0.5, 0) or Vector2.new(0.5, 0.5),
					Position = v.Position or UDim2.fromScale(0.5, 0.17),
					Size = v.Size or UDim2.fromScale(1, 0.05),
					Visible = props.Visible,
					ZIndex = props.ZIndex,
					name = v3
				})
			else
				preview2 = createElement(TagPreview, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					Visible = props.Visible,
					ZIndex = props.ZIndex,
					ImageTransparency = imageTransparency,
					ClipsDescendants = props.ClipsDescendants,
					name = v3,
					text = v.Text or `@{LocalPlayer.DisplayName}`,
					showPlayer = v.ShowPlayer,
					playing = playing,
					tagAnchorPoint = v.AnchorPoint or props.Flat and Vector2.new(0.5, 0) or Vector2.new(0.5, 0.5),
					tagPosition = v.Position,
					tagSize = v.Size
				})
			end
		end
	elseif previewType == "Stickers" or previewType == "Sticker" then
		if v3 then
			preview2 = createElement(StickerPreview, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Visible = props.Visible,
				ZIndex = props.ZIndex,
				ImageTransparency = imageTransparency,
				ClipsDescendants = props.ClipsDescendants,
				name = v3
			})
		end
	elseif (previewType == "Consumables" or previewType == "Consumable") and v3 then
		preview2 = createElement(ConsumablePreview, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			Visible = props.Visible,
			ZIndex = props.ZIndex,
			ImageTransparency = imageTransparency,
			ClipsDescendants = props.ClipsDescendants,
			name = v3
		})
	end

	return createElement("Frame", frameProps(props), {
		preview = preview2,
		children = createElement(React.Fragment, nil, props.children or {})
	})
end