local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AttributeSerializer = require(ReplicatedStorage.Shared.Modules.AttributeSerializer)

local SessionAudioPayload = {}
SessionAudioPayload.STATE_NAME = "SessionAudio"

function SessionAudioPayload.empty(version: number, complete: boolean)
	return {
		Version = version,
		Complete = complete,
		Priority = {},
		Rest = {},
		Voices = {}
	}
end

function SessionAudioPayload.withoutVoices(p, items)
	local voiceSet = {}

	for _, voice in p.Voices do
		voiceSet[voice] = true
	end

	local result = {}

	for _, item in items do
		if not voiceSet[item] then
			table.insert(result, item)
		end
	end

	return result
end

local function readIds(items)
	local ids = {}

	if type(items) ~= "table" then
		return ids
	end

	for _, item in items do
		if type(item) == "string" then
			table.insert(ids, item)
		end
	end

	return ids
end

function SessionAudioPayload.sanitize(data)
	if type(data) == "table" then
		return {
			Version = type(data.Version) ~= "number" and 0 or data.Version,
			Complete = data.Complete == true,
			Priority = readIds(data.Priority),
			Rest = readIds(data.Rest),
			Voices = readIds(data.Voices)
		}
	end

	return nil
end

function SessionAudioPayload.read(instance)
	local attribute = instance:GetAttribute(SessionAudioPayload.STATE_NAME)

	if attribute == nil then
		return nil
	end

	local success, result = pcall(AttributeSerializer.Deserialize, attribute)

	if success then
		return (SessionAudioPayload.sanitize(result))
	end

	return nil
end

function SessionAudioPayload.getReplicatorFolder(p: number)
	if p <= 0 then
		return nil
	end

	local v = os.clock() + p
	local stateReplicators = ReplicatedStorage:WaitForChild("StateReplicators", p)
	local v2 = v - os.clock()

	if stateReplicators and not (v2 <= 0) then
		return stateReplicators:WaitForChild("GameStateReplicator", v2)
	end

	return nil
end

function SessionAudioPayload.waitForPayload(p: number, p2: number?)
	local replicatorFolder = SessionAudioPayload.getReplicatorFolder(p - os.clock())

	if not replicatorFolder then
		return nil
	end

	while true do
		local v = SessionAudioPayload.read(replicatorFolder)

		if v and (p2 == nil or p2 < v.Version) then
			return v
		end

		if p <= os.clock() then
			return nil
		end

		task.wait(0.1)
	end
end

return SessionAudioPayload