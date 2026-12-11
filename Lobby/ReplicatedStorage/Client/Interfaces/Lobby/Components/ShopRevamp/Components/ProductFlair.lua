local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Client = ReplicatedStorage.Client

local React = require(Packages.React)
local Sift = require(Packages.Sift)

local TextLabel = require(Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local memo = React.memo

local v = {
	Red = {
		background = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(172, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 54, 47))
		}),
		accent = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 33, 28)),
			ColorSequenceKeypoint.new(0.289, Color3.fromRGB(255, 33, 28)),
			ColorSequenceKeypoint.new(0.569, Color3.fromRGB(255, 91, 86)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 91, 86))
		}),
		outline = Color3.fromRGB(255, 115, 115),
		glow = Color3.fromRGB(255, 0, 0)
	},
	Green = {
		background = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 130, 48)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(54, 255, 115))
		}),
		accent = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 210, 79)),
			ColorSequenceKeypoint.new(0.289, Color3.fromRGB(20, 210, 79)),
			ColorSequenceKeypoint.new(0.569, Color3.fromRGB(99, 255, 146)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(99, 255, 146))
		}),
		outline = Color3.fromRGB(126, 255, 165),
		glow = Color3.fromRGB(0, 255, 76)
	}
}

local function ProductFlair(props)
	local v2 = v[props.theme or "Red"]
	return createElement("Frame", Sift.Dictionary.join({
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(-0.02, 0.25),
		Size = UDim2.fromScale(0.25, 0.25),
		ZIndex = 100
	}, props.native or {}), {
		UIAspectRatioConstraint = not props.custom and createElement("UIAspectRatioConstraint", {
			AspectRatio = 1.67
		}),
		BaseBackground = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			Image = "rbxassetid://135656053365824",
			Rotation = props.flipped and 180 or 0,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(216, 152, 216, 152)
		}, {
			UIGradient = createElement("UIGradient", { Color = v2.background, Rotation = 180 }),
			Outline = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				Image = "rbxassetid://88576814442237",
				ImageColor3 = v2.outline,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(212, 152, 214, 152)
			})
		}),
		TextLabel = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = props.textPosition or UDim2.fromScale(0.7, 0.5),
			Size = props.textLabelSize or UDim2.fromScale(0.8, 0.7),
			TextScaled = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Text = props.flairText,
			ZIndex = 2,
			FontWeight = "Bold",
			StrokeThickness = 0.1,
			StrokeTransparency = 0.3,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			TextXAlignment = Enum.TextXAlignment.Left
		}),
		DropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.6),
			Size = UDim2.fromScale(1, 1),
			Image = "rbxassetid://139642951391099",
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0.5,
			ZIndex = -2,
			Rotation = props.flipped and 180 or 0,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(203, 156, 205, 156)
		}),
		Glow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.3, 1.3),
			Image = "rbxassetid://133779443473993",
			ImageColor3 = v2.glow,
			ImageTransparency = 1,
			ZIndex = -1,
			Rotation = props.flipped and 180 or 0,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(232, 169, 232, 169)
		})
	})
end

return memo(ProductFlair)