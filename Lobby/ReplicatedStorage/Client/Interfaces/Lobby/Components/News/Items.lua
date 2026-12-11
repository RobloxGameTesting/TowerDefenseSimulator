local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Components
local Previews = Components.Previews

local CharmPreview = require(Previews.CharmPreview)
local ConsumablePreview = require(Previews.ConsumablePreview)
local CrateDisplayName = require(ReplicatedStorage.Client.Interfaces.CrateDisplayName)
local CratePreview = require(Previews.CratePreview)
local EmotePreview = require(Previews.EmotePreview)
local FlairPreview = require(Previews.FlairPreview)
local React = require(ReplicatedStorage.Shared.UI.React)
local Sift = require(ReplicatedStorage.Packages.Sift)
local StickerPreview = require(Previews.StickerPreview)
local TagPreview = require(Previews.TagPreview)
local TextLabel = require(Components.TextLabel)
local TowerPreview = require(Previews.TowerPreview)

local Change = React.Change
local createElement = React.createElement
local memo = React.memo
local useState = React.useState

local function getItemDisplayName(data)
	if type(data.DisplayName) == "string" and data.DisplayName ~= "" then
		return data.DisplayName
	end

	if data.Type == "crate" then
		return CrateDisplayName.withSuffix(data.Name)
	end

	return data.Name or "Minigunner"
end

local v = memo(function(props)
	local kind = props.Type
	local text

	if type(props.DisplayName) == "string" and props.DisplayName ~= "" then
		text = props.DisplayName
	elseif props.Type == "crate" then
		text = CrateDisplayName.withSuffix(props.Name)
	else
		text = props.Name or "Minigunner"
	end

	local icon = nil

	if kind == "emote" then
		icon = createElement(EmotePreview, {
			Size = UDim2.fromScale(1.25, 1.25),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,
			ImageTransparency = props.transparency or 0,
			playing = false,
			name = props.Name
		})
	elseif kind == "tower" or kind == "skin" then
		icon = createElement(TowerPreview, {
			Size = UDim2.fromScale(1.25, 1.25),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,
			ImageTransparency = props.transparency or 0,
			tower = props.Name,
			skin = props.Skin or "Default",
			icon = props.Icon
		})
	elseif kind == "crate" then
		icon = createElement(CratePreview, {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,
			ImageTransparency = props.transparency or 0,
			name = props.Name
		})
	elseif kind == "charm" then
		icon = createElement(CharmPreview, {
			Size = UDim2.fromScale(1.25, 1.25),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,
			ImageTransparency = props.transparency or 0,
			name = props.Name
		})
	elseif kind == "sticker" then
		icon = createElement(StickerPreview, {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,
			ImageTransparency = props.transparency or 0,
			name = props.Name
		})
	elseif kind == "consumable" then
		icon = createElement(ConsumablePreview, {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,
			ImageTransparency = props.transparency or 0,
			name = props.Name
		})
	elseif kind == "nametag" then
		icon = createElement(TagPreview, {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,
			ImageTransparency = props.transparency or 0,
			playing = false,
			name = props.Name
		})
	elseif kind == "flair" then
		icon = createElement(FlairPreview, {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ZIndex = 2,
			ImageTransparency = props.transparency or 0,
			playing = false,
			name = props.Name
		})
	end

	local v = {
		BackgroundColor3 = Color3.fromRGB(0, 68, 50),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = props.Size or UDim2.new(0.3, 0, 0, 160),
		Text = "",
		BackgroundTransparency = props.transparency
	}
	local children = {
		innerGlow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://85104292402513",
			ImageColor3 = Color3.fromRGB(0, 170, 127),
			ImageTransparency = props.transparency:map(function(p)
				return math.map(p, 0, 1, 0.25, 1)
			end),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2
		}, {
			uIGradient = createElement("UIGradient", {
				Rotation = -90,
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
			}),
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) })
		}),
		uICorner1 = createElement("UICorner"),
		uIGradient1 = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(89, 89, 89))
			}),
			Rotation = 90
		}),
		uIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(0, 170, 127),
			Thickness = 2,
			Transparency = props.transparency
		}),
		icon = icon,
		details = props.Details and createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0),
			FontWeight = "SemiBold",
			Position = UDim2.fromScale(0.5, 0.889),
			Size = UDim2.fromScale(0.95, 0.111),
			Text = props.Details,
			TextColor3 = Color3.fromRGB(199, 199, 199),
			ZIndex = 2,
			RichText = true,
			StrokeThickness = 2,
			TextTransparency = props.transparency,
			StrokeTransparency = props.transparency
		}, {
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 17 })
		}),
		title = 0,
		rarity = 0,
		uIAspectRatioConstraint1 = 0,
		uITextSizeConstraint3 = 0
	}
	local title

	if props.Type ~= "nametag" then
		title = createElement(TextLabel, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.739),
			Size = UDim2.fromScale(0.95, 0.15),
			Text = text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			ZIndex = 3,
			StrokeThickness = 2,
			FontWeight = "SemiBold",
			TextTransparency = props.transparency,
			StrokeTransparency = props.transparency
		}, {
			uITextSizeConstraint1 = createElement("UITextSizeConstraint", { MaxTextSize = 24 })
		})
	end

	children.title = title

	children.rarity = createElement(TextLabel, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.02),
		Size = UDim2.fromScale(1, 0.152),
		Text = props.Rarity,
		TextColor3 = props.RarityColor or Color3.fromRGB(85, 255, 127),
		TextScaled = true,
		ZIndex = 2,
		StrokeThickness = 2,
		FontWeight = "SemiBold",
		TextTransparency = props.transparency,
		StrokeTransparency = props.transparency
	}, {
		uITextSizeConstraint2 = createElement("UITextSizeConstraint", { MaxTextSize = 24 })
	})

	children.uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint")

	children.uITextSizeConstraint3 = createElement("UITextSizeConstraint", { MaxTextSize = 14 })
	return createElement("TextButton", v, children)
end)

return function(props)
	local state, setState = useState(0)
	local children = {}

	for _, item in props.Items do
		table.insert(children, createElement(v, Sift.Dictionary.merge(item, {
			transparency = props.Transparency
		})))
	end

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, state),
		LayoutOrder = props.LayoutOrder
	}, {
		listLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
			ItemLineAlignment = Enum.ItemLineAlignment.Center,
			Padding = UDim.new(0.02, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Wraps = true,
			[Change.AbsoluteContentSize] = function(p)
				local v2 = p.AbsoluteContentSize.Y + 10 + 10

				if v2 ~= state then
					setState(v2)
				end
			end
		}),
		padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10)
		}),
		createElement(React.Fragment, nil, children)
	})
end