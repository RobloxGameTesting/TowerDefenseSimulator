local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local createElement = React.createElement

local function EmoteWheelPagination(props)
	local page = props.page or 0
	local maxPages = props.maxPages or 0
	local mapped = props.transparency:map(function(p)
		return 1 - p
	end)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.2, 0.2),
		Visible = maxPages > 1 and page > 0
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
		textLabel = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = "Page",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextTransparency = mapped,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.375),
			Size = UDim2.fromScale(1.25, 0.2),
			ZIndex = 3
		}, {
			uIStroke = createElement("UIStroke", {
				Thickness = 4,
				Transparency = props.transparency:map(function(p)
					return 1 - 0.75 * p
				end)
			})
		}),
		textLabel1 = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = `{page}/{maxPages}`,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextTransparency = mapped,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.625),
			Size = UDim2.fromScale(1.25, 0.2),
			ZIndex = 3
		}, {
			uIStroke1 = createElement("UIStroke", {
				Thickness = 4,
				Transparency = props.transparency:map(function(p)
					return 1 - 0.75 * p
				end)
			})
		}),
		previous = createElement("ImageButton", {
			Image = "rbxassetid://6764432408",
			ImageColor3 = Color3.fromRGB(156, 156, 156),
			ImageRectOffset = Vector2.new(0, 550),
			ImageRectSize = Vector2.new(50, 50),
			ImageTransparency = mapped,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = mapped,
			BackgroundColor3 = Color3.fromRGB(244, 244, 244),
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(0.2, 0.2),
			ZIndex = 2,
			[React.Event.MouseButton1Click] = function()
				props.onNextPage(false)
			end
		}, {
			uICorner = createElement("UICorner"),
			uIStroke2 = createElement("UIStroke", {
				Color = Color3.fromRGB(159, 159, 159),
				Thickness = 2,
				Transparency = mapped
			}),
			uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint")
		}),
		next = createElement("ImageButton", {
			Image = "rbxassetid://6764432408",
			ImageColor3 = Color3.fromRGB(156, 156, 156),
			ImageRectOffset = Vector2.new(0, 500),
			ImageRectSize = Vector2.new(50, 50),
			ImageTransparency = mapped,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(244, 244, 244),
			BackgroundTransparency = mapped,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			LayoutOrder = 2,
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromScale(0.2, 0.2),
			ZIndex = 2,
			[React.Event.MouseButton1Click] = function()
				props.onNextPage(true)
			end
		}, {
			uICorner1 = createElement("UICorner"),
			uIStroke3 = createElement("UIStroke", {
				Color = Color3.fromRGB(159, 159, 159),
				Thickness = 2,
				Transparency = mapped
			}),
			uIAspectRatioConstraint2 = createElement("UIAspectRatioConstraint")
		})
	})
end

return React.memo(EmoteWheelPagination)