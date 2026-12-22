--!strict
-- UiCheck. AlterioProductions. See LICENSE: do not share or sell.
-- Generated from src/ by tools/bundle.py: do not edit.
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

export type RuleOptions = {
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

function Rules.check(nodes: { Node }, options: RuleOptions?): { Issue }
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

-- UiCheck: lists layout mistakes in a Roblox GUI as plain text.
--   local UiCheck = require(path.to.UiCheck)
--   local issues = UiCheck.run()        -- PlayerGui while playing, StarterGui in edit mode
--   print(UiCheck.format(issues))
local Players = game:GetService("Players")

export type Options = RuleOptions & {
	root: Instance?, -- what to check (a ScreenGui, a frame, or a container of ScreenGuis)
}

local UiCheck = {}

local function defaultRoot(): Instance
	local player = Players.LocalPlayer
	local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
	return playerGui or game:GetService("StarterGui")
end

local function rectAt(x: number, y: number, w: number, h: number): Rect
	return { x0 = x, y0 = y, x1 = x + w, y1 = y + h }
end

local function rectOf(g: GuiBase2d): Rect
	return rectAt(g.AbsolutePosition.X, g.AbsolutePosition.Y, g.AbsoluteSize.X, g.AbsoluteSize.Y)
end

local function isText(g: Instance): boolean
	return g:IsA("TextLabel") or g:IsA("TextButton") or g:IsA("TextBox")
end

local function isDrawn(g: any): boolean
	if g.BackgroundTransparency < 0.85 then
		-- a soft glow (a gradient that fades out at both ends) has no edge
		local gradient = g:FindFirstChildOfClass("UIGradient")
		if gradient then
			local points = gradient.Transparency.Keypoints
			if points[1].Value > 0.9 and points[#points].Value > 0.9 then
				return false
			end
		end
		return true
	end
	if (g:IsA("ImageLabel") or g:IsA("ImageButton")) and g.Image ~= "" and g.ImageTransparency < 0.85 then
		return true
	end
	local stroke = g:FindFirstChildOfClass("UIStroke")
	return stroke ~= nil
		and stroke.Enabled
		and stroke.Transparency < 0.5
		and (not isText(g) or stroke.ApplyStrokeMode == Enum.ApplyStrokeMode.Border)
end

-- every UIScale above a node multiplies its padding offsets
local function scaleOf(g: Instance): number
	local scale = 1
	local current: Instance? = g
	while current do
		local uiScale = current:FindFirstChildOfClass("UIScale")
		if uiScale then
			scale *= uiScale.Scale
		end
		current = current.Parent
	end
	return scale
end

local function addText(node: Node, g: any)
	if g.Text == "" or g.TextTransparency >= 0.95 then
		return
	end
	local left, right, top, bottom = 0, 0, 0, 0
	local padding = g:FindFirstChildOfClass("UIPadding")
	if padding then
		local scale = scaleOf(g)
		local w, h = g.AbsoluteSize.X, g.AbsoluteSize.Y
		left = padding.PaddingLeft.Offset * scale + padding.PaddingLeft.Scale * w
		right = padding.PaddingRight.Offset * scale + padding.PaddingRight.Scale * w
		top = padding.PaddingTop.Offset * scale + padding.PaddingTop.Scale * h
		bottom = padding.PaddingBottom.Offset * scale + padding.PaddingBottom.Scale * h
	end
	local x, y = g.AbsolutePosition.X + left, g.AbsolutePosition.Y + top
	local w, h = g.AbsoluteSize.X - left - right, g.AbsoluteSize.Y - top - bottom
	local bounds: Vector2 = g.TextBounds
	local tx = x + (w - bounds.X) / 2
	if g.TextXAlignment == Enum.TextXAlignment.Left then
		tx = x
	elseif g.TextXAlignment == Enum.TextXAlignment.Right then
		tx = x + w - bounds.X
	end
	local ty = y + (h - bounds.Y) / 2
	if g.TextYAlignment == Enum.TextYAlignment.Top then
		ty = y
	elseif g.TextYAlignment == Enum.TextYAlignment.Bottom then
		ty = y + h - bounds.Y
	end
	node.text = g.Text
	node.textRect = rectAt(tx, ty, bounds.X, bounds.Y)
	node.textFits = g.TextFits
	node.innerWidth, node.innerHeight = w, h
	node.autoSize = g.AutomaticSize ~= Enum.AutomaticSize.None
end

-- set the attribute UiCheckIgnore to true (all rules) or "spill,overlap" on anything that breaks a rule on purpose
local function ignoreOf(g: Instance, inherited: { [string]: boolean }?): { [string]: boolean }?
	local value = g:GetAttribute("UiCheckIgnore")
	if value == nil or value == false then
		return inherited
	end
	local set = if inherited then table.clone(inherited) else {}
	if value == true then
		set["*"] = true
	else
		for _, name in string.split(tostring(value), ",") do
			set[(string.gsub(name, "%s", ""))] = true
		end
	end
	return set
end

local function collect(root: Instance): { Node }
	local nodes: { Node } = {}

	local function visit(
		instance: Instance,
		path: string,
		parent: Node?,
		screen: Rect?,
		ignore: { [string]: boolean }?
	)
		local skip = ignoreOf(instance, ignore)
		local node = parent
		local area = screen
		if instance:IsA("LayerCollector") then
			-- BillboardGui and SurfaceGui live in the world, not on the screen
			if not (instance:IsA("ScreenGui") and instance.Enabled) then
				return
			end
			area = rectOf(instance)
			node = {
				path = path,
				rect = area :: Rect,
				screen = area :: Rect,
				drawn = false,
				button = false,
				clips = false,
			}
		elseif instance:IsA("GuiObject") then
			if not instance.Visible or instance.AbsoluteSize.X <= 1 or instance.AbsoluteSize.Y <= 1 then
				return
			end
			local own = rectOf(instance)
			area = area or own
			local made: Node = {
				path = path,
				parent = parent,
				rect = own,
				screen = area :: Rect,
				drawn = isDrawn(instance),
				button = instance:IsA("GuiButton"),
				clips = instance.ClipsDescendants or instance:IsA("ScrollingFrame"),
				ignore = skip,
			}
			if isText(instance) then
				addText(made, instance)
			end
			table.insert(nodes, made)
			node = made
		end
		for _, child in instance:GetChildren() do
			visit(child, `{path}.{child.Name}`, node, area, skip)
		end
	end

	if root:IsA("GuiBase2d") then
		-- checking one frame: the screen is still its ScreenGui, not the frame itself
		local screenGui = root:FindFirstAncestorWhichIsA("ScreenGui")
		visit(root, root.Name, nil, screenGui and rectOf(screenGui), nil)
	else
		for _, child in root:GetChildren() do
			visit(child, child.Name, nil, nil, nil)
		end
	end
	return nodes
end

function UiCheck.run(options: Options?): { Issue }
	local root = (options and options.root) or defaultRoot()
	return Rules.check(collect(root), options)
end

UiCheck.format = Rules.format
UiCheck.RULES = Rules.NAMES

-- pasted into the command bar there is no module script: run straight away
if not (script and script:IsA("ModuleScript")) then
	print(UiCheck.format(UiCheck.run()))
end

return UiCheck
