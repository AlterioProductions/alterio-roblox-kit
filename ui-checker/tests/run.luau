-- AlterioProductions. See LICENSE: do not share or sell.
-- Rule tests. `lune run tests/run` (no Roblox needed).
local Rules = require("../src/rules")

local function rect(x, y, w, h)
	return { x0 = x, y0 = y, x1 = x + w, y1 = y + h }
end

local SCREEN = rect(0, 0, 800, 600)

local function node(name, parent, box, extra)
	local n = {
		path = if parent then `{parent.path}.{name}` else name,
		parent = parent,
		rect = box,
		screen = SCREEN,
		drawn = false,
		button = false,
		clips = false,
	}
	for key, value in extra or {} do
		n[key] = value
	end
	return n
end

local function text(name, parent, box, glyphs, extra)
	local n = node(name, parent, box, extra)
	n.text = name
	n.textRect = glyphs
	if n.textFits == nil then
		n.textFits = true
	end
	n.innerWidth, n.innerHeight = box.x1 - box.x0, box.y1 - box.y0
	return n
end

local gui = node("Gui", nil, SCREEN)
local card = node("Card", gui, rect(100, 100, 200, 100), { drawn = true })

local function found(nodes, options)
	local out = {}
	for _, issue in Rules.check(nodes, options) do
		table.insert(out, `{issue.rule}:{issue.path}`)
	end
	return table.concat(out, " ")
end

local failed, total = 0, 0
local function test(name, got, expected)
	total += 1
	if got ~= expected then
		failed += 1
		print(`FAIL {name}\n  expected: "{expected}"\n  got:      "{got}"`)
	end
end

local fine = text("Fine", card, rect(110, 110, 100, 30), rect(130, 115, 60, 20))
test("a clean card has no issues", found({ card, fine }), "")

local cut = text("Cut", card, rect(110, 110, 100, 30), rect(130, 115, 60, 20), { textFits = false })
test("truncated text", found({ card, cut }), "truncated:Gui.Card.Cut")

local big = text("Big", card, rect(110, 110, 50, 20), rect(105, 110, 60, 20))
test("text bigger than its box", found({ card, big }), "overflow:Gui.Card.Big")

local grown = text("Grown", card, rect(110, 110, 50, 20), rect(105, 110, 60, 20), { autoSize = true })
test("auto-sized text is not overflow", found({ card, grown }), "")

local out = node("Out", card, rect(280, 110, 50, 20), { drawn = true })
test("box sticking out of its card", found({ card, out }), "spill:Gui.Card.Out")

local hair = node("Hair", card, rect(251, 110, 50, 20), { drawn = true })
test("1px is within tolerance", found({ card, hair }), "")
test("tolerance 0 reports it", found({ card, hair }, { tolerance = 0 }), "spill:Gui.Card.Hair")

local list = node("List", card, rect(100, 100, 200, 100), { clips = true })
local scrolled = node("Row", list, rect(110, 400, 100, 30), { drawn = true })
test("scrolled-away content is not spill or offscreen", found({ card, list, scrolled }), "")

local backdrop = node("Backdrop", gui, rect(0, 0, 800, 600), { drawn = true })
local edge = node("Edge", backdrop, rect(780, 10, 60, 30), { drawn = true })
test("a backdrop is not a card, so this is offscreen", found({ backdrop, edge }), "offscreen:Gui.Backdrop.Edge")

local hidden = node("Frame", gui, rect(900, 10, 60, 30))
test("an invisible holder off screen is fine", found({ hidden }), "")

local a = node("A", gui, rect(400, 400, 100, 40), { drawn = true, button = true })
local b = node("B", gui, rect(480, 400, 100, 40), { drawn = true, button = true })
test("overlapping buttons", found({ a, b }), "overlap:Gui.A")

local pad = node("Pad", gui, rect(390, 390, 200, 60), { button = true })
test("a button holding another is fine", found({ pad, a }), "")

local badge = node("Badge", card, rect(285, 90, 30, 30), { drawn = true, ignore = { spill = true } })
test("an ignored rule is skipped", found({ card, badge }), "")

test("a disabled rule is skipped", found({ card, out }, { disable = { "spill" } }), "")

local ok = pcall(Rules.check, {}, { disable = { "nope" } })
test("unknown rule names are an error", tostring(ok), "false")

test("format", Rules.format({ { rule = "spill", path = "A.B", message = "m" } }), "UiCheck: 1 issue(s)\n  [spill] A.B: m")

print(`{total - failed}/{total} passed`)
if failed > 0 then
	error(`{failed} test(s) failed`)
end
