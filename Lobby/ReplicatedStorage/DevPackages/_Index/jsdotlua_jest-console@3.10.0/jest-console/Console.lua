local helpers = require(script.Parent:WaitForChild("helpers"))
local format = helpers.format

require(script.Parent.Parent:WaitForChild("jest-roblox-shared"))

local class = {}
class.__index = class

function class.new(stdout, stderr, options)
	local object = setmetatable({}, class)
	local v = options or {}

	if typeof(stdout.write) == "function" then
		v.stdout = stdout
		v.stderr = stderr
	end

	if v.stderr == nil then
		v.stderr = v.stdout
	end

	if v.stdout == nil or typeof(v.stdout.write) ~= "function" then
		error("stdout must have a write method")
	end

	if v.stderr == nil or typeof(v.stderr.write) ~= "function" then
		error("stderr must have a write method")
	end

	object._stdout = v.stdout
	object._stderr = v.stderr

	return object
end

function class:_write(p: string, p2: string)
	local v = if p == "stdout" then self._stdout else self._stderr
	v:write(p2)
end

function class:log(...)
	self:_write("stdout", format(...))
end

function class:error(...)
	self:_write("stderr", format(...))
end

return { default = class }