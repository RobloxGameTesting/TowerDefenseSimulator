local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientAdapter = require(ReplicatedStorage.Shared.Data.Quests.ClientAdapter)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
require(ReplicatedStorage.Shared.Types.QuestTypes)
local React = require(ReplicatedStorage.Shared.UI.React)
local StudioElements = require(script.Parent.StudioElements)

local createElement = React.createElement
local scaledStroke = StudioElements.scaledStroke
local textStroke = StudioElements.textStroke

local v = {
	daily = "rbxassetid://77379119157860",
	seasonal = "rbxassetid://128460064413219",
	weekly = "rbxassetid://86361624497791"
}

local function getTaskText(objective, titleText: string, current: number, amount: number)
	local progressType = objective.progressType or objective.description or objective.type or ""
	local v2 = string.gsub(progressType, "^Make progress on%s+", "")
	local v3 = string.gsub(v2, "^Complete%s+", "")
	local v4 = string.gsub(v3, "%.$", "")

	local formatted = `{Comma((math.floor((math.min(current, amount)))))} / {Comma(amount)}`

	if v4 == "" or v4 == titleText then
		return formatted
	end

	return `{formatted} {v4}`
end

local function objectiveRow(props)
	local objective = props.Objective
	local amount = objective.amount or 0
	local current = objective.current or 0
	local taskText = getTaskText(objective, props.TitleText, current, amount)

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 1,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(1, 0.2)
	}, {
		AspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 3.5 }),
		Title = createElement("TextLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.5,
			BorderSizePixel = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0, 0.08),
			Size = UDim2.fromScale(0.7609, 0.3),
			Text = props.TitleText,
			TextColor3 = Color3.fromRGB(65, 65, 65),
			TextScaled = true,
			TextSize = 20,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center
		}, {
			Padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0.2, 0),
				PaddingRight = UDim.new(0.075, 0)
			}),
			Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			CategoryIcon = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 127),
				BackgroundTransparency = 1,
				BorderSizePixel = 1,
				Image = v[props.GroupName or ""] or "rbxassetid://77379119157860",
				Position = UDim2.fromScale(-0.2, 0.5),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(0.3, 1.5),
				ZIndex = 0
			}, {
				AspectRatio = createElement("UIAspectRatioConstraint", {
					AspectRatio = 1,
					DominantAxis = Enum.DominantAxis.Height
				})
			})
		}),
		Task = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 1,
			Position = UDim2.fromScale(0.5, 0.45),
			Size = UDim2.fromScale(0.962, 0.4298)
		}, {
			TextLabel = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.5, 0.1),
				Size = UDim2.fromScale(1.5, 0.556),
				Text = taskText,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 20,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center
			}, {
				Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0), Transparency = 0.5 }),
				Padding = createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 32),
					PaddingRight = UDim.new(0, 32)
				})
			}),
			Progress = createElement(
				"Frame",
				{
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderSizePixel = 1,
					Position = UDim2.fromOffset(0, 26),
					Size = UDim2.new(1, 0, 0, 10)
				},
				{
					Stroke = scaledStroke({
						Color = Color3.fromRGB(255, 255, 255),
						Thickness = 0.01,
						Transparency = 0
					}),
					Gradient = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
							ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
							ColorSequenceKeypoint.new(0.501, Color3.fromRGB(0, 0, 0)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
						}),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0.2),
							NumberSequenceKeypoint.new(0.5, 0.2),
							NumberSequenceKeypoint.new(0.501, 0.5),
							NumberSequenceKeypoint.new(1, 0.5)
						})
					})
				}
			),
			Padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 32),
				PaddingRight = UDim.new(0, 32)
			})
		})
	})
end

local function buildChildren(record, maxRows: number?)
	local children = {
		ListLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		Padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 8)
		})
	}

	local count = 0

	if record then
		for k, objective in record.quest.objectives do
			if maxRows and maxRows <= count then
				break
			end

			count += 1
			children[`ObjectiveRow_{k}`] = objectiveRow({
				GroupName = record.group,
				LayoutOrder = count,
				Objective = objective,
				TitleText = record.quest.name
			})
		end
	end

	if count ~= 0 then
		return children
	end

	local v2

	if record then
		v2 = ClientAdapter.getProgress(record)
	end

	local groupName

	if record then
		groupName = record.group or nil
	end

	children.Empty = objectiveRow({
		GroupName = groupName,
		LayoutOrder = 1,
		Objective = {
			description = not v2 and "No tracked quest" or v2.description,
			current = not v2 and 0 or v2.current,
			amount = not v2 and 0 or v2.amount,
			type = "objective"
		},
		TitleText = not record and "No tracked quest" or record.quest.name
	})

	return children
end

return function(props)
	local v2 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = props.Size or UDim2.fromScale(1, 0.8855)
	}

	if props.Scrolling == false then
		return createElement("Frame", v2, buildChildren(props.Record, props.MaxRows))
	end

	return createElement("ScrollingFrame", {
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		ScrollBarImageTransparency = 0.15,
		ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Size = props.Size or UDim2.fromScale(1, 0.8855)
	}, buildChildren(props.Record, props.MaxRows))
end