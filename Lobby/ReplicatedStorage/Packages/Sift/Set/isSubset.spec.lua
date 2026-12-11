return function()
	local isSubset = require(script.Parent.isSubset)

	it("should check if a set is a subset of another set", function()
		local v = { hello = true, world = true }
		local v2 = { hello = true }

		expect(isSubset(v2, v)).to.equal(true)
		expect(isSubset(v, v2)).to.equal(false)
	end)
end