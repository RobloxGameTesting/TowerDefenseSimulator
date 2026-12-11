local luaupolyfill = require(script.Parent.Parent:WaitForChild("luau-polyfill"))
local array = luaupolyfill.Array

local CleanupSemantic = require(script.Parent:WaitForChild("CleanupSemantic"))
local DIFF_DELETE = CleanupSemantic.DIFF_DELETE
local DIFF_EQUAL = CleanupSemantic.DIFF_EQUAL
local DIFF_INSERT = CleanupSemantic.DIFF_INSERT
local Diff = CleanupSemantic.Diff

require(script.Parent:WaitForChild("types"))

local function concatenateRelevantDiffs(op: number, line, changeColor)
	return array.reduce(line, function(p: string, list)
		if list[1] == DIFF_EQUAL then
			return p .. list[2]
		end

		if list[1] == op and #list[2] ~= 0 then
			return p .. changeColor(list[2])
		end

		return p .. ""
	end, "")
end

local class = {}
class.__index = class
function class.new(op: number, changeColor)
	local self = setmetatable({}, class)
	self.op = op
	self.line = {}
	self.lines = {}
	self.changeColor = changeColor

	return self
end

function class:pushSubstring(p: string)
	self:pushDiff(Diff.new(self.op, p))
end

function class:pushLine()
	local lines = self.lines
	local v

	if #self.line == 1 then
		if self.line[1][1] == self.op then
			v = self.line[1]
		else
			v = Diff.new(self.op, self.line[1][2])
		end
	else
		v = Diff.new(self.op, concatenateRelevantDiffs(self.op, self.line, self.changeColor))
	end

	table.insert(lines, v)

	self.line = {}
end

function class:isLineEmpty(): boolean
	return #self.line == 0
end

function class:pushDiff(p)
	table.insert(self.line, p)
end

function class:align(list)
	local item = list[2]

	if not item:match("\n") then
		self:pushDiff(list)

		return
	end

	local parts = item:split("\n")

	local v = #parts

	for i, part in ipairs(parts) do
		if i < v then
			self:pushSubstring(part)
			self:pushLine()
		elseif #part ~= 0 then
			self:pushSubstring(part)
		end
	end
end

function class:moveLinesTo(lines)
	if not self:isLineEmpty() then
		self:pushLine()
	end

	for _, line in ipairs(self.lines) do
		table.insert(lines, line)
	end

	self.lines = {}
end

local class2 = {}
class2.__index = class2
function class2.new(deleteBuffer, insertBuffer)
	local v = { ["deleteBuffer"] = deleteBuffer, insertBuffer = insertBuffer, lines = {} }
	setmetatable(v, class2)
	return v
end

function class2:pushDiffCommonLine(p)
	table.insert(self.lines, p)
end

function class2:pushDiffChangeLines(list)
	local v = #list[2] == 0

	if not v or self.deleteBuffer:isLineEmpty() then
		self.deleteBuffer:pushDiff(list)
	end

	if not v or self.insertBuffer:isLineEmpty() then
		self.insertBuffer:pushDiff(list)
	end
end

function class2:flushChangeLines()
	self.deleteBuffer:moveLinesTo(self.lines)
	self.insertBuffer:moveLinesTo(self.lines)
end

function class2:align(list)
	local item = list[1]
	local item2 = list[2]

	if not item2:match("\n") then
		self:pushDiffChangeLines(list)

		return
	end

	local parts = item2:split("\n")

	local v = #parts

	for i, part in ipairs(parts) do
		if i == 1 then
			local v2 = Diff.new(item, part)

			if self.deleteBuffer:isLineEmpty() and self.insertBuffer:isLineEmpty() then
				self:flushChangeLines()
				self:pushDiffCommonLine(v2)
			else
				self:pushDiffChangeLines(v2)
				self:flushChangeLines()
			end
		elseif i < v then
			self:pushDiffCommonLine(Diff.new(item, part))
		elseif #part ~= 0 then
			self:pushDiffChangeLines(Diff.new(item, part))
		end
	end
end

function class2:getLines()
	self:flushChangeLines()
	return self.lines
end

return function(list, p)
	local v = class.new(DIFF_DELETE, p)
	local v2 = class.new(DIFF_INSERT, p)

	local v3 = class2.new(v, v2)

	for _, item in ipairs(list) do
		local v4 = item[1]

		if v4 == DIFF_DELETE then
			v:align(item)
		elseif v4 == DIFF_INSERT then
			v2:align(item)
		else
			v3:align(item)
		end
	end

	return v3:getLines()
end