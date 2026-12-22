-- AlterioProductions. See LICENSE: do not share or sell.
-- Builds a small GUI with one mistake of each kind, so you can see UiCheck report them.
-- To try it: paste into the Studio command bar, then paste dist/UiCheck.luau. Delete UiCheckExample from StarterGui after.
local gui = Instance.new("ScreenGui")
gui.Name = "UiCheckExample"

local function make(class, name, parent, x, y, w, h, props)
	local object = Instance.new(class)
	object.Name = name
	object.Position = UDim2.fromOffset(x, y)
	object.Size = UDim2.fromOffset(w, h)
	object.BorderSizePixel = 0
	for key, value in props or {} do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local card = make("Frame", "Card", gui, 40, 40, 300, 200)

make("TextLabel", "Fine", card, 20, 10, 260, 30, { Text = "Daily reward", TextSize = 18 })
make("TextLabel", "Truncated", card, 20, 50, 80, 24, {
	Text = "A title that is far too long for its box",
	TextSize = 18,
	TextTruncate = Enum.TextTruncate.AtEnd,
})
make("TextButton", "Spill", card, 250, 90, 90, 30, { Text = "Claim", TextSize = 18 })
make("TextButton", "Buy", card, 20, 140, 120, 36, { Text = "Buy", TextSize = 18 })
make("TextButton", "Gift", card, 110, 140, 120, 36, { Text = "Gift", TextSize = 18 })
make("Frame", "Offscreen", gui, -30, 300, 100, 40)

gui.Parent = game:GetService("StarterGui")
