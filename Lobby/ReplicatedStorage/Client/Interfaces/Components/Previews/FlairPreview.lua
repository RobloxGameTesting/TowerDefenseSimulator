local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local Flairs = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Flairs)
local React = require(ui.React)

local createElement = React.createElement

local useMemo = React.useMemo
local memo = React.memo

local Fragment = React.Fragment

local function FlairPreview(props)
	local name = props.name
	local v = useMemo(function()
		return Flairs(name)
	end, { name })

	if v then
		return createElement("TextLabel", {
			Size = props.Size,
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			ZIndex = props.ZIndex,
			Visible = props.Visible,
			BackgroundTransparency = 1,
			LayoutOrder = props.LayoutOrder,
			Text = props.name,
			TextScaled = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
		}, {
			children = createElement(Fragment, nil, props.children),
			gradient = createElement("UIGradient", {
				Color = v.color or ColorSequence.new(Color3.new(1, 1, 1)),
				Rotation = v.colorRotation or 90
			}),
			stroke = createElement("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }, {
				gradient = createElement("UIGradient", {
					Transparency = v.strokeTransparency or NumberSequence.new(0.5),
					Color = v.strokeColor or ColorSequence.new(Color3.new(0, 0, 0)),
					Rotation = v.strokeColorRotation or 90
				})
			})
		})
	end
end

return memo(FlairPreview)