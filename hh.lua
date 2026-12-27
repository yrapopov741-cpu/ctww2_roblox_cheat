-- HH lite v3 · разделы · удобный драг · ручная страна
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunS = game:GetService("RunService")
local Http = game:GetService("HttpService")
local plr = Players.LocalPlayer
local pg = plr:WaitForChild("PlayerGui")

local GEN = (_G.__HH_GEN or 0) + 1
_G.__HH_GEN = GEN
local function alive() return _G.__HH_GEN == GEN end
for _, c in ipairs(_G.__HH_C or {}) do pcall(function() c:Disconnect() end) end
_G.__HH_C = {}
local function track(c) table.insert(_G.__HH_C, c) return c end
for _, g in ipairs(_G.__HH_W or {}) do pcall(function() g:Destroy() end) end
_G.__HH_W = {}
local function regW(g) table.insert(_G.__HH_W, g) return g end
local old = pg:FindFirstChild("HH_LITE")
if old then old:Destroy() end

local C = {
	bg = Color3.fromRGB(10, 10, 10),
	sur = Color3.fromRGB(20, 20, 20),
	btn = Color3.fromRGB(32, 32, 32),
	line = Color3.fromRGB(52, 52, 52),
	txt = Color3.fromRGB(236, 236, 236),
	mut = Color3.fromRGB(145, 145, 145),
	on = Color3.fromRGB(242, 242, 242),
	ont = Color3.fromRGB(10, 10, 10),
	sec = Color3.fromRGB(26, 26, 26),
}
local F = {
	mono = Enum.Font.RobotoMono,
	med = Enum.Font.GothamMedium,
	bold = Enum.Font.GothamBold,
}

local S = {
	farmOn = false, limit = 7, form = 1, sent = 0, pend = {},
	takeLand = false, busy = false, sel = {}, marks = {}, press = 0,
	accOn = false, accepted = {},
	drOn = false, drInt = 1, drWar = true, drMode = "units", drFired = 0,
	lhOn = false, lhThr = 35, lhOwn = false, lh = {},
	myOverride = "",
}
local R = { buyF = nil, sendT = nil, respT = nil, strike = nil }
local UI = {}

local function set(i, p, v) pcall(function() i[p] = v end) end
local function cor(p, r)
	pcall(function()
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, r or 6)
		c.Parent = p
	end)
end
local function stk(p, col)
	pcall(function()
		local s = Instance.new("UIStroke")
		s.Color = col or C.line
		s.Thickness = 1
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = p
	end)
end
local function chip(b, on)
	set(b, "BackgroundColor3", on and C.on or C.btn)
	set(b, "TextColor3", on and C.ont or C.txt)
end

task.spawn(function()
	pcall(function() R.buyF = RS:WaitForChild("Cities", 5):WaitForChild("PurchaseFactory", 5) end)
	pcall(function() R.sendT = RS:WaitForChild("Diplomacy", 5):WaitForChild("TrySendTreaty", 5) end)
	pcall(function() R.respT = RS:WaitForChild("Diplomacy", 5):WaitForChild("TreatyResponse", 5) end)
	pcall(function() R.strike = RS:WaitForChild("Strikes", 5):WaitForChild("UseStrike", 5) end)
end)

local function croot()
	local r = RS:FindFirstChild("Countries")
	return r
end
local function map()
	return workspace:FindFirstChild("Map")
end
local function col(c)
	if not c then return nil end
	local ok, v = pcall(function() return c:GetAttribute("color") end)
	if ok and typeof(v) == "Color3" then return v end
	return nil
end
local function near(a, b)
	return math.abs(a.R - b.R) < 0.03 and math.abs(a.G - b.G) < 0.03 and math.abs(a.B - b.B) < 0.03
end
local function cities()
	local r = croot()
	local l = {}
	if r then
		for _, c in ipairs(r:GetChildren()) do
			local cf = c:FindFirstChild("Cities")
			if cf then
				for _, x in ipairs(cf:GetChildren()) do
					local ok, h = pcall(function()
						return x:GetAttribute("tileName") ~= nil and type(x:GetAttribute("factories")) == "number"
					end)
					if ok and h then l[#l + 1] = x end
				end
			end
		end
	end
	return l
end
local function owner(c)
	local r = croot()
	if not r then return nil end
	local p, g = c, 0
	while p and p.Parent and p.Parent ~= r and g < 10 do p = p.Parent g += 1 end
	if p and p.Parent == r then return p end
	return nil
end
local function prog(c)
	local f, q = 0, 0
	pcall(function() f = c:GetAttribute("factories") end)
	pcall(function() q = c:GetAttribute("factoryBuildQueue") end)
	return (type(f) == "number" and f or 0) + (type(q) == "number" and q or 0)
end
local function cmax(c)
	local m = 0
	pcall(function() m = c:GetAttribute("maxFactories") end)
	return type(m) == "number" and m or 0
end
local function isCap(c)
	local v = false
	pcall(function() v = c:GetAttribute("isCapital") end)
	return v == true
end
local function tname(c)
	local t
	pcall(function() t = c:GetAttribute("tileName") end)
	return t
end
local function tileOf(c)
	local t = tname(c)
	local m = map()
	return t and m and m:FindFirstChild(t) or nil
end

local function me()
	local r = croot()
	if S.myOverride ~= "" and r then
		local c = r:FindFirstChild(S.myOverride)
		if c then return c end
	end
	local ov = plr:FindFirstChild("Country")
	if ov and ov.Value then return ov.Value end
	local top = pg:FindFirstChild("TopScreen")
	if top and r then
		local best, found = math.huge, nil
		pcall(function()
			for _, d in ipairs(top:GetDescendants()) do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible then
					local ok, t = pcall(function() return d.Text end)
					local ok2, y = pcall(function() return d.AbsolutePosition.Y end)
					if ok and ok2 and type(t) == "string" and y >= 0 and y < 200 then
						local c = r:FindFirstChild((t:match("^%s*(.-)%s*$")))
						if c and y < best then best = y found = c end
					end
				end
			end
		end)
		if found then return found end
	end
	return nil
end

local function warColors(c)
	local out = {}
	local r = croot()
	if not c or not r then return out end
	local d = c:FindFirstChild("Diplomacy")
	local e = d and d:FindFirstChild("Enemies")
	if e then
		for _, ch in ipairs(e:GetChildren()) do
			local ec = r:FindFirstChild(ch.Name)
			local v = col(ec)
			if v then out[#out + 1] = v end
		end
	end
	return out
end

-- ================= UI =================
local sg = Instance.new("ScreenGui")
sg.Name = "HH_LITE"
set(sg, "ResetOnSpawn", false)
set(sg, "DisplayOrder", 999998)
set(sg, "IgnoreGuiInset", true)
set(sg, "ZIndexBehavior", Enum.ZIndexBehavior.Global)
sg.Parent = pg

UI.open = Instance.new("TextButton")
set(UI.open, "Size", UDim2.new(0, 52, 0, 34))
set(UI.open, "Position", UDim2.new(0, 8, 0, 60))
set(UI.open, "BackgroundColor3", C.bg)
set(UI.open, "Text", "HH")
set(UI.open, "TextColor3", C.txt)
set(UI.open, "TextSize", 14)
set(UI.open, "Font", F.bold)
set(UI.open, "ZIndex", 40)
UI.open.Parent = sg
cor(UI.open, 8)
stk(UI.open, C.txt)

UI.panel = Instance.new("Frame")
set(UI.panel, "Size", UDim2.new(0, 330, 0, 540))
set(UI.panel, "AnchorPoint", Vector2.new(1, 0))
set(UI.panel, "Position", UDim2.new(1, -8, 0, 60))
set(UI.panel, "BackgroundColor3", C.bg)
set(UI.panel, "BackgroundTransparency", 0.03)
set(UI.panel, "Active", true)
set(UI.panel, "ClipsDescendants", true)
set(UI.panel, "ZIndex", 30)
UI.panel.Parent = sg
cor(UI.panel, 10)
stk(UI.panel, C.line)

UI.head = Instance.new("TextButton")
set(UI.head, "Size", UDim2.new(1, 0, 0, 38))
set(UI.head, "BackgroundColor3", C.sur)
set(UI.head, "Text", "⋮⋮   HH lite   ⋮⋮")
set(UI.head, "TextColor3", C.mut)
set(UI.head, "TextSize", 13)
set(UI.head, "Font", F.bold)
set(UI.head, "AutoButtonColor", false)
set(UI.head, "BorderSizePixel", 0)
set(UI.head, "ZIndex", 31)
UI.head.Parent = UI.panel
cor(UI.head, 10)

UI.scroll = Instance.new("ScrollingFrame")
set(UI.scroll, "Size", UDim2.new(1, -12, 1, -46))
set(UI.scroll, "Position", UDim2.new(0, 6, 0, 42))
set(UI.scroll, "BackgroundTransparency", 1)
set(UI.scroll, "BorderSizePixel", 0)
set(UI.scroll, "ScrollBarThickness", 4)
set(UI.scroll, "ScrollBarImageColor3", C.mut)
set(UI.scroll, "CanvasSize", UDim2.new(0, 0, 0, 0))
set(UI.scroll, "AutomaticCanvasSize", Enum.AutomaticSize.Y)
set(UI.scroll, "ScrollingDirection", Enum.ScrollingDirection.Y)
set(UI.scroll, "ZIndex", 31)
UI.scroll.Parent = UI.panel

local root = Instance.new("UIListLayout")
root.Padding = UDim.new(0, 8)
root.SortOrder = Enum.SortOrder.LayoutOrder
root.Parent = UI.scroll
local rootPad = Instance.new("UIPadding")
rootPad.PaddingRight = UDim.new(0, 6)
rootPad.PaddingBottom = UDim.new(0, 8)
rootPad.Parent = UI.scroll

UI.ctrls = { UI.head, UI.open }

local function section(title)
	local f = Instance.new("Frame")
	set(f, "Size", UDim2.new(1, 0, 0, 0))
	set(f, "AutomaticSize", Enum.AutomaticSize.Y)
	set(f, "BackgroundColor3", C.sec)
	set(f, "BackgroundTransparency", 0.35)
	set(f, "BorderSizePixel", 0)
	set(f, "ZIndex", 31)
	f.Parent = UI.scroll
	cor(f, 8)
	stk(f, C.line)
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 5)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = f
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.Parent = f
	local t = Instance.new("TextLabel")
	set(t, "Size", UDim2.new(1, 0, 0, 18))
	set(t, "BackgroundTransparency", 1)
	set(t, "Text", title)
	set(t, "TextColor3", C.txt)
	set(t, "TextSize", 12)
	set(t, "Font", F.bold)
	set(t, "TextXAlignment", Enum.TextXAlignment.Left)
	set(t, "LayoutOrder", 0)
	set(t, "ZIndex", 32)
	t.Parent = f
	return f
end

local function row(parent, h)
	local f = Instance.new("Frame")
	set(f, "Size", UDim2.new(1, 0, 0, h or 28))
	set(f, "BackgroundTransparency", 1)
	set(f, "ZIndex", 31)
	f.Parent = parent
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.Padding = UDim.new(0, 5)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = f
	return f
end

local function btn(parent, frac, text, ts)
	local b = Instance.new("TextButton")
	set(b, "Size", UDim2.new(frac, -5, 1, 0))
	set(b, "BackgroundColor3", C.btn)
	set(b, "Text", text)
	set(b, "TextColor3", C.txt)
	set(b, "TextSize", ts or 12)
	set(b, "Font", F.med)
	set(b, "BorderSizePixel", 0)
	set(b, "AutoButtonColor", false)
	set(b, "ZIndex", 32)
	b.Parent = parent
	cor(b, 6)
	stk(b, C.line)
	table.insert(UI.ctrls, b)
	return b
end

local function inp(parent, frac, def, ph)
	local t = Instance.new("TextBox")
	set(t, "Size", UDim2.new(frac, -5, 1, 0))
	set(t, "BackgroundColor3", C.sur)
	set(t, "Text", def or "")
	set(t, "PlaceholderText", ph or "")
	set(t, "TextColor3", C.txt)
	set(t, "PlaceholderColor3", C.mut)
	set(t, "TextSize", 12)
	set(t, "Font", F.mono)
	set(t, "ClearTextOnFocus", false)
	set(t, "BorderSizePixel", 0)
	set(t, "ZIndex", 32)
	t.Parent = parent
	cor(t, 6)
	stk(t, C.line)
	table.insert(UI.ctrls, t)
	return t
end

local function lab(parent, h)
	local f = Instance.new("Frame")
	set(f, "Size", UDim2.new(1, 0, 0, h or 20))
	set(f, "BackgroundTransparency", 1)
	set(f, "ZIndex", 31)
	f.Parent = parent
	local t = Instance.new("TextLabel")
	set(t, "Size", UDim2.new(1, 0, 1, 0))
	set(t, "BackgroundTransparency", 1)
	set(t, "Text", "")
	set(t, "TextColor3", C.mut)
	set(t, "TextSize", 11)
	set(t, "Font", F.mono)
	set(t, "TextXAlignment", Enum.TextXAlignment.Left)
	set(t, "TextWrapped", true)
	set(t, "ZIndex", 32)
	t.Parent = f
	return t
end

-- ОБЩЕЕ
local secMain = section("ОБЩЕЕ · страна")
local r = row(secMain, 28)
UI.myIn = inp(r, 0.68, "", "моя страна (вписать)")
UI.autoB = btn(r, 0.32, "ОПРЕДЕЛИТЬ", 11)
UI.myInfo = lab(secMain, 18)
local r2 = row(secMain, 30)
UI.stopB = btn(r2, 1, "СТОП ВСЁ")

-- ФАРМ + ЗАПРОС
local secFarm = section("АВТОФАРМ + ЗАПРОС")
local f1 = row(secFarm, 30)
UI.farmB = btn(f1, 0.56, "ФАРМ: ВЫКЛ")
UI.limIn = inp(f1, 0.2, "7", "лимит")
UI.maxB = btn(f1, 0.24, "MAX", 11)
UI.farmInfo = lab(secFarm, 18)
local f2 = row(secFarm, 28)
UI.friendIn = inp(f2, 1, "", "страна друга")
local f3 = row(secFarm, 28)
UI.thrIn = inp(f3, 0.22, "7", "порог")
UI.cntIn = inp(f3, 0.22, "20", "кол-во")
UI.hlB = btn(f3, 0.56, "ПОДСВЕТ")
local f4 = row(secFarm, 28)
UI.clrB = btn(f4, 0.5, "СНЯТЬ")
UI.landB = btn(f4, 0.5, "СУША: ВЫКЛ", 11)
local f5 = row(secFarm, 28)
UI.monIn = inp(f5, 1, "", "деньги (пусто = 90% друга)")
local f6 = row(secFarm, 30)
UI.reqB = btn(f6, 0.5, "ЗАПРОС")
UI.giveB = btn(f6, 0.5, "ОТДАТЬ")
UI.trInfo = lab(secFarm, 20)
local f7 = row(secFarm, 28)
UI.wlIn = inp(f7, 0.66, "", "принятие от (через ,)")
UI.accB = btn(f7, 0.34, "ПРИЁМ", 11)

-- ДРОНЫ
local secDr = section("ДРОНЫ")
local d1 = row(secDr, 30)
UI.drB = btn(d1, 0.5, "ДРОНЫ: ВЫКЛ")
UI.drIn = inp(d1, 0.2, "1", "сек")
UI.warB = btn(d1, 0.3, "ВОЙНА", 11)
local d2 = row(secDr, 26)
UI.drModeB = btn(d2, 1, "ЦЕЛЬ: ЮНИТЫ", 11)
UI.drInfo = lab(secDr, 18)

-- LOW HP
local secLh = section("LOW HP · подсветка")
local l1 = row(secLh, 30)
UI.lhB = btn(l1, 0.5, "LOW HP: ВЫКЛ")
UI.lhIn = inp(l1, 0.2, "35", "HP")
UI.ownB = btn(l1, 0.3, "СВОИ", 11)
UI.lhInfo = lab(secLh, 18)

chip(UI.warB, true)

-- ================= драг =================
do
	local dragging, moved = false, false
	local startPos, startOffset = nil, nil
	local lastTap = 0
	local function inRect(p, o)
		if not o.Visible then return false end
		local a, s = o.AbsolutePosition, o.AbsoluteSize
		return p.X >= a.X and p.X <= a.X + s.X and p.Y >= a.Y and p.Y <= a.Y + s.Y
	end
	local function vp()
		local cam = workspace.CurrentCamera
		return cam and cam.ViewportSize or Vector2.new(1280, 720)
	end
	local function reset()
		set(UI.panel, "AnchorPoint", Vector2.new(1, 0))
		set(UI.panel, "Position", UDim2.new(1, -8, 0, 60))
	end
	track(UIS.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		if not UI.panel.Visible then return end
		local p = Vector2.new(i.Position.X, i.Position.Y)
		if not inRect(p, UI.panel) then return end
		if not inRect(p, UI.head) then
			for _, c in ipairs(UI.ctrls) do
				if c ~= UI.head and inRect(p, c) then return end
			end
		end
		local ap = UI.panel.AbsolutePosition
		set(UI.panel, "AnchorPoint", Vector2.new(0, 0))
		set(UI.panel, "Position", UDim2.fromOffset(ap.X, ap.Y))
		dragging, moved = true, false
		startPos, startOffset = p, ap
		local t = os.clock()
		if t - lastTap < 0.32 and inRect(p, UI.head) then reset() dragging = false end
		lastTap = t
	end))
	track(UIS.InputChanged:Connect(function(i)
		if not dragging then return end
		local t = i.UserInputType
		if t ~= Enum.UserInputType.Touch and t ~= Enum.UserInputType.MouseMovement then return end
		local d = Vector2.new(i.Position.X, i.Position.Y) - startPos
		if math.abs(d.X) > 4 or math.abs(d.Y) > 4 then moved = true end
		if not moved then return end
		local v, s = vp(), UI.panel.AbsoluteSize
		local x = math.clamp(startOffset.X + d.X, 4, math.max(4, v.X - s.X - 4))
		local y = math.clamp(startOffset.Y + d.Y, 4, math.max(4, v.Y - s.Y - 4))
		set(UI.panel, "Position", UDim2.fromOffset(x, y))
	end))
	track(UIS.InputEnded:Connect(function(i)
		local t = i.UserInputType
		if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then dragging = false end
	end))
end

UI.head.MouseButton1Click:Connect(function() end)
UI.open.MouseButton1Click:Connect(function()
	UI.panel.Visible = not UI.panel.Visible
end)

-- ================= маркеры =================
local function marker(tile, text, size)
	local ok, g = pcall(function()
		local b = Instance.new("BillboardGui")
		b.Adornee = tile
		b.Size = size or UDim2.new(0, 54, 0, 30)
		b.AlwaysOnTop = true
		b.Active = false
		b.LightInfluence = 0
		b.StudsOffset = Vector3.new(0, 2.4, 0)
		b.Parent = tile
		local f = Instance.new("Frame")
		f.Name = "Bg"
		f.Size = UDim2.new(1, 0, 1, 0)
		f.BackgroundColor3 = C.bg
		f.BackgroundTransparency = 0.25
		f.BorderSizePixel = 0
		f.Active = false
		f.Parent = b
		cor(f, 5)
		stk(f, C.on)
		local t = Instance.new("TextLabel")
		t.Name = "V"
		t.Size = UDim2.new(1, 0, 1, 0)
		t.BackgroundTransparency = 1
		t.Text = text
		t.TextColor3 = C.txt
		t.TextSize = 12
		t.Font = F.mono
		t.Active = false
		t.Parent = f
		regW(b)
		return b
	end)
	return ok and g or nil
end
local function clearMarks()
	for _, m in ipairs(S.marks) do pcall(function() m:Destroy() end) end
	S.marks = {}
	S.sel = {}
end

local function highlight()
	clearMarks()
	local r = croot()
	local f = r and r:FindFirstChild((UI.friendIn.Text or ""):match("^%s*(.-)%s*$"))
	if not f then UI.trInfo.Text = "нет страны друга" return end
	S.press += 1
	local n = math.clamp(math.floor(tonumber(UI.cntIn.Text) or 20), 1, 200)
	local th = tonumber(UI.thrIn.Text) or 7
	local cand, total = {}, 0
	for _, c in ipairs(cities()) do
		if owner(c) == f and not isCap(c) then
			total += 1
			if prog(c) < th then cand[#cand + 1] = { c = c, e = prog(c) } end
		end
	end
	table.sort(cand, function(a, b) return a.e < b.e end)
	local drawn = 0
	if #cand > 0 then
		local off = ((S.press - 1) * n) % #cand
		for i = 0, math.min(n, #cand) - 1 do
			local c = cand[(off + i) % #cand + 1].c
			local t = tileOf(c)
			local g = t and marker(t, prog(c) .. "/" .. cmax(c))
			if g then
				S.marks[#S.marks + 1] = g
				S.sel[#S.sel + 1] = c
				drawn += 1
			end
		end
	end
	UI.trInfo.Text = ("подсвет %d/%d  #%d"):format(drawn, total, S.press)
end

-- ================= фарм =================
local function fire(c, form)
	if not R.buyF then return end
	if form == 1 then
		pcall(function() R.buyF:FireServer(c) end)
	elseif form == 2 then
		pcall(function() R.buyF:FireServer(c.Name) end)
	else
		pcall(function() R.buyF:FireServer(c.Name, c.Parent.Parent.Name) end)
	end
end

local function farmTick()
	local m = me()
	if not m then UI.farmInfo.Text = "нет страны — впиши или ОПРЕДЕЛИТЬ" return end
	if not R.buyF then UI.farmInfo.Text = "нет remote заводов" return end
	local lim = (S.limit == "max") and 999 or S.limit
	local need, built = 0, 0
	for _, c in ipairs(cities()) do
		if owner(c) == m and not isCap(c) then
			local e = prog(c)
			local target = math.min(lim, cmax(c))
			local p = S.pend[c]
			local left = (p and os.clock() - p.t < 3) and p.n or 0
			local want = target - e - left
			if want > 0 then
				need += want
				local before = prog(c)
				fire(c, S.form)
				S.pend[c] = { n = left + 1, t = os.clock() }
				S.sent += 1
				task.wait(0.05)
				if prog(c) > before then built += 1 end
			end
		end
	end
	if S.sent > 0 and built == 0 and need > 0 and S.form < 3 then S.form += 1 end
	UI.farmInfo.Text = ("осталось %d | отправ %d | f%d"):format(need, S.sent, S.form)
end

-- ================= договоры =================
local function friendMoney(f)
	for _, k in ipairs({ "money", "Money", "treasury", "cash", "balance" }) do
		local ok, v = pcall(function() return f:GetAttribute(k) end)
		if ok and type(v) == "number" and v > 0 then return v end
	end
	return 0
end
local function emptyTiles(co)
	local out = {}
	local m = map()
	local cc = col(co)
	if not m or not cc then return out end
	local ct = {}
	for _, x in ipairs(cities()) do
		local t = tname(x)
		if t then ct[t] = true end
	end
	for _, t in ipairs(m:GetChildren()) do
		if t:IsA("BasePart") and not ct[t.Name] then
			local ok, tc = pcall(function() return t.Color end)
			if ok and near(tc, cc) then out[#out + 1] = t.Name end
		end
	end
	return out
end
local function send(f, data)
	if not R.sendT then return false end
	if R.sendT:IsA("RemoteFunction") then
		local ok, res = pcall(function() return R.sendT:InvokeServer(f, data) end)
		return ok and res == true
	end
	return (pcall(function() R.sendT:FireServer(f, data) end))
end

local function request()
	if S.busy then UI.trInfo.Text = "ждём" return end
	local m = me()
	local r = croot()
	local f = r and r:FindFirstChild((UI.friendIn.Text or ""):match("^%s*(.-)%s*$"))
	if not m or not f or f == m then UI.trInfo.Text = "нет друга/страны" return end
	local names = {}
	for _, c in ipairs(S.sel) do
		if owner(c) == f then
			local t = tname(c)
			if t then names[#names + 1] = t end
		end
	end
	local land = S.takeLand and emptyTiles(f) or {}
	if #names == 0 and #land == 0 then UI.trInfo.Text = "подсвети или вкл СУША" return end
	local txt = (UI.monIn.Text or ""):gsub("[%s,]", "")
	local money = (txt == "") and math.floor(friendMoney(f) * 0.9) or math.max(0, tonumber(txt) or 0)
	S.busy = true
	task.spawn(function()
		if #names > 0 then
			UI.trInfo.Text = "шлю города " .. #names
			send(f, { takeTiles = names, giveTiles = {}, money = money, treatyType = "Demand", manpower = 0, puppet = false })
			money = 0
			task.wait(1)
		end
		local i = 1
		while i <= #land and alive() do
			local chunk = {}
			for j = i, math.min(i + 59, #land) do chunk[#chunk + 1] = land[j] end
			UI.trInfo.Text = ("суша %d/%d"):format(math.min(i + 59, #land), #land)
			send(f, { takeTiles = chunk, giveTiles = {}, money = money, treatyType = "Demand", manpower = 0, puppet = false })
			money = 0
			i += 60
			task.wait(1)
		end
		UI.trInfo.Text = "готово"
		S.busy = false
	end)
end

local function give()
	if S.busy then UI.trInfo.Text = "ждём" return end
	local m = me()
	local r = croot()
	local f = r and r:FindFirstChild((UI.friendIn.Text or ""):match("^%s*(.-)%s*$"))
	if not m or not f or f == m then UI.trInfo.Text = "нет друга/страны" return end
	local tiles = {}
	for _, c in ipairs(cities()) do
		if owner(c) == m and not isCap(c) then
			local t = tname(c)
			if t then tiles[#tiles + 1] = t end
		end
	end
	for _, n in ipairs(emptyTiles(m)) do tiles[#tiles + 1] = n end
	if #tiles == 0 then UI.trInfo.Text = "нечего отдавать" return end
	S.busy = true
	task.spawn(function()
		UI.trInfo.Text = "отдаю " .. #tiles
		send(f, { takeTiles = {}, giveTiles = tiles, money = 0, treatyType = "Aid", manpower = 0, puppet = false })
		task.wait(1)
		UI.trInfo.Text = "отдано"
		S.busy = false
	end)
end

local function acceptScan()
	if not S.accOn or not R.respT then return end
	local m = me()
	local d = m and m:FindFirstChild("Diplomacy")
	local tf = d and d:FindFirstChild("Treaties")
	if not tf then return end
	local wl = {}
	for w in (UI.wlIn.Text or ""):gmatch("[^,]+") do
		wl[w:match("^%s*(.-)%s*$"):lower()] = true
	end
	for _, t in ipairs(tf:GetChildren()) do
		if wl[t.Name:lower()] and not S.accepted[t] then
			S.accepted[t] = true
			if R.respT:IsA("RemoteFunction") then
				pcall(function() R.respT:InvokeServer(t, true) end)
			else
				pcall(function() R.respT:FireServer(t, true) end)
			end
			UI.trInfo.Text = "принято: " .. t.Name
		end
	end
	for k in pairs(S.accepted) do
		if not k.Parent then S.accepted[k] = nil end
	end
end

-- ================= дроны =================
local function droneLevel(m)
	local t = m and m:FindFirstChild("Techs")
	if not t then return 0 end
	local function done(n)
		local x = t:FindFirstChild(n)
		if not x then return false end
		local ok, v = pcall(function() return x:GetAttribute("purchased") end)
		if ok and v == true then return true end
		local ok2, p = pcall(function() return x:GetAttribute("progress") end)
		return ok2 and p == 1
	end
	if done("Drones II") then return 2 end
	if done("Drones I") then return 1 end
	return 0
end

local function pickDroneTarget(m)
	local mp = map()
	if not mp then return nil end
	local myCol = col(m)
	local wc = S.drWar and warColors(m) or nil
	local best, bestScore = nil, nil
	for _, t in ipairs(mp:GetChildren()) do
		if t:IsA("BasePart") then
			local ok, tc = pcall(function() return t.Color end)
			if ok and typeof(tc) == "Color3" and not (myCol and near(tc, myCol)) then
				local enemy = true
				if wc then
					enemy = false
					for _, v in ipairs(wc) do
						if near(tc, v) then enemy = true break end
					end
				end
				if enemy then
					if S.drMode == "units" then
						for _, u in ipairs(t:GetChildren()) do
							local hp = u:GetAttribute("health")
							if type(hp) == "number" and hp > 0 then
								if not bestScore or hp < bestScore then best, bestScore = t, hp end
							end
						end
					else
						local f = t:GetAttribute("factories")
						local silo = t:GetAttribute("hasMissileSilo") == true
						local fort = t:GetAttribute("fortLevel") or t:GetAttribute("bunkerLevel") or 0
						local sc = (type(f) == "number" and f or 0) + (silo and 5 or 0) + (type(fort) == "number" and fort or 0)
						if sc > 0 and (not bestScore or sc > bestScore) then best, bestScore = t, sc end
					end
				end
			end
		end
	end
	return best
end

local function droneTick()
	local m = me()
	if not m then UI.drInfo.Text = "нет страны" return end
	if not R.strike then UI.drInfo.Text = "нет UseStrike" return end
	local lvl = droneLevel(m)
	local pi = m:FindFirstChild("ProductionItems")
	local d = pi and pi:FindFirstChild("Drones")
	local stock = d and d:GetAttribute("stock") or 0
	stock = type(stock) == "number" and math.floor(stock) or 0
	if lvl < 1 then UI.drInfo.Text = "дроны не изучены" return end
	if stock < 1 then UI.drInfo.Text = ("дронов 0 | ур %d"):format(lvl) return end
	local t = pickDroneTarget(m)
	if t then
		local ok, res = pcall(function() return R.strike:InvokeServer(t, "drone") end)
		if ok and res then S.drFired += 1 end
	end
	UI.drInfo.Text = ("дронов %d | ур %d | пуск %d"):format(stock, lvl, S.drFired)
end

-- ================= LOW HP =================
local function lhDrop(u)
	local e = S.lh[u]
	if not e then return end
	pcall(function() if e.bb then e.bb:Destroy() end end)
	pcall(function() if e.edge then e.edge:Destroy() end end)
	S.lh[u] = nil
end
local function lhClear()
	for u in pairs(S.lh) do lhDrop(u) end
end
local function lhEdge()
	local f = Instance.new("Frame")
	set(f, "Size", UDim2.new(0, 44, 0, 44))
	set(f, "AnchorPoint", Vector2.new(0.5, 0.5))
	set(f, "BackgroundColor3", C.bg)
	set(f, "BackgroundTransparency", 0.25)
	set(f, "BorderSizePixel", 0)
	set(f, "Visible", false)
	set(f, "Active", false)
	set(f, "ZIndex", 20)
	f.Parent = sg
	cor(f, 22)
	stk(f, C.on)
	local a = Instance.new("TextLabel")
	a.Name = "A"
	set(a, "Size", UDim2.new(1, 0, 0, 20))
	set(a, "Position", UDim2.new(0, 0, 0, 2))
	set(a, "BackgroundTransparency", 1)
	set(a, "Text", "▲")
	set(a, "TextColor3", C.on)
	set(a, "TextSize", 15)
	set(a, "Font", F.bold)
	set(a, "ZIndex", 21)
	a.Parent = f
	local h = Instance.new("TextLabel")
	h.Name = "H"
	set(h, "Size", UDim2.new(1, 0, 0, 16))
	set(h, "Position", UDim2.new(0, 0, 0, 24))
	set(h, "BackgroundTransparency", 1)
	set(h, "Text", "0")
	set(h, "TextColor3", C.txt)
	set(h, "TextSize", 11)
	set(h, "Font", F.mono)
	set(h, "ZIndex", 21)
	h.Parent = f
	return f
end

local function lhScan()
	local mp = map()
	if not mp then return end
	local m = me()
	local myCol = col(m)
	local found = {}
	for _, t in ipairs(mp:GetChildren()) do
		if t:IsA("BasePart") then
			for _, u in ipairs(t:GetChildren()) do
				local hp = u:GetAttribute("health")
				if type(hp) == "number" and hp > 0 and hp <= S.lhThr then
					local ok, uc = pcall(function() return u:GetAttribute("color") end)
					if ok and typeof(uc) == "Color3" then
						local own = myCol and near(uc, myCol)
						local pass = own and S.lhOwn or (not own)
						if pass then
							local p = u:IsA("BasePart") and u or (u:IsA("Model") and (u.PrimaryPart or u:FindFirstChildWhichIsA("BasePart", true)))
							if p then found[#found + 1] = { u = u, h = hp, p = p } end
						end
					end
				end
			end
		end
	end
	table.sort(found, function(a, b) return a.h < b.h end)
	local keep = {}
	for i = 1, math.min(#found, 24) do
		local it = found[i]
		keep[it.u] = true
		local e = S.lh[it.u]
		if not e then
			e = { bb = marker(it.p, "! " .. math.floor(it.h), UDim2.new(0, 56, 0, 30)), edge = lhEdge(), ph = math.random() * 6 }
			S.lh[it.u] = e
		end
		e.p = it.p
		local b = e.bb and e.bb:FindFirstChild("Bg")
		local v = b and b:FindFirstChild("V")
		if v then v.Text = "! " .. math.floor(it.h) end
		local eh = e.edge:FindFirstChild("H")
		if eh then eh.Text = tostring(math.floor(it.h)) end
	end
	for u in pairs(S.lh) do
		if not keep[u] then lhDrop(u) end
	end
	local n = 0
	for _ in pairs(S.lh) do n += 1 end
	UI.lhInfo.Text = n .. " целей"
end

local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end
track(RunS.RenderStepped:Connect(function()
	if not alive() or not S.lhOn then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local v = cam.ViewportSize
	local cx, cy = v.X / 2, v.Y / 2
	local hw, hh = cx - 44, cy - 44
	local t = os.clock()
	for u, e in pairs(S.lh) do
		if not u.Parent or not e.p or not e.p.Parent then lhDrop(u) continue end
		local sp, on = cam:WorldToViewportPoint(e.p.Position)
		local inside = on and sp.Z > 0 and sp.X >= 8 and sp.X <= v.X - 8 and sp.Y >= 8 and sp.Y <= v.Y - 8
		if inside then
			if e.bb then
				e.bb.Enabled = true
				e.bb.StudsOffset = Vector3.new(0, 2.4 + 0.25 * math.sin(t * 3 + e.ph), 0)
			end
			e.edge.Visible = false
		else
			if e.bb then e.bb.Enabled = false end
			local d = Vector2.new(sp.X - cx, sp.Y - cy)
			if sp.Z <= 0 then d = -d end
			if d.Magnitude < 1 then d = Vector2.new(0, -1) end
			d = d.Unit
			local ax = math.max(math.abs(d.X), 1e-4)
			local ay = math.max(math.abs(d.Y), 1e-4)
			local k = math.min(hw / ax, hh / ay)
			e.edge.Position = UDim2.fromOffset(cx + d.X * k, cy + d.Y * k)
			local a = e.edge:FindFirstChild("A")
			if a then a.Rotation = math.deg(atan2(d.Y, d.X)) + 90 end
			e.edge.Visible = true
		end
	end
end))

-- ================= кнопки =================
UI.autoB.MouseButton1Click:Connect(function()
	S.myOverride = ""
	local c = me()
	if c then
		UI.myIn.Text = c.Name
		UI.myInfo.Text = "Я: " .. c.Name .. " (авто)"
	else
		UI.myIn.Text = ""
		UI.myInfo.Text = "не найдено — впиши вручную"
	end
end)
UI.myIn.FocusLost:Connect(function()
	local t = (UI.myIn.Text or ""):match("^%s*(.-)%s*$")
	local r = croot()
	if t == "" then
		S.myOverride = ""
		UI.myInfo.Text = "авто"
		return
	end
	local c = r and r:FindFirstChild(t)
	if c then
		S.myOverride = c.Name
		UI.myIn.Text = c.Name
		UI.myInfo.Text = "Я: " .. c.Name .. " (вручную)"
	else
		UI.myInfo.Text = "нет такой страны: " .. t
	end
end)
UI.farmB.MouseButton1Click:Connect(function()
	S.farmOn = not S.farmOn
	chip(UI.farmB, S.farmOn)
	UI.farmB.Text = S.farmOn and "ФАРМ: ВКЛ" or "ФАРМ: ВЫКЛ"
end)
UI.maxB.MouseButton1Click:Connect(function()
	S.limit = (S.limit == "max") and 7 or "max"
	chip(UI.maxB, S.limit == "max")
	UI.limIn.Text = (S.limit == "max") and "MAX" or "7"
end)
UI.limIn.FocusLost:Connect(function()
	local t = (UI.limIn.Text or ""):lower()
	if t == "max" then
		S.limit = "max"
		chip(UI.maxB, true)
	else
		S.limit = math.clamp(math.floor(tonumber(t) or 7), 1, 50)
		chip(UI.maxB, false)
		UI.limIn.Text = tostring(S.limit)
	end
end)
UI.hlB.MouseButton1Click:Connect(highlight)
UI.clrB.MouseButton1Click:Connect(function()
	clearMarks()
	UI.trInfo.Text = "снято"
end)
UI.landB.MouseButton1Click:Connect(function()
	S.takeLand = not S.takeLand
	chip(UI.landB, S.takeLand)
	UI.landB.Text = S.takeLand and "СУША: ВКЛ" or "СУША: ВЫКЛ"
end)
UI.reqB.MouseButton1Click:Connect(request)
UI.giveB.MouseButton1Click:Connect(give)
UI.accB.MouseButton1Click:Connect(function()
	S.accOn = not S.accOn
	chip(UI.accB, S.accOn)
end)
UI.drB.MouseButton1Click:Connect(function()
	S.drOn = not S.drOn
	chip(UI.drB, S.drOn)
	UI.drB.Text = S.drOn and "ДРОНЫ: ВКЛ" or "ДРОНЫ: ВЫКЛ"
end)
UI.drIn.FocusLost:Connect(function()
	S.drInt = math.clamp(tonumber(UI.drIn.Text) or 1, 0.3, 30)
	UI.drIn.Text = tostring(S.drInt)
end)
UI.warB.MouseButton1Click:Connect(function()
	S.drWar = not S.drWar
	chip(UI.warB, S.drWar)
end)
UI.drModeB.MouseButton1Click:Connect(function()
	S.drMode = (S.drMode == "units") and "buildings" or "units"
	UI.drModeB.Text = (S.drMode == "units") and "ЦЕЛЬ: ЮНИТЫ" or "ЦЕЛЬ: ЗДАНИЯ"
end)
UI.lhB.MouseButton1Click:Connect(function()
	S.lhOn = not S.lhOn
	chip(UI.lhB, S.lhOn)
	UI.lhB.Text = S.lhOn and "LOW HP: ВКЛ" or "LOW HP: ВЫКЛ"
	if not S.lhOn then
		lhClear()
		UI.lhInfo.Text = "выкл"
	end
end)
UI.lhIn.FocusLost:Connect(function()
	S.lhThr = math.clamp(math.floor(tonumber(UI.lhIn.Text) or 35), 1, 100)
	UI.lhIn.Text = tostring(S.lhThr)
end)
UI.ownB.MouseButton1Click:Connect(function()
	S.lhOwn = not S.lhOwn
	chip(UI.ownB, S.lhOwn)
end)
UI.stopB.MouseButton1Click:Connect(function()
	S.farmOn, S.drOn, S.lhOn, S.accOn = false, false, false, false
	chip(UI.farmB, false) UI.farmB.Text = "ФАРМ: ВЫКЛ"
	chip(UI.drB, false) UI.drB.Text = "ДРОНЫ: ВЫКЛ"
	chip(UI.lhB, false) UI.lhB.Text = "LOW HP: ВЫКЛ"
	chip(UI.accB, false)
	lhClear()
	clearMarks()
	UI.trInfo.Text = "стоп"
end)

-- ================= циклы =================
task.spawn(function()
	while alive() do
		if S.farmOn then pcall(farmTick) end
		task.wait(0.4)
	end
end)
task.spawn(function()
	while alive() do
		if S.drOn then pcall(droneTick) end
		task.wait(S.drInt)
	end
end)
task.spawn(function()
	while alive() do
		if S.lhOn then pcall(lhScan) end
		pcall(acceptScan)
		task.wait(0.5)
	end
end)
task.spawn(function()
	while alive() do
		task.wait(1)
		if S.myOverride == "" then
			local c = me()
			if c then
				UI.myInfo.Text = "Я: " .. c.Name .. " (авто)"
				if (UI.myIn.Text or "") == "" then UI.myIn.Text = c.Name end
			else
				UI.myInfo.Text = "страна не определена"
			end
		end
	end
end)

print("HH LITE v3 OK")
