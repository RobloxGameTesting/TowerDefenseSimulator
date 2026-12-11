local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local Components = ReplicatedStorage.Client.Interfaces.Components
local ActionButton = require(Components.ActionButton)
local Dropdown = require(Components.Dropdown)
local TextBox = require(Components.TextBox)
local TextLabel = require(Components.TextLabel)
local Theme = require(script.Parent.Theme)

local createElement = React.createElement

local Controls = {}

function Controls.Text(props)
	local v = {
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.order,
		Size = UDim2.fromScale(1, 0),
		FontFace = 0,
		Text = 0,
		TextColor3 = 0,
		TextSize = 0,
		TextScaled = false,
		TextWrapped = true,
		TextXAlignment = 0,
		TextYAlignment = 0
	}
	local fontFace

	if props.strong then
		fontFace = Theme.strongFont
	else
		fontFace = Theme.font
	end

	v.FontFace = fontFace
	v.Text = props.text
	v.TextColor3 = props.color or Theme.text
	v.TextSize = props.size or 16

	v.TextXAlignment = Enum.TextXAlignment.Left
	v.TextYAlignment = Enum.TextYAlignment.Top
	return createElement(TextLabel, v)
end

function Controls.Button(props)
	local v = not (props.primary or props.selected or props.danger)
	local v2 = {
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		Label = props.text,
		OnActivated = props.onActivated,
		Disabled = props.disabled,
		Variant = props.danger and "danger" or "primary",
		BackgroundColor3 = 0,
		StrokeColor = 0,
		TextSize = 16,
		TextSizeIsScaled = true,
		LayoutOrder = 0,
		Size = 0
	}
	local backgroundColor

	if v then
		backgroundColor = Theme.raised
	end

	v2.BackgroundColor3 = backgroundColor
	local strokeColor

	if v then
		strokeColor = Theme.outline
	end

	v2.StrokeColor = strokeColor

	v2.LayoutOrder = props.order
	local size

	if props.width then
		size = UDim2.fromOffset(props.width, 48)
	else
		size = UDim2.new(1, 0, 0, 48)
	end

	v2.Size = size
	return createElement(ActionButton, v2)
end

function Controls.Input(props)
	local v = {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.order,
		Size = UDim2.fromScale(1, 0)
	}
	local v2 = {
		Layout = createElement("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Label = createElement(Controls.Text, { text = props.label, color = Theme.muted, order = 1 }),
		Input = 0,
		Error = 0
	}

	local v3 = {
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		BackgroundColor3 = Theme.background,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		CornerRadius = 4,
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 48),
		FontFace = Theme.font,
		Text = props.value,
		TextColor3 = 0,
		TextSize = 16,
		TextScaled = false,
		TextEditable = 0,
		Selectable = 0,
		TextTruncate = 0,
		TextXAlignment = 0,
		StrokeColor = 0,
		StrokeThickness = 1,
		StrokeMode = 0,
		OnTextChanged = 0
	}
	local textColor = if props.disabled then Theme.muted else Theme.text
	v3.TextColor3 = textColor

	v3.TextEditable = props.disabled ~= true
	v3.Selectable = props.disabled ~= true
	v3.TextTruncate = Enum.TextTruncate.AtEnd
	v3.TextXAlignment = Enum.TextXAlignment.Left
	local strokeColor

	if props.error then
		strokeColor = Theme.warning
	else
		strokeColor = Theme.outline
	end

	v3.StrokeColor = strokeColor

	v3.StrokeMode = Enum.ApplyStrokeMode.Border
	function v3.OnTextChanged(p)
		if not props.disabled and p.Text ~= props.value then
			props.onChanged(p.Text)
		end
	end

	v2.Input = createElement(TextBox, v3, {
		Padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12)
		})
	})

	v2.Error = props.error and createElement(Controls.Text, {
		text = props.error,
		color = Theme.warning,
		order = 3
	})
	return createElement("Frame", v, v2)
end

function Controls.Select(props)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState("")
	local v = #props.options > 8

	local v2 = props.value

	for _, option in props.options do
		if option.id == props.value then
			v2 = option.label
			break
		end
	end

	local options = props.options

	if v and state2 ~= "" then
		local v3 = string.lower(state2)
		options = {}

		for _, option in props.options do
			if not string.find(string.lower(option.label), v3, 1, true) then
				continue
			end

			table.insert(options, option)
		end
	end

	local items = {}

	for k, v3 in options do
		items[k] = {
			Id = v3.id,
			Label = v3.label,
			LayoutOrder = k,
			Selected = v3.id == props.value,
			Disabled = props.disabled
		}
	end

	local v3 = state and not props.disabled
	local v4 = #options > 0

	local function closeSelect() -- 2 equivalent calls inferred from this helper
		setState(false)
		setState2("")
	end

	return createElement(
		"Frame",
		{
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = props.order,
			Size = UDim2.fromScale(1, 0)
		},
		{
			Layout = createElement("UIListLayout", {
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			Label = createElement(Controls.Text, {
				text = props.label,
				color = Theme.muted,
				order = 1
			}),
			Toggle = createElement(Controls.Button, {
				text = `{v2}  {state and "−" or "+"}`,
				disabled = props.disabled or #props.options == 0,
				order = 2,
				onActivated = function()
					if not state then
						setState(true)

						return
					end

					closeSelect() -- inferred equivalent call
				end
			}),
			Search = v3 and v and createElement(TextBox, {
				AnchorPoint = Vector2.zero,
				Position = UDim2.new(),
				BackgroundColor3 = Theme.background,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClearTextOnFocus = false,
				CornerRadius = 4,
				LayoutOrder = 3,
				Size = UDim2.new(1, 0, 0, 48),
				FontFace = Theme.font,
				Text = state2,
				PlaceholderText = "Search",
				TextColor3 = Theme.text,
				TextSize = 16,
				TextScaled = false,
				TextXAlignment = Enum.TextXAlignment.Left,
				StrokeColor = Theme.outline,
				StrokeThickness = 1,
				StrokeMode = Enum.ApplyStrokeMode.Border,
				OnTextChanged = function(p)
					if p.Text ~= state2 then
						setState2(p.Text)
					end
				end
			}, {
				Padding = createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 12)
				})
			}),
			Options = v3 and v4 and createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 4,
				Size = UDim2.new(1, 0, 0, (math.min(#options * 50 + 20, 220)))
			}, {
				Dropdown = createElement(Dropdown, {
					AnchorPoint = Vector2.zero,
					Position = UDim2.new(),
					Items = items,
					Size = UDim2.fromScale(1, 1),
					ItemHeight = 48,
					ItemPadding = 2,
					MaxHeight = 220,
					LabelTextSize = 16,
					OnItemActivated = function(p)
						if not props.disabled and p.Id then
							closeSelect() -- inferred equivalent call
							props.onChanged(p.Id)
						end
					end
				})
			}),
			NoMatches = v3 and not v4 and createElement(Controls.Text, {
				text = "No matching options",
				color = Theme.muted,
				order = 4
			})
		}
	)
end

function Controls.Scroll(props)
	return createElement("ScrollingFrame", {
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.surface,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		LayoutOrder = props.order,
		Position = props.position,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = Theme.muted,
		Size = props.size or UDim2.fromScale(1, 1),
		ScrollingDirection = Enum.ScrollingDirection.Y
	}, {
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 14),
			PaddingBottom = UDim.new(0, 14),
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14)
		}),
		Layout = createElement("UIListLayout", {
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Content = createElement(React.Fragment, {}, props.children)
	})
end

return Controls