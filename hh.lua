-- HH lite v21 · timeout remotes · batch pending · slice scan · 15Hz markers · hold steppers · cfg save
print("HH LITE V21 START")
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local RunS=game:GetService("RunService")
local Http=game:GetService("HttpService")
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
local S={farmOn=false,farmMode="chaos",limN=7,limitMax=false,form=1,formLocked=false,probeIdx=0,probeDead={},probeWatch=nil,
sent=0,grown=0,lastReason="",stopAll=false,myOverride="",friend="",
sel={},marks={},press=0,hlCnt=50,reqMode=1,giveMode=1,money="",wl="",
busy=false,accOn=false,accepted={},
drOn=false,drInt=2,drMode="finish",drWar=true,drFired=0,drMsg="",hpPrev={},
lhOn=false,lhThr=35,lhOwn=false,lhWar=true,lh={},pick=nil,lastTile=nil,dirty=false}
local R={buyF=nil,sendT=nil,respT=nil,strike=nil,SC=nil}
local UI={ctrls={}}
local Cache={list={},cursor=0,own={},war={},other={},bOwn={},bWar={},bOther={},idx={},warKeys={},myKey=nil,mapCount=0}
local Pend={objs={}}

local function set(i,p,v) pcall(function() i[p]=v end) end
local function cor(p,r) pcall(function() local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r or 6) c.Parent=p end) end
local function stk(p,c) pcall(function() local s=Instance.new("UIStroke") s.Color=c or C.line s.Thickness=1 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=p end) end
local function chip(b,on,col) set(b,"BackgroundColor3",on and (col or C.mint) or C.btn) set(b,"TextColor3",on and C.dark or C.txt) end
local function dirty() S.dirty=true end

-- ========== universal remote call ==========
local function callRemote(r,args,timeout)
	if typeof(r)~="Instance" then return false,nil,"нет remote" end
	local n=args.n or #args
	if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
		local ok=pcall(function() r:FireServer(table.unpack(args,1,n)) end)
		if not ok then return false,nil,"err вызова" end
		return true,nil,"sent"
	end
	if not r:IsA("RemoteFunction") then return false,nil,"не remote" end
	local co=coroutine.running()
	local done,out,timer=false,nil,nil
	local function finish(res)
		if done then return end
		done,out=true,res
		if timer then pcall(function() task.cancel(timer) end) end
		if coroutine.status(co)=="suspended" then pcall(task.spawn,co) end
	end
	task.spawn(function()
		finish(table.pack(pcall(function() return r:InvokeServer(table.unpack(args,1,n)) end)))
	end)
	if not done then
		timer=task.delay(timeout or 5,finish,nil)
		coroutine.yield()
	end
	if not out then return false,nil,"таймаут" end
	if not out[1] then return false,nil,"err вызова" end
	local res=table.pack(table.unpack(out,2,out.n))
	if res[1]==false and type(res[2])=="string" then return false,res,res[2] end
	return true,res,nil
end

task.spawn(function()
	pcall(function() R.buyF=RS:WaitForChild("Cities",6):WaitForChild("PurchaseFactory",6) end)
	pcall(function() R.sendT=RS:WaitForChild("Diplomacy",6):WaitForChild("TrySendTreaty",6) end)
	pcall(function() R.respT=RS:WaitForChild("Diplomacy",6):WaitForChild("TreatyResponse",6) end)
	pcall(function() R.strike=RS:WaitForChild("Strikes",6):WaitForChild("UseStrike",6) end)
	pcall(function() R.SC=require(RS:WaitForChild("Common",6):WaitForChild("StrikesCommon",6)) end)
	if not R.buyF then pcall(function() local hit local function scan(o,d) if d>3 or hit then return end for _,ch in ipairs(o:GetChildren()) do if ch.Name=="PurchaseFactory" then hit=ch return end scan(ch,d+1) end end scan(RS,0) R.buyF=hit end) end
end)

-- ========== world ==========
local function croot() return RS:FindFirstChild("Countries") end
local function map() return workspace:FindFirstChild("Map") end
local function col(c) if not c then return nil end local ok,v=pcall(function() return c:GetAttribute("color") end) if ok and typeof(v)=="Color3" then return v end end
local function ckey(c)
	if typeof(c)~="Color3" then return nil end
	return math.floor(c.R*255+0.5)*65536+math.floor(c.G*255+0.5)*256+math.floor(c.B*255+0.5)
end
local function findCountry(name)
	local r=croot()
	if not r or type(name)~="string" then return nil end
	local t=name:match("^%s*(.-)%s*$")
	if t=="" then return nil end
	local e=r:FindFirstChild(t)
	if e then return e end
	local low=t:lower()
	for _,c in ipairs(r:GetChildren()) do if c.Name:lower()==low then return c end end
	return nil
end
local function me()
	if S.myOverride~="" then local c=findCountry(S.myOverride) if c then return c end end
	local ov=plr:FindFirstChild("Country")
	if ov and ov.Value then return ov.Value end
	return nil
end
local function cityList(co)
	local out={}
	local cf=co and co:FindFirstChild("Cities")
	if cf then for _,c in ipairs(cf:GetChildren()) do if c:GetAttribute("tileName")~=nil then out[#out+1]=c end end end
	return out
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
local function attr(co,k) local v=co and co:GetAttribute(k) return type(v)=="number" and v or 0 end
local function tech(co,k,d)
	local t=co and co:FindFirstChild("Techs")
	local v=t and t:GetAttribute(k)
	return type(v)=="number" and v or d
end
local function refreshIndex()
	local r=croot()
	Cache.idx={}
	if r then for _,co in ipairs(r:GetChildren()) do local k=ckey(col(co)) if k then Cache.idx[k]=co end end end
	local m=me()
	Cache.myKey=ckey(col(m))
	Cache.warKeys={}
	local d=m and m:FindFirstChild("Diplomacy")
	local e=d and d:FindFirstChild("Enemies")
	if e and r then
		for _,ch in ipairs(e:GetChildren()) do
			local k=ckey(col(r:FindFirstChild(ch.Name)))
			if k then Cache.warKeys[k]=true end
		end
	end
end
local function scanStep()
	local mp=map()
	if not mp then return end
	if #Cache.list==0 or Cache.mapCount~= #mp:GetChildren() then
		Cache.list=mp:GetChildren()
		Cache.mapCount=#Cache.list
		Cache.cursor=0
		Cache.bOwn={};Cache.bWar={};Cache.bOther={}
	end
	local t0=os.clock()
	local n=#Cache.list
	while Cache.cursor<n do
		Cache.cursor+=1
		local t=Cache.list[Cache.cursor]
		if t and t:IsA("BasePart") then
			local ok,tc=pcall(function() return t.Color end)
			if ok then
				local k=ckey(tc)
				if k and k==Cache.myKey then Cache.bOwn[#Cache.bOwn+1]=t
				elseif k and Cache.warKeys[k] then Cache.bWar[#Cache.bWar+1]=t
				else Cache.bOther[#Cache.bOther+1]=t end
			end
		end
		if os.clock()-t0>0.0015 then return end
	end
	Cache.own=Cache.bOwn;Cache.war=Cache.bWar;Cache.other=Cache.bOther
	Cache.bOwn={};Cache.bWar={};Cache.bOther={}
	Cache.cursor=0
end
local function enemyTiles(warOnly)
	if warOnly then return Cache.war end
	local out={}
	for _,t in ipairs(Cache.war) do out[#out+1]=t end
	for _,t in ipairs(Cache.other) do out[#out+1]=t end
	return out
end

-- ========== pending (per batch) ==========
local TTL,DIP=4,2.5
local function pstate(c)
	local s=Pend.objs[c]
	if not s then s={hw=nil,lowAt=nil,q={}} Pend.objs[c]=s end
	return s
end
local function observe(c,eff)
	local s=pstate(c)
	local now=os.clock()
	if s.hw==nil then s.hw=eff return end
	if eff>s.hw then
		local d=eff-s.hw
		s.hw,s.lowAt=eff,nil
		S.grown+=d
		local i=1
		while d>0 and i<=#s.q do
			local b=s.q[i]
			if b.sent then
				local take=math.min(b.n,d)
				b.n-=take d-=take
				if b.n<=0 then table.remove(s.q,i) continue end
			end
			i+=1
		end
	elseif eff<s.hw then
		s.lowAt=s.lowAt or now
		if now-s.lowAt>=DIP then s.hw,s.lowAt=eff,nil end
	else
		s.lowAt=nil
	end
	for i=#s.q,1,-1 do
		local b=s.q[i]
		if b.n<=0 or (b.sent and now-b.t>=TTL) then table.remove(s.q,i) end
	end
end
local function pendingOf(c,eff)
	local s=Pend.objs[c]
	if not s then return 0 end
	observe(c,eff)
	local sum=0
	for _,b in ipairs(s.q) do sum+=b.n end
	if sum==0 and #s.q==0 then Pend.objs[c]=nil end
	return sum
end
local function addPending(c,n)
	if n<=0 then return nil end
	observe(c,prog(c))
	local s=pstate(c)
	local b={n=n,asked=n,t=os.clock(),sent=false}
	table.insert(s.q,b)
	return b
end
local function sentPending(b,n)
	if not b then return end
	b.n=math.max(0,b.n-(b.asked-n))
	b.t=os.clock() b.sent=true
end
local function cancelPending(b) if b then b.n=0 end end

-- ========== config ==========
local CFG="hh_lite_cfg.json"
local canFile=(typeof(writefile)=="function" and typeof(readfile)=="function")
local function saveCfg()
	if not canFile then return end
	pcall(function()
		writefile(CFG,Http:JSONEncode({my=S.myOverride,fr=S.friend,lim=S.limN,max=S.limitMax,mode=S.farmMode,
		cnt=S.hlCnt,req=S.reqMode,give=S.giveMode,money=S.money,wl=S.wl,
		drInt=S.drInt,drMode=S.drMode,drWar=S.drWar,lhThr=S.lhThr,lhOwn=S.lhOwn,lhWar=S.lhWar}))
	end)
end
local function loadCfg()
	if not canFile then return end
	pcall(function()
		if typeof(isfile)=="function" and not isfile(CFG) then return end
		local d=Http:JSONDecode(readfile(CFG))
		if type(d)~="table" then return end
		S.myOverride=d.my or S.myOverride; S.friend=d.fr or S.friend
		S.limN=d.lim or S.limN; S.limitMax=d.max==true; S.farmMode=d.mode or S.farmMode
		S.hlCnt=d.cnt or S.hlCnt; S.reqMode=d.req or S.reqMode; S.giveMode=d.give or S.giveMode
		S.money=d.money or S.money; S.wl=d.wl or S.wl
		S.drInt=d.drInt or S.drInt; S.drMode=d.drMode or S.drMode
		if d.drWar~=nil then S.drWar=d.drWar==true end
		S.lhThr=d.lhThr or S.lhThr
		if d.lhOwn~=nil then S.lhOwn=d.lhOwn==true end
		if d.lhWar~=nil then S.lhWar=d.lhWar==true end
	end)
end
loadCfg()

-- ========== UI ==========
local sg=Instance.new("ScreenGui"); sg.Name="HH_LITE"
set(sg,"ResetOnSpawn",false); set(sg,"DisplayOrder",999998); set(sg,"IgnoreGuiInset",true); set(sg,"ZIndexBehavior",Enum.ZIndexBehavior.Global)
sg.Parent=PG
UI.pill=Instance.new("TextButton")
set(UI.pill,"Size",UDim2.fromOffset(64,34)); set(UI.pill,"AnchorPoint",Vector2.new(0,0)); set(UI.pill,"Position",UDim2.fromOffset(10,60))
set(UI.pill,"BackgroundColor3",C.bg); set(UI.pill,"Text","HH"); set(UI.pill,"TextColor3",C.amber); set(UI.pill,"TextSize",14); set(UI.pill,"Font",F.bold)
set(UI.pill,"AutoButtonColor",false); set(UI.pill,"Active",true); set(UI.pill,"ZIndex",60); UI.pill.Parent=sg
cor(UI.pill,8); stk(UI.pill,C.amber)
UI.panel=Instance.new("Frame")
set(UI.panel,"Size",UDim2.fromOffset(286,272)); set(UI.panel,"AnchorPoint",Vector2.new(0,0))
set(UI.panel,"BackgroundColor3",C.bg); set(UI.panel,"BackgroundTransparency",0.03); set(UI.panel,"Active",true); set(UI.panel,"ClipsDescendants",true); set(UI.panel,"ZIndex",30); UI.panel.Parent=sg
cor(UI.panel,10); stk(UI.panel,C.line)
UI.head=Instance.new("Frame")
set(UI.head,"Size",UDim2.new(1,0,0,40)); set(UI.head,"BackgroundColor3",C.sur); set(UI.head,"BorderSizePixel",0); set(UI.head,"Active",true); set(UI.head,"ZIndex",31); UI.head.Parent=UI.panel
cor(UI.head,10)
local title=Instance.new("TextLabel")
set(title,"Size",UDim2.new(1,-76,1,0)); set(title,"Position",UDim2.fromOffset(10,0)); set(title,"BackgroundTransparency",1)
set(title,"Text","⋮⋮  HH lite · тяни здесь"); set(title,"TextColor3",C.mut); set(title,"TextSize",12); set(title,"Font",F.bold); set(title,"TextXAlignment",Enum.TextXAlignment.Left); set(title,"ZIndex",32); title.Parent=UI.head
UI.hide=Instance.new("TextButton")
set(UI.hide,"Size",UDim2.fromOffset(60,22)); set(UI.hide,"Position",UDim2.new(1,-66,0,9)); set(UI.hide,"BackgroundColor3",C.btn)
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
local function mkStep(parent,frac,min,max,get,setv)
	local minus=B(parent,frac*0.24,"−",14)
	local inp=I(parent,frac*0.52,tostring(get()),"")
	local plus=B(parent,frac*0.24,"+",14)
	local function refresh() inp.Text=tostring(get()) end
	local function apply(d) setv(math.clamp(get()+d,min,max)) refresh() dirty() end
	local function bindHold(btn,d)
		track(btn.InputBegan:Connect(function(i)
			local t=i.UserInputType
			if t~=Enum.UserInputType.Touch and t~=Enum.UserInputType.MouseButton1 then return end
			apply(d)
			local held,phase=0,0
			local hb=RunS.Heartbeat:Connect(function(dt)
				dt=math.min(dt,0.1); held+=dt
				phase+=(1+7*math.min(held/1.2,1))*dt
				while phase>=1 do phase-=1 apply(d) end
			end)
			local c1,c2
			local function stop()
				if hb then hb:Disconnect() hb=nil end
				if c1 then c1:Disconnect() c1=nil end
				if c2 then c2:Disconnect() c2=nil end
			end
			c1=UIS.InputEnded:Connect(function(i2)
				if i2==i or i2.UserInputType==Enum.UserInputType.MouseButton1 then stop() end
			end)
			c2=UIS.InputChanged:Connect(function(i2)
				local ok=(i2==i) or (t==Enum.UserInputType.MouseButton1 and i2.UserInputType==Enum.UserInputType.MouseMovement)
				if not ok then return end
				local a,s=btn.AbsolutePosition,btn.AbsoluteSize
				local x,y=i2.Position.X,i2.Position.Y
				if x<a.X or x>a.X+s.X or y<a.Y or y>a.Y+s.Y then stop() end
			end)
		end))
	end
	bindHold(minus,-1); bindHold(plus,1)
	inp.FocusLost:Connect(function()
		local n=tonumber(inp.Text)
		if n then setv(math.clamp(math.floor(n),min,max)) dirty() end
		refresh()
	end)
	return inp,refresh
end
-- ФАРМ
local a1=row(UI.pages[1],26); UI.myIn=I(a1,0.52,S.myOverride,"моя страна"); UI.autoB=B(a1,0.24,"УЗНАТЬ",10); UI.pickMyB=B(a1,0.24,"КАРТА",10)
UI.myInfo=L(UI.pages[1],16)
local a2=row(UI.pages[1],28); UI.farmB=B(a2,0.5,"ФАРМ: ВЫКЛ"); UI.modeB=B(a2,0.5,S.farmMode=="chaos" and "ХАОС" or "ТИХО",10)
local a3=row(UI.pages[1],26); LB(a3,0.22,"ЛИМИТ")
UI.limIn,UI.limRefresh=mkStep(a3,0.56,1,50,function() return S.limN end,function(v) S.limN=v S.limitMax=false chip(UI.maxB,false,C.amber) UI.maxB.Text="MAX" end)
UI.maxB=B(a3,0.22,"MAX",10)
UI.farmInfo=L(UI.pages[1],30)
-- ДРУГ
local b1=row(UI.pages[2],26); UI.friendIn=I(b1,0.72,S.friend,"страна друга"); UI.pickFrB=B(b1,0.28,"КАРТА",10)
local b2=row(UI.pages[2],26); LB(b2,0.22,"ГОР"); UI.cntIn=mkStep(b2,0.78,1,500,function() return S.hlCnt end,function(v) S.hlCnt=v end)
local b3=row(UI.pages[2],28); UI.hlB=B(b3,0.5,"ПОДСВЕТ"); UI.clrB=B(b3,0.5,"СНЯТЬ")
local REQ_TXT={"ВЗЯТЬ: ВСЁ","ВЗЯТЬ: ГОРОДА","ВЗЯТЬ: СУША"}
local GIVE_TXT={"ОТДАТЬ: ВСЁ","ОТДАТЬ: ГОРОДА","ОТДАТЬ: СУША"}
local b4=row(UI.pages[2],26); UI.reqModeB=B(b4,0.5,REQ_TXT[S.reqMode],10); UI.giveModeB=B(b4,0.5,GIVE_TXT[S.giveMode],10)
local b5=row(UI.pages[2],26); UI.monIn=I(b5,1,S.money,"деньги (пусто=90%)")
local b6=row(UI.pages[2],28); UI.reqB=B(b6,0.5,"ЗАПРОС"); UI.giveB=B(b6,0.5,"ОТДАТЬ")
UI.trInfo=L(UI.pages[2],18)
local b7=row(UI.pages[2],26); UI.wlIn=I(b7,0.64,S.wl,"принятие от (,)"); UI.accB=B(b7,0.36,"ПРИЁМ",10)
-- ДРОНЫ
local d1=row(UI.pages[3],28); UI.drB=B(d1,0.62,"ДРОНЫ: ВЫКЛ"); UI.drIn=I(d1,0.38,tostring(S.drInt),"сек")
local d2=row(UI.pages[3],26); UI.drModeB=B(d2,1,"РЕЖИМ: ДОБИВАТЬ",10)
local d3=row(UI.pages[3],26); UI.warB=B(d3,1,S.drWar and "ТОЛЬКО ВОЙНА" or "ВСЕ ВРАГИ",10)
UI.drInfo=L(UI.pages[3],32)
-- HP
local h1=row(UI.pages[4],28); UI.lhB=B(h1,0.56,"LOW HP: ВЫКЛ",10); UI.lhIn=I(h1,0.2,tostring(S.lhThr),"HP"); UI.ownB=B(h1,0.24,"СВОИ",10)
local h2=row(UI.pages[4],26); UI.lhWarB=B(h2,1,S.lhWar and "LOW HP: ТОЛЬКО ВОЙНА" or "LOW HP: ВСЕ ВРАГИ",10)
UI.lhInfo=L(UI.pages[4],16)
local h3=row(UI.pages[4],28); UI.stopB=B(h3,1,"СТОП ВСЁ"); set(UI.stopB,"TextColor3",C.red)
setTab(1)
chip(UI.modeB,S.farmMode=="chaos",C.amber); chip(UI.warB,S.drWar,C.amber); chip(UI.lhWarB,S.lhWar,C.amber)
chip(UI.ownB,S.lhOwn); chip(UI.accB,S.accOn); chip(UI.reqModeB,S.reqMode~=1,C.amber); chip(UI.giveModeB,S.giveMode~=1,C.amber)
if S.limitMax then UI.limIn.Text="MAX" chip(UI.maxB,true,C.amber) UI.maxB.Text="MAX ✓" end

-- ========== drag (head only) ==========
local D={obj=nil,input=nil,moved=false,start=nil,base=nil}
local function rect(p,o) if not o or not o.Visible then return false end local a,s=o.AbsolutePosition,o.AbsoluteSize return p.X>=a.X and p.X<=a.X+s.X and p.Y>=a.Y and p.Y<=a.Y+s.Y end
local cam=workspace.CurrentCamera
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
local function bindCam()
	cam=workspace.CurrentCamera
	if cam then vp=cam.ViewportSize track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function() vp=cam.ViewportSize end)) end
end
track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCam))
bindCam()
track(UIS.InputBegan:Connect(function(i)
	local t=i.UserInputType
	if t~=Enum.UserInputType.Touch and t~=Enum.UserInputType.MouseButton1 then return end
	if D.input then return end
	local p=Vector2.new(i.Position.X,i.Position.Y)
	if not UI.panel.Visible or not rect(p,UI.head) or rect(p,UI.hide) then return end
	local ap=UI.panel.AbsolutePosition
	set(UI.panel,"AnchorPoint",Vector2.new(0,0)); set(UI.panel,"Position",UDim2.fromOffset(ap.X,ap.Y))
	D.obj,D.input,D.moved=UI.panel,i,false
	D.start=p; D.base=ap
end))
track(UIS.InputChanged:Connect(function(i)
	if not D.obj or not D.input then return end
	local ok=(i==D.input) or (D.input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)
	if not ok then return end
	local d=Vector2.new(i.Position.X,i.Position.Y)-D.start
	if not D.moved and d.Magnitude>3 then D.moved=true end
	if not D.moved then return end
	local s=D.obj.AbsoluteSize
	D.obj.Position=UDim2.fromOffset(math.clamp(D.base.X+d.X,2,math.max(2,vp.X-s.X-2)),math.clamp(D.base.Y+d.Y,2,math.max(2,vp.Y-s.Y-2)))
end))
track(UIS.InputEnded:Connect(function(i)
	if D.input and (i==D.input or i.UserInputType==Enum.UserInputType.MouseButton1) then D.obj,D.input=nil,nil end
end))
local function syncPill()
	UI.pill.Text=UI.panel.Visible and "×" or "HH"
	UI.pill.TextColor3=UI.panel.Visible and C.mut or C.amber
end
UI.pill.MouseButton1Click:Connect(function() UI.panel.Visible=not UI.panel.Visible syncPill() end)
UI.hide.MouseButton1Click:Connect(function() UI.panel.Visible=false syncPill() end)
task.defer(function() UI.panel.Position=UDim2.fromOffset(math.max(8,vp.X-296),60) syncPill() end)

-- ========== markers ==========
local function marker(adornee,text,size,tag,strokeCol)
	if not adornee or not adornee.Parent then return nil end
	local ok,g=pcall(function()
		local b=Instance.new("BillboardGui")
		b.Name=tag or "HH_CITY"
		b.Adornee=adornee; b.Size=size or UDim2.fromOffset(46,22); b.AlwaysOnTop=true; b.Active=false; b.LightInfluence=0
		b.StudsOffsetWorldSpace=Vector3.new(0,3,0); set(b,"ResetOnSpawn",false); b.Parent=sg
		local f=Instance.new("Frame"); f.Name="Bg"; f.Size=UDim2.fromScale(1,1); f.BackgroundColor3=C.bg; f.BackgroundTransparency=0.2; f.BorderSizePixel=0; f.Active=false; f.Parent=b
		cor(f,5); stk(f,strokeCol or C.amber)
		local t=Instance.new("TextLabel"); t.Name="V"; t.Size=UDim2.fromScale(1,1); t.BackgroundTransparency=1; t.Text=text
		t.TextColor3=C.txt; t.TextSize=11; t.Font=F.mono; t.Active=false; t.Parent=f
		regW(b); return b
	end)
	return ok and g or nil
end
local function sweepSG(tag) for _,ch in ipairs(sg:GetChildren()) do if ch.Name==tag then pcall(function() ch:Destroy() end) end end end
local function clearMarks()
	for _,m in ipairs(S.marks) do pcall(function() m.gui:Destroy() end) end
	S.marks={}; S.sel={}
	sweepSG("HH_CITY")
end
local function markText(c) local _,f,q=prog(c) return q>0 and (f.."+"..q) or tostring(f) end
local function highlight()
	local ok,err=pcall(function()
		clearMarks()
		local f=findCountry(UI.friendIn.Text)
		if not f then UI.trInfo.Text="нет страны друга" return end
		local fk=ckey(col(f))
		local list={}
		for _,c in ipairs(cityList(f)) do
			if not isCap(c) then
				local t=tileFor(c)
				if t and t.Parent then
					local ok2,tc=pcall(function() return t.Color end)
					if not fk or (ok2 and ckey(tc)==fk) then list[#list+1]={c=c,t=t,e=prog(c)} end
				end
			end
		end
		table.sort(list,function(a,b) return a.e<b.e end)
		S.press+=1
		local n=math.min(S.hlCnt,#list)
		local drawn=0
		if n>0 then
			local off=((S.press-1)*n)%#list
			for i=0,n-1 do
				local r=list[(off+i)%#list+1]
				local g=marker(r.t,markText(r.c))
				if g then S.marks[#S.marks+1]={gui=g,city=r.c}; S.sel[#S.sel+1]=r.c; drawn+=1 end
			end
		end
		UI.trInfo.Text=("подсвет %d/%d #%d"):format(drawn,#list,S.press)
	end)
	if not ok then UI.trInfo.Text="ERR: "..tostring(err) end
end

-- ========== pick country by tap ==========
local function countryOfTile(t)
	if not t then return nil end
	local ok,tc=pcall(function() return t.Color end)
	if ok then local k=ckey(tc) if k and Cache.idx[k] then return Cache.idx[k] end end
	local r=croot()
	if r then
		for _,co in ipairs(r:GetChildren()) do
			for _,ci in ipairs(cityList(co)) do
				if tostring(ci:GetAttribute("tileName"))==t.Name then return co end
			end
		end
	end
	return nil
end
local function armPick(which)
	S.pick=(S.pick==which) and nil or which
	chip(UI.pickMyB,S.pick=="my",C.amber); UI.pickMyB.Text=(S.pick=="my") and "ЖМИ ТАЙЛ" or "КАРТА"
	chip(UI.pickFrB,S.pick=="friend",C.amber); UI.pickFrB.Text=(S.pick=="friend") and "ЖМИ ТАЙЛ" or "КАРТА"
	if S.pick then
		if which=="my" then UI.myInfo.Text="тапни тайл своей страны" else UI.trInfo.Text="тапни тайл страны друга" end
	end
end
local function resolvePick(tn)
	local m=map()
	local t=m and m:FindFirstChild(tostring(tn))
	local c=countryOfTile(t)
	if not c then
		if S.pick=="my" then UI.myInfo.Text="тайл без владельца" else UI.trInfo.Text="тайл без владельца" end
		return
	end
	if S.pick=="my" then
		S.myOverride=c.Name; UI.myIn.Text=c.Name; UI.myInfo.Text="Я: "..c.Name
	else
		S.friend=c.Name; UI.friendIn.Text=c.Name; UI.trInfo.Text="друг: "..c.Name
	end
	dirty()
	S.pick=nil
	chip(UI.pickMyB,false); UI.pickMyB.Text="КАРТА"
	chip(UI.pickFrB,false); UI.pickFrB.Text="КАРТА"
	refreshIndex()
end

-- ========== farm ==========
local function buyArgs(c,shape)
	if shape==1 then return {c} end
	if shape==2 then return {c.Name} end
	local p=c.Parent and c.Parent.Parent
	return {c.Name,(p and p.Name) or ""}
end
local function probeForm(c)
	local isRF=R.buyF:IsA("RemoteFunction")
	if isRF then
		for shape=1,3 do
			local b=addPending(c,1)
			local ok,res,reason=callRemote(R.buyF,buyArgs(c,shape),4)
			S.sent+=1
			if ok and res and res[1]==true then
				sentPending(b,1); S.form=shape; S.formLocked=true; S.lastReason=""
				return
			end
			cancelPending(b)
			if ok and res and res[1]==false then
				S.form=shape; S.formLocked=true; S.lastReason=reason or "отказ"
				return
			end
		end
		S.lastReason="форма не найдена"
		return
	end
	local w=S.probeWatch
	if w then
		if os.clock()-w.t<1 then return end
		if prog(w.c)>w.base then
			S.form=w.shape; S.formLocked=true; S.lastReason=""; S.probeWatch=nil
		else
			S.probeDead[w.shape]=true; S.probeWatch=nil
			if S.probeDead[1] and S.probeDead[2] and S.probeDead[3] then
				S.form=1; S.formLocked=true; S.lastReason="сервер молчит"
			end
		end
		return
	end
	for shape=1,3 do
		if not S.probeDead[shape] then
			local b=addPending(c,1)
			callRemote(R.buyF,buyArgs(c,shape),4)
			S.sent+=1
			sentPending(b,1)
			S.probeWatch={c=c,shape=shape,base=prog(c),t=os.clock()}
			return
		end
	end
end
local function farmTick()
	local m=me()
	if not m then UI.farmInfo.Text="нет страны — УЗНАТЬ/КАРТА" return end
	if not R.buyF then UI.farmInfo.Text="нет remote заводов" return end
	local lim=S.limitMax and 999 or S.limN
	local list,need={},0
	for _,c in ipairs(cityList(m)) do
		if not isCap(c) then
			local eff=prog(c)
			local want=math.min(lim,cmax(c))-eff-pendingOf(c,eff)
			if want>0 then list[#list+1]={c=c,want=want}; need+=want end
		end
	end
	if #list==0 then
		UI.farmInfo.Text=("в лимите %s | отправ %d | рост %d"):format(S.limitMax and "MAX" or tostring(S.limN),S.sent,S.grown)
		return
	end
	local price=tech(m,"factoryPrice",1000)
	local mp=tech(m,"factoryManpowerPrice",100)
	if attr(m,"money")<price then UI.farmInfo.Text=("мало денег: %d < %d"):format(math.floor(attr(m,"money")),price) return end
	if attr(m,"manpower")<mp then UI.farmInfo.Text=("мало manpower: %d < %d"):format(math.floor(attr(m,"manpower")),mp) return end
	if not S.formLocked then
		probeForm(list[1].c)
		UI.farmInfo.Text=("калибр f%d | %s"):format(S.form,S.lastReason)
		return
	end
	local isRF=R.buyF:IsA("RemoteFunction")
	S.stopAll=false
	local function doCity(it,count)
		local b=addPending(it.c,count)
		local sentN=0
		for _=1,count do
			if S.stopAll or not alive() or not S.farmOn then break end
			local ok,res,reason=callRemote(R.buyF,buyArgs(it.c,S.form),4)
			S.sent+=1
			if ok and (not isRF or (res and res[1]==true)) then
				sentN+=1
			else
				cancelPending(b)
				S.lastReason=reason or "отказ"
				local lw=(reason or ""):lower()
				if lw:find("money") or lw:find("manpower") then S.stopAll=true end
				break
			end
		end
		sentPending(b,sentN)
	end
	if S.farmMode=="calm" then
		for _,it in ipairs(list) do
			if S.stopAll then break end
			doCity(it,1)
			task.wait(0.03)
		end
	else
		for _,it in ipairs(list) do
			task.spawn(function() doCity(it,it.want) end)
		end
	end
	UI.farmInfo.Text=("осталось %d | отправ %d | рост %d | f%d %s%s"):format(need,S.sent,S.grown,S.form,isRF and "RF" or "RE",S.lastReason~="" and (" | "..S.lastReason) or "")
end

-- ========== treaties ==========
local function emptyTiles(co)
	local out,m=({},map())
	local k=ckey(col(co))
	if not m or not k then return out end
	local ct={}
	local r=croot()
	if r then for _,c2 in ipairs(r:GetChildren()) do for _,c in ipairs(cityList(c2)) do ct[tostring(c:GetAttribute("tileName"))]=true end end end
	for _,t in ipairs(m:GetChildren()) do
		if t:IsA("BasePart") and not ct[t.Name] and t.Name:sub(1,3)~="Sea" then
			local ok,tc=pcall(function() return t.Color end)
			if ok and ckey(tc)==k then out[#out+1]=t.Name end
		end
	end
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
local function sendTreaty(f,data)
	local ok,res=callRemote(R.sendT,{f,data},6)
	return ok and res and res[1]==true
end
local function request()
	if S.busy then UI.trInfo.Text="ждём" return end
	local m=me()
	local f=findCountry(UI.friendIn.Text)
	if not m or not f or f==m then UI.trInfo.Text="нет друга/страны" return end
	local names={}
	if S.reqMode~=3 then
		for _,c in ipairs(S.sel) do local tn=c:GetAttribute("tileName") if tn then names[#names+1]=tostring(tn) end end
	end
	local land=(S.reqMode~=2) and emptyTiles(f) or {}
	if #names==0 and #land==0 then UI.trInfo.Text="подсвети города или смени режим" return end
	local txt=(UI.monIn.Text or "")
	local money=(txt:match("^%s*$")) and math.floor(attr(f,"money")*0.9) or parseNum(txt)
	S.busy=true
	task.spawn(function()
		if #names>0 then
			UI.trInfo.Text="города "..#names
			sendTreaty(f,{takeTiles=names,giveTiles={},money=money,treatyType="Demand",manpower=0,puppet=false})
			money=0
			task.wait(1)
		end
		local i=1
		while i<=#land and alive() do
			local chunk={}
			for j=i,math.min(i+59,#land) do chunk[#chunk+1]=land[j] end
			UI.trInfo.Text=("суша %d/%d"):format(math.min(i+59,#land),#land)
			sendTreaty(f,{takeTiles=chunk,giveTiles={},money=money,treatyType="Demand",manpower=0,puppet=false})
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
	if S.giveMode~=3 then
		for _,c in ipairs(cityList(m)) do
			if not isCap(c) then local tn=c:GetAttribute("tileName") if tn then tiles[#tiles+1]=tostring(tn) end end
		end
	end
	if S.giveMode~=2 then
		for _,n in ipairs(emptyTiles(m)) do tiles[#tiles+1]=n end
	end
	if #tiles==0 then UI.trInfo.Text="нечего отдавать" return end
	S.busy=true
	task.spawn(function()
		local i=1
		while i<=#tiles and alive() do
			local chunk={}
			for j=i,math.min(i+59,#tiles) do chunk[#chunk+1]=tiles[j] end
			UI.trInfo.Text=("отдаю %d/%d"):format(math.min(i+59,#tiles),#tiles)
			sendTreaty(f,{takeTiles={},giveTiles=chunk,money=0,treatyType="Aid",manpower=0,puppet=false})
			i+=60
			task.wait(1)
		end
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
			callRemote(R.respT,{t,true},4)
			UI.trInfo.Text="принято: "..t.Name
		end
	end
	for k in pairs(S.accepted) do if not k.Parent then S.accepted[k]=nil end end
end

-- ========== drones ==========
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
	return sea and 20 or 55
end
local function drTarget(m,lvl)
	if not R.SC then return nil end
	local byTile={}
	if S.drMode=="build" then
		local r=croot()
		if r then for _,co in ipairs(r:GetChildren()) do for _,c in ipairs(cityList(co)) do local tn=c:GetAttribute("tileName") if tn then byTile[tostring(tn)]=c end end end end
	end
	local cand={}
	for _,t in ipairs(enemyTiles(S.drWar)) do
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
					local prev=S.hpPrev[u]
					local cls=(st=="Retreating" or u:GetAttribute("dieOnNextRetreat")==true) and 0 or ((prev and hp<prev-0.5) and 1 or 2)
					S.hpPrev[u]=hp
					if S.drMode=="units" or hp<=dmg then cand[#cand+1]={t=t,cls=cls,s=hp} end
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
	local ok,res,reason=callRemote(R.strike,{t,"drone"},5)
	if ok and res and res[1]==true then
		S.drFired+=1
		S.drMsg=(cls==0 and "отступающий") or (cls==1 and "теряет HP") or ("юнит "..t.Name)
	else
		S.drMsg=reason or "отказ"
	end
	UI.drInfo.Text=("дронов %d | ур %d | урон %d | пуск %d\n%s"):format(stock,lvl,drDamage(lvl,false),S.drFired,S.drMsg)
end

-- ========== LOW HP ==========
local function lhDrop(u)
	local e=S.lh[u]; if not e then return end
	pcall(function() if e.bb then e.bb:Destroy() end end)
	pcall(function() if e.edge then e.edge:Destroy() end end)
	S.lh[u]=nil
end
local function lhClear()
	for u in pairs(S.lh) do lhDrop(u) end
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
	local found={}
	local tiles=S.lhOwn and Cache.own or enemyTiles(S.lhWar)
	for _,t in ipairs(tiles) do
		for _,u in ipairs(t:GetChildren()) do
			local hp=u:GetAttribute("health")
			if type(hp)~="number" then hp=u:GetAttribute("shipHealth") end
			if type(hp)=="number" and hp>0 and hp<=S.lhThr then
				local p=u:IsA("BasePart") and u or (u:IsA("Model") and (u.PrimaryPart or u:FindFirstChildWhichIsA("BasePart",true)))
				if p then found[#found+1]={u=u,h=hp,p=p} end
			end
		end
	end
	table.sort(found,function(a,b) return a.h<b.h end)
	local keep={}
	for i=1,math.min(#found,20) do
		local it=found[i]; keep[it.u]=true
		local e=S.lh[it.u]
		if not e then
			e={bb=marker(it.p,"! "..math.floor(it.h),UDim2.fromOffset(52,26),"HH_LHP",C.red),edge=lhEdge()}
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
local atan2=math.atan2 or function(y,x) return math.atan(y,x) end
local function updateEdges()
	if not S.lhOn or not cam then return end
	local cx,cy=vp.X/2,vp.Y/2
	local hw,hh=cx-40,cy-40
	local cf=cam.CFrame
	for u,e in pairs(S.lh) do
		if not u.Parent or not e.p or not e.p.Parent or not e.bb or not e.bb.Parent then lhDrop(u) continue end
		local sp,on=cam:WorldToViewportPoint(e.p.Position)
		local inside=on and sp.Z>0 and sp.X>=8 and sp.X<=vp.X-8 and sp.Y>=8 and sp.Y<=vp.Y-8
		if inside then
			e.bb.Enabled=true
			e.edge.Visible=false
		else
			e.bb.Enabled=false
			local lp=cf:PointToObjectSpace(e.p.Position)
			local d=Vector2.new(lp.X,-lp.Y)
			if d.Magnitude<1e-3 then d=Vector2.new(0,-1) end
			d=d.Unit
			local k=math.min(hw/math.max(math.abs(d.X),1e-3),hh/math.max(math.abs(d.Y),1e-3))
			e.edge.Position=UDim2.fromOffset(cx+d.X*k,cy+d.Y*k)
			local a=e.edge:FindFirstChild("A")
			if a then a.Rotation=math.deg(atan2(d.Y,d.X))+90 end
			e.edge.Visible=true
		end
	end
end

-- ========== buttons ==========
UI.autoB.MouseButton1Click:Connect(function()
	S.myOverride=""
	local c=me()
	if c then UI.myIn.Text=c.Name UI.myInfo.Text="Я: "..c.Name else UI.myIn.Text="" UI.myInfo.Text="не найдено — впиши/КАРТА" end
	dirty(); refreshIndex()
end)
UI.pickMyB.MouseButton1Click:Connect(function() armPick("my") end)
UI.pickFrB.MouseButton1Click:Connect(function() armPick("friend") end)
UI.myIn.FocusLost:Connect(function()
	local t=(UI.myIn.Text or ""):match("^%s*(.-)%s*$")
	if t=="" then S.myOverride="" dirty() refreshIndex() return end
	local c=findCountry(t)
	if c then S.myOverride=c.Name UI.myIn.Text=c.Name dirty() refreshIndex() else UI.myInfo.Text="нет страны: "..t end
end)
UI.friendIn.FocusLost:Connect(function() S.friend=(UI.friendIn.Text or ""):match("^%s*(.-)%s*$") dirty() end)
UI.monIn.FocusLost:Connect(function() S.money=UI.monIn.Text or "" dirty() end)
UI.wlIn.FocusLost:Connect(function() S.wl=UI.wlIn.Text or "" dirty() end)
UI.farmB.MouseButton1Click:Connect(function()
	S.farmOn=not S.farmOn
	chip(UI.farmB,S.farmOn)
	UI.farmB.Text=S.farmOn and "ФАРМ: ВКЛ" or "ФАРМ: ВЫКЛ"
end)
UI.modeB.MouseButton1Click:Connect(function()
	S.farmMode=(S.farmMode=="chaos") and "calm" or "chaos"
	chip(UI.modeB,S.farmMode=="chaos",C.amber)
	UI.modeB.Text=S.farmMode=="chaos" and "ХАОС" or "ТИХО"
	dirty()
end)
UI.maxB.MouseButton1Click:Connect(function()
	S.limitMax=not S.limitMax
	chip(UI.maxB,S.limitMax,C.amber)
	UI.maxB.Text=S.limitMax and "MAX ✓" or "MAX"
	UI.limIn.Text=S.limitMax and "MAX" or tostring(S.limN)
	dirty()
end)
UI.hlB.MouseButton1Click:Connect(highlight)
UI.clrB.MouseButton1Click:Connect(function() clearMarks() UI.trInfo.Text="снято" end)
UI.reqModeB.MouseButton1Click:Connect(function()
	S.reqMode=S.reqMode%3+1
	UI.reqModeB.Text=REQ_TXT[S.reqMode]
	chip(UI.reqModeB,S.reqMode~=1,C.amber)
	dirty()
end)
UI.giveModeB.MouseButton1Click:Connect(function()
	S.giveMode=S.giveMode%3+1
	UI.giveModeB.Text=GIVE_TXT[S.giveMode]
	chip(UI.giveModeB,S.giveMode~=1,C.amber)
	dirty()
end)
UI.reqB.MouseButton1Click:Connect(request)
UI.giveB.MouseButton1Click:Connect(give)
UI.accB.MouseButton1Click:Connect(function() S.accOn=not S.accOn chip(UI.accB,S.accOn) end)
UI.drB.MouseButton1Click:Connect(function()
	S.drOn=not S.drOn
	chip(UI.drB,S.drOn)
	UI.drB.Text=S.drOn and "ДРОНЫ: ВКЛ" or "ДРОНЫ: ВЫКЛ"
end)
UI.drIn.FocusLost:Connect(function() S.drInt=math.clamp(tonumber(UI.drIn.Text) or 2,0.5,30) UI.drIn.Text=tostring(S.drInt) dirty() end)
UI.drModeB.MouseButton1Click:Connect(function()
	if S.drMode=="finish" then S.drMode="units" elseif S.drMode=="units" then S.drMode="build" else S.drMode="finish" end
	UI.drModeB.Text=(S.drMode=="finish" and "РЕЖИМ: ДОБИВАТЬ") or (S.drMode=="units" and "РЕЖИМ: ЮНИТЫ") or "РЕЖИМ: ЗДАНИЯ"
	dirty()
end)
UI.warB.MouseButton1Click:Connect(function()
	S.drWar=not S.drWar
	chip(UI.warB,S.drWar,C.amber)
	UI.warB.Text=S.drWar and "ТОЛЬКО ВОЙНА" or "ВСЕ ВРАГИ"
	dirty()
end)
UI.lhB.MouseButton1Click:Connect(function()
	S.lhOn=not S.lhOn
	chip(UI.lhB,S.lhOn)
	UI.lhB.Text=S.lhOn and "LOW HP: ВКЛ" or "LOW HP: ВЫКЛ"
	if not S.lhOn then lhClear() UI.lhInfo.Text="выкл" end
end)
UI.lhIn.FocusLost:Connect(function() S.lhThr=math.clamp(math.floor(tonumber(UI.lhIn.Text) or 35),1,100) UI.lhIn.Text=tostring(S.lhThr) dirty() end)
UI.ownB.MouseButton1Click:Connect(function() S.lhOwn=not S.lhOwn chip(UI.ownB,S.lhOwn) dirty() end)
UI.lhWarB.MouseButton1Click:Connect(function()
	S.lhWar=not S.lhWar
	chip(UI.lhWarB,S.lhWar,C.amber)
	UI.lhWarB.Text=S.lhWar and "LOW HP: ТОЛЬКО ВОЙНА" or "LOW HP: ВСЕ ВРАГИ"
	dirty()
end)
UI.stopB.MouseButton1Click:Connect(function()
	S.farmOn,S.drOn,S.lhOn,S.accOn=false,false,false,false
	S.pick=nil; S.stopAll=true
	chip(UI.farmB,false) UI.farmB.Text="ФАРМ: ВЫКЛ"
	chip(UI.drB,false) UI.drB.Text="ДРОНЫ: ВЫКЛ"
	chip(UI.lhB,false) UI.lhB.Text="LOW HP: ВЫКЛ"
	chip(UI.accB,false)
	chip(UI.pickMyB,false) UI.pickMyB.Text="КАРТА"
	chip(UI.pickFrB,false) UI.pickFrB.Text="КАРТА"
	lhClear() clearMarks()
	UI.trInfo.Text="стоп"
end)

-- ========== cleanup old world markers ==========
task.spawn(function()
	local m=workspace:FindFirstChild("Map") or workspace:WaitForChild("Map",10)
	if not m then return end
	for _,t in ipairs(m:GetChildren()) do
		for _,ch in ipairs(t:GetChildren()) do
			if ch:IsA("BillboardGui") then pcall(function() ch:Destroy() end) end
		end
	end
end)

-- ========== loops ==========
local edgeAcc=0
track(RunS.Heartbeat:Connect(function(dt)
	if not alive() then return end
	scanStep()
	edgeAcc+=dt
	if edgeAcc>=1/15 then edgeAcc=0 updateEdges() end
end))
task.spawn(function()
	while alive() do
		if S.farmOn then pcall(farmTick) end
		task.wait(S.farmMode=="calm" and 0.4 or 0.12)
	end
end)
task.spawn(function()
	while alive() do
		if S.drOn then pcall(droneTick) end
		for k in pairs(S.hpPrev) do if not k.Parent then S.hpPrev[k]=nil end end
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
		task.wait(0.25)
		pcall(function()
			local gg=PG:FindFirstChild("GameGui")
			local ti=gg and gg:FindFirstChild("TileInfo")
			local tn=ti and ti:GetAttribute("tile")
			if tn and tn~=S.lastTile then
				S.lastTile=tn
				if S.pick then resolvePick(tn) end
			end
		end)
	end
end)
task.spawn(function()
	while alive() do
		task.wait(1)
		pcall(refreshIndex)
		pcall(function()
			local m=me()
			if m then
				local tf,tq=0,0
				for _,c in ipairs(cityList(m)) do local _,f,q=prog(c) tf+=f tq+=q end
				if S.myOverride=="" or UI.myInfo.Text:sub(1,2)=="Я:" then
					UI.myInfo.Text=("Я: %s | заводы %d+%d | $%d"):format(m.Name,tf,tq,math.floor(attr(m,"money")))
				end
			end
			for _,rec in ipairs(S.marks) do
				if rec.city and rec.city.Parent and rec.gui and rec.gui.Parent then
					local b=rec.gui:FindFirstChild("Bg")
					local v=b and b:FindFirstChild("V")
					if v then v.Text=markText(rec.city) end
				end
			end
			for c in pairs(Pend.objs) do if not c.Parent then Pend.objs[c]=nil end end
		end)
		if S.dirty then S.dirty=false saveCfg() end
	end
end)
refreshIndex()
print("HH LITE V21 OK")
end
local ok,err=pcall(main)
if not ok then warn("HH LITE V21 ERR: "..tostring(err)) end
