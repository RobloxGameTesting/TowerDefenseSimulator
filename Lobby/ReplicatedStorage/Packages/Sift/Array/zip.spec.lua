return function()
	local zip = require(script.Parent.zip)

	it("should zip together two arrays", function()
		local v = zip({ 1, 2, 3 }, { "a", "b", "c" })

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)

		expect(v[1]).to.be.a("table")
		expect(v[1][1]).to.equal(1)
		expect(v[1][2]).to.equal("a")

		expect(v[2]).to.be.a("table")
		expect(v[2][1]).to.equal(2)
		expect(v[2][2]).to.equal("b")

		expect(v[3]).to.be.a("table")
		expect(v[3][1]).to.equal(3)
		expect(v[3][2]).to.equal("c")
	end)

	it("should not modify the original arrays", function()
		local v = { 1, 2, 3 }
		local v2 = { "a", "b", "c" }

		zip(v, v2)

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)

		expect(v2).to.be.a("table")
		expect(#v2).to.equal(3)

		expect(v2[1]).to.equal("a")
		expect(v2[2]).to.equal("b")
		expect(v2[3]).to.equal("c")
	end)
end