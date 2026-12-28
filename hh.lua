-- HH lite v19 · farm fix: class-aware remote + server reasons + money guard
print("HH LITE V19 START")
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local RunS=game:GetService("RunService")
local plr=Players.LocalPlayer
local PG=plr:WaitForChild("PlayerGui")
local GEN=(_G.__HH_GEN or 0)+1
_G.__HH_GEN=GEN
local function alive() return _G.__HH_GEN==GEN end
for _,c in ipairs(_G.__HH_C or {}) do pcall(function() c:Disconnect() end) end
_G.__HH_C={}
local function track(c) table.insert(_G.__HH_C,c) return c end
for _,g in ipairs(_G.__HH_W or {}) do pcall(function() g:Destroy() end) end
_G.__HH_W={}
local function regW(g) table.insert(_G.__HH_W,g) return g end
for _,n in ipairs({"HH_LITE","HH_LOWHP","HH_AUTODRONE","HH_DRONEDBG","HH_MEGADUMP"}) do local g=PG:FindFirstChild(n) if g then g:Destroy() end end

local function main()
local C={bg=Color3.fromRGB(18,20,26),sur=Color3.fromRGB(26,29,38),btn=Color3.fromRGB(38,42,54),line=Color3.fromRGB(58,64,80),txt=Color3.fromRGB(226,232,240),mut=Color3.fromRGB(140,150,168),amber=Color3.fromRGB(224,175,104),mint=Color3.fromRGB(126,196,152),red=Color3.fromRGB(200,110,110),dark=Color3.fromRGB(18,20,26)}
local F={mono=Enum.Font.RobotoMono,med=Enum.Font.GothamMedium,bold=Enum.Font.GothamBold}
local S={farmOn=false,farmMode="chaos",limit=7,form=1,formLocked=false,sent=0,grown=0,pend={},lastReason="",probeWatch=nil,probeDead={},
myOverride="",sel={},marks={},press=0,hlThr=7,hlCnt=50,hlLand=120,
takeLand=false,busy=false,accOn=false,accepted={},
drOn=false,drInt=2,drMode="finish",drWar=true,drDmg=55,drFired=0,drMsg="",hpPrev={},
lhOn=false,lhThr=35,lhOwn=false,lhWar=true,lh={},pick=nil,lastTile=nil}
local R={buyF=nil,sendT=nil,respT=nil,strike=nil,SC=nil}
local UI={ctrls={}}
local function set(i,p,v) pcall(function() i[p]=v end) end
local function cor(p,r) pcall(function() local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r or 6) c.Parent=p end) end
local function stk(p,c) pcall(function() local s=Instance.new("UIStroke") s.Color=c or C.line s.Thickness=1 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=p end) end
local function chip(b,on,col) set(b,"BackgroundColor3",on and (col or C.mint) or C.btn) set(b,"TextColor3",on and C.dark or C.txt) end

task.spawn(function()
	pcall(function() R.buyF=RS:WaitForChild("Cities",6):WaitForChild("PurchaseFactory",6) end)
	pcall(function() R.sendT=RS:WaitForChild("Diplomacy",6):WaitForChild("TrySendTreaty",6) end)
	pcall(function() R.respT=RS:WaitForChild("Diplomacy",6):WaitForChild("TreatyResponse",6) end)
	pcall(function() R.strike=RS:WaitForChild("Strikes",6):WaitForChild("UseStrike",6) end)
	pcall(function() R.SC=require(RS:WaitForChild("Common",6):WaitForChild("StrikesCommon",6)) end)
	if not R.buyF then pcall(function() local hit=nil local function scan(o,d) if d>3 or hit then return end for _,ch in ipairs(o:GetChildren()) do if ch.Name=="PurchaseFactory" then hit=ch return end scan(ch,d+1) end end scan(RS,0) if hit then R.buyF=hit end end) end
end)

local function croot() return RS:FindFirstChild("Countries") end
local function map() return workspace:FindFirstChild("Map") end
local function col(c) if not c then return nil end local ok,v=pcall(function() return c:GetAttribute("color") end) if ok and typeof(v)=="Color3" then return v end end
local function near(a,b) if not a or not b then return false end return math.abs(a.R-b.R)<0.03 and math.abs(a.G-b.G)<0.03 and math.abs(a.B-b.B)<0.03 end
local function findCountry(name)
	local r=croot()
	if not r or type(name)~="string" then return nil end
	local t=name:match("^%s*(.-)%s*$")
	if t=="" then return nil end
	local exact=r:FindFirstChild(t)
	if exact then return exact end
	local low=t:lower()
	for _,c in ipairs(r:GetChildren()) do if c.Name:lower()==low then return c end end
	return nil
end
local function me()
	local r=croot()
	if S.myOverride~="" and r then local c=r:FindFirstChild(S.myOverride) if c then return c end end
	local ov=plr:FindFirstChild("Country")
	if ov and ov.Value then return ov.Value end
	local top=PG:FindFirstChild("TopScreen")
	if top and r then
		local best,f=nil,nil
		pcall(function() for _,d in ipairs(top:GetDescendants()) do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible then
				local o1,t=pcall(function() return d.Text end) local o2,y=pcall(function() return d.AbsolutePosition.Y end)
				if o1 and o2 and type(t)=="string" and y>=0 and y<200 then
					local c=r:FindFirstChild(t:match("^%s*(.-)%s*$"))
					if c and (not best or y<best) then best=y f=c end
				end
			end
		end end)
		if f then return f end
	end
	return nil
end
local function cityList(co)
	local out={}
	local cf=co and co:FindFirstChild("Cities")
	if cf then for _,c in ipairs(cf:GetChildren()) do if c:GetAttribute("tileName")~=nil then out[#out+1]=c end end end
	return out
end
local function owner(c)
	local r=croot() if not r then return nil end
	local p,g=c,0
	while p and p.Parent and p.Parent~=r and g<10 do p=p.Parent g+=1 end
	if p and p.Parent==r then return p end
end
local function prog(c)
	local f=c:GetAttribute("factories") local q=c:GetAttribute("factoryBuildQueue")
	f=type(f)=="number" and f or 0 q=type(q)=="number" and q or 0
	return f+q,f,q
end
local function cmax(c) local m=c:GetAttribute("maxFactories") return type(m)=="number" and m or 0 end
local function isCap(c) return c:GetAttribute("isCapital")==true end
local function tileFor(c)
	local tn=c:GetAttribute("tileName")
	if tn==nil then return nil end
	local m=map()
	return m and m:FindFirstChild(tostring(tn)) or nil
end
local function warCols(m)
	local out,r={},croot()
	if not m or not r then return out end
	local d=m:FindFirstChild("Diplomacy") local e=d and d:FindFirstChild("Enemies")
	if e then for _,ch in ipairs(e:GetChildren()) do local v=col(r:FindFirstChild(ch.Name)) if v then out[#out+1]=v end end end
	return out
end
local function parseNum(v)
	local s=tostring(v or ""):gsub("[%s,]",""):lower()
	local mult=({k=1e3,m=1e6,b=1e9,t=1e12})[s:sub(-1)]
	if mult then s=s:sub(1,-2) end
	local n=tonumber(s)
	if not n or n~=n or n<0 then return 0 end
	return n*(mult or 1)
end

-- ================= UI =================
local sg=Instance.new("ScreenGui")
sg.Name="HH_LITE"
set(sg,"ResetOnSpawn",false); set(sg,"DisplayOrder",999998); set(sg,"IgnoreGuiInset",true); set(sg,"ZIndexBehavior",Enum.ZIndexBehavior.Global)
sg.Parent=PG
UI.pill=Instance.new("TextButton")
set(UI.pill,"Size",UDim2.new(0,64,0,34)); set(UI.pill,"AnchorPoint",Vector2.new(0,0)); set(UI.pill,"Position",UDim2.fromOffset(10,60))
set(UI.pill,"BackgroundColor3",C.bg); set(UI.pill,"Text","HH"); set(UI.pill,"TextColor3",C.amber); set(UI.pill,"TextSize",14); set(UI.pill,"Font",F.bold)
set(UI.pill,"AutoButtonColor",false); set(UI.pill,"Active",true); set(UI.pill,"ZIndex",60); UI.pill.Parent=sg
cor(UI.pill,8); stk(UI.pill,C.amber)
UI.panel=Instance.new("Frame")
set(UI.panel,"Size",UDim2.new(0,286,0,286)); set(UI.panel,"AnchorPoint",Vector2.new(0,0))
set(UI.panel,"BackgroundColor3",C.bg); set(UI.panel,"BackgroundTransparency",0.03); set(UI.panel,"Active",true); set(UI.panel,"ClipsDescendants",true); set(UI.panel,"ZIndex",30); UI.panel.Parent=sg
cor(UI.panel,10); stk(UI.panel,C.line)
UI.head=Instance.new("Frame")
set(UI.head,"Size",UDim2.new(1,0,0,40)); set(UI.head,"BackgroundColor3",C.sur); set(UI.head,"BorderSizePixel",0); set(UI.head,"Active",true); set(UI.head,"ZIndex",31); UI.head.Parent=UI.panel
cor(UI.head,10)
local title=Instance.new("TextLabel")
set(title,"Size",UDim2.new(1,-76,1,0)); set(title,"Position",UDim2.fromOffset(10,0)); set(title,"BackgroundTransparency",1)
set(title,"Text","⋮⋮  HH lite · тяни здесь"); set(title,"TextColor3",C.mut); set(title,"TextSize",12); set(title,"Font",F.bold); set(title,"TextXAlignment",Enum.TextXAlignment.Left); set(title,"ZIndex",32); title.Parent=UI.head
UI.hide=Instance.new("TextButton")
set(UI.hide,"Size",UDim2.new(0,60,0,22)); set(UI.hide,"Position",UDim2.new(1,-66,0,9)); set(UI.hide,"BackgroundColor3",C.btn)
set(UI.hide,"Text","СКРЫТЬ"); set(UI.hide,"TextColor3",C.txt); set(UI.hide,"TextSize",10); set(UI.hide,"Font",F.med); set(UI.hide,"AutoButtonColor",false); set(UI.hide,"BorderSizePixel",0); set(UI.hide,"ZIndex",33); UI.hide.Parent=UI.head
cor(UI.hide,5); stk(UI.hide,C.line); table.insert(UI.ctrls,UI.hide)
local tabBar=Instance.new("Frame")
set(tabBar,"Size",UDim2.new(1,-12,0,24)); set(tabBar,"Position",UDim2.fromOffset(6,44)); set(tabBar,"BackgroundTransparency",1); set(tabBar,"ZIndex",31); tabBar.Parent=UI.panel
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
	s.Size=UDim2.new(1,-12,1,-78); s.Position=UDim2.fromOffset(6,72); s.BackgroundTransparency=1; s.BorderSizePixel=0
	s.ScrollBarThickness=4; s.ScrollBarImageColor3=C.amber; s.ScrollBarImageTransparency=0.25
	s.CanvasSize=UDim2.new(0,0,0,0); s.AutomaticCanvasSize=Enum.AutomaticSize.Y; s.ScrollingDirection=Enum.ScrollingDirection.Y
	s.ElasticBehavior=Enum.ElasticBehavior.Never; s.ZIndex=31; s.Visible=false; s.Parent=UI.panel
	local l=Instance.new("UIListLayout"); l.Padding=UDim.new(0,5); l.SortOrder=Enum.SortOrder.LayoutOrder; l.Parent=s
	local p=Instance.new("UIPadding"); p.PaddingRight=UDim.new(0,6); p.PaddingBottom=UDim.new(0,8); p.Parent=s
	return s
end
UI.pages={mkPage(),mkPage(),mkPage(),mkPage()}
local function setTab(i) for k,b in ipairs(UI.tabs) do chip(b,k==i,C.amber) end for k,s in ipairs(UI.pages) do s.Visible=(k==i) end end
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
local function LB(p,frac,t)
	local l=Instance.new("TextLabel"); l.Size=UDim2.new(frac,-4,1,0); l.BackgroundTransparency=1; l.Text=t
	l.TextColor3=C.mut; l.TextSize=10; l.Font=F.mono; l.TextXAlignment=Enum.TextXAlignment.Left; l.ZIndex=32; l.Parent=p
	return l
end
local function mkStep(rw,frac,def,min,max,get,setv)
	local minus=B(rw,frac*0.22,"−",13)
	local inp=I(rw,frac*0.56,tostring(def),"")
	local plus=B(rw,frac*0.22,"+",13)
	local function refresh() inp.Text=tostring(get()) end
	minus.MouseButton1Click:Connect(function() setv(math.clamp(get()-1,min,max)) refresh() end)
	plus.MouseButton1Click:Connect(function() setv(math.clamp(get()+1,min,max)) refresh() end)
	inp.FocusLost:Connect(function() local n=tonumber(inp.Text) if n then setv(math.clamp(math.floor(n),min,max)) end refresh() end)
	return inp
end
local function mkStepL(page,label,def,min,max,get,setv)
	local f=row(page,26)
	LB(f,0.22,label)
	local minus=B(f,0.16,"−",13)
	local inp=I(f,0.4,tostring(def),"")
	local plus=B(f,0.16,"+",13)
	local function refresh() inp.Text=tostring(get()) end
	minus.MouseButton1Click:Connect(function() setv(math.clamp(get()-1,min,max)) refresh() end)
	plus.MouseButton1Click:Connect(function() setv(math.clamp(get()+1,min,max)) refresh() end)
	inp.FocusLost:Connect(function() local n=tonumber(inp.Text) if n then setv(math.clamp(math.floor(n),min,max)) end refresh() end)
	return inp
end
-- ФАРМ
local a1=row(UI.pages[1],26); UI.myIn=I(a1,0.52,"","моя страна"); UI.autoB=B(a1,0.24,"УЗНАТЬ",10); UI.pickMyB=B(a1,0.24,"КАРТА",10)
UI.myInfo=L(UI.pages[1],16)
local a2=row(UI.pages[1],28); UI.farmB=B(a2,0.5,"ФАРМ: ВЫКЛ"); UI.modeB=B(a2,0.5,"ХАОС",10)
local a3=row(UI.pages[1],26); UI.limIn=mkStep(a3,0.78,7,1,50,function() return S.limit end,function(v) S.limit=v chip(UI.maxB,false,C.amber) end); UI.maxB=B(a3,0.22,"MAX",10)
UI.farmInfo=L(UI.pages[1],30)
-- ДРУГ
local b1=row(UI.pages[2],26); UI.friendIn=I(b1,0.72,"","страна друга"); UI.pickFrB=B(b1,0.28,"КАРТА",10)
mkStepL(UI.pages[2],"ГОР",50,1,500,function() return S.hlCnt end,function(v) S.hlCnt=v end)
mkStepL(UI.pages[2],"СУШ",120,0,500,function() return S.hlLand end,function(v) S.hlLand=v end)
mkStepL(UI.pages[2],"ПОРОГ",7,1,60,function() return S.hlThr end,function(v) S.hlThr=v end)
local b5=row(UI.pages[2],28); UI.hlB=B(b5,0.5,"ПОДСВЕТ"); UI.clrB=B(b5,0.5,"СНЯТЬ")
local b6=row(UI.pages[2],26); UI.landB=B(b6,0.4,"СУША: ВЫКЛ",10); UI.monIn=I(b6,0.6,"","деньги (пусто=90%)")
local b7=row(UI.pages[2],28); UI.reqB=B(b7,0.5,"ЗАПРОС"); UI.giveB=B(b7,0.5,"ОТДАТЬ")
UI.trInfo=L(UI.pages[2],18)
local b8=row(UI.pages[2],26); UI.wlIn=I(b8,0.64,"","принятие от (,)"); UI.accB=B(b8,0.36,"ПРИЁМ",10)
-- ДРОНЫ
local d1=row(UI.pages[3],28); UI.drB=B(d1,0.62,"ДРОНЫ: ВЫКЛ"); UI.drIn=I(d1,0.38,"2","сек")
local d2=row(UI.pages[3],26); UI.drModeB=B(d2,1,"РЕЖИМ: ДОБИВАТЬ",10)
local d3=row(UI.pages[3],26); UI.warB=B(d3,1,"ТОЛЬКО ВОЙНА",10)
UI.drInfo=L(UI.pages[3],32)
-- HP
local h1=row(UI.pages[4],28); UI.lhB=B(h1,0.56,"LOW HP: ВЫКЛ",10); UI.lhIn=I(h1,0.2,"35","HP"); UI.ownB=B(h1,0.24,"СВОИ",10)
local h2=row(UI.pages[4],26); UI.lhWarB=B(h2,1,"LOW HP: ТОЛЬКО ВОЙНА",10)
UI.lhInfo=L(UI.pages[4],16)
local h3=row(UI.pages[4],28); UI.stopB=B(h3,1,"СТОП ВСЁ"); set(UI.stopB,"TextColor3",C.red)
setTab(1); chip(UI.warB,true,C.amber); chip(UI.lhWarB,true,C.amber); chip(UI.modeB,true,C.amber); chip(UI.drModeB,true,C.amber)

-- ================= ДРАГ =================
local D={obj=nil,moved=false,start=nil,base=nil}
local function rect(p,o) if not o or not o.Visible then return false end local a,s=o.AbsolutePosition,o.AbsoluteSize return p.X>=a.X and p.X<=a.X+s.X and p.Y>=a.Y and p.Y<=a.Y+s.Y end
local function vp() local cam=workspace.CurrentCamera return cam and cam.ViewportSize or Vector2.new(1280,720) end
track(UIS.InputBegan:Connect(function(i)
	local t=i.UserInputType
	if t~=Enum.UserInputType.Touch and t~=Enum.UserInputType.MouseButton1 then return end
	if D.obj then return end
	local p=Vector2.new(i.Position.X,i.Position.Y)
	if UI.panel.Visible and rect(p,UI.panel) then
		if rect(p,UI.hide) then return end
		if rect(p,UI.head) then
			local ap=UI.panel.AbsolutePosition
			set(UI.panel,"AnchorPoint",Vector2.new(0,0)); set(UI.panel,"Position",UDim2.fromOffset(ap.X,ap.Y))
			D.obj,D.moved=UI.panel,false; D.start=p; D.base=ap
			return
		end
		for _,c in ipairs(UI.ctrls) do if rect(p,c) then return end end
		for _,pg2 in ipairs(UI.pages) do if pg2.Visible and rect(p,pg2) then return end end
		local ap=UI.panel.AbsolutePosition
		set(UI.panel,"AnchorPoint",Vector2.new(0,0)); set(UI.panel,"Position",UDim2.fromOffset(ap.X,ap.Y))
		D.obj,D.moved=UI.panel,false; D.start=p; D.base=ap
	end
end))
track(UIS.InputChanged:Connect(function(i)
	if not D.obj then return end
	local t=i.UserInputType
	if t~=Enum.UserInputType.Touch and t~=Enum.UserInputType.MouseMovement then return end
	local d=Vector2.new(i.Position.X,i.Position.Y)-D.start
	if math.abs(d.X)>4 or math.abs(d.Y)>4 then D.moved=true end
	if not D.moved then return end
	local v,s=vp(),D.obj.AbsoluteSize
	D.obj.Position=UDim2.fromOffset(math.clamp(D.base.X+d.X,4,math.max(4,v.X-s.X-4)),math.clamp(D.base.Y+d.Y,4,math.max(4,v.Y-s.Y-4)))
end))
track(UIS.InputEnded:Connect(function(i)
	if not D.obj then return end
	local t=i.UserInputType
	if t==Enum.UserInputType.Touch or t==Enum.UserInputType.MouseButton1 then D.obj=nil end
end))
local function syncPill()
	UI.pill.Text=UI.panel.Visible and "×" or "HH"
	UI.pill.TextColor3=UI.panel.Visible and C.mut or C.amber
end
UI.pill.MouseButton1Click:Connect(function() UI.panel.Visible=not UI.panel.Visible syncPill() end)
UI.hide.MouseButton1Click:Connect(function() UI.panel.Visible=false syncPill() end)
task.defer(function() local v=vp() set(UI.panel,"Position",UDim2.fromOffset(math.max(8,v.X-296),60)) syncPill() end)

-- ================= маркеры =================
local function marker(adornee,text,size,tag,strokeCol)
	if not adornee or not adornee.Parent then return nil end
	local ok,g=pcall(function()
		local b=Instance.new("BillboardGui")
		b.Name=tag or "HH_CITY"
		b.Adornee=adornee; b.Size=size or UDim2.fromOffset(64,24); b.AlwaysOnTop=true; b.Active=false; b.LightInfluence=0
		b.StudsOffsetWorldSpace=Vector3.new(0,3,0); set(b,"ResetOnSpawn",false); b.Parent=sg
		local f=Instance.new("Frame"); f.Name="Bg"; f.Size=UDim2.fromScale(1,1); f.BackgroundColor3=C.bg; f.BackgroundTransparency=0.2; f.BorderSizePixel=0; f.Active=false; f.Parent=b
		cor(f,5); stk(f,strokeCol or C.amber)
		local t=Instance.new("TextLabel"); t.Name="V"; t.Size=UDim2.fromScale(1,1); t.BackgroundTransparency=1; t.Text=text
		t.TextColor3=C.txt; t.TextSize=10; t.Font=F.mono; t.Active=false; t.Parent=f
		regW(b); return b
	end)
	return ok and g or nil
end
local function sweepSG(tag) for _,ch in ipairs(sg:GetChildren()) do if ch.Name==tag then ch:Destroy() end end end
local function clearMarks()
	for _,m in ipairs(S.marks) do pcall(function() m:Destroy() end) end
	S.marks={}; S.sel={}
	sweepSG("HH_CITY"); sweepSG("HH_LAND")
end
local function markText(c)
	local _,f,q=prog(c)
	local s=(q>0 and (f.."+"..q) or tostring(f)).."/"..cmax(c)
	local def=c:GetAttribute("defenses")
	if type(def)=="number" and def>0 then s=s.." d"..def end
	if c:GetAttribute("isPort")==true then s=s.." P" end
	if c:GetAttribute("isAirfield")==true then s=s.." A" end
	return s
end
local function emptyTiles(co)
	local out,m,cc={},map(),col(co)
	if not m or not cc then return out end
	local ct={}
	local r=croot()
	if r then for _,c2 in ipairs(r:GetChildren()) do for _,c in ipairs(cityList(c2)) do ct[c:GetAttribute("tileName")]=true end end end
	for _,t in ipairs(m:GetChildren()) do
		if t:IsA("BasePart") and not ct[t.Name] then
			local ok,tc=pcall(function() return t.Color end)
			if ok and near(tc,cc) then out[#out+1]=t.Name end
		end
	end
	return out
end
local function highlight()
	local ok,err=pcall(function()
		clearMarks()
		local f=findCountry(UI.friendIn.Text)
		if not f then UI.trInfo.Text="нет страны друга" return end
		S.press+=1
		local cc=col(f)
		local owned,any={},{}
		for _,c in ipairs(cityList(f)) do
			if not isCap(c) then
				local t=tileFor(c)
				if t and t.Parent then
					local rec={c=c,t=t,e=prog(c)}
					any[#any+1]=rec
					local ok2,tc=pcall(function() return t.Color end)
					if (not cc) or (ok2 and near(tc,cc)) then owned[#owned+1]=rec end
				end
			end
		end
		local src=(#owned>0) and owned or any
		local cand={}
		for _,r in ipairs(src) do if r.e<S.hlThr then cand[#cand+1]=r end end
		local fb=false
		if #cand==0 then fb=true cand=src end
		table.sort(cand,function(a,b) return a.e<b.e end)
		local n=S.hlCnt
		local drawn=0
		if #cand>0 then
			local off=((S.press-1)*n)%#cand
			for i=0,math.min(n,#cand)-1 do
				local r=cand[(off+i)%#cand+1]
				local g=marker(r.t,markText(r.c))
				if g then S.marks[#S.marks+1]=g; S.sel[#S.sel+1]=r.c; drawn+=1 end
			end
		end
		local landN=0
		if S.hlLand>0 then
			local lt=emptyTiles(f)
			local m=map()
			for i=1,math.min(S.hlLand,#lt) do
				local t=m and m:FindFirstChild(lt[i])
				if t then
					local g=marker(t,"СУША",UDim2.fromOffset(38,16),"HH_LAND",C.mut)
					if g then S.marks[#S.marks+1]=g; landN+=1 end
				end
			end
		end
		UI.trInfo.Text=("подсвет %d гор+%d суш (порог<%d)%s #%d"):format(drawn,landN,S.hlThr,fb and " [мин]" or "",S.press)
	end)
	if not ok then UI.trInfo.Text="ERR подсвет: "..tostring(err) end
end

-- ================= выбор страны тапом =================
local function armPick(which)
	if S.pick==which then S.pick=nil else S.pick=which end
	chip(UI.pickMyB,S.pick=="my",C.amber); UI.pickMyB.Text=(S.pick=="my") and "ЖМИ ТАЙЛ" or "КАРТА"
	chip(UI.pickFrB,S.pick=="friend",C.amber); UI.pickFrB.Text=(S.pick=="friend") and "ЖМИ ТАЙЛ" or "КАРТА"
	if S.pick then
		if which=="my" then UI.myInfo.Text="тапни тайл своей страны на карте"
		else UI.trInfo.Text="тапни тайл страны друга на карте" end
	end
end
local function countryOfTile(t)
	if not t then return nil end
	local r=croot()
	if not r then return nil end
	local ok,tc=pcall(function() return t.Color end)
	if ok and typeof(tc)=="Color3" then
		for _,co in ipairs(r:GetChildren()) do
			local cc=col(co)
			if cc and near(tc,cc) then return co end
		end
	end
	for _,co in ipairs(r:GetChildren()) do
		for _,ci in ipairs(cityList(co)) do
			if tostring(ci:GetAttribute("tileName"))==t.Name then return co end
		end
	end
	return nil
end
local function resolvePick(tn)
	local m=map()
	local t=m and m:FindFirstChild(tostring(tn))
	if not t then return end
	local c=countryOfTile(t)
	if not c then
		if S.pick=="my" then UI.myInfo.Text="тайл без владельца" else UI.trInfo.Text="тайл без владельца" end
		return
	end
	if S.pick=="my" then
		S.myOverride=c.Name; UI.myIn.Text=c.Name; UI.myInfo.Text="Я: "..c.Name.." (с карты)"
	else
		UI.friendIn.Text=c.Name; UI.trInfo.Text="друг: "..c.Name.." (с карты)"
	end
	S.pick=nil
	chip(UI.pickMyB,false); UI.pickMyB.Text="КАРТА"
	chip(UI.pickFrB,false); UI.pickFrB.Text="КАРТА"
end

-- ================= ФАРМ (fix v19) =================
local function pendLeft(c) local p=S.pend[c] return (p and os.clock()-p.t<3) and p.n or 0 end
local function myMoney(m) local v=m and m:GetAttribute("money") return type(v)=="number" and v or 0 end
local function factoryPrice(m) local t=m and m:FindFirstChild("Techs") local p=t and t:GetAttribute("factoryPrice") return type(p)=="number" and p or 1000 end
local function callBuy(c,shape)
	local r=R.buyF
	if not r then return nil,"нет remote" end
	local args
	if shape==1 then args={c}
	elseif shape==2 then args={c.Name}
	else local o=owner(c) args={c.Name,(o and o.Name) or ""} end
	if r:IsA("RemoteFunction") then
		local ok,res,reason=pcall(function() return r:InvokeServer(table.unpack(args)) end)
		if not ok then return nil,"err вызова" end
		if res==true then return true,nil end
		if type(res)=="string" and res~="" then return false,res end
		if type(reason)=="string" and reason~="" then return false,reason end
		return false,"отказ"
	end
	local ok=pcall(function() r:FireServer(table.unpack(args)) end)
	if not ok then return nil,"err вызова" end
	return "unknown",nil
end
local function probeRF(c)
	for shape=1,3 do
		local res,why=callBuy(c,shape)
		S.sent+=1
		if res==true then S.form=shape; S.formLocked=true; S.lastReason=""; S.grown+=1 return end
		if res==false then S.form=shape; S.formLocked=true; S.lastReason=why or "отказ" return end
	end
	S.lastReason="err вызова (форма?)"
end
local function probeRE(c)
	local w=S.probeWatch
	if w then
		if os.clock()-w.t0<2 then return end
		if prog(w.city)>w.before then
			S.form=w.shape; S.formLocked=true; S.lastReason=""; S.probeWatch=nil; S.grown+=1
		else
			S.probeDead[w.shape]=true; S.probeWatch=nil
			if S.probeDead[1] and S.probeDead[2] and S.probeDead[3] then
				S.formLocked=true; S.form=1; S.lastReason="сервер молчит (форма?)"
			end
		end
		return
	end
	for _,sh in ipairs({1,2,3}) do
		if not S.probeDead[sh] then
			local before=prog(c)
			callBuy(c,sh)
			S.sent+=1
			S.probeWatch={shape=sh,city=c,before=before,t0=os.clock()}
			return
		end
	end
end
local function farmTick()
	local m=me()
	if not m then UI.farmInfo.Text="нет страны — УЗНАТЬ/КАРТА или впиши" return end
	if not R.buyF then UI.farmInfo.Text="нет remote заводов" return end
	local lim=(S.limit=="max") and 999 or S.limit
	local list,needTotal={},0
	for _,c in ipairs(cityList(m)) do
		if not isCap(c) then
			local want=math.min(lim,cmax(c))-prog(c)-pendLeft(c)
			if want>0 then list[#list+1]={c=c,want=want}; needTotal+=want end
		end
	end
	if #list==0 then
		UI.farmInfo.Text=("в лимите | отправ %d | f%d"):format(S.sent,S.form)
		return
	end
	local price=factoryPrice(m)
	if myMoney(m)<price then
		UI.farmInfo.Text=("мало денег: %d < %d"):format(math.floor(myMoney(m)),price)
		return
	end
	if not S.formLocked then
		if R.buyF:IsA("RemoteFunction") then probeRF(list[1].c) else probeRE(list[1].c) end
		UI.farmInfo.Text=("калибр f%d | отправ %d%s"):format(S.form,S.sent,S.lastReason~="" and (" | "..S.lastReason) or "")
		return
	end
	local isRF=R.buyF:IsA("RemoteFunction")
	local stopAll=false
	for _,it in ipairs(list) do
		local count=(S.farmMode=="calm") and 1 or it.want
		local done=0
		for _=1,count do
			local res,why=callBuy(it.c,S.form)
			S.sent+=1
			if res==true then S.grown+=1; done+=1
			elseif res=="unknown" then done+=1
			else
				S.lastReason=why or "отказ"
				local lw=(why or ""):lower()
				if lw:find("money") or lw:find("manpower") then stopAll=true end
				break
			end
		end
		if done>0 then S.pend[it.c]={n=pendLeft(it.c)+done,t=os.clock()} end
		if stopAll then break end
		task.wait(0.05)
	end
	if S.sent>6 and S.grown==0 and S.lastReason=="" then S.lastReason="сервер молчит (деньги/мп?)" end
	UI.farmInfo.Text=("осталось %d | отправ %d | рост %d | f%d %s%s"):format(needTotal,S.sent,S.grown,S.form,isRF and "RF" or "RE",S.lastReason~="" and (" | "..S.lastReason) or "")
end

-- ================= договоры =================
local function friendMoney(f)
	for _,k in ipairs({"money","Money","treasury","cash","balance"}) do
		local ok,v=pcall(function() return f:GetAttribute(k) end)
		if ok and type(v)=="number" and v>0 then return v end
	end
	return 0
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
	local m=me()
	local f=findCountry(UI.friendIn.Text)
	if not m or not f or f==m then UI.trInfo.Text="нет друга/страны" return end
	local names={}
	for _,c in ipairs(S.sel) do local tn=c:GetAttribute("tileName") if tn then names[#names+1]=tostring(tn) end end
	local land=S.takeLand and emptyTiles(f) or {}
	if #names==0 and #land==0 then UI.trInfo.Text="подсвети или вкл СУША" return end
	local txt=(UI.monIn.Text or "")
	local money=(txt:match("^%s*$")) and math.floor(friendMoney(f)*0.9) or parseNum(txt)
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
	local m=me()
	local f=findCountry(UI.friendIn.Text)
	if not m or not f or f==m then UI.trInfo.Text="нет друга/страны" return end
	local tiles={}
	for _,c in ipairs(cityList(m)) do
		if not isCap(c) then local tn=c:GetAttribute("tileName") if tn then tiles[#tiles+1]=tostring(tn) end end
	end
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
	local pi=m and m:FindFirstChild("ProductionItems")
	local d=pi and pi:FindFirstChild("Drones")
	local s=d and d:GetAttribute("stock")
	return type(s)=="number" and math.floor(s) or 0
end
local function drDamage(lvl,sea)
	if R.SC and type(R.SC.drones)=="table" then
		local t=sea and R.SC.drones.fleetDamage or R.SC.drones.damage
		if type(t)=="table" and type(t[lvl])=="number" then return t[lvl] end
	end
	return S.drDmg
end
local function drTarget(m,lvl)
	local mp=map(); if not mp or not R.SC then return nil end
	local myCol=col(m)
	local wc=S.drWar and warCols(m) or nil
	if S.drWar and #wc==0 then return nil end
	local byTile={}
	if S.drMode=="build" then
		local r=croot()
		if r then for _,co in ipairs(r:GetChildren()) do for _,c in ipairs(cityList(co)) do local tn=c:GetAttribute("tileName") if tn then byTile[tostring(tn)]=c end end end end
	end
	local cand={}
	for _,t in ipairs(mp:GetChildren()) do
		if t:IsA("BasePart") then
			local ok,tc=pcall(function() return t.Color end)
			if ok and typeof(tc)=="Color3" and not (myCol and near(tc,myCol)) then
				local enemy=true
				if wc then enemy=false for _,v in ipairs(wc) do if near(tc,v) then enemy=true break end end end
				if enemy then
					if S.drMode=="build" then
						local c=byTile[t.Name]
						if c then
							local f=c:GetAttribute("factories")
							f=type(f)=="number" and f or 0
							if f>0 then cand[#cand+1]={t=t,cls=2,s=-f} end
						end
					else
						local sea=t.Name:sub(1,3)=="Sea"
						local dmg=drDamage(lvl,sea)
						for _,u in ipairs(t:GetChildren()) do
							local hp=u:GetAttribute("health")
							if type(hp)~="number" then hp=u:GetAttribute("shipHealth") end
							if type(hp)=="number" and hp>0 then
								local st=u:GetAttribute("state")
								local cls=(st=="Retreating" or u:GetAttribute("dieOnNextRetreat")==true) and 0 or ((S.hpPrev[u] and hp<S.hpPrev[u]-0.5) and 1 or 2)
								S.hpPrev[u]=hp
								if S.drMode=="units" or hp<=dmg then cand[#cand+1]={t=t,cls=cls,s=hp} end
							end
						end
					end
				end
			end
		end
	end
	if #cand==0 then return nil end
	table.sort(cand,function(a,b) if a.cls~=b.cls then return a.cls<b.cls end return a.s<b.s end)
	for i=1,math.min(#cand,14) do
		local t=cand[i].t
		local ok1,sel=pcall(R.SC.CanSelectTile,m,t)
		local ok2,reason=pcall(R.SC.GetDroneBlockReason,m,t)
		if ok1 and sel and ok2 and reason==nil then return t,cand[i].cls end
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
	local t,cls=drTarget(m,lvl)
	if not t then UI.drInfo.Text=("дронов %d | ур %d | целей нет"):format(stock,lvl) return end
	local ok,res,why=pcall(function() return R.strike:InvokeServer(t,"drone") end)
	if ok and res==true then
		S.drFired+=1
		S.drMsg=(cls==0 and "отступающий") or (cls==1 and "теряет HP") or ("юнит "..t.Name)
	elseif ok and type(why)=="string" then S.drMsg=why
	else S.drMsg="отказ" end
	UI.drInfo.Text=("дронов %d | ур %d | урон %d | пуск %d\n%s"):format(stock,lvl,drDamage(lvl,false),S.drFired,S.drMsg)
end

-- ================= LOW HP =================
local function lhDrop(u)
	local e=S.lh[u]; if not e then return end
	pcall(function() if e.edge then e.edge:Destroy() end end)
	S.lh[u]=nil
end
local function lhClear()
	for u,e in pairs(S.lh) do pcall(function() e.edge:Destroy() end) end
	S.lh={}
	sweepSG("HH_LHP")
end
local function lhEdge()
	local f=Instance.new("Frame"); f.Size=UDim2.fromOffset(40,40); f.AnchorPoint=Vector2.new(0.5,0.5); f.BackgroundColor3=C.bg; f.BackgroundTransparency=0.2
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
	local m=me(); local myCol=col(m)
	local wc=S.lhWar and warCols(m) or nil
	local found={}
	for _,t in ipairs(mp:GetChildren()) do
		if t:IsA("BasePart") then
			local ok,tc=pcall(function() return t.Color end)
			if ok and typeof(tc)=="Color3" then
				local own=myCol and near(tc,myCol)
				local pass=false
				if own then pass=S.lhOwn
				elseif wc then for _,v in ipairs(wc) do if near(tc,v) then pass=true break end end
				else pass=true end
				if pass then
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
	end
	table.sort(found,function(a,b) return a.h<b.h end)
	local keep={}
	for i=1,math.min(#found,20) do
		local it=found[i]; keep[it.u]=true
		local e=S.lh[it.u]
		if not e then
			e={bb=marker(it.p,"! "..math.floor(it.h),UDim2.fromOffset(52,26),"HH_LHP",C.red),edge=lhEdge(),ph=math.random()*6}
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
	for _,ch in ipairs(sg:GetChildren()) do
		if ch.Name=="HH_LHP" then
			local tracked=false
			for _,e in pairs(S.lh) do if e.bb==ch then tracked=true break end end
			if not tracked then ch:Destroy() end
		end
	end
	local n=0 for _ in pairs(S.lh) do n+=1 end
	UI.lhInfo.Text=n.." целей"
end

-- ================= кнопки =================
UI.autoB.MouseButton1Click:Connect(function()
	S.myOverride=""
	local c=me()
	if c then UI.myIn.Text=c.Name UI.myInfo.Text="Я: "..c.Name
	else UI.myIn.Text="" UI.myInfo.Text="не найдено — впиши или КАРТА" end
end)
UI.pickMyB.MouseButton1Click:Connect(function() armPick("my") end)
UI.pickFrB.MouseButton1Click:Connect(function() armPick("friend") end)
UI.myIn.FocusLost:Connect(function()
	local t=(UI.myIn.Text or ""):match("^%s*(.-)%s*$")
	if t=="" then S.myOverride="" UI.myInfo.Text="авто" return end
	local c=findCountry(t)
	if c then S.myOverride=c.Name UI.myIn.Text=c.Name UI.myInfo.Text="Я: "..c.Name
	else UI.myInfo.Text="нет страны: "..t end
end)
UI.farmB.MouseButton1Click:Connect(function()
	S.farmOn=not S.farmOn
	chip(UI.farmB,S.farmOn)
	UI.farmB.Text=S.farmOn and "ФАРМ: ВКЛ" or "ФАРМ: ВЫКЛ"
end)
UI.modeB.MouseButton1Click:Connect(function()
	S.farmMode=(S.farmMode=="chaos") and "calm" or "chaos"
	chip(UI.modeB,S.farmMode=="chaos",C.amber)
	UI.modeB.Text=S.farmMode=="chaos" and "ХАОС" or "ТИХО"
end)
UI.maxB.MouseButton1Click:Connect(function()
	if S.limit=="max" then S.limit=7 UI.limIn.Text="7" chip(UI.maxB,false,C.amber) UI.maxB.Text="MAX"
	else S.limit="max" UI.limIn.Text="MAX" chip(UI.maxB,true,C.amber) UI.maxB.Text="MAX: ВКЛ" end
end)
UI.hlB.MouseButton1Click:Connect(highlight)
UI.clrB.MouseButton1Click:Connect(function() clearMarks() UI.trInfo.Text="снято" end)
UI.landB.MouseButton1Click:Connect(function()
	S.takeLand=not S.takeLand
	chip(UI.landB,S.takeLand)
	UI.landB.Text=S.takeLand and "СУША: ВКЛ" or "СУША: ВЫКЛ"
end)
UI.reqB.MouseButton1Click:Connect(request)
UI.giveB.MouseButton1Click:Connect(give)
UI.accB.MouseButton1Click:Connect(function() S.accOn=not S.accOn chip(UI.accB,S.accOn) end)
UI.drB.MouseButton1Click:Connect(function()
	S.drOn=not S.drOn
	chip(UI.drB,S.drOn)
	UI.drB.Text=S.drOn and "ДРОНЫ: ВКЛ" or "ДРОНЫ: ВЫКЛ"
end)
UI.drIn.FocusLost:Connect(function() S.drInt=math.clamp(tonumber(UI.drIn.Text) or 2,0.5,30) UI.drIn.Text=tostring(S.drInt) end)
UI.drModeB.MouseButton1Click:Connect(function()
	if S.drMode=="finish" then S.drMode="units" elseif S.drMode=="units" then S.drMode="build" else S.drMode="finish" end
	UI.drModeB.Text=(S.drMode=="finish" and "РЕЖИМ: ДОБИВАТЬ") or (S.drMode=="units" and "РЕЖИМ: ЮНИТЫ") or "РЕЖИМ: ЗДАНИЯ (-2 зав)"
end)
UI.warB.MouseButton1Click:Connect(function() S.drWar=not S.drWar chip(UI.warB,S.drWar,C.amber) UI.warB.Text=S.drWar and "ТОЛЬКО ВОЙНА" or "ВСЕ ВРАГИ" end)
UI.lhB.MouseButton1Click:Connect(function()
	S.lhOn=not S.lhOn
	chip(UI.lhB,S.lhOn)
	UI.lhB.Text=S.lhOn and "LOW HP: ВКЛ" or "LOW HP: ВЫКЛ"
	if not S.lhOn then lhClear() UI.lhInfo.Text="выкл" end
end)
UI.lhIn.FocusLost:Connect(function() S.lhThr=math.clamp(math.floor(tonumber(UI.lhIn.Text) or 35),1,100) UI.lhIn.Text=tostring(S.lhThr) end)
UI.ownB.MouseButton1Click:Connect(function() S.lhOwn=not S.lhOwn chip(UI.ownB,S.lhOwn) end)
UI.lhWarB.MouseButton1Click:Connect(function() S.lhWar=not S.lhWar chip(UI.lhWarB,S.lhWar,C.amber) UI.lhWarB.Text=S.lhWar and "LOW HP: ТОЛЬКО ВОЙНА" or "LOW HP: ВСЕ ВРАГИ" end)
UI.stopB.MouseButton1Click:Connect(function()
	S.farmOn,S.drOn,S.lhOn,S.accOn=false,false,false,false
	S.pick=nil
	chip(UI.farmB,false) UI.farmB.Text="ФАРМ: ВЫКЛ"
	chip(UI.drB,false) UI.drB.Text="ДРОНЫ: ВЫКЛ"
	chip(UI.lhB,false) UI.lhB.Text="LOW HP: ВЫКЛ"
	chip(UI.accB,false)
	chip(UI.pickMyB,false) UI.pickMyB.Text="КАРТА"
	chip(UI.pickFrB,false) UI.pickFrB.Text="КАРТА"
	lhClear() clearMarks()
	UI.trInfo.Text="стоп"
end)

-- ================= выметание старых маркеров =================
task.spawn(function()
	local m=workspace:FindFirstChild("Map") or workspace:WaitForChild("Map",10)
	if not m then return end
	for _,t in ipairs(m:GetChildren()) do
		for _,ch in ipairs(t:GetChildren()) do
			if ch:IsA("BillboardGui") then pcall(function() ch:Destroy() end) end
		end
	end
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
		if not u.Parent or not e.p or not e.p.Parent or not e.bb or not e.bb.Parent then lhDrop(u) continue end
		local sp,on=cam:WorldToViewportPoint(e.p.Position)
		local inside=on and sp.Z>0 and sp.X>=8 and sp.X<=v.X-8 and sp.Y>=8 and sp.Y<=v.Y-8
		if inside then
			e.bb.Enabled=true
			e.bb.StudsOffsetWorldSpace=Vector3.new(0,2.6+0.22*math.sin(t*3+e.ph),0)
			e.edge.Visible=false
		else
			e.bb.Enabled=false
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
task.spawn(function() while alive() do if S.farmOn then pcall(farmTick) end task.wait(S.farmMode=="calm" and 0.5 or 0.4) end end)
task.spawn(function()
	while alive() do
		if S.drOn then pcall(droneTick) end
		for k in pairs(S.hpPrev) do if not k.Parent then S.hpPrev[k]=nil end end
		task.wait(S.drInt)
	end
end)
task.spawn(function() while alive() do if S.lhOn then pcall(lhScan) end pcall(acceptScan) task.wait(0.5) end end)
task.spawn(function()
	while alive() do
		task.wait(0.5)
		pcall(function()
			local gg=PG:FindFirstChild("GameGui")
			local ti=gg and gg:FindFirstChild("TileInfo")
			local tn=ti and ti:GetAttribute("tile")
			if tn and tn~=S.lastTile then
				S.lastTile=tn
				if S.pick then resolvePick(tn) end
			end
			local m=me()
			if m then
				local tf,tq=0,0
				for _,c in ipairs(cityList(m)) do local _,f,q=prog(c) tf+=f tq+=q end
				local lim=(S.limit=="max") and "MAX" or tostring(S.limit)
				if S.myOverride=="" then UI.myInfo.Text=("Я: %s | заводы %d+%d | лимит %s"):format(m.Name,tf,tq,lim) end
			else
				if S.myOverride=="" then UI.myInfo.Text="страна не задана" end
			end
			for _,g in ipairs(S.marks) do
				if g.Parent and g.Name=="HH_CITY" then
					local b=g:FindFirstChild("Bg")
					local v=b and b:FindFirstChild("V")
					if v then
						local city=nil
						for _,rec in ipairs(S.sel) do
							local t2=tileFor(rec)
							if t2==g.Adornee then city=rec break end
						end
						if city then v.Text=markText(city) end
					end
				end
			end
		end)
	end
end)
print("HH LITE V19 OK")
end
local ok,err=pcall(main)
if not ok then warn("HH LITE V19 ERR: "..tostring(err)) end
