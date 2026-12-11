local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local Computed = Fusion.Computed
local value = Fusion.Value
local Tween = Fusion.Tween

local mobileNavButton = Elements.MobileNavButton

return function(data)
	local clone = mobileNavButton:Clone()

	local selected = data.Selected or value(true)

	local tween = Tween(Computed(function(): number
		return if selected:get() then 0.5 else 0.9
	end), TweenInfo.new(0.2), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	return Hydrate(clone)({
		Size = data.Size,
		Position = data.Positiion,
		AnchorPoint = data.AnchorPoint,
		BackgroundTransparency = tween,
		LayoutOrder = data.LayoutOrder,
		[OnEvent("Activated")] = data.Clicked,
		[Children] = { Hydrate(clone.Value)({ Text = data.Text }), Hydrate(clone.Icon)({
				Image = data.Icon
			}) }
	})
end