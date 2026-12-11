local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Hooks = Interfaces.Hooks
local Components = Interfaces.Components
local components = Interfaces.Lobby.Components

local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Achievement = require(script.Achievement)
local BattlepassWindow = require(components.Battlepass.BattlepassWindow)
local IconButton = require(Components.IconButton)

local useMediaQuery = require(Hooks.useMediaQuery)
local useSound = require(Hooks.useSound)

local useBinding = React.useBinding
local createElement = React.createElement
local memo = React.memo

local function withSound(callback, close) -- 1 equivalent call inferred from this helper
	return function()
		callback()

		if close then
			close()
		end
	end
end

local v = memo(function(props)
	local v, v2 = useBinding(0)

	local achievements = props.achievements or {}
	local reduced = tbl.reduce(achievements, function(p, props2, layoutOrder)
		p[tostring(layoutOrder)] = createElement(Achievement, {
			size = UDim2.fromScale(1, 1),
			name = props2.name,
			title = props2.title,
			description = props2.description,
			progress = props2.progress,
			maxProgress = props2.maxProgress,
			rewards = props2.rewards,
			completed = props2.completed,
			claimable = props2.claimable,
			equipped = props2.equipped,
			onEquip = function()
				if props.onEquip then
					props.onEquip(props2.name or props2.title or "")
				end
			end,
			onClaim = function()
				if props.onClaim then
					props.onClaim(props2.name or props2.title or "")
				end
			end,
			layoutOrder = layoutOrder
		})

		return p
	end, {})

	return createElement("ScrollingFrame", {
		Size = UDim2.fromScale(1, 0.79),
		Position = UDim2.fromScale(0, 0.2),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = v:map(function(p)
			return UDim2.fromOffset(0, p)
		end),
		TopImage = "",
		BottomImage = "",
		ScrollBarThickness = 8
	}, {
		padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 0),
			PaddingBottom = UDim.new(0, 0),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 15)
		}),
		listLayout = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 10),
			[React.Change.AbsoluteContentSize] = function(p)
				v2(p.AbsoluteContentSize.Y)
			end
		})
	}, reduced)
end)

return (memo(function(props)
	local v2 = useSound("Click")

	return createElement(BattlepassWindow, {
		title = "Achievements",
		titleSize = UDim2.fromScale(0.622, 0.08),
		subTitle = "Earn different titles!",
		subTitlePosition = UDim2.fromScale(0.034, 0.12),
		subTitleSize = UDim2.fromScale(0.452, 0.05),
		disableIcon = true,
		disableSizeConstraint = true,
		render = 123630164799190,
		size = useMediaQuery("large", true):map(function(p)
			return p and UDim2.fromScale(0.6, 0.6) or UDim2.fromScale(0.8, 0.8)
		end)
	}, {
		close = createElement(IconButton, {
			AnchorPoint = Vector2.new(1, 0),
			Size = UDim2.fromScale(0.044, 0.069),
			Position = UDim2.fromScale(0.982, 0.035),
			Color = Color3.fromRGB(255, 60, 60),
			Clicked = withSound(v2, props.close) -- inferred equivalent call
		}),
		achievements = createElement(v, {
			achievements = props.achievements,
			onClaim = props.onClaim,
			onEquip = props.onEquip
		})
	})
end))