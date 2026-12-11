local ReplicatedStorage = game:GetService("ReplicatedStorage")

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local ProfilerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ProfilerStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local createElement = React.createElement

local function formatTimes(items)
	local v = {}

	for k, list in items do
		tbl.insert(v, { k, unpack(list) })
	end

	tbl.sort(v, function(list, list2): boolean
		return list[1] > list2[1]
	end)

	return v
end

local function renderTimes(p)
	local rbxassetfontsfamiliesGothamSSmjson = Font.new(
		"rbxasset://fonts/families/GothamSSm.json",
		Enum.FontWeight.Medium,
		Enum.FontStyle.Normal
	)
	local elements = {}

	for _, list in formatTimes(p) do
		local v = 1 / #list
		local elements2 = {}

		for i, item in ipairs(list) do
			local textXAlignment

			if i == 1 then
				textXAlignment = Enum.TextXAlignment.Left
			elseif i == #list then
				textXAlignment = Enum.TextXAlignment.Right
			else
				textXAlignment = Enum.TextXAlignment.Center
			end

			local element = createElement("TextLabel", {
				Text = item,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextXAlignment = textXAlignment,
				FontFace = rbxassetfontsfamiliesGothamSSmjson,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(v, 1),
				Position = UDim2.fromScale(0.5, 0),
				TextScaled = true,
				LayoutOrder = i
			})

			elements2[tostring(i)] = element
		end

		local element = createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 12),
			BackgroundTransparency = 1
		}, {
			uiListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 0)
			}),
			labels = React.createElement(React.Fragment, {}, elements2)
		})

		elements[list[1]] = element
	end

	return elements
end

return function(props)
	local v = ReactCharm.useSignalState(ProfilerStore.getState)
	local v2 = props.Visible == nil or props.Visible

	if _G.__DEV__ then
		return createElement("Frame", {
			Visible = v2 and next(v) ~= nil,
			AnchorPoint = props.AnchorPoint or Vector2.new(1, 1),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = props.Position or UDim2.new(1, -20, 1, -20),
			Size = UDim2.fromOffset(300, 0),
			BackgroundTransparency = 1,
			ZIndex = 999
		}, {
			title = createElement("TextLabel", {
				Text = "PROFILER",
				Size = UDim2.new(1, 0, 0, 15),
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.fromOffset(0, -20),
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true,
				TextStrokeTransparency = 0.8,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				)
			}),
			content = createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromScale(1, 0),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.5,
				BorderSizePixel = 0
			}, {
				uiPadding = createElement("UIPadding", {
					PaddingBottom = UDim.new(0, 10),
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10),
					PaddingTop = UDim.new(0, 10)
				}),
				uiListLayout = createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 5)
				}),
				content = React.createElement(React.Fragment, {}, renderTimes(v))
			})
		})
	end
end