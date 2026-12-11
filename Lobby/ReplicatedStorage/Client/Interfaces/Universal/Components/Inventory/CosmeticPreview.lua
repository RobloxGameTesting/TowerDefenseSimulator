local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharmPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.CharmPreview)
local EmotePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.EmotePreview)
local FlairPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.FlairPreview)
local React = require(ReplicatedStorage.Shared.UI.React)

local StickerPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.StickerPreview)
local TagPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.TagPreview)

local createElement = React.createElement
return (React.memo(function(props)
	if props.type == "emotes" then
		return createElement(EmotePreview, {
			AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
			Position = props.Position or UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.fromScale(0.85, 0.85),
			name = props.name,
			children = props.children
		})
	end

	if props.type == "flairs" then
		return createElement(FlairPreview, {
			AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
			Position = props.Position or UDim2.new(0.5, 0, 0.5, 0),
			Size = props.Size or UDim2.fromScale(1, 1),
			name = props.name,
			children = props.children
		})
	end

	if props.type == "stickers" then
		return createElement(StickerPreview, {
			AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.1, 0),
			Size = UDim2.fromScale(0.5, 0.5),
			name = props.name,
			children = props.children
		})
	end

	if props.type == "tags" then
		return createElement(TagPreview, {
			AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.1, 0),
			Size = UDim2.fromScale(0.5, 0.5),
			name = props.name,
			children = props.children
		})
	end

	if props.type == "totems" then
		return createElement(CharmPreview, {
			AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 0),
			Size = UDim2.fromScale(0.7, 0.7),
			name = props.name,
			children = props.children
		})
	end

	return nil
end))