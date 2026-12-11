local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local RewardList = require(script.Parent.RewardList)

local createElement = React.createElement
local memo = React.memo

local color = Color3.fromRGB(16, 18, 22)
local color2 = Color3.fromRGB(80, 92, 108)

local function Disclosure(p)
	local part = p.part
	local shownRewardKeys = p.shownRewardKeys

	return createElement("SurfaceGui", {
		Adornee = part,
		AlwaysOnTop = false,
		Face = Enum.NormalId.Front,
		LightInfluence = 0,
		PixelsPerStud = 55,
		ResetOnSpawn = false,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	}, {
		root = createElement("Frame", {
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1)
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			stroke = createElement("UIStroke", { Color = color2, Thickness = 2, Transparency = 0.1 }),
			padding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 15),
				PaddingLeft = UDim.new(0, 15),
				PaddingRight = UDim.new(0, 15),
				PaddingTop = UDim.new(0, -15)
			}),
			list = createElement("ScrollingFrame", {
				Active = true,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.fromScale(0, 0),
				ClipsDescendants = true,
				ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
				Position = UDim2.new(0, 0, 0, 38),
				ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
				ScrollBarImageTransparency = 0.2,
				ScrollBarThickness = 5,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Selectable = true,
				SelectionGroup = true,
				Size = UDim2.new(1, 0, 1, -38)
			}, {
				rows = createElement(RewardList, { shownRewardKeys = shownRewardKeys })
			})
		})
	})
end

return memo(Disclosure)