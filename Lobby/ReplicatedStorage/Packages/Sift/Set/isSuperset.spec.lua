return function()
	local isSuperset = require(script.Parent.isSuperset)

	it("should check if a set is a superset of another set", function()
		local v = { hello = true, world = true }
		local v2 = { hello = true }

		expect(isSuperset(v, v2)).to.equal(true)
		expect(isSuperset(v2, v)).to.equal(false)
	end)
end