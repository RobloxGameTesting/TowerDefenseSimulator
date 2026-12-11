local GlobalModifierReplicator = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local GlobalModifier = require(ReplicatedStorage.Shared.Modules.GlobalModifier)
local GlobalModifierTypes = require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)

local content = Content("GlobalModifiers")

local v = {}

function GlobalModifierReplicator.getOrMakeModifier(childName: string, flag: boolean?)
	local v2 = v[childName]
	local v3

	if v2 then
		v3 = false
	else
		local moduleScript = content:FindFirstChild(childName)
		assert(moduleScript and moduleScript:IsA("ModuleScript"), `Global modifier {childName} not found`)

		local module = require(moduleScript)
		assert(GlobalModifierTypes.check(module))

		v2 = GlobalModifier.new(module, flag or false)
		v[childName] = v2

		GameState.GlobalModifiers[childName] = v2
		v3 = true
	end

	return v2, v3
end

function GlobalModifierReplicator.setModifierEnabled(p: string, flag: boolean?)
	local v2 = flag == nil or flag

	local modifier = GlobalModifierReplicator.getOrMakeModifier(p)
	modifier:setEnabled(v2)

	return modifier
end

local function onStateChanged()
	for k, v2 in GameState.Replicator:Get("GlobalModifiersEnabled") or {} do
		GlobalModifierReplicator.setModifierEnabled(k, v2)
	end
end

onStateChanged()

GameState.Replicator:GetStateChangedSignal("GlobalModifiersEnabled"):Connect(onStateChanged)

return GlobalModifierReplicator