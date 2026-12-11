local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ChapterCollection = require(script.Parent.Parent.ChapterCollection)
local ChapterEntry = require(script.Parent.ChapterEntry)

local createElement = React.createElement

return function(props)
	local progress = props.progress

	local function isMissionCompleted(p: number, i: number): boolean -- 2 equivalent calls inferred from this helper
		local v = progress and progress.Chapters[p]
		return v ~= nil and v.Missions[i] ~= nil
	end

	local children = {
		UIListLayout = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.008, 0)
		}),
		UIPadding = createElement("UIPadding", {
			PaddingTop = UDim.new(0.003, 0),
			PaddingBottom = UDim.new(0.003, 0),
			PaddingLeft = UDim.new(0.033, 0),
			PaddingRight = UDim.new(0.033, 0)
		})
	}

	local sortedNumericKeys = ChapterCollection.getSortedNumericKeys(props.chapters)

	for _, sortedNumericKey in sortedNumericKeys do
		local chapter = props.chapters[sortedNumericKey]

		local count = #chapter.Missions
		local count2 = 0

		for i = 1, count do
			if isMissionCompleted(sortedNumericKey, i) then -- inferred equivalent call
				count2 += 1
			end
		end

		local v = props.storyMaxChapter == nil or sortedNumericKey <= props.storyMaxChapter
		local chapter2 = props.chapters[sortedNumericKey - 1]
		local v2 = sortedNumericKey <= 1

		if sortedNumericKey > 1 and chapter2 then
			v2 = #chapter2.Missions > 0

			for i = 1, #chapter2.Missions do
				if not isMissionCompleted(sortedNumericKey - 1, i) then -- inferred equivalent call
					v2 = false
					break
				end
			end
		end

		local mission = chapter.Missions[1]
		children[`Chapter_{sortedNumericKey}`] = createElement(ChapterEntry, {
			title = chapter.Title,
			map = mission and mission.Map,
			completed = count2,
			total = count,
			selected = sortedNumericKey == props.selectedChapter,
			locked = not (v2 and v),
			layoutOrder = sortedNumericKey,
			onActivate = function()
				props.onSelect(sortedNumericKey)
			end
		})
	end

	return createElement("ScrollingFrame", {
		Active = true,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0.215, 0.885),
		CanvasSize = UDim2.fromScale(0, 4),
		ScrollBarThickness = 8
	}, children)
end