return function()
	local create = require(script.Parent.create)

	it("should return an array of the given length, filled with the given value", function()
		local v = create(3, "Hello")

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)

		expect(v[1]).to.equal("Hello")
		expect(v[2]).to.equal("Hello")
		expect(v[3]).to.equal("Hello")
	end)
end