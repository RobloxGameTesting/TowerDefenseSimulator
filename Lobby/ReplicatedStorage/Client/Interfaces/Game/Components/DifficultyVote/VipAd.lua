local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useGamepass)
local createElement = React.createElement

return function(p)
	local v, v2 = useGamepass(10518590)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, 45),
		Size = UDim2.new(1, 0, 0, 40),
		Visible = not (v or p.voteCompleted)
	}, {
		textLabel = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			RichText = true,
			Text = "<b><font color=\"rgb(255,148,58)\">[VIP]</font></b> users get <b>x2</b> extra votes!",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 18,
			TextStrokeTransparency = 0,
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(0, 40)
		}),
		textButton = createElement("TextButton", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = `{utf8.char(57346)} 350`,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 14,
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(85, 255, 0),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			LayoutOrder = 1,
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromOffset(105.60000000000001, 26.400000000000002),
			[React.Event.Activated] = function()
				if v then
					return
				end

				v2()
			end
		}, {
			uIStroke15 = createElement("UIStroke", { Thickness = 2 }),
			uICorner8 = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			borderStroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(255, 255, 255)
			})
		}),
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 16),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		})
	})
end