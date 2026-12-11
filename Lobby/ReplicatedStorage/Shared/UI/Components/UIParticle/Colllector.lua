local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local v = Signal.new()

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if workspace.CurrentCamera then
		v:Fire(workspace.CurrentCamera)
	end
end)

local function recomputeCollector(parent, frame)
	local currentCamera = workspace.CurrentCamera

	if not (currentCamera and frame.Parent) then
		return
	end

	local viewportSize = currentCamera.ViewportSize
	local v2 = -parent.AbsolutePosition
	local udim = UDim2.fromOffset(v2.X, v2.Y)
	local udim2 = UDim2.fromOffset(viewportSize.X, viewportSize.Y)

	if frame.Position ~= udim then
		frame.Position = udim
	end

	if frame.Size ~= udim2 then
		frame.Size = udim2
	end
end

local function createCollector(p)
	local parent = p.Parent

	if not parent:IsA("LayerCollector") then
		assert(not parent.AutomaticSize ~= Enum.AutomaticSize.None, "hook must have AutomaticSize set to None")
	end

	local v2 = Maid.new()
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0, 0)
	frame.BackgroundTransparency = 1
	frame.ZIndex = parent.ZIndex
	local flag = false

	local function queueRecompute() -- 3 equivalent calls inferred from this helper
		if flag then
			return
		end

		flag = true
		task.defer(function()
			flag = false
			recomputeCollector(parent, frame)
		end)
	end

	v2:Mark(v:Connect(function()
		queueRecompute() -- inferred equivalent call
	end))

	v2:Mark(parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		queueRecompute() -- inferred equivalent call
	end))

	v2:Mark(parent:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
		queueRecompute() -- inferred equivalent call
	end))

	v2:Mark(parent.AncestryChanged:Connect(function(_, parent2)
		if not parent2 then
			v2:Sweep()
			frame:Destroy()
		end
	end))

	recomputeCollector(parent, frame)

	frame.Parent = parent
	return frame
end

return createCollector