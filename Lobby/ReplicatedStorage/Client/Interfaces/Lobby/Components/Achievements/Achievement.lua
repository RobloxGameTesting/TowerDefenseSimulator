local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Components = Interfaces.Lobby.Components
local components = Interfaces.Components

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local BattlepassButton = require(Components.Battlepass.BattlepassButton)
local BattlepassPreview = require(Components.Battlepass.BattlepassPreview)
local ImageLabel = require(components.ImageLabel)

local createElement = React.createElement

local function withBindingOrState(progress, fn) -- 2 equivalent calls inferred from this helper
	if typeof(progress) == "table" and progress.map then
		return progress:map(fn)
	end

	return (fn(progress))
end

local function shouldShowReward(p): boolean -- 1 equivalent call inferred from this helper
	local kind = p and p.type
	return typeof(kind) ~= "string" or string.lower(kind) ~= "badge"
end

return (React.memo(function(props)
	local rewards = props.rewards or {}

	local v = {
		Size = props.size or UDim2.fromScale(1, 1),
		Position = props.position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		LayoutOrder = props.layoutOrder or 1,
		BorderSizePixel = 0,
		BackgroundTransparency = 0.5,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	}
	local v2 = {
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 11 }),
		corner = createElement("UICorner", { CornerRadius = UDim.new(0, 10) }),
		titleContainer = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0.02, 0.35),
				Size = UDim2.fromScale(0.2, 0.23),
				BackgroundTransparency = 1
			},
			{
				list = createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 10)
				}),
				title = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = props.title or "??????",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextSize = 14,
					TextWrapped = true,
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.02, 0.35),
					Size = UDim2.fromScale(0, 1),
					AutomaticSize = Enum.AutomaticSize.X,
					LayoutOrder = 0
				}),
				equip = props.completed and createElement(BattlepassButton, {
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromScale(0.45, 1.2),
					text = props.equipped and "Unequip" or "Equip",
					clicked = props.onEquip
				})
			}
		),
		subTitle = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Regular,
				Enum.FontStyle.Normal
			),
			Text = props.description or "womp womp wompppp",
			TextColor3 = Color3.fromRGB(147, 147, 147),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 14,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.02, 0.65),
			Size = UDim2.fromScale(0.5, 0.19),
			LayoutOrder = 1
		}, {}),
		claim = props.claimable and createElement(BattlepassButton, {
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.15, 0.45),
			text = "Claim",
			clicked = function()
				if props.onClaim then
					props.onClaim(props.name or props.title)
				end
			end
		}),
		check = props.completed and createElement(ImageLabel, {
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.4, 0.4),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			Image = "rbxassetid://12289762618",
			BackgroundTransparency = 1
		}),
		progress = 0,
		items = 0
	}

	local progress = props.progress and props.maxProgress and not (props.completed or props.claimable)

	if progress then
		local v3 = {
			Size = UDim2.fromScale(0.3, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1
		}

		local children = {
			list = createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 10)
			}),
			progress = 0,
			bar = 0
		}

		local v4 = {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = 0,
			TextColor3 = 0,
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			AnchorPoint = 0,
			BackgroundColor3 = 0,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = 0,
			Size = 0,
			LayoutOrder = 0
		}

		local text = props.progress

		if text then
			local function fn(value)
				local v5

				if props.maxProgress > 1 then
					v5 = Comma(props.maxProgress)
				else
					v5 = props.maxProgress
				end

				local v6 = math.floor((math.clamp(value, 0, props.maxProgress)))

				if v6 > 1 then
					v6 = Comma(v6)
				end

				return `{v6} / {v5}`
			end

			text = withBindingOrState(props.progress, fn) -- inferred equivalent call
		end

		v4.Text = text

		v4.TextColor3 = Color3.fromRGB(255, 255, 255)

		v4.AnchorPoint = Vector2.new(0, 0.5)
		v4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

		v4.Position = UDim2.fromScale(0.02, 0.35)
		v4.Size = UDim2.fromScale(1, 0.23)
		children.progress = createElement("TextLabel", v4, {})

		local v5 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.9,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.534, 0.523),
			Size = UDim2.fromScale(1, 0.08),
			LayoutOrder = 1
		}

		local v6 = {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			bar = 0
		}

		local v7 = {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 0.5),
			Size = 0
		}
		local function fn(p)
			local v8 = math.clamp(props.maxProgress == 0 and 0 or p / props.maxProgress, 0, 1)

			return UDim2.fromScale(v8, 1)
		end

		v7.Size = withBindingOrState(props.progress, fn) -- inferred equivalent call
		v6.bar = createElement("Frame", v7, {
			uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 122, 0)),
					ColorSequenceKeypoint.new(0.827, Color3.fromRGB(255, 208, 22)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
				})
			}),
			emitterFrame = createElement(
				"Frame",
				{
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.new(0, 1, 1, 0),
					BackgroundTransparency = 1
				},
				{}
			)
		})
		children.bar = createElement("Frame", v5, v6)
		progress = createElement("Frame", v3, children)
	end

	v2.progress = progress

	v2.items = createElement(
		"Frame",
		{
			Size = UDim2.new(1, -20, 0.8, 0),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1
		},
		{
			list = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 10)
			})
		},
		tbl.reduce(rewards, function(p, p2)
			if not shouldShowReward(p2) then -- inferred equivalent call
				return p
			end

			tbl.insert(p, createElement(BattlepassPreview, {
				Size = UDim2.fromScale(1, 1),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				item = p2,
				color = Color3.fromRGB(58, 58, 58),
				completed = props.completed,
				locked = false
			}))

			return p
		end, {})
	)
	return createElement("Frame", v, v2)
end))