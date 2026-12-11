local ReplicatedStorage = game:GetService("ReplicatedStorage")

local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local NumberedButton = require(ReplicatedStorage.Client.Interfaces.Components.NumberedButton)

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local createElement = React.createElement

local function VoteMenu(props)
	local yesVotes = props.YesVotes or 0
	local noVotes = props.NoVotes or 0

	local v = math.max(props.TotalVotes or 0, yesVotes)

	local state, setState = useState()
	local v2 = props.Shown == nil or props.Shown == true
	local v3, v4 = useSpring(4, 1, 20, true)

	React.useEffect(function()
		v4(v2 and 1 or 4)
	end, { v2 })

	if not v2 and state ~= nil then
		setState(nil)
	end

	local v5 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = v3:map(function(p)
			return UDim2.new(0.5 * p, -10 * (1 - p), 0.5, 0)
		end),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.3
	}

	local children = {
		uICorner = createElement("UICorner"),
		dropShadow = createElement("ImageLabel", {
			Image = "rbxassetid://9239716855",
			ImageTransparency = 0.2,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(14, 14, 64, 24),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 14, 1, 14),
			ZIndex = -1
		}),
		prompt = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = props.Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 26,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 16, 0.5, -16),
			Size = UDim2.new(1, -176, 0, 32)
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2 })
		}),
		count = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			Text = string.format("%d/%d Required", yesVotes, v),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 22,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 16, 0.5, 16),
			Size = UDim2.new(1, -176, 0, 24)
		}, {
			uIStroke1 = createElement("UIStroke", { Thickness = 2 })
		}),
		timer = 0,
		votesYes = 0,
		votesNo = 0
	}
	local timer

	if props.Timer then
		timer = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = props.Timer,
			TextColor3 = Color3.fromRGB(245, 245, 245),
			TextSize = 24,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(126, 126, 126),
			Position = UDim2.fromOffset(8, 8),
			Rotation = -8,
			Size = UDim2.fromOffset(36, 36)
		}, {
			uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			uIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 4),
				PaddingLeft = UDim.new(0, 4),
				PaddingRight = UDim.new(0, 4),
				PaddingTop = UDim.new(0, 4)
			}),
			borderStroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Thickness = 2,
				Transparency = 0.5
			}),
			uIStroke2 = createElement("UIStroke", { Thickness = 2 })
		}) or nil
	end

	children.timer = timer

	local v6 = {
		Position = UDim2.new(1, -84, 0.5, 0),
		Selected = state == "Yes",
		Color = 0,
		Icon = 12289762618,
		Text = 0,
		Clicked = 0
	}
	local color

	if state == "Yes" or state == nil then
		color = Color3.fromRGB(43, 235, 0) or nil
	end

	v6.Color = color

	v6.Text = yesVotes

	function v6.Clicked()
		if state then
			return
		end

		setState("Yes")

		if props.Voted then
			props.Voted(true)
		end
	end

	children.votesYes = createElement(NumberedButton, v6)

	local v7 = {
		Position = UDim2.new(1, -8, 0.5, 0),
		Selected = state == "No",
		Color = 0,
		Icon = 12289763206,
		Text = 0,
		Clicked = 0
	}
	local color2

	if state == "No" or state == nil then
		color2 = Color3.fromRGB(229, 31, 31) or nil
	end

	v7.Color = color2

	v7.Text = noVotes

	function v7.Clicked()
		if state then
			return
		end

		setState("No")

		if props.Voted then
			props.Voted(false)
		end
	end

	children.votesNo = createElement(NumberedButton, v7)
	return createElement("Frame", v5, children)
end

return function(props)
	local v = useMediaQuery("large", true)

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0),
		Position = v:map(function(p)
			if props.Position then
				return props.Position
			end

			if props.Title == "Skip Cutscene?" then
				return UDim2.new(0.5, 0, 0, 0)
			end

			return p and UDim2.new(0.5, 0, 0, 80) or UDim2.new(0.5, 0, 0, 0)
		end),
		Size = props.Size or UDim2.fromOffset(376, 116),
		BackgroundTransparency = 1,
		ClipsDescendants = true
	}, {
		padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 8)
		}),
		children = React.createElement(React.Fragment, {}, props.children or {}),
		vote = createElement(VoteMenu, props)
	})
end