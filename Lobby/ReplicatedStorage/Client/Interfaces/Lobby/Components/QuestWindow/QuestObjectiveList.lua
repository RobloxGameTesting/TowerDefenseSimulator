local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientAdapter = require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
local QuestObjectiveRow = require(script.Parent.QuestObjectiveRow)
require(ReplicatedStorage.Shared.Types.QuestTypes)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	local record = props.Record
	local objectives = ClientAdapter.getObjectives(record)
	local rowHeight = props.RowHeight or 58
	local rowPadding = props.RowPadding or 8
	local listPadding = props.ListPadding or 14
	local children = {
		Layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, rowPadding),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		Padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, listPadding),
			PaddingLeft = UDim.new(0, listPadding),
			PaddingRight = UDim.new(0, listPadding),
			PaddingTop = UDim.new(0, listPadding)
		})
	}

	for k, objective in objectives do
		children[`Objective_{k}`] = createElement(QuestObjectiveRow, {
			ActiveObjectiveIndex = props.ActiveObjectiveIndex,
			LayoutOrder = k,
			Objective = objective,
			ObjectiveMode = record.quest.objectiveMode,
			RowHeight = rowHeight,
			ZIndex = props.ZIndex
		})
	end

	local v = listPadding * 2 + #objectives * rowHeight + math.max(#objectives - 1, 0) * rowPadding

	return createElement("ScrollingFrame", {
		Active = true,
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		BottomImage = "",
		CanvasSize = UDim2.fromOffset(0, v),
		ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
		LayoutOrder = props.LayoutOrder,
		MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
		Position = props.Position,
		ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
		ScrollBarImageTransparency = 0.15,
		ScrollBarThickness = props.ScrollBarThickness or 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollingEnabled = true,
		Size = props.Size or UDim2.fromScale(1, 1),
		TopImage = "",
		ZIndex = props.ZIndex
	}, children)
end