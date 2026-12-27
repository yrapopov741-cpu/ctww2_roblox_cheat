-- HH lite v6 · tabs · farm+treaties+drones+lowhp · fixed drag
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local RunS=game:GetService("RunService")
local plr=Players.LocalPlayer
local pg=plr:WaitForChild("PlayerGui")

local GEN=(_G.__HH_GEN or 0)+1
_G.__HH_GEN=GEN
local function alive() return _G.__HH_GEN==GEN end
for _,c in ipairs(_G.__HH_C or {}) do pcall(function() c:Disconnect() end) end
_G.__HH_C={}
local function track(c) table.insert(_G.__HH_C,c) return c end
for _,g in ipairs(_G.__HH_W or {}) do pcall(function() g:Destroy() end) end
_G.__HH_W={}
local function regW(g) table.insert(_G.__HH_W,g) return g end
for _,n in ipairs({"HH_LITE","HH_AUTODRONE","HH_LOWHP","HH_DRONEDBG","HomourHubUI"}) do
	local g=pg:FindFirstChild(n); if g then g:Destroy() end
end

local function main()
	local C={bg=Color3.fromRGB(18,20,26),sur=Color3.fromRGB(26,29,38),btn=Color3.fromRGB(38,42,54),
		line=Color3.fromRGB(58,64,80),txt=Color3.fromRGB(226,232,240),mut=Color3.fromRGB(140,150,168),
		amber=Color3.fromRGB(224,175,104),mint=Color3.fromRGB(126,196,152),red=Color3.fromRGB(200,110,110),dark=Color3.fromRGB(18,20,26)}
	local F={mono=Enum.Font.RobotoMono,med=Enum.Font.GothamMedium,bold=Enum.Font.GothamBold}
	local S={farmOn=false,limit=7,form=1,sent=0,pend={},myOverride="",sel={},marks={},press=0,
		takeLand=false,busy=false,accOn=false,accepted={},
		drOn=false,drInt=1,drMode="finish",drWar=true,drDmg=55,drFired=0,drMsg="",
		lhOn=false,lhThr=35,lhOwn=false,lh={}}
	local R={buyF=nil,sendT=nil,respT=nil,strike=nil,SC=nil}
	local UI={ctrls={}}

	local function set(i,p,v) pcall(function() i[p]=v end) end
	local function cor(p,r) pcall(function() local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r or 6) c.Parent=p end) end
	local function stk(p,c) pcall(function() local s=Instance.new("UIStroke") s.Color=c or C.line s.Thickness=1 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=p end) end
	local function chip(b,on,col) set(b,"BackgroundColor3",on and (col or C.mint) or C.btn) set(b,"TextColor3",on and C.dark or C.txt) end
	local function vp() local cam=workspace.CurrentCamera return cam and cam.ViewportSize or Vector2.new(1280,720) end
	local function croot() return RS:FindFirstChild("Countries") end
	local function map() return workspace:FindFirstChild("Map") end
	local function col(c) if not c then return nil end local ok,v=pcall(function() return c:GetAttribute("color") end) if ok and typeof(v)=="Color3" then return v end end
	local function near(a,b) if not a or not b then return false end return math.abs(a.R-b.R)<0.03 and math.abs(a.G-b.G)<0.03 and math.abs(a.B-b.B)<0.03 end
	local function me()
		local r=croot()
		if S.myOverride~="" and r then local c=r:FindFirstChild(S.myOverride) if c then return c end end
		local ov=plr:FindFirstChild("Country")
		if ov and ov.Value then return ov.Value end
	end
	local function cities()
		local r,l=croot(),{}
		if r then for _,c in ipairs(r:GetChildren()) do local cf=c:FindFirstChild("Cities")
			if cf then for _,x in ipairs(cf:GetChildren()) do
				local ok,h=pcall(function() return x:GetAttribute("tileName")~=nil and type(x:GetAttribute("factories"))=="number" end)
				if ok and h then l[#l+1]=x end
			end end
		end end
		return l
	end
	local function owner(c)
		local r=croot(); if not r then return nil end
		local p,g=c,0
		while p and p.Parent and p.Parent~=r and g<10 do p=p.Parent g+=1 end
		if p and p.Parent==r then return p end
	end
	local function prog(c)
		local f,q=0,0
		pcall(function() f=c:GetAttribute("factories") end)
		pcall(function() q=c:GetAttribute("factoryBuildQueue") end)
		return (type(f)=="number" and f or 0)+(type(q)=="number" and q or 0)
	end
	local function cmax(c) local m=0 pcall(function() m=c:GetAttribute("maxFactories") end) return type(m)=="number" and m or 0 end
	local function isCap(c) local v=false pcall(function() v=c:GetAttribute("isCapital") end) return v==true end
	local function tname(c) local t pcall(function() t=c:GetAttribute("tileName") end) return t end
	local function tileOf(c) local t,m=tname(c),map() return t and m and m:FindFirstChild(t) or nil end
	local function warCols(c)
		local out,r={},croot()
		if not c or not r then return out end
		local d=c:FindFirstChild("Diplomacy"); local e=d and d:FindFirstChild("Enemies")
		if e then for _,ch in ipairs(e:GetChildren()) do local v=col(r:FindFirstChild(ch.Name)) if v then out[#out+1]=v end end end
		return out
	end
	local function tileEnemy(t,myCol,wc)
		local ok,tc=pcall(function() return t.Color end)
		if not ok or typeof(tc)~="Color3" then return false,false end
		if myCol and near(tc,myCol) then return false,true end
		if wc then
			if #wc==0 then return false,false end
			for _,v in ipairs(wc) do if near(tc,v) then return true,false end end
			return false,false
		end
		return true,false
	end
	local function parseMoney(v)
		local s=tostring(v or ""):gsub("[%s,]",""):lower()
		local mult=({k=1e3,m=1e6,b=1e9,t=1e12})[s:sub(-1)]
		if mult then s=s:sub(1,-2) end
		local n=tonumber(s)
		if not n or n~=n or n<0 then return 0 end
		return n*(mult or 1)
	end

	task.spawn(function()
		pcall(function() R.buyF=RS:WaitForChild("Cities",5):WaitForChild("PurchaseFactory",5) end)
		pcall(function() R.sendT=RS:WaitForChild("Diplomacy",5):WaitForChild("TrySendTreaty",5) end)
		pcall(function() R.respT=RS:WaitForChild("Diplomacy",5):WaitForChild("TreatyResponse",5) end)
		pcall(function() R.strike=RS:WaitForChild("Strikes",5):WaitForChild("UseStrike",5) end)
		pcall(function() R.SC=require(RS:WaitForChild("Common",5):WaitForChild("StrikesCommon",5)) end)
	end)

	-- ================= UI =================
	local sg=Instance.new("ScreenGui"); sg.Name="HH_LITE"
	set(sg,"ResetOnSpawn",false); set(sg,"DisplayOrder",999998); set(sg,"IgnoreGuiInset",true); set(sg,"ZIndexBehavior",Enum.ZIndexBehavior.Global); sg.Parent=pg

	UI.pill=Instance.new("TextButton")
	set(UI.pill,"Size",UDim2.new(0,96,0,32)); set(UI.pill,"AnchorPoint",Vector2.new(0,0)); set(UI.pill,"Position",UDim2.fromOffset(10,60))
	set(UI.pill,"BackgroundColor3",C.bg); set(UI.pill,"Text","СКРЫТЬ"); set(UI.pill,"TextColor3",C.amber); set(UI.pill,"TextSize",12); set(UI.pill,"Font",F.bold)
	set(UI.pill,"AutoButtonColor",false); set(UI.pill,"Active",true); set(UI.pill,"ZIndex",60); UI.pill.Parent=sg
	cor(UI.pill,8); stk(UI.pill,C.amber)

	UI.panel=Instance.new("Frame")
	set(UI.panel,"Size",UDim2.new(0,282,0,268)); set(UI.panel,"AnchorPoint",Vector2.new(0,0))
	set(UI.panel,"BackgroundColor3",C.bg); set(UI.panel,"BackgroundTransparency",0.03); set(UI.panel,"Active",true); set(UI.panel,"ClipsDescendants",true); set(UI.panel,"ZIndex",30); UI.panel.Parent=sg
	cor(UI.panel,10); stk(UI.panel,C.line)

	UI.head=Instance.new("Frame")
	set(UI.head,"Size",UDim2.new(1,0,0,34)); set(UI.head,"BackgroundColor3",C.sur); set(UI.head,"BorderSizePixel",0); set(UI.head,"Active",true); set(UI.head,"ZIndex",31); UI.head.Parent=UI.panel
	cor(UI.head,10)
	local title=Instance.new("TextLabel")
	set(title,"Size",UDim2.new(1,-80,1,0)); set(title,"Position",UDim2.fromOffset(10,0)); set(title,"BackgroundTransparency",1)
	set(title,"Text","⋮⋮  HH lite"); set(title,"TextColor3",C.mut); set(title,"TextSize",12); set(title,"Font",F.bold); set(title,"TextXAlignment",Enum.TextXAlignment.Left); set(title,"ZIndex",32); title.Parent=UI.head
	UI.hide=Instance.new("TextButton")
	set(UI.hide,"Size",UDim2.new(0,62,0,22)); set(UI.hide,"Position",UDim2.new(1,-68,0,6)); set(UI.hide,"BackgroundColor3",C.btn)
	set(UI.hide,"Text","СКРЫТЬ"); set(UI.hide,"TextColor3",C.txt); set(UI.hide,"TextSize",10); set(UI.hide,"Font",F.med); set(UI.hide,"AutoButtonColor",false); set(UI.hide,"BorderSizePixel",0); set(UI.hide,"ZIndex",33); UI.hide.Parent=UI.head
	cor(UI.hide,5); stk(UI.hide,C.line); table.insert(UI.ctrls,UI.hide)

	local tabBar=Instance.new("Frame")
	set(tabBar,"Size",UDim2.new(1,-12,0,26)); set(tabBar,"Position",UDim2.fromOffset(6,38)); set(tabBar,"BackgroundTransparency",1); set(tabBar,"ZIndex",31); tabBar.Parent=UI.panel
	local tl=Instance.new("UIListLayout"); tl.FillDirection=Enum.FillDirection.Horizontal; tl.Padding=UDim.new(0,4); tl.SortOrder=Enum.SortOrder.LayoutOrder; tl.Parent=tabBar
	UI.tabs={}
	for i,n in ipairs({"ФАРМ","ДРУГ","ДРОНЫ","HP"}) do
		local b=Instance.new("TextButton")
		b.Size=UDim2.new(0.25,-3,1,0); b.BackgroundColor3=C.btn; b.Text=n; b.TextColor3=C.txt; b.TextSize=11; b.Font=F.med
		b.BorderSizePixel=0; b.AutoButtonColor=false; b.ZIndex=32; b.LayoutOrder=i; b.Parent=tabBar
		cor(b,5); UI.tabs[i]=b; table.insert(UI.ctrls,b)
	end
	local function mkPage()
		local s=Instance.new("ScrollingFrame")
		s.Size=UDim2.new(1,-12,1,-76); s.Position=UDim2.fromOffset(6,70); s.BackgroundTransparency=1; s.BorderSizePixel=0
		s.ScrollBarThickness=4; s.ScrollBarImageColor3=C.amber; s.ScrollBarImageTransparency=0.3
		s.CanvasSize=UDim2.new(0,0,0,0); s.AutomaticCanvasSize=Enum.AutomaticSize.Y; s.ScrollingDirection=Enum.ScrollingDirection.Y
		s.ElasticBehavior=Enum.ElasticBehavior.Never; s.ZIndex=31; s.Visible=false; s.Parent=UI.panel
		local l=Instance.new("UIListLayout"); l.Padding=UDim.new(0,5); l.SortOrder=Enum.SortOrder.LayoutOrder; l.Parent=s
		local p=Instance.new("UIPadding"); p.PaddingRight=UDim.new(0,6); p.PaddingBottom=UDim.new(0,8); p.Parent=s
		return s
	end
	UI.pages={mkPage(),mkPage(),mkPage(),mkPage()}
	local function setTab(i)
		for k,b in ipairs(UI.tabs) do chip(b,k==i,C.amber) end
		for k,s in ipairs(UI.pages) do s.Visible=(k==i) end
	end
	for i,b in ipairs(UI.tabs) do b.MouseButton1Click:Connect(function() setTab(i) end) end

	local function row(page,h)
		local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,h or 26); f.BackgroundTransparency=1; f.ZIndex=31; f.Parent=page
		local l=Instance.new("UIListLayout"); l.FillDirection=Enum.FillDirection.Horizontal; l.Padding=UDim.new(0,4); l.SortOrder=Enum.SortOrder.LayoutOrder; l.Parent=f
		return f
	end
	local function B(p,frac,t,ts)
		local b=Instance.new("TextButton"); b.Size=UDim2.new(frac,-4,1,0); b.BackgroundColor3=C.btn; b.Text=t; b.TextColor3=C.txt
		b.TextSize=ts or 11; b.Font=F.med; b.BorderSizePixel=0; b.AutoButtonColor=false; b.ZIndex=32; b.Parent=p
		cor(b,5); stk(b,C.line); table.insert(UI.ctrls,b); return b
	end
	local function I(p,frac,d,ph)
		local t=Instance.new("TextBox"); t.Size=UDim2.new(frac,-4,1,0); t.BackgroundColor3=C.sur; t.Text=d or ""; t.PlaceholderText=ph or ""
		t.TextColor3=C.txt; t.PlaceholderColor3=C.mut; t.TextSize=11; t.Font=F.mono; t.ClearTextOnFocus=false; t.BorderSizePixel=0; t.ZIndex=32; t.Parent=p
		cor(t,5); stk(t,C.line); table.insert(UI.ctrls,t); return t
	end
	local function L(p,h)
		local f=Instance.new("Frame"); f.Size=UDim2.new(1,0,0,h or 16); f.BackgroundTransparency=1; f.ZIndex=31; f.Parent=p
		local t=Instance.new("TextLabel"); t.Size=UDim2.new(1,0,1,0); t.BackgroundTransparency=1; t.Text=""; t.TextColor3=C.mut
		t.TextSize=10; t.Font=F.mono; t.TextXAlignment=Enum.TextXAlignment.Left; t.TextWrapped=true; t.ZIndex=32; t.Parent=f
		return t
	end

	-- ФАРМ
	local a1=row(UI.pages[1],26); UI.myIn=I(a1,0.68,"","моя страна"); UI.autoB=B(a1,0.32,"УЗНАТЬ")
	UI.myInfo=L(UI.pages[1],16)
	local a2=row(UI.pages[1],28); UI.farmB=B(a2,0.54,"ФАРМ: ВЫКЛ"); UI.limIn=I(a2,0.2,"7","лимит"); UI.maxB=B(a2,0.26,"MAX")
	UI.farmInfo=L(UI.pages[1],30)
	-- ДРУГ
	local b1=row(UI.pages[2],26); UI.friendIn=I(b1,1,"","страна друга")
	local b2=row(UI.pages[2],26); UI.thrIn=I(b2,0.22,"7","порог"); UI.cntIn=I(b2,0.22,"20","кол-во"); UI.hlB=B(b2,0.56,"ПОДСВЕТ")
	local b3=row(UI.pages[2],26); UI.clrB=B(b3,0.5,"СНЯТЬ"); UI.landB=B(b3,0.5,"СУША: ВЫКЛ",10)
	local b4=row(UI.pages[2],26); UI.monIn=I(b4,1,"","деньги (пусто = 90%)")
	local b5=row(UI.pages[2],28); UI.reqB=B(b5,0.5,"ЗАПРОС"); UI.giveB=B(b5,0.5,"ОТДАТЬ")
	UI.trInfo=L(UI.pages[2],18)
	local b6=row(UI.pages[2],26); UI.wlIn=I(b6,0.64,"","принятие от (,)"); UI.accB=B(b6,0.36,"ПРИЁМ",10)
	-- ДРОНЫ
	local d1=row(UI.pages[3],28); UI.drB=B(d1,0.62,"ДРОНЫ: ВЫКЛ"); UI.drIn=I(d1,0.38,"1","сек")
	local d2=row(UI.pages[3],26); UI.drModeB=B(d2,1,"РЕЖИМ: ДОБИВАТЬ",10)
	local d3=row(UI.pages[3],26); UI.drDmgIn=I(d3,0.4,"55","урон"); UI.warB=B(d3,0.6,"ТОЛЬКО ВОЙНА",10)
	UI.drInfo=L(UI.pages[3],34)
	-- HP
	local h1=row(UI.pages[4],28); UI.lhB=B(h1,0.56,"LOW HP: ВЫКЛ",10); UI.lhIn=I(h1,0.2,"35","HP"); UI.ownB=B(h1,0.24,"СВОИ",10)
	UI.lhInfo=L(UI.pages[4],16)
	local h2=row(UI.pages[4],28); UI.stopB=B(h2,1,"СТОП ВСЁ"); set(UI.stopB,"TextColor3",C.red)
	setTab(1); chip(UI.warB,true,C.amber); chip(UI.drModeB,true,C.amber)

	-- ================= ДРАГ =================
	local D={obj=nil,pill=false,moved=false,start=nil,base=nil}
	local function rect(p,o)
		if not o or not o.Visible then return false end
		local a,s=o.AbsolutePosition,o.AbsoluteSize
		return p.X>=a.X and p.X<=a.X+s.X and p.Y>=a.Y and p.Y<=a.Y+s.Y
	end
	local function syncPill()
		UI.pill.Text=UI.panel.Visible and "СКРЫТЬ" or "ВЕРНУТЬ"
		UI.pill.TextColor3=UI.panel.Visible and C.mut or C.amber
	end
	local function togglePanel() UI.panel.Visible=not UI.panel.Visible syncPill() end
	local function beginDrag(obj,pos,isPill)
		local ap=obj.AbsolutePosition
		obj.AnchorPoint=Vector2.new(0,0)
		obj.Position=UDim2.fromOffset(ap.X,ap.Y)
		D.obj,D.pill,D.moved=obj,isPill,false
		D.start=Vector2.new(pos.X,pos.Y)
		D.base=Vector2.new(ap.X,ap.Y)
	end
	local function moveDrag(pos)
		if not D.obj then return end
		local d=Vector2.new(pos.X,pos.Y)-D.start
		if not D.moved and (math.abs(d.X)>3 or math.abs(d.Y)>3) then D.moved=true end
		if not D.moved then return end
		local v,s=vp(),D.obj.AbsoluteSize
		D.obj.Position=UDim2.fromOffset(math.clamp(D.base.X+d.X,2,math.max(2,v.X-s.X-2)),math.clamp(D.base.Y+d.Y,2,math.max(2,v.Y-s.Y-2)))
	end
	track(UIS.InputBegan:Connect(function(i)
		local t=i.UserInputType
		if t~=Enum.UserInputType.Touch and t~=Enum.UserInputType.MouseButton1 then return end
		if D.obj then return end
		local p=Vector2.new(i.Position.X,i.Position.Y)
		if rect(p,UI.pill) then beginDrag(UI.pill,p,true) return end
		if UI.panel.Visible and rect(p,UI.panel) then
			if rect(p,UI.hide) then return end
			if rect(p,UI.head) then beginDrag(UI.panel,p,false) return end
			for _,c in ipairs(UI.ctrls) do if rect(p,c) then return end end
			for _,pg2 in ipairs(UI.pages) do if pg2.Visible and rect(p,pg2) then return end end
			beginDrag(UI.panel,p,false)
		end
	end))
	track(UIS.InputChanged:Connect(function(i)
		if not D.obj then return end
		local t=i.UserInputType
		if t~=Enum.UserInputType.Touch and t~=Enum.UserInputType.MouseMovement then return end
		moveDrag(i.Position)
	end))
	track(UIS.InputEnded:Connect(function(i)
		if not D.obj then return end
		local t=i.UserInputType
		if t~=Enum.UserInputType.Touch and t~=Enum.UserInputType.MouseButton1 then return end
		if D.pill and not D.moved then togglePanel() end
		D.obj=nil
	end))
	UI.hide.MouseButton1Click:Connect(function() UI.panel.Visible=false syncPill() end)
	UI.pill.MouseButton1Click:Connect(function() if not D.moved then togglePanel() end end)
	task.defer(function()
		local v=vp()
		UI.panel.Position=UDim2.fromOffset(math.max(8,v.X-292),60)
		syncPill()
	end)

	-- ================= маркеры =================
	local function marker(tile,text,size)
		local ok,g=pcall(function()
			local b=Instance.new("BillboardGui")
			b.Adornee=tile; b.Size=size or UDim2.new(0,52,0,28); b.AlwaysOnTop=true; b.Active=false; b.LightInfluence=0
			b.StudsOffset=Vector3.new(0,2.4,0); b.Parent=tile
			local f=Instance.new("Frame"); f.Name="Bg"; f.Size=UDim2.new(1,0,1,0); f.BackgroundColor3=C.bg; f.BackgroundTransparency=0.2; f.BorderSizePixel=0; f.Active=false; f.Parent=b
			cor(f,5); stk(f,C.amber)
			local t=Instance.new("TextLabel"); t.Name="V"; t.Size=UDim2.new(1,0,1,0); t.BackgroundTransparency=1; t.Text=text
			t.TextColor3=C.txt; t.TextSize=11; t.Font=F.mono; t.Active=false; t.Parent=f
			regW(b); return b
		end)
		return ok and g or nil
	end
	local function clearMarks()
		for _,m in ipairs(S.marks) do pcall(function() m:Destroy() end) end
		S.marks={}; S.sel={}
	end
	local function highlight()
		clearMarks()
		local r=croot()
		local f=r and r:FindFirstChild((UI.friendIn.Text or ""):match("^%s*(.-)%s*$"))
		if not f then UI.trInfo.Text="нет страны друга" return end
		S.press+=1
		local n=math.clamp(math.floor(tonumber(UI.cntIn.Text) or 20),1,200)
		local th=tonumber(UI.thrIn.Text) or 7
		local cand,total={},0
		for _,c in ipairs(cities()) do
			if owner(c)==f and not isCap(c) then
				total+=1
				if prog(c)<th then cand[#cand+1]={c=c,e=prog(c)} end
			end
		end
		table.sort(cand,function(a,b) return a.e<b.e end)
		local drawn=0
		if #cand>0 then
			local off=((S.press-1)*n)%#cand
			for i=0,math.min(n,#cand)-1 do
				local c=cand[(off+i)%#cand+1].c
				local t=tileOf(c)
				local g=t and marker(t,prog(c).."/"..cmax(c))
				if g then S.marks[#S.marks+1]=g S.sel[#S.sel+1]=c drawn+=1 end
			end
		end
		UI.trInfo.Text=("подсвет %d/%d #%d"):format(drawn,total,S.press)
	end

	-- ================= фарм =================
	local function fire(c,form)
		if not R.buyF then return end
		if form==1 then pcall(function() R.buyF:FireServer(c) end)
		elseif form==2 then pcall(function() R.buyF:FireServer(c.Name) end)
		else pcall(function() R.buyF:FireServer(c.Name,c.Parent.Parent.Name) end) end
	end
	local function farmTick()
		local m=me()
		if not m then UI.farmInfo.Text="нет страны — УЗНАТЬ или впиши" return end
		if not R.buyF then UI.farmInfo.Text="нет remote заводов" return end
		local lim=(S.limit=="max") and 999 or S.limit
		local need,built=0,0
		for _,c in ipairs(cities()) do
			if owner(c)==m and not isCap(c) then
				local e=prog(c)
				local target=math.min(lim,cmax(c))
				local p=S.pend[c]
				local left=(p and os.clock()-p.t<3) and p.n or 0
				local want=target-e-left
				if want>0 then
					need+=want
					local before=prog(c)
					fire(c,S.form)
					S.pend[c]={n=left+1,t=os.clock()}
					S.sent+=1
					task.wait(0.05)
					if prog(c)>before then built+=1 end
				end
			end
		end
		if S.sent>0 and built==0 and need>0 and S.form<3 then S.form+=1 end
		UI.farmInfo.Text=("осталось %d | отправ %d | f%d"):format(need,S.sent,S.form)
	end

	-- ================= договоры =================
	local function friendMoney(f)
		for _,k in ipairs({"money","Money","treasury","cash","balance"}) do
			local ok,v=pcall(function() return f:GetAttribute(k) end)
			if ok and type(v)=="number" and v>0 then return v end
		end
		return 0
	end
	local function emptyTiles(co)
		local out,m,cc={},map(),col(co)
		if not m or not cc then return out end
		local ct={}
		for _,x in ipairs(cities()) do local t=tname(x) if t then ct[t]=true end end
		for _,t in ipairs(m:GetChildren()) do
			if t:IsA("BasePart") and not ct[t.Name] then
				local ok,tc=pcall(function() return t.Color end)
				if ok and near(tc,cc) then out[#out+1]=t.Name end
			end
		end
		return out
	end
	local function send(f,data)
		if not R.sendT then return false end
		if R.sendT:IsA("RemoteFunction") then
			local ok,res=pcall(function() return R.sendT:InvokeServer(f,data) end)
			return ok and res==true
		end
		return (pcall(function() R.sendT:FireServer(f,data) end))
	end
	local function request()
		if S.busy then UI.trInfo.Text="ждём" return end
		local m,r=me(),croot()
		local f=r and r:FindFirstChild((UI.friendIn.Text or ""):match("^%s*(.-)%s*$"))
		if not m or not f or f==m then UI.trInfo.Text="нет друга/страны" return end
		local names={}
		for _,c in ipairs(S.sel) do if owner(c)==f then local t=tname(c) if t then names[#names+1]=t end end end
		local land=S.takeLand and emptyTiles(f) or {}
		if #names==0 and #land==0 then UI.trInfo.Text="подсвети или вкл СУША" return end
		local txt=(UI.monIn.Text or ""):gsub("[%s,]","")
		local money=(txt=="") and math.floor(friendMoney(f)*0.9) or parseMoney(txt)
		S.busy=true
		task.spawn(function()
			if #names>0 then
				UI.trInfo.Text="шлю города "..#names
				send(f,{takeTiles=names,giveTiles={},money=money,treatyType="Demand",manpower=0,puppet=false})
				money=0
				task.wait(1)
			end
			local i=1
			while i<=#land and alive() do
				local chunk={}
				for j=i,math.min(i+59,#land) do chunk[#chunk+1]=land[j] end
				UI.trInfo.Text=("суша %d/%d"):format(math.min(i+59,#land),#land)
				send(f,{takeTiles=chunk,giveTiles={},money=money,treatyType="Demand",manpower=0,puppet=false})
				money=0
				i+=60
				task.wait(1)
			end
			UI.trInfo.Text="готово"
			S.busy=false
		end)
	end
	local function give()
		if S.busy then UI.trInfo.Text="ждём" return end
		local m,r=me(),croot()
		local f=r and r:FindFirstChild((UI.friendIn.Text or ""):match("^%s*(.-)%s*$"))
		if not m or not f or f==m then UI.trInfo.Text="нет друга/страны" return end
		local tiles={}
		for _,c in ipairs(cities()) do if owner(c)==m and not isCap(c) then local t=tname(c) if t then tiles[#tiles+1]=t end end end
		for _,n in ipairs(emptyTiles(m)) do tiles[#tiles+1]=n end
		if #tiles==0 then UI.trInfo.Text="нечего отдавать" return end
		S.busy=true
		task.spawn(function()
			UI.trInfo.Text="отдаю "..#tiles
			send(f,{takeTiles={},giveTiles=tiles,money=0,treatyType="Aid",manpower=0,puppet=false})
			task.wait(1)
			UI.trInfo.Text="отдано"
			S.busy=false
		end)
	end
	local function acceptScan()
		if not S.accOn or not R.respT then return end
		local m=me()
		local d=m and m:FindFirstChild("Diplomacy")
		local tf=d and d:FindFirstChild("Treaties")
		if not tf then return end
		local wl={}
		for w in (UI.wlIn.Text or ""):gmatch("[^,]+") do wl[w:match("^%s*(.-)%s*$"):lower()]=true end
		for _,t in ipairs(tf:GetChildren()) do
			if wl[t.Name:lower()] and not S.accepted[t] then
				S.accepted[t]=true
				if R.respT:IsA("RemoteFunction") then pcall(function() R.respT:InvokeServer(t,true) end)
				else pcall(function() R.respT:FireServer(t,true) end) end
				UI.trInfo.Text="принято: "..t.Name
			end
		end
		for k in pairs(S.accepted) do if not k.Parent then S.accepted[k]=nil end end
	end

	-- ================= дроны =================
	local function drLevel(m)
		if R.SC and R.SC.GetDroneLevel then local ok,v=pcall(R.SC.GetDroneLevel,m) if ok and type(v)=="number" then return v end end
		return 0
	end
	local function drStock(m)
		if R.SC and R.SC.GetDroneStock then local ok,v=pcall(R.SC.GetDroneStock,m) if ok and type(v)=="number" then return math.floor(v) end end
		return 0
	end
	local function drDamage(lvl,sea)
		if R.SC and type(R.SC.drones)=="table" then
			local t=sea and R.SC.drones.fleetDamage or R.SC.drones.damage
			if type(t)=="table" and type(t[lvl])=="number" then return t[lvl] end
		end
		return S.drDmg
	end
	local function drTarget(m,lvl)
		local mp=map(); if not mp then return nil end
		local myCol=col(m)
		local wc=S.drWar and warCols(m) or nil
		local byTile={}
		if S.drMode=="build" then
			for _,c in ipairs(cities()) do local t=tname(c) if t then byTile[t]=c end end
		end
		local cand={}
		for _,t in ipairs(mp:GetChildren()) do
			if t:IsA("BasePart") then
				local enemy=tileEnemy(t,myCol,wc)
				if enemy then
					if S.drMode=="build" then
						local c=byTile[t.Name]
						if c and owner(c)~=m then
							local ok,hit=pcall(function() return R.SC.GetBuildingHit(t,lvl) end)
							if ok and hit then
								local f=c:GetAttribute("factories")
								cand[#cand+1]={t=t,s=-(type(f)=="number" and f or 0)}
							end
						end
					else
						local sea=t.Name:sub(1,3)=="Sea"
						local dmg=drDamage(lvl,sea)
						for _,u in ipairs(t:GetChildren()) do
							local hp=u:GetAttribute("health")
							if type(hp)~="number" then hp=u:GetAttribute("shipHealth") end
							if type(hp)=="number" and hp>0 then
								if S.drMode=="finish" then
									if hp<=dmg then cand[#cand+1]={t=t,s=hp} end
								else
									cand[#cand+1]={t=t,s=hp}
								end
							end
						end
					end
				end
			end
		end
		if #cand==0 then return nil end
		table.sort(cand,function(a,b) return a.s<b.s end)
		for i=1,math.min(#cand,14) do
			local t=cand[i].t
			local ok1,sel=pcall(R.SC.CanSelectTile,m,t)
			local ok2,reason=pcall(R.SC.GetDroneBlockReason,m,t)
			if ok1 and sel and ok2 and reason==nil then return t end
		end
		return nil
	end
	local function droneTick()
		local m=me()
		if not m then UI.drInfo.Text="нет страны" return end
		if not R.strike or not R.SC then UI.drInfo.Text="нет UseStrike/StrikesCommon" return end
		local lvl=drLevel(m)
		local stock=drStock(m)
		if lvl<1 then UI.drInfo.Text="дроны не изучены" return end
		if stock<1 then UI.drInfo.Text=("дронов 0 | ур %d"):format(lvl) return end
		local t=drTarget(m,lvl)
		if not t then
			UI.drInfo.Text=("дронов %d | ур %d | урон %d | целей нет"):format(stock,lvl,drDamage(lvl,false))
			return
		end
		local ok,res,why=pcall(function() return R.strike:InvokeServer(t,"drone") end)
		if ok and res==true then S.drFired+=1 S.drMsg=t.Name
		elseif ok and type(why)=="string" then S.drMsg=why
		else S.drMsg="отказ" end
		UI.drInfo.Text=("дронов %d | ур %d | урон %d | пуск %d\n%s"):format(stock,lvl,drDamage(lvl,false),S.drFired,S.drMsg)
	end

	-- ================= LOW HP =================
	local function lhDrop(u)
		local e=S.lh[u]; if not e then return end
		pcall(function() if e.bb then e.bb:Destroy() end end)
		pcall(function() if e.edge then e.edge:Destroy() end end)
		S.lh[u]=nil
	end
	local function lhClear() for u in pairs(S.lh) do lhDrop(u) end end
	local function lhEdge()
		local f=Instance.new("Frame")
		f.Size=UDim2.new(0,40,0,40); f.AnchorPoint=Vector2.new(0.5,0.5); f.BackgroundColor3=C.bg; f.BackgroundTransparency=0.2
		f.BorderSizePixel=0; f.Visible=false; f.Active=false; f.ZIndex=20; f.Parent=sg
		cor(f,20); stk(f,C.red)
		local a=Instance.new("TextLabel"); a.Name="A"; a.Size=UDim2.new(1,0,0,18); a.Position=UDim2.fromOffset(0,2); a.BackgroundTransparency=1
		a.Text="▲"; a.TextColor3=C.red; a.TextSize=14; a.Font=F.bold; a.ZIndex=21; a.Parent=f
		local h=Instance.new("TextLabel"); h.Name="H"; h.Size=UDim2.new(1,0,0,14); h.Position=UDim2.fromOffset(0,22); h.BackgroundTransparency=1
		h.Text="0"; h.TextColor3=C.txt; h.TextSize=10; h.Font=F.mono; h.ZIndex=21; h.Parent=f
		return f
	end
	local function lhScan()
		local mp=map(); if not mp then return end
		local m=me()
		local myCol=col(m)
		local found={}
		for _,t in ipairs(mp:GetChildren()) do
			if t:IsA("BasePart") then
				local enemy,own=tileEnemy(t,myCol,nil)
				if (own and S.lhOwn) or enemy then
					for _,u in ipairs(t:GetChildren()) do
						local hp=u:GetAttribute("health")
						if type(hp)~="number" then hp=u:GetAttribute("shipHealth") end
						if type(hp)=="number" and hp>0 and hp<=S.lhThr then
							local p=u:IsA("BasePart") and u or (u:IsA("Model") and (u.PrimaryPart or u:FindFirstChildWhichIsA("BasePart",true)))
							if p then found[#found+1]={u=u,h=hp,p=p} end
						end
					end
				end
			end
		end
		table.sort(found,function(a,b) return a.h<b.h end)
		local keep={}
		for i=1,math.min(#found,20) do
			local it=found[i]; keep[it.u]=true
			local e=S.lh[it.u]
			if not e then
				e={bb=marker(it.p,"! "..math.floor(it.h),UDim2.new(0,54,0,28)),edge=lhEdge(),ph=math.random()*6}
				S.lh[it.u]=e
			end
			e.p=it.p
			local b=e.bb and e.bb:FindFirstChild("Bg")
			local v=b and b:FindFirstChild("V")
			if v then v.Text="! "..math.floor(it.h) end
			local eh=e.edge:FindFirstChild("H")
			if eh then eh.Text=tostring(math.floor(it.h)) end
		end
		for u in pairs(S.lh) do if not keep[u] then lhDrop(u) end end
		local n=0 for _ in pairs(S.lh) do n+=1 end
		UI.lhInfo.Text=n.." целей"
	end

	-- ================= кнопки =================
	UI.autoB.MouseButton1Click:Connect(function()
		S.myOverride=""
		local c=me()
		if c then UI.myIn.Text=c.Name UI.myInfo.Text="Я: "..c.Name
		else UI.myIn.Text="" UI.myInfo.Text="не найдено — впиши вручную" end
	end)
	UI.myIn.FocusLost:Connect(function()
		local t=(UI.myIn.Text or ""):match("^%s*(.-)%s*$")
		local r=croot()
		if t=="" then S.myOverride="" UI.myInfo.Text="авто" return end
		local c=r and r:FindFirstChild(t)
		if c then S.myOverride=c.Name UI.myIn.Text=c.Name UI.myInfo.Text="Я: "..c.Name
		else UI.myInfo.Text="нет страны: "..t end
	end)
	UI.farmB.MouseButton1Click:Connect(function()
		S.farmOn=not S.farmOn chip(UI.farmB,S.farmOn)
		UI.farmB.Text=S.farmOn and "ФАРМ: ВКЛ" or "ФАРМ: ВЫКЛ"
	end)
	UI.maxB.MouseButton1Click:Connect(function()
		S.limit=(S.limit=="max") and 7 or "max"
		chip(UI.maxB,S.limit=="max",C.amber)
		UI.limIn.Text=(S.limit=="max") and "MAX" or "7"
	end)
	UI.limIn.FocusLost:Connect(function()
		local t=(UI.limIn.Text or ""):lower()
		if t=="max" then S.limit="max" chip(UI.maxB,true,C.amber)
		else S.limit=math.clamp(math.floor(tonumber(t) or 7),1,50) chip(UI.maxB,false) UI.limIn.Text=tostring(S.limit) end
	end)
	UI.hlB.MouseButton1Click:Connect(highlight)
	UI.clrB.MouseButton1Click:Connect(function() clearMarks() UI.trInfo.Text="снято" end)
	UI.landB.MouseButton1Click:Connect(function()
		S.takeLand=not S.takeLand chip(UI.landB,S.takeLand)
		UI.landB.Text=S.takeLand and "СУША: ВКЛ" or "СУША: ВЫКЛ"
	end)
	UI.reqB.MouseButton1Click:Connect(request)
	UI.giveB.MouseButton1Click:Connect(give)
	UI.accB.MouseButton1Click:Connect(function() S.accOn=not S.accOn chip(UI.accB,S.accOn) end)
	UI.drB.MouseButton1Click:Connect(function()
		S.drOn=not S.drOn chip(UI.drB,S.drOn)
		UI.drB.Text=S.drOn and "ДРОНЫ: ВКЛ" or "ДРОНЫ: ВЫКЛ"
	end)
	UI.drIn.FocusLost:Connect(function()
		S.drInt=math.clamp(tonumber(UI.drIn.Text) or 1,0.5,30)
		UI.drIn.Text=tostring(S.drInt)
	end)
	UI.drModeB.MouseButton1Click:Connect(function()
		if S.drMode=="finish" then S.drMode="units" elseif S.drMode=="units" then S.drMode="build" else S.drMode="finish" end
		UI.drModeB.Text=(S.drMode=="finish" and "РЕЖИМ: ДОБИВАТЬ") or (S.drMode=="units" and "РЕЖИМ: ЮНИТЫ") or "РЕЖИМ: ЗДАНИЯ (-2 зав)"
	end)
	UI.drDmgIn.FocusLost:Connect(function()
		S.drDmg=math.clamp(math.floor(tonumber(UI.drDmgIn.Text) or 55),1,500)
		UI.drDmgIn.Text=tostring(S.drDmg)
	end)
	UI.warB.MouseButton1Click:Connect(function()
		S.drWar=not S.drWar chip(UI.warB,S.drWar,C.amber)
		UI.warB.Text=S.drWar and "ТОЛЬКО ВОЙНА" or "ВСЕ ВРАГИ"
	end)
	UI.lhB.MouseButton1Click:Connect(function()
		S.lhOn=not S.lhOn chip(UI.lhB,S.lhOn)
		UI.lhB.Text=S.lhOn and "LOW HP: ВКЛ" or "LOW HP: ВЫКЛ"
		if not S.lhOn then lhClear() UI.lhInfo.Text="выкл" end
	end)
	UI.lhIn.FocusLost:Connect(function()
		S.lhThr=math.clamp(math.floor(tonumber(UI.lhIn.Text) or 35),1,100)
		UI.lhIn.Text=tostring(S.lhThr)
	end)
	UI.ownB.MouseButton1Click:Connect(function() S.lhOwn=not S.lhOwn chip(UI.ownB,S.lhOwn) end)
	UI.stopB.MouseButton1Click:Connect(function()
		S.farmOn,S.drOn,S.lhOn,S.accOn=false,false,false,false
		chip(UI.farmB,false) UI.farmB.Text="ФАРМ: ВЫКЛ"
		chip(UI.drB,false) UI.drB.Text="ДРОНЫ: ВЫКЛ"
		chip(UI.lhB,false) UI.lhB.Text="LOW HP: ВЫКЛ"
		chip(UI.accB,false)
		lhClear() clearMarks()
		UI.trInfo.Text="стоп"
	end)

	-- ================= циклы =================
	local atan2=math.atan2 or function(y,x) return math.atan(y,x) end
	track(RunS.RenderStepped:Connect(function()
		if not alive() or not S.lhOn then return end
		local cam=workspace.CurrentCamera; if not cam then return end
		local v=cam.ViewportSize
		local cx,cy=v.X/2,v.Y/2
		local hw,hh=cx-40,cy-40
		local t=os.clock()
		for u,e in pairs(S.lh) do
			if not u.Parent or not e.p or not e.p.Parent then lhDrop(u) continue end
			local sp,on=cam:WorldToViewportPoint(e.p.Position)
			local inside=on and sp.Z>0 and sp.X>=8 and sp.X<=v.X-8 and sp.Y>=8 and sp.Y<=v.Y-8
			if inside then
				if e.bb then e.bb.Enabled=true e.bb.StudsOffset=Vector3.new(0,2.4+0.22*math.sin(t*3+e.ph),0) end
				e.edge.Visible=false
			else
				if e.bb then e.bb.Enabled=false end
				local d=Vector2.new(sp.X-cx,sp.Y-cy)
				if sp.Z<=0 then d=-d end
				if d.Magnitude<1 then d=Vector2.new(0,-1) end
				d=d.Unit
				local ax,ay=math.max(math.abs(d.X),1e-4),math.max(math.abs(d.Y),1e-4)
				local k=math.min(hw/ax,hh/ay)
				e.edge.Position=UDim2.fromOffset(cx+d.X*k,cy+d.Y*k)
				local a=e.edge:FindFirstChild("A")
				if a then a.Rotation=math.deg(atan2(d.Y,d.X))+90 end
				e.edge.Visible=true
			end
		end
	end))
	task.spawn(function() while alive() do if S.farmOn then pcall(farmTick) end task.wait(0.4) end end)
	task.spawn(function() while alive() do if S.drOn then pcall(droneTick) end task.wait(S.drInt) end end)
	task.spawn(function() while alive() do if S.lhOn then pcall(lhScan) end pcall(acceptScan) task.wait(0.5) end end)
	task.spawn(function()
		while alive() do
			task.wait(2)
			if S.myOverride=="" then
				local c=me()
				if c then
					UI.myInfo.Text="Я: "..c.Name
					if (UI.myIn.Text or "")=="" then UI.myIn.Text=c.Name end
				else
					UI.myInfo.Text="страна не определена"
				end
			end
			if R.SC and type(R.SC.drones)=="table" and type(R.SC.drones.damage)=="table" then
				local m=me()
				if m then
					local v=R.SC.drones.damage[drLevel(m)]
					if type(v)=="number" and v>0 and (UI.drDmgIn.Text or "")~=tostring(v) then
						S.drDmg=v UI.drDmgIn.Text=tostring(v)
					end
				end
			end
			local cam=workspace.CurrentCamera
			if cam then
				local v,s=cam.ViewportSize,UI.panel.AbsoluteSize
				local ap=UI.panel.AbsolutePosition
				if ap.X>v.X-20 or ap.Y>v.Y-20 or ap.X+s.X<20 or ap.Y+s.Y<20 then
					UI.panel.Position=UDim2.fromOffset(math.clamp(ap.X,2,math.max(2,v.X-s.X-2)),math.clamp(ap.Y,2,math.max(2,v.Y-s.Y-2)))
				end
			end
		end
	end)
	print("HH LITE v6 OK")
end
local ok,err=pcall(main)
if not ok then warn("HH LITE v6 ERR: "..tostring(err)) end
