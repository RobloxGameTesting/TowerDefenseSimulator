local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function GiftboxItem(props)
	local sender = props.sender

	return createElement("ImageLabel", {
		BackgroundTransparency = 0,
		Image = `rbxassetid://{props.cover or 9361085943}`,
		ImageColor3 = Color3.fromRGB(107, 107, 107),
		ScaleType = Enum.ScaleType.Crop,
		Size = UDim2.new(1, 0, 0, 100),
		LayoutOrder = props.layoutOrder
	}, {
		stroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 1,
			Transparency = 0.85
		}),
		reward = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 4, 0.5, 0),
				Size = UDim2.fromOffset(96, 96)
			},
			{
				glow = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://5948620849",
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					ZIndex = 0
				}, {
					aspect = createElement("UIAspectRatioConstraint")
				}),
				icon = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = `rbxassetid://{props.rewardIcon or 9378098303}`,
					Position = UDim2.fromScale(0.5, 0.5),
					ScaleType = Enum.ScaleType.Fit,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 1
				})
			}
		),
		sender = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.new(0.5, 44, 0, 6),
			RichText = false,
			Size = UDim2.fromOffset(180, 16),
			Text = sender or "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextWrapped = true,
			Visible = sender ~= nil
		}, {
			stroke = createElement("UIStroke", { Color = Color3.fromRGB(0, 0, 0), Thickness = 2 }),
			size = createElement("UITextSizeConstraint", { MaxTextSize = 16, MinTextSize = 8 })
		}),
		value = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.new(0.5, 44, 0, sender and 26 or 18),
			Size = UDim2.fromOffset(180, 24),
			Text = props.reward,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextWrapped = true
		}, {
			stroke = createElement("UIStroke", { Color = Color3.fromRGB(0, 0, 0), Thickness = 2 }),
			size = createElement("UITextSizeConstraint", { MaxTextSize = 20, MinTextSize = 8 })
		}),
		buttonFrame = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 44, 1, -28),
			Size = UDim2.fromOffset(140, 40)
		}, {
			button = createElement("ImageButton", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				AutoButtonColor = true,
				BackgroundTransparency = 1,
				Image = "rbxassetid://8429088937",
				ImageColor3 = Color3.fromRGB(255, 170, 0),
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.fromScale(1, 1),
				SliceCenter = Rect.new(8, 8, 152, 32),
				[React.Event.Activated] = function()
					if props.onClaim then
						props.onClaim()
					end
				end
			}, {
				layout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				}),
				label = createElement("TextLabel", {
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					LayoutOrder = 1,
					Size = UDim2.new(0, 0, 0.5, 0),
					Text = "Claim",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextWrapped = true
				}, {
					stroke = createElement("UIStroke", {
						Color = Color3.fromRGB(0, 0, 0),
						Thickness = 2
					})
				}),
				icon = createElement("ImageLabel", {
					BackgroundTransparency = 1,
					Image = "rbxassetid://6031091004",
					LayoutOrder = 2,
					Size = UDim2.fromScale(0.5, 0.5),
					SizeConstraint = Enum.SizeConstraint.RelativeYY
				})
			})
		})
	})
end

return GiftboxItem