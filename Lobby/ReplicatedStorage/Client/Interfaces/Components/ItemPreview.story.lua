local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local ItemPreview = require(script.Parent.ItemPreview)
local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local preview = { Type = "Crates", Item = "Golden" }

local defaults = {
	Flat = true,
	PauseAnimation = true,
	IgnoreAnimation = true,
	IgnoreShadow = true,
	CameraOffset = CFrame.new(0, 3.6, 40),
	HidePreviewText = true,
	Preview = preview
}

local _ = {
	CameraOffset = CFrame.new(0, 0.2, 1),
	Dynamic = true,
	IsPreview = false,
	Preview = preview
}

local function CreateFrame()
	return createElement("Frame", {
		Size = UDim2.fromOffset(200, 200),
		Position = UDim2.fromOffset(50, 50)
	}, {
		itemPreview = createElement(
			ItemPreview,
			tbl.merge(defaults, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(4, 4)
			})
		)
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(CreateFrame))

	return function()
		root:unmount()
	end
end