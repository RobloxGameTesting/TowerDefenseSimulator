local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local StoryMissionAvailability = require(ReplicatedStorage.Shared.Modules.StoryMissionAvailability)

local MissionEntry = require(script.Parent.MissionEntry)

local createElement = React.createElement
local useState = React.useState

return function(props)
	local progress = props.progress
	local state, setState = useState(0)

	local function isMissionCompleted(p: number): boolean -- 1 equivalent call inferred from this helper
		local v = progress and progress.Chapters[props.chapter]
		return v ~= nil and v.Missions[p] ~= nil
	end

	local children = {
		UIListLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.03, 0),
			[React.Change.AbsoluteContentSize] = function(p)
				local parent = p.Parent

				local v = not parent and 0 or parent.AbsoluteSize.Y * 0.056

				setState((math.ceil(p.AbsoluteContentSize.Y + v)))
			end
		}),
		UIPadding = createElement("UIPadding", {
			PaddingTop = UDim.new(0.02, 0),
			PaddingBottom = UDim.new(0.003, 0),
			PaddingLeft = UDim.new(0.033, 0),
			PaddingRight = UDim.new(0.033, 0)
		})
	}

	local missions = props.missions or {}

	for i = 1, #missions do
		local mission = missions[i]
		local locked = props.chapterDefinition == nil
			or not StoryMissionAvailability.isMissionReleased(props.chapterDefinition, i, props.nowTimestamp)

		if not locked then
			if i > 1 then
				locked = not isMissionCompleted(i - 1) -- inferred equivalent call
			else
				locked = false
			end
		end

		children[`Mission_{i}`] = createElement(MissionEntry, {
			title = mission.Title,
			subtitle = `Mission {i}`,
			map = mission.Map,
			selected = i == props.selectedMission,
			locked = locked,
			layoutOrder = i,
			onActivate = function()
				props.onSelect(i)
			end
		})
	end

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.009, 0.019),
			Size = UDim2.fromScale(0.262, 0.823)
		},
		{
			UICorner = createElement("UICorner", { CornerRadius = UDim.new(0.018, 0) }),
			List = createElement("ScrollingFrame", {
				Active = true,
				AutomaticCanvasSize = Enum.AutomaticSize.None,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.fromOffset(0, state),
				ClipsDescendants = true,
				ElasticBehavior = Enum.ElasticBehavior.Never,
				ScrollBarThickness = 5,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Size = UDim2.fromScale(1, 1),
				VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
			}, children)
		}
	)
end