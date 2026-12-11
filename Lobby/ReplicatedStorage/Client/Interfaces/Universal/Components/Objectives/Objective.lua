local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local ProgressBar = require(ReplicatedStorage.Client.Interfaces.Universal.Components.ProgressBar)

local createElement = React.createElement

return function(props)
	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 0)
	}, {
		title = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Text = props.Title,
			TextColor3 = Color3.fromRGB(65, 65, 65),
			TextSize = 20,
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.5,
			Size = UDim2.fromOffset(0, 24)
		}, {
			padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 32),
				PaddingRight = UDim.new(0, 8)
			}),
			corner = createElement("UICorner"),
			shape = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = props.ObjectiveColor or Color3.fromRGB(255, 255, 127),
				Position = UDim2.new(0, -24, 0.5, 0),
				Rotation = 45,
				Size = UDim2.fromOffset(24, 24),
				ZIndex = 0
			}, {
				corner = createElement("UICorner"),
				stroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
			}),
			icon = createElement("ImageLabel", {
				Image = "http://www.roblox.com/asset/?id=9363073916",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 127),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, -24, 0.5, 0),
				Size = UDim2.fromOffset(20, 20)
			})
		}),
		task = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 30),
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y
		}, {
			listLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, 8)
			}),
			description = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = props.GoalDescription,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = props.GoalDescriptionTextSize or 20,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				TextWrapped = true,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 0),
				LayoutOrder = 1
			}, {
				stroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
			}),
			progress = createElement(ProgressBar, {
				Value = props.Progress,
				Size = UDim2.new(1, 0, 0, 10),
				Position = UDim2.fromOffset(0, 26),
				LayoutOrder = 2
			}),
			padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 16),
				PaddingRight = UDim.new(0, 16)
			})
		})
	})
end