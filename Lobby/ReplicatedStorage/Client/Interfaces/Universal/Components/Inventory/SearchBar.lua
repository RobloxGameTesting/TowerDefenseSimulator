local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function SearchBar(props)
	local ref = React.useRef(nil)

	React.useEffect(function()
		if ref.current then
			ref.current:GetPropertyChangedSignal("Text"):Connect(function()
				local text = ref.current.Text
				props.onSearch(text)
			end)
		end
	end, { ref })

	return createElement("Frame", {
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(21, 21, 21),
		Position = props.position or UDim2.new(0.24, 0, 0.5, 0),
		Selectable = true,
		Size = props.size or UDim2.fromScale(0.444372, 0.666667)
	}, {
		imageLabel = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://93748616033191",
			Position = UDim2.fromScale(-2.90889e-8, 0.5),
			Size = UDim2.fromScale(0.06, 0.06),
			ScaleType = Enum.ScaleType.Fit
		}, {
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
				AspectType = Enum.AspectType.ScaleWithParentSize
			})
		}),
		textBox = createElement("TextBox", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			PlaceholderText = props.placeholderText or "[ Search ]",
			Position = UDim2.fromScale(0.971823, 0.5),
			Size = UDim2.fromScale(0.849281, 0.75),
			Text = "",
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true,
			ref = ref
		}, {
			uIPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0.1, 0),
				PaddingRight = UDim.new(0.1, 0)
			})
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.23, 0) }),
		uIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(7, 7, 7),
			Thickness = 2
		}),
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0.05, 0),
			PaddingLeft = UDim.new(0.05, 0),
			PaddingRight = UDim.new(0.05, 0),
			PaddingTop = UDim.new(0.05, 0)
		})
	})
end

return React.memo(SearchBar)