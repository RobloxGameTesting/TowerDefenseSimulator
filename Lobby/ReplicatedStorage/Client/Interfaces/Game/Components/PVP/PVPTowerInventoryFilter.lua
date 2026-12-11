local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Change = React.Change
local createElement = React.createElement
local useCallback = React.useCallback
local useRef = React.useRef
local memo = React.memo

local v = memo(function(props)
	local selected = props.selected

	return createElement("TextButton", {
		BackgroundColor3 = selected and Color3.new(1, 1, 1) or Color3.fromRGB(21, 21, 21),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
		Size = UDim2.new(0, 128, 1, 0),
		Text = "",
		TextColor3 = Color3.fromRGB(0, 0, 0),
		TextSize = 14,
		ZIndex = props.ZIndex,
		LayoutOrder = props.LayoutOrder,
		[React.Event.MouseButton1Click] = function()
			if props.onClick then
				local onClick = props.onClick
				local v

				if not selected then
					v = props.text
				end

				onClick(v)
			end
		end
	}, {
		uiCorner = createElement("UICorner"),
		uiPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 4),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 4)
		}),
		uiStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(7, 7, 7),
			Thickness = 2
		}),
		listLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		label1 = createElement("ImageLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = typeof(props.icon) == "number" and "rbxassetid://" .. props.icon or props.icon,
			ImageColor3 = selected and Color3.new(0, 0, 0) or Color3.new(1, 1, 1),
			Size = UDim2.fromScale(0.2, 1)
		}, {
			aspectRatio = createElement("UIAspectRatioConstraint")
		}),
		label = createElement("TextLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.SemiBold,
				Enum.FontStyle.Normal
			),
			LayoutOrder = 2,
			Size = UDim2.fromScale(0.6, 1),
			Text = props.text,
			TextColor3 = selected and Color3.new(0, 0, 0) or Color3.new(1, 1, 1),
			TextScaled = true,
			TextSize = 16,
			TextWrapped = true
		})
	})
end)

local v2 = memo(function(props)
	local onClick = props.onClick
	local selected = props.selected

	local reduced = tbl.reduce(props.categories, function(p, p2, p3)
		p[p2.text] = createElement(v, {
			icon = p2.icon,
			text = p2.text,
			selected = p2.text == selected,
			onClick = onClick,
			ZIndex = p3,
			LayoutOrder = p3
		})

		return p
	end, {})

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0.7, 1)
	}, {
		uIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		uIPadding1 = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 8)
		}),
		components = createElement(React.Fragment, {}, reduced)
	})
end)

return memo(function(props)
	local onSearch = props.onSearch

	local v3 = useRef()

	return createElement("Frame", {
		Size = props.Size or UDim2.new(1, 0, 0, 48),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		LayoutOrder = -1
	}, {
		categories = createElement(v2, {
			onClick = props.categoryChanged,
			selected = props.category,
			categories = props.categories or {
				{ icon = 11702759774, text = "Offense" },
				{ icon = 11702759774, text = "Defense" },
				{ icon = 11702759774, text = "Support" }
			}
		}),
		textBox = createElement("Frame", {
			Active = true,
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(21, 21, 21),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(1, -8, 0.5, 0),
			Selectable = true,
			Size = UDim2.new(0.35, 0, 1, -16)
		}, {
			uICorner3 = createElement("UICorner"),
			uIStroke3 = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(7, 7, 7),
				Thickness = 2
			}),
			uIPadding4 = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 4)
			}),
			imageLabel3 = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Image = "rbxassetid://93748616033191",
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(0.05, 0.7)
			}, {
				uIAspectRatioConstraint3 = createElement("UIAspectRatioConstraint", {
					AspectType = Enum.AspectType.ScaleWithParentSize
				})
			}),
			textBox1 = createElement("TextBox", {
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = Color3.fromRGB(21, 21, 21),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				PlaceholderText = "[ Search ]",
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.fromScale(0.9, 1),
				Text = "",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				[Change.Text] = useCallback(function(p)
					if not onSearch then
						return
					end

					local thread = nil
					thread = task.delay(0.25, function()
						if v3.current == thread then
							onSearch(p.Text)
						end
					end)

					v3.current = thread
				end, { onSearch })
			}, {
				uIPadding5 = createElement("UIPadding", {
					PaddingBottom = UDim.new(0, 4),
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8),
					PaddingTop = UDim.new(0, 4)
				})
			})
		})
	})
end)