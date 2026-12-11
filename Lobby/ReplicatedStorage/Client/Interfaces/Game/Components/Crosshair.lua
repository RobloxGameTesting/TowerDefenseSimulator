local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function render(p)
	local spread = p.spread

	local mapped = spread:map(function(p2)
		return UDim2.new(0, -p2, 0.5, 0)
	end)

	local mapped2 = spread:map(function(p2)
		return UDim2.new(1, p2, 0.5, 0)
	end)

	local mapped3 = spread:map(function(p2)
		return UDim2.new(0.5, 0, 0.5, -p2)
	end)

	local mapped4 = spread:map(function(p2)
		return UDim2.new(0.5, 0, 1, p2)
	end)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(2, 2)
	}, {
		left = createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = mapped,
			Size = UDim2.fromOffset(5, 2)
		}, {
			uIStroke = createElement("UIStroke", { Transparency = 0.7 })
		}),
		uIStroke1 = createElement("UIStroke", { Transparency = 0.7 }),
		right = createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = mapped2,
			Size = UDim2.fromOffset(5, 2)
		}, {
			uIStroke2 = createElement("UIStroke", { Transparency = 0.7 })
		}),
		top = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = mapped3,
			Size = UDim2.fromOffset(2, 5)
		}, {
			uIStroke3 = createElement("UIStroke", { Transparency = 0.7 })
		}),
		bottom = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = mapped4,
			Size = UDim2.fromOffset(2, 5)
		}, {
			uIStroke4 = createElement("UIStroke", { Transparency = 0.7 })
		})
	})
end

return render