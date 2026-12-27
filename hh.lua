-- HH lite · farm + treaties + drones + lowhp · single panel
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local RunS=game:GetService("RunService")
local plr=Players.LocalPlayer
local pg=plr:WaitForChild("PlayerGui")
local G=(_G.__HH_GEN or 0)+1
_G.__HH_GEN=G
local function alive() return _G.__HH_GEN==G end
for _,c in ipairs(_G.__HH_C or {}) do pcall(function() c:Disconnect() end) end
_G.__HH_C={}
local function track(c) table.insert(_G.__HH_C,c) return c end
for _,g in ipairs(_G.__HH_W or {}) do pcall(function() g:Destroy() end) end
_G.__HH_W={}
local function regW(g) table.insert(_G.__HH_W,g) return g end
local old=pg:FindFirstChild("HH_LITE"); if old then old:Destroy() end
local FO,FM,FB=Enum.Font.RobotoMono,Enum.Font.GothamMedium,Enum.Font.GothamBold
local BG,SU,S2,LN=Color3.fromRGB(10,10,10),Color3.fromRGB(20,20,20),Color3.fromRGB(32,32,32),Color3.fromRGB(52,52,52)
local TX,MU,ON,OT=Color3.fromRGB(236,236,236),Color3.fromRGB(145,145,145),Color3.fromRGB(242,242,242),Color3.fromRGB(10,10,10)
local function set(i,p,v) pcall(function() i[p]=v end) end
local function cor(p,r) pcall(function() local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r or 6) c.Parent=p end) end
local function stk(p,c) pcall(function() local s=Instance.new("UIStroke") s.Color=c or LN s.Thickness=1 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=p end) end
local sg=Instance.new("ScreenGui"); sg.Name="HH_LITE"
set(sg,"ResetOnSpawn",false); set(sg,"DisplayOrder",999998); set(sg,"IgnoreGuiInset",true); set(sg,"ZIndexBehavior",Enum.ZIndexBehavior.Global); sg.Parent=pg
local map=workspace:FindFirstChild("Map")
local cRoot=RS:FindFirstChild("Countries")
local buyF,sendT,respT,useStrike
task.spawn(function()
	pcall(function() buyF=RS:WaitForChild("Cities",3):WaitForChild("PurchaseFactory",3) end)
	pcall(function() sendT=RS:WaitForChild("Diplomacy",3):WaitForChild("TrySendTreaty",3) end)
	pcall(function() respT=RS:WaitForChild("Diplomacy",3):WaitForChild("TreatyResponse",3) end)
	pcall(function() useStrike=RS:WaitForChild("Strikes",3):WaitForChild("UseStrike",3) end)
end)
local function me()
	local ov=plr:FindFirstChild("Country")
	if ov and ov.Value then return ov.Value end
	if not cRoot or not cRoot.Parent then cRoot=RS:FindFirstChild("Countries") end
	local top=pg:FindFirstChild("TopScreen")
	if top and cRoot then
		local best,f=nil,nil
		pcall(function()
			for _,d in ipairs(top:GetDescendants()) do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible then
					local ok,t=pcall(function() return d.Text end)
					local ok2,y=pcall(function() return d.AbsolutePosition.Y end)
					if ok and ok2 and y<160 then
						local c=cRoot:FindFirstChild((t or ""):match("^%s*(.-)%s*$"))
						if c and (not best or y<best) then best=y f=c end
					end
				end
			end
		end)
		return f
	end
end
local function col(c) if not c then return nil end local ok,v=pcall(function() return c:GetAttribute("color") end) if ok and typeof(v)=="Color3" then return v end end
local function near(a,b) return math.abs(a.R-b.R)<0.03 and math.abs(a.G-b.G)<0.03 and math.abs(a.B-b.B)<0.03 end
local function cities()
	if not cRoot or not cRoot.Parent then cRoot=RS:FindFirstChild("Countries") end
	local l={}
	if cRoot then for _,c in ipairs(cRoot:GetChildren()) do local cf=c:FindFirstChild("Cities")
		if cf then for _,x in ipairs(cf:GetChildren()) do
			local ok,h=pcall(function() return x:GetAttribute("tileName")~=nil and type(x:GetAttribute("factories"))=="number" end)
			if ok and h then l[#l+1]=x end
		end end
	end end
	return l
end
local function owner(c)
	local p,g=c,0
	while p and p.Parent and p.Parent~=cRoot and g<10 do p=p.Parent g+=1 end
	return p and p.Parent==cRoot and p or nil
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
local function tileOf(c) local t=tname(c) return t and map and map:FindFirstChild(t) or nil end
local function warSet(c)
	local s={}
	local d=c and c:FindFirstChild("Diplomacy")
	local e=d and d:FindFirstChild("Enemies")
	if e then for _,ch in ipairs(e:GetChildren()) do s[ch.Name]=true end end
	return s
end
local function warCols(ws)
	local t={}
	if cRoot then for n in pairs(ws) do local c=cRoot:FindFirstChild(n) local v=col(c) if v then t[#t+1]=v end end end
	return t
end
-- UI
local panel=Instance.new("Frame")
set(panel,"Size",UDim2.new(0,300,0,392)); set(panel,"AnchorPoint",Vector2.new(1,0)); set(panel,"Position",UDim2.new(1,-8,0,60))
set(panel,"BackgroundColor3",BG); set(panel,"BackgroundTransparency",0.04); set(panel,"Active",true); set(panel,"ZIndex",10); panel.Parent=sg
cor(panel,8); stk(panel,LN)
local head=Instance.new("TextButton")
set(head,"Size",UDim2.new(1,0,0,22)); set(head,"BackgroundColor3",SU); set(head,"Text","⋮⋮  HH lite"); set(head,"TextColor3",MU); set(head,"TextSize",11); set(head,"Font",FB); set(head,"AutoButtonColor",false); set(head,"BorderSizePixel",0); set(head,"ZIndex",11); head.Parent=panel
cor(head,8)
local open=Instance.new("TextButton")
set(open,"Size",UDim2.new(0,44,0,30)); set(open,"Position",UDim2.new(0,8,0,60)); set(open,"BackgroundColor3",BG); set(open,"Text","HH"); set(open,"TextColor3",TX); set(open,"TextSize",13); set(open,"Font",FB); set(open,"ZIndex",12); open.Parent=sg
cor(open,6); stk(open,TX)
local function B(x,y,w,h,t)
	local b=Instance.new("TextButton")
	set(b,"Size",UDim2.new(0,w,0,h)); set(b,"Position",UDim2.new(0,x,0,y)); set(b,"BackgroundColor3",S2); set(b,"Text",t); set(b,"TextColor3",TX); set(b,"TextSize",11); set(b,"Font",FM); set(b,"BorderSizePixel",0); set(b,"AutoButtonColor",false); set(b,"ZIndex",11); b.Parent=panel
	cor(b,5); stk(b,LN); return b
end
local function I(x,y,w,h,def,ph)
	local t=Instance.new("TextBox")
	set(t,"Size",UDim2.new(0,w,0,h)); set(t,"Position",UDim2.new(0,x,0,y)); set(t,"BackgroundColor3",SU); set(t,"Text",def); set(t,"PlaceholderText",ph or ""); set(t,"TextColor3",TX); set(t,"PlaceholderColor3",MU); set(t,"TextSize",11); set(t,"Font",FO); set(t,"ClearTextOnFocus",false); set(t,"BorderSizePixel",0); set(t,"ZIndex",11); t.Parent=panel
	cor(t,5); stk(t,LN); return t
end
local function L(x,y,w,h)
	local l=Instance.new("TextLabel")
	set(l,"Size",UDim2.new(0,w,0,h)); set(l,"Position",UDim2.new(0,x,0,y)); set(l,"BackgroundTransparency",1); set(l,"Text",""); set(l,"TextColor3",MU); set(l,"TextSize",10); set(l,"Font",FO); set(l,"TextXAlignment",Enum.TextXAlignment.Left); set(l,"TextWrapped",true); set(l,"ZIndex",11); l.Parent=panel
	return l
end
local function chip(b,on) set(b,"BackgroundColor3",on and ON or S2) set(b,"TextColor3",on and OT or TX) end
local farmB=B(6,26,150,24,"ФАРМ: ВЫКЛ")
local limI=I(160,26,60,24,"7","лимит")
local maxB=B(224,26,70,24,"MAX")
local farmL=L(6,52,288,14)
local frI=I(6,70,288,24,"","страна друга")
local thrI=I(6,98,64,24,"7","порог")
local cntI=I(74,98,64,24,"20","кол-во")
local hlB=B(142,98,152,24,"ПОДСВЕТ")
local clrB=B(6,126,140,24,"СНЯТЬ")
local landB=B(150,126,144,24,"СУША: ВЫКЛ")
local monI=I(6,154,288,24,"","деньги (пусто = 90% друга)")
local reqB=B(6,182,140,26,"ЗАПРОС")
local giveB=B(150,182,144,26,"ОТДАТЬ")
local trL=L(6,210,288,16)
local wlI=I(6,230,196,24,"","принятие от (через ,)")
local accB=B(206,230,88,24,"ПРИЁМ")
local drB=B(6,258,140,24,"ДРОНЫ: ВЫКЛ")
local drI=I(150,258,54,24,"1","сек")
local warB=B(208,258,86,24,"ВОЙНА")
local drL=L(6,284,288,14)
local lhB=B(6,302,110,24,"LOW HP")
local lhI=I(120,302,54,24,"35","HP")
local ownB=B(178,302,54,24,"СВОИ")
local lhL=L(236,302,58,24)
local stopB=B(6,330,288,26,"СТОП ВСЁ")
local hint=L(6,360,288,26)
set(hint,"Text","тяни за шапку · двойной тап = сброс")
-- state
local farmOn,limit,form,pend=false,7,1,{}
local takeLand,accOn,drOn,warOnly,lhOn,lhOwn=false,false,false,true,false,false
local thr,cnt,lhThr,drInt=7,20,35,1
local marks,sel,press={},{},0
local lhEnt={}
local sent,busy=0,false
local drFired=0
-- drag
do
	local drag,moved,sp,gp,tap=false,false,nil,nil,0
	local function rect(p,o) local a,s=o.AbsolutePosition,o.AbsoluteSize return p.X>=a.X and p.X<=a.X+s.X and p.Y>=a.Y and p.Y<=a.Y+s.Y end
	local ctrl={farmB,limI,maxB,frI,thrI,cntI,hlB,clrB,landB,monI,reqB,giveB,wlI,accB,drB,drI,warB,lhB,lhI,ownB,stopB}
	track(UIS.InputBegan:Connect(function(i)
		if i.UserInputType~=Enum.UserInputType.Touch and i.UserInputType~=Enum.UserInputType.MouseButton1 then return end
		if not panel.Visible then return end
		local p=Vector2.new(i.Position.X,i.Position.Y)
		if not rect(p,panel) then return end
		if not rect(p,head) then for _,c in ipairs(ctrl) do if rect(p,c) then return end end end
		local ap=panel.AbsolutePosition
		set(panel,"AnchorPoint",Vector2.new(0,0)); set(panel,"Position",UDim2.fromOffset(ap.X,ap.Y))
		drag,moved=true,false; sp=p; gp=ap
		local t=os.clock(); if t-tap<0.32 then set(panel,"AnchorPoint",Vector2.new(1,0)) set(panel,"Position",UDim2.new(1,-8,0,60)) drag=false end; tap=t
	end))
	track(UIS.InputChanged:Connect(function(i)
		if not drag then return end
		local t=i.UserInputType
		if t~=Enum.UserInputType.Touch and t~=Enum.UserInputType.MouseMovement then return end
		local d=Vector2.new(i.Position.X,i.Position.Y)-sp
		if math.abs(d.X)>4 or math.abs(d.Y)>4 then moved=true end
		if not moved then return end
		local cam=workspace.CurrentCamera
		local v=cam and cam.ViewportSize or Vector2.new(1280,720)
		local s=panel.AbsoluteSize
		set(panel,"Position",UDim2.fromOffset(math.clamp(gp.X+d.X,4,math.max(4,v.X-s.X-4)),math.clamp(gp.Y+d.Y,4,math.max(4,v.Y-s.Y-4))))
	end))
	track(UIS.InputEnded:Connect(function(i)
		local t=i.UserInputType
		if t==Enum.UserInputType.Touch or t==Enum.UserInputType.MouseButton1 then drag=false end
	end))
end
head.MouseButton1Click:Connect(function() panel.Visible=false end)
open.MouseButton1Click:Connect(function() panel.Visible=not panel.Visible end)
-- markers
local function marker(tile,text,size)
	local ok,g=pcall(function()
		local b=Instance.new("BillboardGui")
		b.Adornee=tile; b.Size=size or UDim2.new(0,52,0,30); b.AlwaysOnTop=true; b.Active=false; b.LightInfluence=0; b.StudsOffset=Vector3.new(0,2.4,0); b.Parent=tile
		local f=Instance.new("Frame"); f.Name="Bg"; f.Size=UDim2.new(1,0,1,0); f.BackgroundColor3=BG; f.BackgroundTransparency=0.25; f.BorderSizePixel=0; f.Active=false; f.Parent=b
		cor(f,5); stk(f,ON)
		local t=Instance.new("TextLabel"); t.Name="V"; t.Size=UDim2.new(1,0,1,0); t.BackgroundTransparency=1; t.Text=text; t.TextColor3=TX; t.TextSize=12; t.Font=FO; t.Active=false; t.Parent=f
		regW(b); return b
	end)
	return ok and g or nil
end
local function clearMarks() for _,m in ipairs(marks) do pcall(function() m:Destroy() end) end marks={} sel={} end
local function highlight()
	clearMarks()
	local f=cRoot and cRoot:FindFirstChild((frI.Text or ""):match("^%s*(.-)%s*$"))
	if not f then set(trL,"Text","нет страны друга") return end
	press+=1
	local n=math.clamp(math.floor(tonumber(cntI.Text) or 20),1,200)
	local th=tonumber(thrI.Text) or 7
	local cand,tot={},0
	for _,c in ipairs(cities()) do
		if owner(c)==f and not isCap(c) then
			tot+=1
			if prog(c)<th then cand[#cand+1]={c=c,e=prog(c)} end
		end
	end
	table.sort(cand,function(a,b) return a.e<b.e end)
	local drawn=0
	if #cand>0 then
		local off=((press-1)*n)%#cand
		for i=0,math.min(n,#cand)-1 do
			local c=cand[(off+i)%#cand+1].c
			local t=tileOf(c)
			local g=t and marker(t,prog(c).."/"..cmax(c))
			if g then marks[#marks+1]=g sel[#sel+1]=c drawn+=1 end
		end
	end
	set(trL,"Text","подсвет "..drawn.."/"..tot.." #"..press)
end
-- farm
local function fireOnce(c)
	if not buyF then return false end
	if form==1 then return pcall(function() buyF:FireServer(c) end)
	elseif form==2 then return pcall(function() buyF:FireServer(c.Name) end)
	else return pcall(function() buyF:FireServer(c.Name,c.Parent.Parent.Name) end) end
end
local function farmTick()
	local m=me()
	if not m or not buyF then set(farmL,"Text","нет страны/remote") return end
	local lim=(limit=="max") and 999 or limit
	local built,need=0,0
	for _,c in ipairs(cities()) do
		if owner(c)==m and not isCap(c) then
			local e=prog(c)
			local mx=cmax(c)
			local target=math.min(lim,mx)
			local p=pend[c]
			local left=(p and os.clock()-p.t<3) and p.n or 0
			local want=target-e-left
			if want>0 then
				need+=want
				local before=prog(c)
				fireOnce(c)
				pend[c]={n=left+1,t=os.clock()}
				sent+=1
				task.wait(0.05)
				if prog(c)>before then built+=1 end
			end
		end
	end
	if sent>0 and built==0 and form<3 and need>0 then form+=1 end
	set(farmL,"Text","осталось "..need.." | отправ "..sent.." | f"..form)
end
-- treaties
local function friendMoney(f)
	for _,k in ipairs({"money","Money","treasury","cash","balance"}) do
		local ok,v=pcall(function() return f:GetAttribute(k) end)
		if ok and type(v)=="number" and v>0 then return v end
	end
	return 0
end
local function emptyTiles(co)
	local out={}
	if not map or not co then return out end
	local c=col(co)
	local ct={}
	for _,x in ipairs(cities()) do local t=tname(x) if t then ct[t]=true end end
	for _,t in ipairs(map:GetChildren()) do
		if t:IsA("BasePart") and not ct[t.Name] then
			local ok,tc=pcall(function() return t.Color end)
			if ok and c and near(tc,c) then out[#out+1]=t.Name end
		end
	end
	return out
end
local function send(f,data)
	if not sendT then return false end
	if sendT:IsA("RemoteFunction") then
		local ok,r=pcall(function() return sendT:InvokeServer(f,data) end)
		return ok and r==true
	end
	local ok=pcall(function() sendT:FireServer(f,data) end)
	return ok
end
local function request()
	if busy then set(trL,"Text","ждём") return end
	local m=me()
	local f=cRoot and cRoot:FindFirstChild((frI.Text or ""):match("^%s*(.-)%s*$"))
	if not m or not f or f==m then set(trL,"Text","нет друга/страны") return end
	local names={}
	for _,c in ipairs(sel) do if owner(c)==f then local t=tname(c) if t then names[#names+1]=t end end end
	local land=takeLand and emptyTiles(f) or {}
	if #names==0 and #land==0 then set(trL,"Text","подсвети или вкл СУША") return end
	local txt=(monI.Text or ""):gsub("[%s,]","")
	local money=(txt=="") and math.floor(friendMoney(f)*0.9) or math.max(0,tonumber(txt) or 0)
	busy=true
	task.spawn(function()
		if #names>0 then
			set(trL,"Text","шлю города "..#names)
			send(f,{takeTiles=names,giveTiles={},money=money,treatyType="Demand",manpower=0,puppet=false})
			money=0
			task.wait(1)
		end
		local i=1
		while i<=#land and alive() do
			local chunk={}
			for j=i,math.min(i+59,#land) do chunk[#chunk+1]=land[j] end
			set(trL,"Text","суша "..math.min(i+59,#land).."/"..#land)
			send(f,{takeTiles=chunk,giveTiles={},money=money,treatyType="Demand",manpower=0,puppet=false})
			money=0
			i+=60
			task.wait(1)
		end
		set(trL,"Text","готово")
		busy=false
	end)
end
local function give()
	if busy then set(trL,"Text","ждём") return end
	local m=me()
	local f=cRoot and cRoot:FindFirstChild((frI.Text or ""):match("^%s*(.-)%s*$"))
	if not m or not f or f==m then set(trL,"Text","нет друга/страны") return end
	local tiles={}
	for _,c in ipairs(cities()) do if owner(c)==m and not isCap(c) then local t=tname(c) if t then tiles[#tiles+1]=t end end end
	for _,n in ipairs(emptyTiles(m)) do tiles[#tiles+1]=n end
	if #tiles==0 then set(trL,"Text","нечего отдавать") return end
	busy=true
	task.spawn(function()
		set(trL,"Text","отдаю "..#tiles)
		send(f,{takeTiles={},giveTiles=tiles,money=0,treatyType="Aid",manpower=0,puppet=false})
		task.wait(1)
		set(trL,"Text","отдано")
		busy=false
	end)
end
local accepted={}
local function scanAccept()
	if not accOn or not respT then return end
	local m=me()
	local d=m and m:FindFirstChild("Diplomacy")
	local tf=d and d:FindFirstChild("Treaties")
	if not tf then return end
	local wl={}
	for w in (wlI.Text or ""):gmatch("[^,]+") do wl[w:match("^%s*(.-)%s*$"):lower()]=true end
	for _,t in ipairs(tf:GetChildren()) do
		if wl[t.Name:lower()] and not accepted[t] then
			accepted[t]=true
			if respT:IsA("RemoteFunction") then pcall(function() respT:InvokeServer(t,true) end)
			else pcall(function() respT:FireServer(t,true) end) end
			set(trL,"Text","принято: "..t.Name)
		end
	end
	for k in pairs(accepted) do if not k.Parent then accepted[k]=nil end end
end
-- drones
local function droneTick()
	local m=me()
	if not m or not useStrike or not map then set(drL,"Text","нет remote/страны") return end
	local pi=m:FindFirstChild("ProductionItems")
	local d=pi and pi:FindFirstChild("Drones")
	local stock=d and d:GetAttribute("stock") or 0
	stock=type(stock)=="number" and math.floor(stock) or 0
	if stock<1 then set(drL,"Text","дронов 0") return end
	local myCol=col(m)
	local wc=warOnly and warCols(warSet(m)) or nil
	local best,bhp=nil,nil
	for _,t in ipairs(map:GetChildren()) do
		if t:IsA("BasePart") then
			local ok,tc=pcall(function() return t.Color end)
			if ok and typeof(tc)=="Color3" and not (myCol and near(tc,myCol)) then
				local enemy=true
				if wc then
					enemy=false
					for _,v in ipairs(wc) do if near(tc,v) then enemy=true break end end
				end
				if enemy then
					for _,u in ipairs(t:GetChildren()) do
						local hp=u:GetAttribute("health")
						if type(hp)=="number" and hp>0 and (not bhp or hp<bhp) then best,bhp=t,hp end
					end
				end
			end
		end
	end
	if best then
		local ok,r=pcall(function() return useStrike:InvokeServer(best,"drone") end)
		if ok and r then drFired+=1 end
	end
	set(drL,"Text","дронов "..stock.." | пуск "..drFired)
end
-- low hp
local function lhDrop(u)
	local e=lhEnt[u]
	if not e then return end
	pcall(function() if e.bb then e.bb:Destroy() end end)
	pcall(function() if e.edge then e.edge:Destroy() end end)
	lhEnt[u]=nil
end
local function lhClear() for u in pairs(lhEnt) do lhDrop(u) end end
local function lhScan()
	if not map then return end
	local m=me()
	local myCol=col(m)
	local wc=warOnly and warCols(warSet(m)) or nil
	local found={}
	for _,t in ipairs(map:GetChildren()) do
		if t:IsA("BasePart") then
			for _,u in ipairs(t:GetChildren()) do
				local hp=u:GetAttribute("health")
				if type(hp)=="number" and hp>0 and hp<=lhThr then
					local ok,uc=pcall(function() return u:GetAttribute("color") end)
					if ok and typeof(uc)=="Color3" then
						local own=myCol and near(uc,myCol)
						local pass=false
						if own then pass=lhOwn
						elseif wc then for _,v in ipairs(wc) do if near(uc,v) then pass=true break end end
						else pass=true end
						if pass then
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
	for i=1,math.min(#found,24) do
		local it=found[i]
		keep[it.u]=true
		local e=lhEnt[it.u]
		if not e then
			local bb=marker(it.p,"! "..math.floor(it.h),UDim2.new(0,56,0,30))
			local f=Instance.new("Frame")
			set(f,"Size",UDim2.new(0,44,0,44)); set(f,"AnchorPoint",Vector2.new(0.5,0.5)); set(f,"BackgroundColor3",BG); set(f,"BackgroundTransparency",0.25); set(f,"BorderSizePixel",0); set(f,"Visible",false); set(f,"Active",false); set(f,"ZIndex",9); f.Parent=sg
			cor(f,22); stk(f,ON)
			local a=Instance.new("TextLabel"); a.Name="A"; set(a,"Size",UDim2.new(1,0,0,20)); set(a,"Position",UDim2.new(0,0,0,2)); set(a,"BackgroundTransparency",1); set(a,"Text","▲"); set(a,"TextColor3",ON); set(a,"TextSize",15); set(a,"Font",FB); set(a,"ZIndex",10); a.Parent=f
			local h=Instance.new("TextLabel"); h.Name="H"; set(h,"Size",UDim2.new(1,0,0,16)); set(h,"Position",UDim2.new(0,0,0,24)); set(h,"BackgroundTransparency",1); set(h,"Text","0"); set(h,"TextColor3",TX); set(h,"TextSize",11); set(h,"Font",FO); set(h,"ZIndex",10); h.Parent=f
			e={bb=bb,edge=f,ph=math.random()*6}
			lhEnt[it.u]=e
		end
		e.p=it.p
		local v=e.bb and e.bb:FindFirstChild("Bg")
		local lbl=v and v:FindFirstChild("V")
		if lbl then lbl.Text="! "..math.floor(it.h) end
		local eh=e.edge:FindFirstChild("H")
		if eh then eh.Text=tostring(math.floor(it.h)) end
	end
	for u in pairs(lhEnt) do if not keep[u] then lhDrop(u) end end
	local n=0 for _ in pairs(lhEnt) do n+=1 end
	set(lhL,"Text",n.." цел.")
end
local atan2=math.atan2 or function(y,x) return math.atan(y,x) end
track(RunS.RenderStepped:Connect(function()
	if not alive() or not lhOn then return end
	local cam=workspace.CurrentCamera
	if not cam then return end
	local v=cam.ViewportSize
	local cx,cy=v.X/2,v.Y/2
	local hw,hh=cx-44,cy-44
	local t=os.clock()
	for u,e in pairs(lhEnt) do
		if not u.Parent or not e.p or not e.p.Parent then lhDrop(u) continue end
		local sp,on=cam:WorldToViewportPoint(e.p.Position)
		local inside=on and sp.Z>0 and sp.X>=8 and sp.X<=v.X-8 and sp.Y>=8 and sp.Y<=v.Y-8
		if inside then
			if e.bb then e.bb.Enabled=true e.bb.StudsOffset=Vector3.new(0,2.4+0.25*math.sin(t*3+e.ph),0) end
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
-- buttons
farmB.MouseButton1Click:Connect(function() farmOn=not farmOn chip(farmB,farmOn) set(farmB,"Text",farmOn and "ФАРМ: ВКЛ" or "ФАРМ: ВЫКЛ") end)
maxB.MouseButton1Click:Connect(function() limit=(limit=="max") and 7 or "max" chip(maxB,limit=="max") set(limI,"Text",limit=="max" and "MAX" or "7") end)
limI.FocusLost:Connect(function()
	local t=(limI.Text or ""):lower()
	if t=="max" then limit="max" chip(maxB,true)
	else limit=math.clamp(math.floor(tonumber(t) or 7),1,50) chip(maxB,false) set(limI,"Text",tostring(limit)) end
end)
hlB.MouseButton1Click:Connect(highlight)
clrB.MouseButton1Click:Connect(function() clearMarks() set(trL,"Text","снято") end)
landB.MouseButton1Click:Connect(function() takeLand=not takeLand chip(landB,takeLand) set(landB,"Text",takeLand and "СУША: ВКЛ" or "СУША: ВЫКЛ") end)
reqB.MouseButton1Click:Connect(request)
giveB.MouseButton1Click:Connect(give)
accB.MouseButton1Click:Connect(function() accOn=not accOn chip(accB,accOn) end)
drB.MouseButton1Click:Connect(function() drOn=not drOn chip(drB,drOn) set(drB,"Text",drOn and "ДРОНЫ: ВКЛ" or "ДРОНЫ: ВЫКЛ") end)
drI.FocusLost:Connect(function() drInt=math.clamp(tonumber(drI.Text) or 1,0.3,30) set(drI,"Text",tostring(drInt)) end)
warB.MouseButton1Click:Connect(function() warOnly=not warOnly chip(warB,warOnly) end)
chip(warB,true)
lhB.MouseButton1Click:Connect(function() lhOn=not lhOn chip(lhB,lhOn) if not lhOn then lhClear() set(lhL,"Text","выкл") end end)
lhI.FocusLost:Connect(function() lhThr=math.clamp(math.floor(tonumber(lhI.Text) or 35),1,100) set(lhI,"Text",tostring(lhThr)) end)
ownB.MouseButton1Click:Connect(function() lhOwn=not lhOwn chip(ownB,lhOwn) end)
stopB.MouseButton1Click:Connect(function()
	farmOn,drOn,lhOn,accOn=false,false,false,false
	chip(farmB,false) set(farmB,"Text","ФАРМ: ВЫКЛ")
	chip(drB,false) set(drB,"Text","ДРОНЫ: ВЫКЛ")
	chip(lhB,false) chip(accB,false)
	lhClear() clearMarks()
	set(trL,"Text","стоп")
end)
-- loops
task.spawn(function() while alive() do if farmOn then pcall(farmTick) end task.wait(0.4) end end)
task.spawn(function() while alive() do if drOn then pcall(droneTick) end task.wait(drInt) end end)
task.spawn(function() while alive() do if lhOn then pcall(lhScan) end pcall(scanAccept) task.wait(0.5) end end)
print("HH LITE OK")