local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cache = require(ReplicatedStorage.Client.Modules.Cache)
local Quill = require(ReplicatedStorage.Packages.Quill)
local StoryModeClient = require(ReplicatedStorage.Client.Modules.StoryModeClient)

local LobbyNPCs = ReplicatedStorage.Shared.Data:WaitForChild("LobbyNPCs")
local cache = Cache("StoryMode")

local v = nil

local function IsMissionCompleted(chapter: number, mission: number): boolean -- 1 equivalent call inferred from this helper
	local chapter2 = v.Chapters[chapter]
	return chapter2 ~= nil and chapter2.Missions[mission] ~= nil
end

local function HookNPC(model)
	if not model:IsA("Model") then
		return
	end

	local npcDefinition = model:GetAttribute("NPCDefinition") or model.Name
	local child = LobbyNPCs:WaitForChild(npcDefinition)
	local module = child and require(child)

	if not module then
		return
	end

	Quill.registerNPC({
		id = module.Id,
		model = model,
		dialog = function()
			for _, dialogue in module.Dialogues do
				local afterMission = dialogue.AfterMission

				if not afterMission or IsMissionCompleted(afterMission.Chapter, afterMission.Mission) then -- inferred equivalent call
					return dialogue.Dialog
				end
			end

			error(`NPC definition "{module.Id}" has no fallback dialogue`)
		end,
		lookBones = module.LookBones,
		isWatchingPlayer = module.IsWatchingPlayer,
		blipSpeaker = module.BlipSpeaker,
		promptAction = module.PromptAction,
		promptObject = module.PromptObject
	})
end

local QuestNPCController = {
	Start = function(_)
		v = StoryModeClient.getProgress()
		cache:Update(v)
		cache.Updated:Connect(function(p)
			v = p
		end)

		for _, v2 in CollectionService:GetTagged("QuestNPC") do
			HookNPC(v2)
		end

		CollectionService:GetInstanceAddedSignal("QuestNPC"):Connect(HookNPC)
	end
}

task.spawn(QuestNPCController.Start, QuestNPCController)
return QuestNPCController