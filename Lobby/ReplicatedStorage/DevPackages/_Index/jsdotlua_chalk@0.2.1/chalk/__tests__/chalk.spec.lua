return function()
	local module = require("../init")

	local function ansi16(p) -- 41 equivalent calls inferred from this helper
		return string.format("%c[%dm", 27, p)
	end

	local function ansi256(p) -- 9 equivalent calls inferred from this helper
		return string.format("%c[%d;5;%dm", 27, 38, p)
	end

	local function bgAnsi256(p) -- 3 equivalent calls inferred from this helper
		return string.format("%c[%d;5;%dm", 27, 48, p)
	end

	it("don't add any styling when called as the base function", function()
		expect(module("foo")).to.equal("foo")
	end)

	it("calls tostring on input", function()
		expect(module(123)).to.equal("123")
	end)

	it("styles string", function()
		expect(module.underline("foo")).to.equal(string.format("%sfoo%s", ansi16(4), ansi16(24))) -- inferred equivalent call
		expect(module.red("foo")).to.equal(string.format("%sfoo%s", ansi16(31), ansi16(39))) -- inferred equivalent call
		expect(module.bgRed("foo")).to.equal(string.format("%sfoo%s", ansi16(41), ansi16(49))) -- inferred equivalent call
	end)

	it("supports applying multiple styles at once", function()
		expect(module.red(module.bgGreen(module.underline("foo")))).to.equal(string.format(
			"%s%s%sfoo%s%s%s",
			ansi16(31), -- inferred equivalent call
			ansi16(42), -- inferred equivalent call
			ansi16(4), -- inferred equivalent call
			ansi16(24), -- inferred equivalent call
			ansi16(49), -- inferred equivalent call
			ansi16(39)
		))

		expect(module.underline(module.red(module.bgGreen("foo")))).to.equal(string.format(
			"%s%s%sfoo%s%s%s",
			ansi16(4), -- inferred equivalent call
			ansi16(31), -- inferred equivalent call
			ansi16(42), -- inferred equivalent call
			ansi16(49), -- inferred equivalent call
			ansi16(39), -- inferred equivalent call
			ansi16(24)
		))
	end)

	it("supports nesting styles of different types", function()
		expect(module.red("r" .. module.bold("b") .. "r")).to.equal(string.format(
			"%sr%sb%sr%s",
			ansi16(31), -- inferred equivalent call
			ansi16(1), -- inferred equivalent call
			ansi16(22), -- inferred equivalent call
			ansi16(39)
		))
	end)

	it("reset all styles with .reset()", function()
		expect(module.reset(module.red(module.bgGreen(module.underline("foo"))))).to.equal(string.format(
			"%s%s%s%sfoo%s%s%s%s",
			ansi16(0), -- inferred equivalent call
			ansi16(31), -- inferred equivalent call
			ansi16(42), -- inferred equivalent call
			ansi16(4), -- inferred equivalent call
			ansi16(24), -- inferred equivalent call
			ansi16(49), -- inferred equivalent call
			ansi16(39), -- inferred equivalent call
			ansi16(0)
		))
	end)

	it("supports composing multiple styles", function()
		local v = module.red .. module.bold
		expect(v("foo")).to.equal(string.format("%s%sfoo%s%s", ansi16(31), ansi16(1), ansi16(22), ansi16(39))) -- inferred equivalent call
	end)

	it("reopens tags when encounters closing tag", function()
		local v = module.red("FIRST ") .. " SECOND"
		expect(module.red(v)).to.equal(string.format(
			"%s%sFIRST %s%s SECOND%s",
			ansi16(31), -- inferred equivalent call
			ansi16(31), -- inferred equivalent call
			ansi16(39), -- inferred equivalent call
			ansi16(31), -- inferred equivalent call
			ansi16(39)
		))
	end)

	it("reopens tags when encounters closing tag - works with unicode chars", function()
		local v = module.red("● FIRST ") .. " ● SECOND"
		expect(module.red(v)).to.equal(string.format(
			"%s%s● FIRST %s%s ● SECOND%s",
			ansi16(31), -- inferred equivalent call
			ansi16(31), -- inferred equivalent call
			ansi16(39), -- inferred equivalent call
			ansi16(31), -- inferred equivalent call
			ansi16(39)
		))
	end)

	describe("aliases for gray", function()
		local gray = module.gray("foo")
		local bgGray = module.bgGray("foo")

		it("grey", function()
			expect(module.grey("foo")).to.equal(gray)
		end)

		it("blackBright", function()
			expect(module.blackBright("foo")).to.equal(gray)
		end)

		it("bgGrey", function()
			expect(module.bgGrey("foo")).to.equal(bgGray)
		end)

		it("bgBlackBright", function()
			expect(module.bgBlackBright("foo")).to.equal(bgGray)
		end)
	end)

	it("don't output escape codes if the input is empty", function()
		expect(module.red()).to.equal("")
		expect(module.red("")).to.equal("")
		expect(module.red(module.blue(module.black()))).to.equal("")
		expect(module.red(module.blue(module.black("")))).to.equal("")
	end)

	it("don't output escape codes if level is 0", function()
		module.level = 0
		expect(module.red("red")).to.equal("red")
		module.level = 2
	end)

	it("should work across line breaks", function()
		expect(module.red("hello\nworld")).to.equal(string.format(
			"%shello%s\n%sworld%s",
			ansi16(31), -- inferred equivalent call
			ansi16(39), -- inferred equivalent call
			ansi16(31), -- inferred equivalent call
			ansi16(39)
		))
	end)

	describe(".ansi()", function()
		it(".ansi()", function()
			expect(module.ansi(31)("foo")).to.equal(module.red("foo"))
		end)

		it(".bgAnsi()", function()
			expect(module.bgAnsi(41)("foo")).to.equal(module.bgRed("foo"))
		end)

		it(".ansi() doesn't output escape codes for invalid inputs", function()
			expect(module.ansi(999)("foo")).to.equal("foo")
		end)

		it(".bgAnsi() doesn't output escape codes for invalid inputs", function()
			expect(module.bgAnsi(999)("foo")).to.equal("foo")
		end)
	end)

	describe(".ansi256()", function()
		it(".ansi256()", function()
			expect(module.ansi256(196)("foo")).to.equal(string.format("%sfoo%s", ansi256(196), ansi16(39))) -- inferred equivalent call
		end)

		it(".bgAnsi256()", function()
			expect(module.bgAnsi256(196)("foo")).to.equal(string.format("%sfoo%s", bgAnsi256(196), ansi16(49))) -- inferred equivalent call
		end)

		it(".ansi256() doesn't output escape codes for invalid inputs", function()
			expect(module.ansi256(999)("foo")).to.equal("foo")
		end)

		it(".bgAnsi256() doesn't output escape codes for invalid inputs", function()
			expect(module.bgAnsi256(999)("foo")).to.equal("foo")
		end)
	end)

	describe(".rgb()", function()
		it(".rgb()", function()
			expect(module.rgb(255, 0, 0)("foo")).to.equal(string.format("%sfoo%s", ansi256(196), ansi16(39))) -- inferred equivalent call
		end)

		it(".bgRgb()", function()
			expect(module.bgRgb(255, 0, 0)("foo")).to.equal(string.format("%sfoo%s", bgAnsi256(196), ansi16(49))) -- inferred equivalent call
		end)

		it("composes with modifiers", function()
			local v = module.rgb(255, 0, 0) .. module.bold
			expect(v("foo")).to.equal(string.format("%s%sfoo%s%s", ansi256(196), ansi16(1), ansi16(22), ansi16(39))) -- inferred equivalent call
		end)

		it("clamps to 16", function()
			expect(module.rgb(0, 0, 0)("foo")).to.equal(string.format("%sfoo%s", ansi256(16), ansi16(39))) -- inferred equivalent call
		end)

		it("clamps to 231", function()
			expect(module.rgb(255, 255, 255)("foo")).to.equal(string.format("%sfoo%s", ansi256(231), ansi16(39))) -- inferred equivalent call
		end)

		it(".rgb() doesn't output escape codes for invalid inputs", function()
			expect(module.rgb(false)("foo")).to.equal("foo")
			expect(module.rgb(999, 999, 999)("foo")).to.equal("foo")
		end)

		it(".bgRgb() doesn't output escape codes for invalid inputs", function()
			expect(module.bgRgb(false)("foo")).to.equal("foo")
			expect(module.bgRgb(999, 999, 999)("foo")).to.equal("foo")
		end)
	end)

	describe(".hex()", function()
		it(".hex()", function()
			expect(module.hex("#ff0000")("foo")).to.equal(string.format("%sfoo%s", ansi256(196), ansi16(39))) -- inferred equivalent call
		end)

		it(".bgHex()", function()
			expect(module.bgHex("#ff0000")("foo")).to.equal(string.format("%sfoo%s", bgAnsi256(196), ansi16(49))) -- inferred equivalent call
		end)

		it("composes with modifiers", function()
			local v = module.hex("#ff0000") .. module.bold
			expect(v("foo")).to.equal(string.format("%s%sfoo%s%s", ansi256(196), ansi16(1), ansi16(22), ansi16(39))) -- inferred equivalent call
		end)

		it("clamps to 16", function()
			expect(module.hex("#000000")("foo")).to.equal(string.format("%sfoo%s", ansi256(16), ansi16(39))) -- inferred equivalent call
		end)

		it("clamps to 231", function()
			expect(module.hex("#FFFFFF")("foo")).to.equal(string.format("%sfoo%s", ansi256(231), ansi16(39))) -- inferred equivalent call
		end)

		it(".hex() doesn't output escape codes for invalid inputs", function()
			expect(module.hex(false)("foo")).to.equal("foo")
			expect(module.hex("#XXX")("foo")).to.equal("foo")
			expect(module.hex("#FFFFFFF")("foo")).to.equal("foo")
		end)

		it(".bgHex() doesn't output escape codes for invalid inputs", function()
			expect(module.bgHex(false)("foo")).to.equal("foo")
			expect(module.bgHex("#XXX")("foo")).to.equal("foo")
			expect(module.bgHex("#FFFFFFF")("foo")).to.equal("foo")
		end)
	end)
end