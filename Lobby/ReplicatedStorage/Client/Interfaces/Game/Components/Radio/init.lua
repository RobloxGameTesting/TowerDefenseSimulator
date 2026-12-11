local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RadioButton = require(script.RadioButton)
local RadioCloseButton = require(script.RadioCloseButton)
local RadioTextBox = require(script.RadioTextBox)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useSpring = ReactFlow.useSpring

local function Radio(props)
	local state, setState = React.useState("")
	local v, v2 = useSpring({
		start = UDim2.fromScale(0.5, 1),
		goal = props.Position or UDim2.fromScale(0.5, 0.5),
		damper = 0.7,
		speed = 24
	})

	local state2, setState2 = React.useState("idle")

	React.useEffect(function()
		v2({
			target = props.Position or UDim2.fromScale(0.5, 0.5)
		})
	end, { props.Position })

	local rotation, v3 = useSpring({ start = -10, damper = 0.5, speed = 20 })

	local v4, v5 = useSpring({ start = UDim2.fromOffset(0, 0), damper = 0.4, speed = 15 })

	local function impulseRadio(p: string)
		v3({
			target = (p == "hover" or p == "pressed") and 2 or 0,
			force = p == "pressed" and 120 or 0
		})

		if p == "pressed" or p == "hover" then
			local udim

			if p == "pressed" then
				udim = UDim2.fromOffset(-50, 200)
			elseif p == "hover" then
				udim = UDim2.fromOffset(-3, 3)
			else
				udim = UDim2.fromOffset(0, 0)
			end

			v5({ force = udim })
		end
	end

	local function rejectInput()
		setState("")
		setState2("sending")
		v3({ force = -50 })

		task.delay(0.33, function()
			setState2("incorrect")
		end)

		task.delay(1.93, function()
			v3({ force = -60 })

			setState2("idle")
		end)
	end

	local function acceptInput()
		setState("")
		setState2("sending")
		v3({ force = -50 })

		task.delay(0.43, function()
			setState2("correct")
		end)

		task.delay(2.45, function()
			v3({ force = -120 })
		end)
	end

	return React.createElement("ImageLabel", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Image = "rbxassetid://76211042266600",
		Position = React.joinBindings({ v, v4 }):map(function(list)
			local v6, v7 = unpack(list)
			return UDim2.new(v6.X.Scale, v6.X.Offset + v7.X.Offset, v6.Y.Scale, v6.Y.Offset + v7.Y.Offset)
		end),
		Size = props.Size or UDim2.fromScale(0.213, 0.594),
		Rotation = rotation
	}, {
		antenna = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://124549926903977",
			Position = UDim2.fromScale(0.165, 0.00784),
			Size = UDim2.fromScale(0.521, 0.565)
		}),
		uIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 0.761
		}),
		button = React.createElement(RadioButton, {
			disabled = state == "" or state2 == "sending",
			onActivated = function()
				if props.onSend and state ~= "" then
					props.onSend(state, rejectInput, acceptInput)
				end
			end,
			onStateChanged = function(p)
				impulseRadio(p)
			end
		}),
		CloseButton = React.createElement(RadioCloseButton, { onActivated = props.onClose }),
		Entry = React.createElement(RadioTextBox, {
			Text = state,
			radioState = state2,
			onTextChanged = setState
		})
	})
end

return Radio