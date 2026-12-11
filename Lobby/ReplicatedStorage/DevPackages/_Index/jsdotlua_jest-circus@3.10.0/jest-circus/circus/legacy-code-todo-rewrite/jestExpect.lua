local JestExpect = {}

require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-types"))

local expect = require(script.Parent.Parent.Parent.Parent:WaitForChild("expect"))
local jestsnapshot = require(script.Parent.Parent.Parent.Parent:WaitForChild("jest-snapshot"))
local addSerializer = jestsnapshot.addSerializer

local toMatchSnapshot = jestsnapshot.toMatchSnapshot

local toThrowErrorMatchingSnapshot = jestsnapshot.toThrowErrorMatchingSnapshot

function JestExpect.default(p)
	expect.setState({ expand = p.expand })
	expect.extend({
		toMatchSnapshot = toMatchSnapshot,
		toThrowErrorMatchingSnapshot = toThrowErrorMatchingSnapshot
	})

	expect.addSnapshotSerializer = addSerializer
	return expect
end

return JestExpect