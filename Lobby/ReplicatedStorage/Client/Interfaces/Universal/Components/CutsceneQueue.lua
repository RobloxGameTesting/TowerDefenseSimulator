local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local function button(text: string, position: UDim2, size: UDim2, callback, flag: boolean?)
	return createElement("TextButton", {
		Position = position,
		Size = size,
		BackgroundColor3 = Color3.fromRGB(36, 38, 42),
		BorderSizePixel = 0,
		Text = text,
		TextColor3 = Color3.fromRGB(239, 181, 88),
		TextTransparency = flag and 0.6 or 0,
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		Selectable = not flag,
		AutoButtonColor = not flag,
		[React.Event.Activated] = function()
			if not flag then
				callback()
			end
		end
	})
end

local function CutsceneQueue(props)
	local state, setState = React.useState(1)
	local v = math.max(1, (math.ceil(#props.queue / 24)))
	local v2 = math.min(state, v)

	local loading = props.loading or props.queueIndex ~= nil
	local children = {}

	for i = (v2 - 1) * 24 + 1, math.min(v2 * 24, #props.queue) do
		local v3 = props.queue[i]

		local v4 = v3.id .. ":" .. tostring(i)
		local v5 = {
			LayoutOrder = i,
			Size = UDim2.new(1, -4, 0, 58),
			BackgroundColor3 = Color3.fromRGB(36, 38, 42),
			BorderSizePixel = 0
		}

		local v6 = {
			Position = UDim2.fromOffset(8, 4),
			Size = UDim2.new(1, -42, 1, -8),
			BackgroundTransparency = 1,
			Text = `{i}. {v3.label}`,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 11,
			Font = Enum.Font.GothamMedium,
			TextColor3 = 0
		}
		local textColor

		if props.queueIndex == i then
			textColor = Color3.fromRGB(239, 181, 88)
		else
			textColor = Color3.fromRGB(232, 232, 234)
		end

		v6.TextColor3 = textColor
		children[v4] = createElement("Frame", v5, {
			label = createElement("TextLabel", v6),
			remove = button("x", UDim2.new(1, -30, 0, 14), UDim2.fromOffset(26, 30), function()
				props.onRemove(i)
			end, loading)
		})
	end

	return createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		ZIndex = 10,
		Active = true,
		BackgroundColor3 = Color3.fromRGB(25, 26, 29),
		BorderSizePixel = 0
	}, {
		back = button("< Scenes", UDim2.fromOffset(12, 8), UDim2.fromOffset(92, 28), props.onBack),
		heading = createElement("TextLabel", {
			Position = UDim2.fromOffset(112, 8),
			Size = UDim2.new(1, -124, 0, 28),
			BackgroundTransparency = 1,
			Text = `QUEUE  {#props.queue}`,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Font = Enum.Font.Code,
			TextSize = 11,
			TextColor3 = Color3.fromRGB(232, 232, 234)
		}),
		list = createElement("ScrollingFrame", {
			Position = UDim2.fromOffset(10, 44),
			Size = UDim2.new(1, -20, 1, -158),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 3
		}, {
			layout = createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4)
			}),
			rows = createElement(React.Fragment, nil, children)
		}),
		previousPage = button("<", UDim2.new(0, 12, 1, -108), UDim2.fromOffset(38, 28), function()
			setState(v2 - 1)
		end, v2 <= 1),
		nextPage = button(">", UDim2.new(1, -50, 1, -108), UDim2.fromOffset(38, 28), function()
			setState(v2 + 1)
		end, v <= v2),
		pageNumber = createElement("TextLabel", {
			Position = UDim2.new(0, 54, 1, -108),
			Size = UDim2.new(1, -108, 0, 28),
			BackgroundTransparency = 1,
			Text = `{v2} / {v}`,
			Font = Enum.Font.Code,
			TextSize = 11,
			TextColor3 = Color3.fromRGB(153, 157, 166)
		}),
		play = button(
			"Play queue / loop",
			UDim2.new(0, 12, 1, -70),
			UDim2.new(1, -24, 0, 30),
			props.onPlay,
			loading or #props.queue == 0
		),
		hint = createElement("TextLabel", {
			Position = UDim2.new(0, 12, 1, -35),
			Size = UDim2.new(1, -24, 0, 28),
			BackgroundTransparency = 1,
			Text = not props.queueIndex and "Add scenes in order. Repeats until Stop." or `Playing {props.queueIndex}/{#props.queue}. Stop to edit.`,
			Font = Enum.Font.GothamMedium,
			TextSize = 10,
			TextColor3 = Color3.fromRGB(153, 157, 166)
		})
	})
end

return CutsceneQueue