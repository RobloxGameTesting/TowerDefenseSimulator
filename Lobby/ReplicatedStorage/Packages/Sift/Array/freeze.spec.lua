return function()
	local freeze = require(script.Parent.freeze)

	it("should return a read-only copy of the given array", function()
		local v = { 1, 2, 3 }

		local v2 = freeze(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)
		expect(#v2).to.equal(3)

		expect(v2[1]).to.equal(1)
		expect(v2[2]).to.equal(2)
		expect(v2[3]).to.equal(3)

		expect(function()
			v2[1] = 4
		end).to.throw()
	end)

	it("should not freeze nested arrays", function()
		local v = {
			1,
			2,
			{ 3, 4 }
		}

		local v2 = freeze(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)
		expect(#v2).to.equal(3)

		expect(v2[1]).to.equal(1)
		expect(v2[2]).to.equal(2)
		expect(v2[3]).to.be.a("table")
		expect(v2[3]).to.equal(v[3])
		expect(#v2[3]).to.equal(2)

		expect(v2[3][1]).to.equal(3)
		expect(v2[3][2]).to.equal(4)

		expect(function()
			v2[1] = 4
		end).to.throw()

		expect(function()
			v2[3][1] = 5
		end).never.to.throw()
	end)
end