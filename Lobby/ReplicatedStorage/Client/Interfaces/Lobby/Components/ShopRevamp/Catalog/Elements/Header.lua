local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local SectionHeader = require(script.Parent.Parent.Parent.Components.SectionHeader)

local Constants = require(script.Parent.Parent.Constants)
local LayoutUtils = require(script.Parent.Parent.LayoutUtils)
require(script.Parent.Parent.Types)
local Container = require(script.Parent.Container)

return function(p, layoutOrder: number)
	return Container(Constants.CONTENT_WIDTH_SCALE * Constants.SECTION_WIDTH_SCALE, {
		Header = React.createElement(SectionHeader, {
			title = p.title,
			layoutOrder = layoutOrder,
			timeLeft = LayoutUtils.getTimeUntilRefresh(p.refreshes),
			size = UDim2.fromScale(1, 1)
		})
	})
end