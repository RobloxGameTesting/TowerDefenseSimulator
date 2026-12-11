return function()
	local copy = require(script.Parent.copy)

	it("should copy a set", function()
		local v = { hello = true }

		local v2 = copy(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.equal(true)
	end)
end