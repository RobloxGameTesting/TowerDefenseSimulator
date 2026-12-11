local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local udim = UDim2.fromOffset(280, 44)

local function PromptTextInput(props)
	return createElement("TextBox", {
		Name = "PromptTextInput",
		BackgroundColor3 = Color3.fromRGB(20, 20, 20),
		BackgroundTransparency = 0.2,
		ClearTextOnFocus = false,
		FontFace = Font.new(
			"rbxasset://fonts/families/SourceSansPro.json",
			Enum.FontWeight.SemiBold,
			Enum.FontStyle.Normal
		),
		PlaceholderColor3 = Color3.fromRGB(120, 120, 120),
		PlaceholderText = props.placeholder,
		Selectable = true,
		Size = udim,
		Text = props.text,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 22,
		TextTruncate = Enum.TextTruncate.AtEnd,
		[React.Change.Text] = function(p)
			props.onTextChanged(p.Text)
		end,
		[React.Event.FocusLost] = function(p, flag: boolean)
			if flag then
				props.onSubmit(p.Text)
			end
		end
	}, {
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		UIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(80, 80, 80),
			Thickness = 1
		}),
		UIPadding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10)
		})
	})
end

return PromptTextInput