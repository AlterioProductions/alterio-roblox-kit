--!strict
-- AlterioProductions. See LICENSE: do not share or sell.
-- The layout rules. Pure Luau with no Roblox APIs, so they can be tested outside Studio.
-- They read plain "node" tables; init.luau builds those from a live GUI.

export type Rect = { x0: number, y0: number, x1: number, y1: number }

export type Node = {
	path: string,
	parent: Node?,
	rect: Rect,
	screen: Rect, -- the area the node's ScreenGui can draw in
	drawn: boolean, -- shows a background, image or border
	button: boolean,
	clips: boolean, -- cuts off its descendants (ClipsDescendants or ScrollingFrame)
	ignore: { [string]: boolean }?, -- rule names to skip for this node; ["*"] skips all

	-- text nodes only
	text: string?,
	textRect: Rect?, -- where the glyphs really are
	textFits: boolean?,
	innerWidth: number?, -- the box minus UIPadding
	innerHeight: number?,
	autoSize: boolean?,
}

export type Issue = { rule: string, path: string, message: string }

export type Options = {
	tolerance: number?, -- pixels of slack before a rule fires (default 2)
	disable: { string }?, -- rule names to turn off
}

local Rules = {}

Rules.NAMES = { "truncated", "overflow", "spill", "offscreen", "overlap" }

local function width(r: Rect): number
	return r.x1 - r.x0
end

local function height(r: Rect): number
	return r.y1 - r.y0
end

-- how far `inner` sticks out of `outer` (0 or less when it is inside)
local function excess(inner: Rect, outer: Rect): number
	return math.max(outer.x0 - inner.x0, outer.y0 - inner.y0, inner.x1 - outer.x1, inner.y1 - outer.y1)
end

-- the depth of the intersection on its shallower axis (0 or less when they do not meet)
local function overlapDepth(a: Rect, b: Rect): number
	return math.min(math.min(a.x1, b.x1) - math.max(a.x0, b.x0), math.min(a.y1, b.y1) - math.max(a.y0, b.y0))
end

-- what the eye sees: the glyphs for a bare text, the frame otherwise
local function visibleRect(n: Node): Rect?
	if n.drawn then
		return n.rect
	end
	if n.text and n.textRect then
		return n.textRect
	end
	if n.button then
		return n.rect
	end
	return nil
end

local function insideClip(n: Node): boolean
	local p = n.parent
	while p do
		if p.clips then
			return true
		end
		p = p.parent
	end
	return false
end

-- the nearest drawn ancestor this node sits on. nil when there is none, or when something in
-- between clips (scrolled or cut content is not spilling).
local function cardOf(n: Node): Node?
	local p = n.parent
	while p do
		if p.clips then
			return nil
		end
		if p.drawn then
			-- a full-screen backdrop is not a card
			if width(p.rect) >= width(p.screen) * 0.95 and height(p.rect) >= height(p.screen) * 0.9 then
				return nil
			end
			return p
		end
		p = p.parent
	end
	return nil
end

local function shortName(path: string): string
	return string.match(path, "[^%.]+$") or path
end

function Rules.check(nodes: { Node }, options: Options?): { Issue }
	local tolerance = (options and options.tolerance) or 2
	local off: { [string]: boolean } = {}
	for _, name in (options and options.disable) or {} do
		if not table.find(Rules.NAMES, name) then
			error(`unknown rule "{name}"`, 2)
		end
		off[name] = true
	end

	local issues: { Issue } = {}
	local function wants(n: Node, rule: string): boolean
		local skip = n.ignore
		return not off[rule] and not (skip and (skip["*"] or skip[rule]))
	end
	local function add(n: Node, rule: string, message: string)
		table.insert(issues, { rule = rule, path = n.path, message = message })
	end

	for _, n in nodes do
		local textReported = false
		if n.text then
			if n.textFits == false and wants(n, "truncated") then
				add(n, "truncated", "text is cut off (TextFits is false)")
				textReported = true
			elseif not n.autoSize and n.textRect and n.innerWidth and n.innerHeight and wants(n, "overflow") then
				local w, h = width(n.textRect), height(n.textRect)
				if w > n.innerWidth + tolerance or h > n.innerHeight + tolerance then
					add(n, "overflow", string.format("text is %dx%d in a %dx%d box", w, h, n.innerWidth, n.innerHeight))
					textReported = true
				end
			end
		end

		local seen = visibleRect(n)
		if not seen then
			continue
		end
		local card = cardOf(n)
		local spilled = false
		if card and not textReported and wants(n, "spill") then
			-- a drawn label is checked by its frame and by its glyphs
			local by = excess(seen, card.rect)
			if n.textRect then
				by = math.max(by, excess(n.textRect, card.rect))
			end
			if by > tolerance then
				add(n, "spill", string.format("sticks out of %s by %dpx", shortName(card.path), math.ceil(by)))
				spilled = true
			end
		end
		if not spilled and wants(n, "offscreen") and not insideClip(n) then
			local by = excess(seen, n.screen)
			if by > tolerance then
				add(n, "offscreen", string.format("is %dpx outside the screen", math.ceil(by)))
			end
		end
	end

	-- overlap: sibling buttons and texts that cross each other without one holding the other
	local groups: { [Node]: { Node } } = {}
	local order: { Node } = {}
	for _, n in nodes do
		local p = n.parent
		if p and (n.button or n.text) then
			local group = groups[p]
			if not group then
				group = {}
				groups[p] = group
				table.insert(order, p)
			end
			table.insert(group, n)
		end
	end
	for _, p in order do
		local group = groups[p]
		for i = 1, #group do
			for j = i + 1, #group do
				local a, b = group[i], group[j]
				local ra, rb = visibleRect(a), visibleRect(b)
				if not (ra and rb and wants(a, "overlap") and wants(b, "overlap")) then
					continue
				end
				local depth = overlapDepth(ra, rb)
				local holds = excess(ra, rb) <= 1 or excess(rb, ra) <= 1
				if depth > tolerance and not holds then
					add(a, "overlap", string.format("overlaps %s by %dpx", shortName(b.path), math.floor(depth)))
				end
			end
		end
	end

	return issues
end

function Rules.format(issues: { Issue }): string
	local lines = { `UiCheck: {#issues} issue(s)` }
	for _, issue in issues do
		table.insert(lines, `  [{issue.rule}] {issue.path}: {issue.message}`)
	end
	return table.concat(lines, "\n")
end

return Rules
