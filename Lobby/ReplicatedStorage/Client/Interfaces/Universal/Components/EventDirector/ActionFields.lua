local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Controls = require(script.Parent.Controls)
local MusicPreview = require(script.Parent.MusicPreview)
local React = require(ReplicatedStorage.Shared.UI.React)
require(script.Parent.Types)

local createElement = React.createElement

local function fieldIssue(issues, key: string)
	for _, v in issues or {} do
		if v.field == key or v.field == `parameters.{key}` then
			return v.message
		end
	end

	return nil
end

local function ActionFields(props)
	local children = {}

	for k, field in props.action.fields do
		local parameter = props.parameters[field.key]
		local function updateParameter(p) -- 2 equivalent calls inferred from this helper
			local clone = table.clone(props.parameters)
			clone[field.key] = p
			props.onChange(clone)
		end
		local v = k + (props.orderOffset or 10)

		if field.kind == "boolean" then
			children[field.key] = createElement(Controls.Button, {
				text = `{field.label}: {parameter == true and "On" or "Off"}`,
				selected = parameter == true,
				order = v,
				disabled = props.disabled,
				onActivated = function()
					updateParameter(parameter ~= true) -- inferred equivalent call
				end
			})
		elseif field.kind == "select" then
			local options = {}

			for _, v2 in field.options or {} do
				table.insert(options, { id = v2, label = v2 })
			end

			if field.preview == "music" then
				children[field.key] = createElement(
					"Frame",
					{
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						LayoutOrder = v,
						Size = UDim2.fromScale(1, 0)
					},
					{
						Layout = createElement("UIListLayout", {
							Padding = UDim.new(0, 6),
							SortOrder = Enum.SortOrder.LayoutOrder
						}),
						Select = createElement(Controls.Select, {
							label = field.label,
							value = tostring(parameter or ""),
							options = options,
							order = 1,
							disabled = props.disabled,
							onChanged = updateParameter
						}),
						Preview = createElement(MusicPreview, {
							track = tostring(parameter or ""),
							order = 2
						})
					}
				)
			else
				children[field.key] = createElement(Controls.Select, {
					label = field.label,
					value = tostring(parameter or ""),
					options = options,
					order = v,
					disabled = props.disabled,
					onChanged = updateParameter
				})
			end
		else
			local label = field.label

			if field.min ~= nil and field.max ~= nil then
				label = `{label} ({field.min}–{field.max})`
			end

			children[field.key] = createElement(Controls.Input, {
				label = label,
				value = parameter == nil and "" or tostring(parameter),
				error = fieldIssue(props.issues, field.key),
				order = v,
				disabled = props.disabled,
				onChanged = function(p)
					p = field.kind == "number" and tonumber(p) or p
					updateParameter(p) -- inferred equivalent call
				end
			})
		end
	end

	return createElement(React.Fragment, {}, children)
end

return ActionFields