local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

require(script.Types)

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local Events = {}
Events.Started = Signal.new()
Events.Active = {}
Events.All = {}

local function isActive(module): boolean -- 1 equivalent call inferred from this helper
	RunService:IsStudio()

	return module.starts.UnixTimestamp < workspace:GetServerTimeNow()
end

local function runWithErrorHandler(p: string, countdown, ...)
	local success, result = xpcall(function(...)
		countdown(...)
	end, debug.traceback, ...)

	if not success then
		local v = string.split(result, "\n")[1]
		local v2 = string.find(v, ": ")

		local v3 = not v2 and "" or v:sub(v2 + 1)

		warn(`Error occured while calling {p} callback:{v3}\n{result}`)
	end
end

local function start(p, flag: boolean?)
	if not flag and p.started then
		p.started()
	end

	if p.running then
		p.running()
	end
end

local v = false
function Events.init()
	assert(not v, "Events has already been init")
	v = true

	local isClient = RunService:IsClient()
	local v2 = {}

	for _, moduleScript in script.Templates:GetChildren() do
		local module = require(moduleScript)
		local v3 = module.clientOnly == false

		assert(not Events.All[module.name], `Found duplicate event with name "{module.name}"`)

		Events.All[module.name] = module

		if isActive(module) then -- inferred equivalent call
			Events.Active[module.name] = true

			if isClient or v3 then
				task.spawn(start, module, true)
			end
		else
			v2[module.name] = true

			if module.inactive then
				task.spawn(module.inactive)
			end
		end
	end

	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
		local serverTimeNow = workspace:GetServerTimeNow()
		local v3 = false

		for k in v2 do
			local v4 = Events.All[k]
			local v5 = v4.clientOnly == false
			local v6 = math.max(0, v4.starts.UnixTimestamp - serverTimeNow)
			v3 = true

			if v6 > 0 then
				if isClient and v4.countdown then
					runWithErrorHandler(`{k}.countdown`, v4.countdown, v6, dt)
				end
			else
				v2[k] = nil

				Events.Active[v4.name] = true
				Events.Started:Fire(v4.name)

				if isClient or v5 then
					task.spawn(start, v4)
				end
			end
		end

		if not v3 then
			heartbeatConnection:Disconnect()
		end
	end)
end

function Events.getAll()
	return Events.All
end

function Events.getActive()
	return Events.Active
end

function Events.getEvent(p: string)
	return Events.All[p]
end

function Events.isActive(p: string): boolean
	return Events.Active[p] ~= nil
end

Events.init()
return Events