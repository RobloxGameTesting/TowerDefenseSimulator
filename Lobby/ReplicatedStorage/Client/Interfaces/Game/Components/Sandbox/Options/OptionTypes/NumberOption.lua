local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)

local Container = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.Container)

local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

return function(props)
	local text2 = useCharmBinding(SandboxStore.getState, function(p)
		return p[props.id] or 0
	end, { props.id })

	local v, v2 = useSpring(1, 1, 30, true)

	return createElement(Container, {
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.25,
		Size = UDim2.new(0, 100, 1, 0),
		CornerRadius = 8,
		StrokeColor = Color3.fromRGB(90, 90, 90),
		StrokeThickness = 2
	}, {
		padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2)
		}),
		content = createElement("TextBox", {
			ClearTextOnFocus = false,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Text = text2,
			Font = Enum.Font.GothamMedium,
			TextScaled = true,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			TextColor3 = v:map(function(p)
				return Color3.fromRGB(168, 64, 64):Lerp(Color3.fromRGB(255, 255, 255), p)
			end),
			[React.Change.Text] = function(p)
				local text = tonumber(p.Text)

				v2(text ~= nil and (props.min or -1e999) <= text and text <= (props.max or 1e999) and 1 or 0)
			end,
			[React.Event.FocusLost] = function(p)
				local text = tonumber(p.Text)

				if not text then
					p.Text = tostring(SandboxStore.getState()[props.id] or 0)

					return
				end

				local v3 = math.clamp(text, props.min or -1e999, props.max or 1e999)

				props.activate(v3)
			end
		}, {
			uICorner = createElement("UICorner"),
			uIGradient = createElement("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.2, 0),
					NumberSequenceKeypoint.new(1, 0.2)
				})
			}),
			stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(115, 116, 128),
				LineJoinMode = Enum.LineJoinMode.Round,
				Transparency = 0
			})
		})
	})
end