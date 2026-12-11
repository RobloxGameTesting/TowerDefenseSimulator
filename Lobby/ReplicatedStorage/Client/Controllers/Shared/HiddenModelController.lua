local CollectionService = game:GetService("CollectionService")

local function onHiddenModelAdded(p) -- 1 equivalent call inferred from this helper
	task.delay(0.2, function()
		if p.Parent == nil then
			return
		end

		p.Parent = workspace
	end)
end

local HiddenModelController = {
	init = function()
		CollectionService:GetInstanceAddedSignal("HiddenModel"):Connect(onHiddenModelAdded)

		for _, v in CollectionService:GetTagged("HiddenModel") do
			onHiddenModelAdded(v) -- inferred equivalent call
		end
	end
}

task.spawn(HiddenModelController.init)
return HiddenModelController