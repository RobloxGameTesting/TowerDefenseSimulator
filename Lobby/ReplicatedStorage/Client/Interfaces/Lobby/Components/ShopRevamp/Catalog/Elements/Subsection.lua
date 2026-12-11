local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)
local SubsectionBreak = require(script.Parent.Parent.Parent.Components.SubsectionBreak)

local Constants = require(script.Parent.Parent.Constants)
local LayoutUtils = require(script.Parent.Parent.LayoutUtils)
local Container = require(script.Parent.Container)

return function(title: string, subsectionKey: string, expanded: boolean, layoutOrder: number, onToggleSubsection, p: number?)
	local timeUntilRefresh = LayoutUtils.getTimeUntilRefresh(p)

	return Container(Constants.CONTENT_WIDTH_SCALE * Constants.SECTION_WIDTH_SCALE, {
		Subsection = React.createElement(SubsectionBreak, {
			title = title,
			subsectionKey = subsectionKey,
			expanded = expanded,
			canExpand = true,
			layoutOrder = layoutOrder,
			visible = true,
			timeLeft = timeUntilRefresh,
			size = UDim2.fromScale(1, 1),
			onToggleSubsection = onToggleSubsection
		})
	})
end