local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local v = Maid.new()

local function update()
	if not workspace:GetAttribute("NyanCats") then
		v:Sweep()
		return
	end

	local NyanCats = require(script.NyanCats)
	v:Mark(NyanCats.create())
end

workspace:GetAttributeChangedSignal("NyanCats"):Connect(update)
task.spawn(update)

return {}