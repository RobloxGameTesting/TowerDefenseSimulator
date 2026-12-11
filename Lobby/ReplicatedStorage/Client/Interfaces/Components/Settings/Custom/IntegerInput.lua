local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useRef = React.useRef

return function(p)
	local clicked = p.Clicked or function() end
	local ref = useRef()
	return createElement("ImageLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 80, 1, 2),
		BackgroundTransparency = 1,
		Image = "rbxassetid://12338367942",
		ImageColor3 = Color3.fromRGB(63, 63, 63),
		ZIndex = 2
	}, {
		inputBox = createElement("TextBox", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = "GothamBold",
			TextSize = 24,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Text = p.Current,
			TextTruncate = Enum.TextTruncate.AtEnd,
			[React.Event.FocusLost] = function()
				if not tonumber(ref.current.Text) then
					ref.current.Text = p.Current
					return
				end

				ref.current.Text = string.gsub(ref.current.Text, "%a", "")
				local text = tonumber(ref.current.Text) or tonumber(p.Current)
				ref.current.Text = text
				clicked(text)
			end,
			ref = ref
		})
	})
end