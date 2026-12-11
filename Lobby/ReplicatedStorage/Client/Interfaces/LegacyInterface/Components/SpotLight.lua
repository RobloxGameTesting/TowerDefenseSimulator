local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpotlightStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SpotlightStore)

return function(data)
	assert(data, "No props provided")
	assert(data.Name, "No Name provided")

	local name = data.Name
	local target = data.Target
	local scale = data.Scale or 1

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(scale, scale)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundTransparency = 1
	frame.Name = `SpotLight:{name}`

	local parentChangedConnection = nil
	local mouseButton1UpConnection = nil

	local function onElement()
		local button = target or frame.Parent

		if not (button and button:IsA("GuiButton")) then
			return
		end

		if mouseButton1UpConnection and mouseButton1UpConnection.Connected then
			mouseButton1UpConnection:Disconnect()
		end

		mouseButton1UpConnection = button.MouseButton1Up:Connect(function()
			if SpotlightStore.getState().selected == name then
				SpotlightStore.fire(name)
			end
		end)
	end

	if not target then
		parentChangedConnection = frame:GetPropertyChangedSignal("Parent"):Connect(onElement)
	end

	onElement()

	frame.Destroying:Once(function()
		if parentChangedConnection and parentChangedConnection.Connected then
			parentChangedConnection:Disconnect()
		end

		if mouseButton1UpConnection and mouseButton1UpConnection.Connected then
			mouseButton1UpConnection:Disconnect()
		end

		SpotlightStore.remove(name)
	end)

	SpotlightStore.add(name, frame)

	return frame
end