local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)

local ShopItemButton = require(script.ShopItemButton)
local ShopWindow = require(script.ShopWindow)

local useScale = require(Hooks.useScale)

local memo = React.memo
local createElement = React.createElement

return (memo(function(props)
	local v = 200 * useScale(1, nil, false)

	local children = {}

	for k, v2 in props.items or {} do
		if v2.loading or next(v2.items) ~= nil then
			children[`item{k}`] = createElement(ShopItemButton, {
				size = UDim2.fromOffset(v, v),
				anchorPoint = Vector2.new(0.5, 0.5),
				layoutOrder = k,
				color = v2.color,
				banner = v2.banner,
				items = v2.items,
				loading = v2.loading,
				onClick = v2.clicked
			})
		end
	end

	return createElement(ShopWindow, {
		visible = props.visible,
		onClose = props.onClose,
		loading = props.loading,
		anchorPoint = Vector2.new(0.5, 0.5),
		position = UDim2.fromScale(0.5, 0.5),
		size = UDim2.fromScale(0.8, 0.8),
		aspectRatio = 1.5,
		icon = 138497422942213,
		header = "MERCH SHOP"
	}, children)
end))