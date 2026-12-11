local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement

local function RewardStats(props)
	local scale, v = ReactFlow.useSpring({ target = 1, start = 1, damper = 0.6, speed = 34 })

	local v2 = {
		BackgroundColor3 = Color3.fromRGB(9, 9, 9),
		BackgroundTransparency = 0.1,
		Position = UDim2.fromScale(0.58871, 0.119298),
		Size = UDim2.fromScale(0.391577, 0.84386)
	}
	local v3 = {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.0183066, 0) }),
		uIStroke = createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 2,
			Transparency = 0.8
		}),
		stats = createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, {
			uIListLayout = createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0.0735875, 0),
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			uIPadding = createElement("UIPadding", { PaddingTop = UDim.new(0, 12) })
		}, props.children),
		starRating = 0,
		adVideoButton = 0
	}
	local starRating

	if props.stars then
		starRating = createElement(
				"Frame",
				{
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.93),
					Size = UDim2.fromScale(0.85, 0.12)
				},
				{
					uIListLayout = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0.04, 0),
						SortOrder = Enum.SortOrder.LayoutOrder
					}),
					star1 = createElement("ImageLabel", {
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(0.5, 1),
						Image = "rbxassetid://17368097932",
						ImageColor3 = props.stars >= 1 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(60, 60, 60),
						ScaleType = Enum.ScaleType.Fit
					}, {
						UIAspectRatio = createElement("UIAspectRatioConstraint")
					}),
					star2 = createElement("ImageLabel", {
						LayoutOrder = 2,
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(0.5, 1),
						Image = "rbxassetid://17368097932",
						ImageColor3 = props.stars >= 2 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(60, 60, 60),
						ScaleType = Enum.ScaleType.Fit
					}, {
						UIAspectRatio = createElement("UIAspectRatioConstraint")
					}),
					star3 = createElement("ImageLabel", {
						LayoutOrder = 3,
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(0.5, 1),
						Image = "rbxassetid://17368097932",
						ImageColor3 = props.stars >= 3 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(60, 60, 60),
						ScaleType = Enum.ScaleType.Fit
					}, {
						UIAspectRatio = createElement("UIAspectRatioConstraint")
					})
				}
			)
			or nil
	end

	v3.starRating = starRating

	v3.adVideoButton = createElement("ImageButton", {
		Visible = props.adVisible or false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(80, 255, 86),
		ImageColor3 = Color3.fromRGB(89, 255, 186),
		Position = UDim2.fromScale(0.78, 0.925),
		ScaleType = Enum.ScaleType.Tile,
		Selectable = false,
		Size = UDim2.fromScale(0.416476, 0.122548),
		TileSize = UDim2.fromOffset(45, 45),
		Active = true,
		[React.Event.Activated] = function()
			if props.adClicked then
				props.adClicked()
			end
		end,
		[React.Event.MouseEnter] = function()
			v({ target = 1.1 })
		end,
		[React.Event.MouseLeave] = function()
			v({ target = 1 })
		end,
		[React.Event.MouseButton1Down] = function()
			v({ target = 0.9 })
		end,
		[React.Event.MouseButton1Up] = function()
			v({ target = 1.1 })
		end
	}, {
		UIScale = createElement("UIScale", { Scale = scale }),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.0615385, 0) }),
		uIGradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
			}),
			Rotation = 90
		}),
		uIStroke = createElement("UIStroke", { Color = Color3.fromRGB(62, 244, 69), Thickness = 2 }),
		textLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.69599, 0.493487),
			Size = UDim2.fromScale(0.653517, 0.809637),
			Text = props.adText or "N/A",
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true
		}, {
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(40, 68, 17),
				LineJoinMode = Enum.LineJoinMode.Bevel,
				Thickness = 2
			})
		}),
		imageLabel = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://128891223142774",
			Position = UDim2.fromScale(-0.253872, -0.604506),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(0.717923, 1.59175)
		})
	})
	return createElement("Frame", v2, v3)
end

return React.memo(RewardStats)