local BlockArea = require(script.Parent.Parent.BlockArea)
local SpeedBoost = {}

function SpeedBoost.init(p)
	for _, child in p.Environment.Blocks:GetChildren() do
		local v = tonumber(child.Name:match("%d+"))

		if not child:GetAttribute("Active") then
			BlockArea.deactivate(p, v)
		end

		child:GetAttributeChangedSignal("Active"):Connect(function()
			if child:GetAttribute("Active") then
				BlockArea.activate(p, v)
			else
				BlockArea.deactivate(p, v)
			end
		end)
	end
end

function SpeedBoost.run(_) end

function SpeedBoost.cleanup(_) end

return SpeedBoost