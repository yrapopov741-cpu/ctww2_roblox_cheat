-- HH lite · debt finish · capital priority · per-type speed · cd scheduler · marker culling · land requests
-- rev2: per-endpoint batch cache · OLS still/moving/jump · adaptive minF · bayes attribution · sched fast descent · passive dump
print("HH LITE START")
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local CAS=game:GetService("ContextActionService")
local RunS=game:GetService("RunService")
local Http=game:GetService("HttpService")
local plr=Players.LocalPlayer
local PG=plr:WaitForChild("PlayerGui")
pcall(function() CAS:UnbindAction("HH_PICK") end)
local GEN=(_G.__HH_GEN or 0)+1
_G.__HH_GEN=GEN
_G.__HH_DRGEN=(_G.__HH_DRGEN or 0)+1
local function alive() return _G.__HH_GEN==GEN end
if _G.__HH_DM then pcall(function() _G.__HH_DM.flush() end) end
for _,c in ipairs(_G.__HH_C or {}) do pcall(function() c:Disconnect() end) end
_G.__HH_C={}
for _,c in pairs(_G.__HH_TILECONNS or {}) do pcall(function() c:Disconnect() end) end
_G.__HH_TILECONNS={}
for _,k in ipairs({"__HH_DRCONN","__HH_DRCONN2","__HH_DRHB"}) do
if _G[k] then pcall(function() _G[k]:Disconnect() end) _G[k]=nil end
end
local function track(c) table.insert(_G.__HH_C,c) return c end
for _,g in ipairs(_G.__HH_W or {}) do pcall(function() g:Destroy() end) end
_G.__HH_W={}
local function regW(g) table.insert(_G.__HH_W,g) return g end
for _,n in ipairs({"HH_LITE","HH_LOWHP","HH_AUTODRONE","HH_DRONEDBG","HH_PROBE","DRONE_RETREAT_GUI","HH_DUMP"}) do
local g=PG:FindFirstChild(n) if g then g:Destroy() end
end
local function main()
local C={bg=Color3.fromRGB(18,20,26),sur=Color3.fromRGB(26,29,38),btn=Color3.fromRGB(38,42,54),line=Color3.fromRGB(58,64,80),txt=Color3.fromRGB(226,232,240),mut=Color3.fromRGB(140,150,168),amber=Color3.fromRGB(224,175,104),mint=Color3.fromRGB(126,196,152),red=Color3.fromRGB(200,110,110),dark=Color3.fromRGB(18,20,26)}
local F={mono=Enum.Font.RobotoMono,med=Enum.Font.GothamMedium,bold=Enum.Font.GothamBold}
local S={farmOn=false,farmMode="chaos",limit=7,form=1,formLocked=false,formOpt=false,optT=0,optBase=0,optShape=1,
probeDead={},probeWatch=nil,sent=0,grown=0,lastReason="",stopAll=false,myOverride="",friend="",
sel={},marks={},pool={},press=0,hlThr=7,hlCnt=50,hlDir="lt",giveMode=1,money="",wl="",
busy=false,accOn=false,accepted={},defOn=false,defMax=5,defShape=1,defSent=0,defEffSum=0,defWatch=0,
lhOn=false,lhThr=35,lhOwn=false,lhWar=true,lh={},lhBig=false,pick=nil,lastTile=nil,dirty=false}
local D={on=false,int=0.25,mode="finish",war=true,pct=60,fired=0,kills=0,noKill=0,miss=0,
factor=2.0,hops=0,dwell=4.0,dMean=11,fly=24,minF=1.2,lastFire=0,lastTile=nil,
best=nil,msg="",cands=0,free=0,idxN={},idxK={},hist={},shots={},pairsO={},byTile={},foreign={},
cand={},noWin=0,originCache={},pathCache={},myTiles={},myTilesAt=0,byTileMap=nil,byTileAt=0,
groups={},debt={},capSet={},capAt=0,minFState={}}
local R={buyF=nil,sendT=nil,respT=nil,strike=nil,SC=nil,defB=nil,launched=nil}
local UI={ctrls={}}
local Cache={own={},war={},other={},enemyAll={},idx={},warKeys={},myKey=-1}
local Grp={own={a=Cache.own,i={}},war={a=Cache.war,i={}},other={a=Cache.other,i={}}}
local Pend={objs={}}
local DefPend={}
local Valid={}
local UnitMeta={}
local CityCache={}
local lastSig=nil
local labelCache={}
local function setLabel(l,t) if labelCache[l]~=t then labelCache[l]=t l.Text=t end end
local function set(i,p,v) pcall(function() i[p]=v end) end
local function cor(p,r) pcall(function() local c=Instance.new("UICorner") c.CornerRadius=UDim.new(0,r or 6) c.Parent=p end) end
local function stk(p,c) pcall(function() local s=Instance.new("UIStroke") s.Color=c or C.line s.Thickness=1 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=p end) end
local function chip(b,on,col) set(b,"BackgroundColor3",on and (col or C.mint) or C.btn) set(b,"TextColor3",on and C.dark or C.txt) end
local function dirty() S.dirty=true end
-- ===== passive dump (JSONL, rotation) =====
local DM={on=false,file=nil,part=1,bytes=0,lines=0,buf={},bufB=0,lastFl=0,t0=os.clock(),warned=false}
local DD={units={},attrsU={},cityAt=0,myAt=0,snapAt=0,grpHop=0}
local DM_LIM=400000
local function dmPlain(v)
local tv=type(v)
if tv=="number" or tv=="boolean" then return v end
if tv=="string" then return v end
return tostring(v)
end
local function dmTable(t)
local out={}
for k,v in pairs(t) do
local tk=type(k)
local key=(tk=="string") and k or ((tk=="number") and tostring(k) or nil)
if key then
local tv=type(v)
if tv=="table" then out[key]=dmTable(v) else out[key]=dmPlain(v) end
end
end
return out
end
local function dmEnc(t)
local ok,s=pcall(Http.JSONEncode,Http,t)
return ok and s or nil
end
local function dmNewFile()
DM.part=DM.part+1
DM.file=("hh_dump_%s_p%d.jsonl"):format(os.date("%y%m%d_%H%M%S",os.time()),DM.part)
DM.bytes=0
end
local function dmFlush(force)
if not DM.on or #DM.buf==0 then return end
local now=os.clock()
if not force and DM.bufB<16000 and now-DM.lastFl<2 then return end
local chunk=table.concat(DM.buf)
DM.buf={} DM.bufB=0 DM.lastFl=now
local ok=pcall(function() appendfile(DM.file,chunk) end)
if ok then
DM.bytes=DM.bytes+#chunk
if DM.bytes>=DM_LIM then dmNewFile() end
end
end
local function dmInit()
if not canFile then
if not DM.warned then DM.warned=true warn("HH DUMP OFF: no writefile/appendfile") end
return
end
if typeof(appendfile)~="function" then
DM.on=canFile
DM.file=("hh_dump_%s_p1.jsonl"):format(os.date("%y%m%d_%H%M%S",os.time()))
else
DM.on=true
DM.file=("hh_dump_%s_p1.jsonl"):format(os.date("%y%m%d_%H%M%S",os.time()))
end
_G.__HH_DM=DM
end
local function dmRow(tbl)
if not DM.on then return end
tbl.t=math.floor((os.clock()-DM.t0)*100)/100
local s=dmEnc(tbl)
if not s then return end
DM.lines=DM.lines+1
DM.buf[#DM.buf+1]=s.."\n"
DM.bufB=DM.bufB+#s+1
dmFlush(false)
end
local DM={}
DM.ev=dmRow
function DM.flush() dmFlush(true) end
function DM.stat() return DM.part,DM.bytes,DM.lines end
local function dmCfg(k,v) DM.ev({ev="cfg",k=k,v=dmPlain(v)}) end
-- ===== access helpers =====
local function callRemote(r,args,timeout)
if typeof(r)~="Instance" then return false,nil,"нет remote" end
local n=args.n or #args
if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
local ok=pcall(r.FireServer,r,table.unpack(args,1,n))
if not ok then return false,nil,"err вызова" end
return true,nil,"sent"
end
if not r:IsA("RemoteFunction") then return false,nil,"не remote" end
local co=coroutine.running()
local done,out,timer=false,nil,nil
local function fin(res)
if done then return end
done,out=true,res
if timer then pcall(function() task.cancel(timer) end) end
if coroutine.status(co)=="suspended" then pcall(task.spawn,co) end
end
task.spawn(function() fin(table.pack(pcall(r.InvokeServer,r,table.unpack(args,1,n)))) end)
if not done then timer=task.delay(timeout or 5,fin,nil) coroutine.yield() end
if not out then return false,nil,"таймаут" end
if not out[1] then return false,nil,"err вызова" end
local res=table.pack(table.unpack(out,2,out.n))
if res[1]==false and type(res[2])=="string" then return false,res,res[2] end
return true,res,nil
end
task.spawn(function()
pcall(function() R.buyF=RS:WaitForChild("Cities",6):WaitForChild("PurchaseFactory",6) end)
pcall(function() R.defB=RS:WaitForChild("Cities",6):WaitForChild("PurchaseDefense",6) end)
pcall(function() R.sendT=RS:WaitForChild("Diplomacy",6):WaitForChild("TrySendTreaty",6) end)
pcall(function() R.respT=RS:WaitForChild("Diplomacy",6):WaitForChild("TreatyResponse",6) end)
pcall(function() R.strike=RS:WaitForChild("Strikes",6):WaitForChild("UseStrike",6) end)
pcall(function() R.launched=RS:WaitForChild("Strikes",6):WaitForChild("DroneLaunched",6) end)
pcall(function() R.SC=require(RS:WaitForChild("Common",6):WaitForChild("StrikesCommon",6)) end)
end)
local function croot() return RS:FindFirstChild("Countries") end
local function map() return workspace:FindFirstChild("Map") end
local function col(c)
if not c then return nil end
local v=c:GetAttribute("color")
if typeof(v)=="Color3" then return v end
return nil
end
local function ckey(c)
if typeof(c)~="Color3" then return nil end
return math.floor(c.R*255+0.5)*65536+math.floor(c.G*255+0.5)*256+math.floor(c.B*255+0.5)
end
-- ===== event tile index =====
local TileKey={}
local Buckets={}
local TileConns=_G.__HH_TILECONNS
local enemyDirty=true
local enemyAt=0
local Load={root=nil,started=false,done=false,count=0}
local function groupOfKey(k)
if k==Cache.myKey then return "own" end
if Cache.warKeys[k] then return "war" end
return "other"
end
local function gAdd(g,t)
local G=Grp[g]
if G.i[t] then return end
local a=G.a
local n=#a+1
a[n]=t G.i[t]=n
end
local function gRemove(g,t)
local G=Grp[g]
local i=G.i[t]
if not i then return end
local a=G.a
local n=#a
local last=a[n]
a[i]=last G.i[last]=i
a[n]=nil G.i[t]=nil
end
local function setTileKey(t,k)
local old=TileKey[t]
if old==k then return end
if old~=nil then
local b=Buckets[old]
if b then
b.set[t]=nil
gRemove(b.g,t)
end
TileKey[t]=nil
end
if k==nil then enemyDirty=true return end
TileKey[t]=k
local b=Buckets[k]
if not b then
b={g=groupOfKey(k),set={}}
Buckets[k]=b
end
b.set[t]=true
gAdd(b.g,t)
enemyDirty=true
end
local function reclassify()
for k,b in pairs(Buckets) do
local ng=groupOfKey(k)
if ng~=b.g then
local old=b.g
for t in pairs(b.set) do
gRemove(old,t)
gAdd(ng,t)
end
b.g=ng
end
end
enemyDirty=true
end
local function attachTile(t)
if not t:IsA("BasePart") then return end
if TileConns[t] then return end
TileConns[t]=t:GetPropertyChangedSignal("Color"):Connect(function()
if not alive() then return end
setTileKey(t,ckey(t.Color))
end)
Load.count=Load.count+1
setTileKey(t,ckey(t.Color))
end
local function detachTile(t)
local c=TileConns[t]
if c then pcall(function() c:Disconnect() end) TileConns[t]=nil Load.count=Load.count-1 end
setTileKey(t,nil)
end
local function resetIndex()
for t,c in pairs(TileConns) do
pcall(function() c:Disconnect() end)
TileConns[t]=nil
end
for g in pairs(Grp) do
local G=Grp[g]
for i=#G.a,1,-1 do G.a[i]=nil end
G.i={}
end
TileKey={}
Buckets={}
Load.count=0
Load.done=false
Load.started=false
enemyDirty=true
end
local function ensureLoad()
local mp=map()
if not mp then return end
if Load.root~=mp then
resetIndex()
Load.root=mp
end
if Load.started then return end
Load.started=true
task.spawn(function()
local root=Load.root
track(root.ChildAdded:Connect(function(ch)
if not alive() then return end
attachTile(ch)
end))
track(root.ChildRemoved:Connect(function(ch)
if not alive() then return end
detachTile(ch)
end))
local list=root:GetChildren()
local t0=os.clock()
for _,o in ipairs(list) do
if not alive() or Load.root~=root then return end
if o.Parent==root then attachTile(o) end
if os.clock()-t0>0.0015 then
task.wait()
t0=os.clock()
end
end
if alive() and Load.root==root then Load.done=true end
end)
end
local function enemyTiles(warOnly)
if warOnly then return Cache.war end
local now=os.clock()
if enemyDirty and now-enemyAt>0.2 then
local out=Cache.enemyAll
local n=0
for _,t in ipairs(Cache.war) do n=n+1 out[n]=t end
for _,t in ipairs(Cache.other) do n=n+1 out[n]=t end
for i=#out,n+1,-1 do out[i]=nil end
enemyDirty=false
enemyAt=now
end
return Cache.enemyAll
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
local r=croot()
if S.myOverride~="" and r then
local c=findCountry(S.myOverride)
if c then return c end
end
local ov=plr:FindFirstChild("Country")
if ov and ov.Value then return ov.Value end
return nil
end
local function cityList(co)
if not co then return {} end
local now=os.clock()
local e=CityCache[co]
if e and now-e.t<0.5 then return e.a end
local out={}
local cf=co:FindFirstChild("Cities")
if cf then
for _,c in ipairs(cf:GetChildren()) do
if c:GetAttribute("tileName")~=nil then out[#out+1]=c end
end
end
CityCache[co]={a=out,t=now}
return out
end
local function cityTiles(co)
local out={}
local mp=map()
if not mp then return out end
for _,c in ipairs(cityList(co)) do
local tn=c:GetAttribute("tileName")
local t=tn and mp:FindFirstChild(tostring(tn))
if t and t:IsA("BasePart") then out[#out+1]=t end
end
return out
end
local function prog(c)
local f=c:GetAttribute("factories") local q=c:GetAttribute("factoryBuildQueue")
f=type(f)=="number" and f or 0 q=type(q)=="number" and q or 0
return f+q,f,q
end
local function cmax(c) local v=c:GetAttribute("maxFactories") return type(v)=="number" and v or 0 end
local function isCap(c) return c:GetAttribute("isCapital")==true end
local function tileFor(c)
local tn=c:GetAttribute("tileName")
if tn==nil then return nil end
local mp=map()
return mp and mp:FindFirstChild(tostring(tn)) or nil
end
local function attr(co,k) local v=co and co:GetAttribute(k) return type(v)=="number" and v or 0 end
local function tech(co,k,d)
local t=co and co:FindFirstChild("Techs")
local v=t and t:GetAttribute(k)
return type(v)=="number" and v or d
end
local function unitHP(u)
local hp=u:GetAttribute("health")
if type(hp)=="number" then return hp end
hp=u:GetAttribute("shipHealth")
if type(hp)=="number" then return hp end
local meta=UnitMeta[u]
local holder=meta and meta.hp
if holder and holder.Parent then
local h2=holder:GetAttribute("health")
if type(h2)=="number" then return h2 end
h2=holder:GetAttribute("shipHealth")
if type(h2)=="number" then return h2 end
end
if u:IsA("Model") then
for _,ch in ipairs(u:GetChildren()) do
local h2=ch:GetAttribute("health")
if type(h2)=="number" then
if meta then meta.hp=ch else UnitMeta[u]={hp=ch} end
return h2
end
h2=ch:GetAttribute("shipHealth")
if type(h2)=="number" then
if meta then meta.hp=ch else UnitMeta[u]={hp=ch} end
return h2
end
end
end
return nil
end
local function unitPart(u)
if u:IsA("BasePart") then return u end
if u:IsA("Model") then
local meta=UnitMeta[u]
if meta and meta.part and meta.part.Parent then return meta.part end
local p=u.PrimaryPart or u:FindFirstChildWhichIsA("BasePart",true)
if p then
if meta then meta.part=p else UnitMeta[u]={part=p} end
end
return p
end
return nil
end
local function attrSpeed(u)
local v=u:GetAttribute("speed")
if type(v)=="number" and v>0.05 then return v end
return 1.2
end
local function isRetreat(u)
local st=u:GetAttribute("state")
if st=="Retreating" then return true end
if type(st)~="string" then return false end
return st:lower():find("retreat")~=nil
end
local function troopType(u)
local tn=u:GetAttribute("troopName") or u.Name
return (tostring(tn):gsub("%d+$",""))
end
local function dxz(a,b) local x,z=a.X-b.X,a.Z-b.Z return math.sqrt(x*x+z*z) end
local DUID_N=0
local DUID={}
local function uidOf(u)
local id=DUID[u]
if not id then DUID_N=DUID_N+1 id=DUID_N DUID[u]=id end
return id
end
local function dmMy(m)
if not m then return end
local a={}
for _,v in ipairs(m:GetAttributes()) do
local tv=typeof(v)
if tv=="number" or tv=="boolean" or tv=="string" then a[v]=m:GetAttribute(v) end
end
local t=m:FindFirstChild("Techs")
if t then
for _,v in ipairs(t:GetAttributes()) do
local tv=typeof(v)
if tv=="number" or tv=="boolean" or tv=="string" then a["tech_"..v]=t:GetAttribute(v) end
end
end
DM.ev({ev="attrs",kind="country",name=m.Name,a=a})
end
local function dmCities(m)
if not m then return end
for _,c in ipairs(cityList(m)) do
local tn=c:GetAttribute("tileName")
if tn then
local _,f,q=prog(c)
DM.ev({ev="attrs",kind="city",name=tostring(tn),a={f=f,q=q,max=cmax(c),cap=c:GetAttribute("isCapital")==true}})
end
end
end
local function dmUnitAttrs(u)
local ty=troopType(u)
if DD.attrsU[ty] then return end
DD.attrsU[ty]=true
local a={}
for _,v in ipairs(u:GetAttributes()) do
local tv=typeof(v)
if tv=="number" or tv=="boolean" or tv=="string" then a[v]=u:GetAttribute(v) end
end
if u:IsA("Model") then
for _,ch in ipairs(u:GetChildren()) do
for _,v in ipairs(ch:GetAttributes()) do
local tv=typeof(v)
if tv=="number" or tv=="boolean" or tv=="string" then a["c_"..v]=ch:GetAttribute(v) end
end
end
end
DM.ev({ev="attrs",kind="unit",name=ty,a=a})
end
-- ===== state detector: still / moving / jump (OLS slope, Claude) =====
local US_WIN,US_SPAN,US_JUMP,US_GAP,US_ON,US_OFF=1.0,0.75,4,1.0,0.4,0.25
local function updateState(h,p,dt)
local state,last=h.state or "still",h[#h]
local gap=dt>US_GAP
local jump=(not gap) and last and ((p.x-last.x)^2+(p.z-last.z)^2)>US_JUMP^2
if gap or jump then table.clear(h) end
h.state,h.t=state,(h.t or 0)+dt
table.insert(h,{t=h.t,x=p.x,z=p.z})
while #h>1 and h.t-h[1].t>US_WIN+1e-6 do table.remove(h,1) end
if jump then return "jump" end
if h.t-h[1].t<US_SPAN-1e-6 then return state end
local n=#h
local mt=0
for i=1,n do mt=mt+h[i].t end
mt=mt/n
local stt,sx,sz=0,0,0
for i=1,n do
local d=h[i].t-mt
stt=stt+d*d sx=sx+d*h[i].x sz=sz+d*h[i].z
end
if stt<1e-9 then return h.state end
local v=math.sqrt(sx*sx+sz*sz)/stt
if v>US_ON then h.state="moving" elseif v<US_OFF then h.state="still" end
return h.state
end
-- ===== adaptive lower bound for minF (Claude) =====
local UB_DOWN,UB_UP,UB_TOL,UB_K=0.045,0.005,0.10,30
local function updateBound(state,x)
if not (x>0 and x<math.huge) then return state.q end
local q=state.q or x
local n,m=state.n or 0,state.m or math.huge
if x>q*(1+UB_TOL) then
n,m=n+1,math.min(m,x)
elseif x>=q*(1-UB_TOL) then
n,m=0,math.huge
end
if x<q then q=math.max(x,q*(1-UB_DOWN)) else q=math.min(x,q*(1+UB_UP)) end
if n>=UB_K then
q,n,m=math.max(q,(q+m)/2),0,math.huge
end
state.q,state.n,state.m=q,n,m
return q
end
-- ===== cooldown scheduler =====
local SCHED={mu=1.15,sig=0.03,eps=0.03,dl=0.04,n=0,bad=0,t0=nil,r=nil,lastRef=0,okrun=0}
local function schedLearn(x,fast)
local lr=fast and 0.6 or 0.3
local e=x-SCHED.mu
if math.abs(e)<=3*math.max(SCHED.sig,0.02) then
SCHED.mu=SCHED.mu+lr*e
SCHED.sig=SCHED.sig+0.15*(math.abs(e)-SCHED.sig)
SCHED.bad=0
elseif SCHED.bad>=2 then
SCHED.mu=x SCHED.bad=0
else
SCHED.bad=SCHED.bad+1
end
SCHED.mu=math.clamp(SCHED.mu,0.4,4)
SCHED.sig=math.clamp(SCHED.sig,0.01,0.4)
end
function SCHED.ok(t)
if SCHED.t0 then
local d=t-SCHED.t0
local n=SCHED.n
if n>0 and SCHED.r then
SCHED.okrun=0
local lo=SCHED.r-SCHED.t0
if d>lo then schedLearn(lo+math.min(d-lo,SCHED.dl)/2,false) end
elseif d<SCHED.mu then
SCHED.okrun=SCHED.okrun+1
schedLearn(d,SCHED.okrun>=3)
else
SCHED.okrun=0
end
local e2=(n==0) and (SCHED.eps+0.2*SCHED.dl) or ((n==1) and SCHED.eps or SCHED.eps*0.7)
SCHED.eps=math.clamp(e2,0.005,0.15)
SCHED.dl=math.clamp(SCHED.dl*((n==0) and 1 or ((n==1) and 0.95 or 1.3)),0.01,0.2)
end
SCHED.t0=t SCHED.n=0
end
function SCHED.refuse(t)
SCHED.r=t SCHED.n=SCHED.n+1 SCHED.lastRef=t SCHED.okrun=0
if SCHED.n==3 and SCHED.t0 then
SCHED.mu=math.clamp(math.max(SCHED.mu,t-SCHED.t0),0.4,4)
SCHED.dl=math.min(2*SCHED.dl,0.2)
end
end
function SCHED.next(t)
if SCHED.n>=3 then return nil end
if not SCHED.t0 then
if SCHED.n==0 then return t end
return math.max(t,(SCHED.r or t)+0.6*SCHED.mu)
end
local at
if SCHED.n==0 then at=SCHED.t0+SCHED.mu-SCHED.eps
elseif SCHED.n==1 then at=(SCHED.r or SCHED.t0)+SCHED.dl
else at=math.max((SCHED.r or SCHED.t0)+2*SCHED.dl,SCHED.t0+SCHED.mu+4*math.max(SCHED.sig,SCHED.dl)) end
return math.max(t,at)
end
function SCHED.reset() SCHED.t0=nil SCHED.n=0 SCHED.r=nil SCHED.okrun=0 end
local function refreshIndex()
local r=croot()
Cache.idx={}
if r then
for _,co in ipairs(r:GetChildren()) do
local k=ckey(col(co))
if k then Cache.idx[k]=co end
end
end
local m=me()
Cache.myKey=ckey(col(m)) or -1
Cache.warKeys={}
local d=m and m:FindFirstChild("Diplomacy")
local e=d and d:FindFirstChild("Enemies")
if e and r then
for _,ch in ipairs(e:GetChildren()) do
local k=ckey(col(r:FindFirstChild(ch.Name)))
if k then Cache.warKeys[k]=true end
end
end
local keys={}
for k in pairs(Cache.warKeys) do keys[#keys+1]=k end
table.sort(keys)
local sig=tostring(Cache.myKey).."|"..table.concat(keys,",")
if sig~=lastSig then
local changed=lastSig~=nil
lastSig=sig
reclassify()
D.capAt=0
if changed and e then
local names={}
for _,ch in ipairs(e:GetChildren()) do names[#names+1]=ch.Name end
DM.ev({ev="wars",n=#names,list=names})
end
end
local now=os.clock()
if r and now-D.capAt>3 then
D.capAt=now
local set={}
local function addCaps(co)
if not co then return end
for _,c in ipairs(cityList(co)) do
if c:GetAttribute("isCapital")==true then
local tn=c:GetAttribute("tileName")
if tn then set[tostring(tn)]=true end
end
end
end
if D.war then
if e then
for _,ch in ipairs(e:GetChildren()) do addCaps(r:FindFirstChild(ch.Name)) end
end
else
for _,co in ipairs(r:GetChildren()) do
if co~=m then addCaps(co) end
end
end
D.capSet=set
end
end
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
S.grown=S.grown+d
local i=1
while d>0 and i<=#s.q do
local b=s.q[i]
if b.sent then
local take=math.min(b.n,d)
b.n=b.n-take d=d-take
if b.n<=0 then table.remove(s.q,i) continue end
end
i=i+1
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
for _,b in ipairs(s.q) do sum=sum+b.n end
if sum==0 and #s.q==0 then Pend.objs[c]=nil end
return sum
end
local function addPending(c,n)
if n<=0 then return nil end
observe(c,prog(c))
local b={n=n,asked=n,t=os.clock(),sent=false}
table.insert(pstate(c).q,b)
return b
end
local function sentPending(b,n)
if not b then return end
b.n=math.max(0,b.n-(b.asked-n))
b.t=os.clock() b.sent=true
end
local function cancelPending(b) if b then b.n=0 end end
local CFG="hh_lite_cfg.json"
local canFile=(typeof(writefile)=="function" and typeof(readfile)=="function")
local REQ={mode=1,cache={}}
-- ===== per-endpoint batch cache (Claude) =====
local function nextBatch(items,cache,endpointId)
local st=cache[endpointId]
if not st then
local m=math.huge
for _,o in pairs(cache) do
if type(o)=="table" and o.lo>0 and o.hi<math.huge then m=math.min(m,o.lo) end
end
st={lo=0,hi=math.huge,start=(m<math.huge) and m or 1,streak=0}
cache[endpointId]=st
end
local k
if st.lo==0 then
k=st.start
elseif st.hi-st.lo<=1 then
k=(st.streak>=50) and st.hi or st.lo
elseif st.hi<math.huge then
k=math.floor((st.lo+st.hi)/2)
else
k=st.lo*2
end
k=math.max(1,math.min(k,#items))
local batch={}
for i=1,k do batch[i]=items[i].id end
return batch,k
end
local function reportBatch(st,k,ok)
if not st or k<=0 then return end
if ok then
st.lo=math.max(st.lo,k) st.streak=st.streak+1
else
st.hi=math.min(st.hi,k) st.streak=0
end
if st.lo>=st.hi then
if ok then st.hi=math.huge else st.lo=0 end
end
end
local function saveCfg()
if not canFile then return end
pcall(function()
writefile(CFG,Http:JSONEncode({my=S.myOverride,fr=S.friend,lim=S.limit,mode=S.farmMode,
cnt=S.hlCnt,thr=S.hlThr,dir=S.hlDir,give=S.giveMode,money=S.money,wl=S.wl,defMax=S.defMax,
drInt=D.int,drMode=D.mode,drWar=D.war,drPct=D.pct,lhThr=S.lhThr,lhOwn=S.lhOwn,lhWar=S.lhWar,reqMode=REQ.mode}))
end)
local function loadCfg()
if not canFile then return end
pcall(function()
if typeof(isfile)=="function" and not isfile(CFG) then return end
local d=Http:JSONDecode(readfile(CFG))
if type(d)~="table" then return end
S.myOverride=d.my or S.myOverride S.friend=d.fr or S.friend
S.limit=d.lim or S.limit S.farmMode=d.mode or S.farmMode
S.hlCnt=d.cnt or S.hlCnt S.hlThr=d.thr or S.hlThr S.hlDir=d.dir or S.hlDir
S.giveMode=d.give or S.giveMode S.money=d.money or S.money S.wl=d.wl or S.wl
S.defMax=d.defMax or S.defMax
D.int=d.drInt or D.int D.mode=d.drMode or D.mode D.pct=d.drPct or D.pct
if d.drWar~=nil then D.war=d.drWar==true end
S.lhThr=d.lhThr or S.lhThr
if d.lhOwn~=nil then S.lhOwn=d.lhOwn==true end
if d.lhWar~=nil then S.lhWar=d.lhWar==true end
REQ.mode=d.reqMode or REQ.mode
end)
end
loadCfg()
dmInit()
local sg=Instance.new("ScreenGui") sg.Name="HH_LITE"
set(sg,"ResetOnSpawn",false) set(sg,"DisplayOrder",999998) set(sg,"IgnoreGuiInset",true) set(sg,"ZIndexBehavior",Enum.ZIndexBehavior.Global)
sg.Parent=PG
UI.pill=Instance.new("TextButton")
set(UI.pill,"Size",UDim2.fromOffset(64,34)) set(UI.pill,"AnchorPoint",Vector2.new(0,0)) set(UI.pill,"Position",UDim2.fromOffset(10,60))
set(UI.pill,"BackgroundColor3",C.bg) set(UI.pill,"Text","HH") set(UI.pill,"TextColor3",C.amber) set(UI.pill,"TextSize",14) set(UI.pill,"Font",F.bold)
set(UI.pill,"AutoButtonColor",false) set(UI.pill,"Active",true) set(UI.pill,"ZIndex",60) UI.pill.Parent=sg
cor(UI.pill,8) stk(UI.pill,C.amber)
UI.panel=Instance.new("Frame")
set(UI.panel,"Size",UDim2.fromOffset(288,306)) set(UI.panel,"AnchorPoint",Vector2.new(0,0))
set(UI.panel,"BackgroundColor3",C.bg) set(UI.panel,"BackgroundTransparency",0.03) set(UI.panel,"Active",true) set(UI.panel,"ClipsDescendants",true) set(UI.panel,"ZIndex",30) UI.panel.Parent=sg
cor(UI.panel,10) stk(UI.panel,C.line)
UI.head=Instance.new("Frame")
set(UI.head,"Size",UDim2.new(1,0,0,40)) set(UI.head,"BackgroundColor3",C.sur) set(UI.head,"BorderSizePixel",0) set(UI.head,"Active",true) set(UI.head,"ZIndex",31) UI.head.Parent=UI.panel
cor(UI.head,10)
local title=Instance.new("TextLabel")
set(title,"Size",UDim2.new(1,-76,1,0)) set(title,"Position",UDim2.fromOffset(10,0)) set(title,"BackgroundTransparency",1)
set(title,"Text","⋮⋮  HH lite · тяни здесь") set(title,"TextColor3",C.mut) set(title,"TextSize",12) set(title,"Font",F.bold) set(title,"TextXAlignment",Enum.TextXAlignment.Left) set(title,"ZIndex",32) title.Parent=UI.head
UI.hide=Instance.new("TextButton")
set(UI.hide,"Size",UDim2.fromOffset(60,22)) set(UI.hide,"Position",UDim2.new(1,-66,0,9)) set(UI.hide,"BackgroundColor3",C.btn)
set(UI.hide,"Text","СКРЫТЬ") set(UI.hide,"TextColor3",C.txt) set(UI.hide,"TextSize",10) set(UI.hide,"Font",F.med) set(UI.hide,"AutoButtonColor",false) set(UI.hide,"BorderSizePixel",0) set(UI.hide,"ZIndex",33) UI.hide.Parent=UI.head
cor(UI.hide,5) stk(UI.hide,C.line) table.insert(UI.ctrls,UI.hide)
local tabBar=Instance.new("Frame")
set(tabBar,"Size",UDim2.new(1,-12,0,24)) set(tabBar,"Position",UDim2.fromOffset(6,44)) set(tabBar,"BackgroundTransparency",1) set(tabBar,"ZIndex",31) tabBar.Parent=UI.panel
local tl=Instance.new("UIListLayout") tl.FillDirection=Enum.FillDirection.Horizontal tl.Padding=UDim.new(0,4) tl.SortOrder=Enum.SortOrder.LayoutOrder tl.Parent=tabBar
UI.tabs={}
for i,n in ipairs({"ФАРМ","ДРУГ","ДРОНЫ","HP"}) do
local b=Instance.new("TextButton")
b.Size=UDim2.new(0.25,-3,1,0) b.BackgroundColor3=C.btn b.Text=n b.TextColor3=C.txt b.TextSize=11 b.Font=F.med
b.BorderSizePixel=0 b.AutoButtonColor=false b.ZIndex=32 b.LayoutOrder=i b.Parent=tabBar
cor(b,5) UI.tabs[i]=b table.insert(UI.ctrls,b)
end
local function mkPage()
local s=Instance.new("ScrollingFrame")
s.Size=UDim2.new(1,-12,1,-78) s.Position=UDim2.fromOffset(6,72) s.BackgroundTransparency=1 s.BorderSizePixel=0
s.ScrollBarThickness=4 s.ScrollBarImageColor3=C.amber s.ScrollBarImageTransparency=0.25
s.CanvasSize=UDim2.new(0,0,0,0) s.AutomaticCanvasSize=Enum.AutomaticSize.Y s.ScrollingDirection=Enum.ScrollingDirection.Y
s.ElasticBehavior=Enum.ElasticBehavior.Never s.ZIndex=31 s.Visible=false s.Parent=UI.panel
local l=Instance.new("UIListLayout") l.Padding=UDim.new(0,5) l.SortOrder=Enum.SortOrder.LayoutOrder l.Parent=s
local p=Instance.new("UIPadding") p.PaddingRight=UDim.new(0,6) p.PaddingBottom=UDim.new(0,8) p.Parent=s
return s
end
UI.pages={mkPage(),mkPage(),mkPage(),mkPage()}
local function setTab(i)
for k,b in ipairs(UI.tabs) do chip(b,k==i,C.amber) end
for k,s in ipairs(UI.pages) do s.Visible=(k==i) end
end
for i,b in ipairs(UI.tabs) do b.MouseButton1Click:Connect(function() setTab(i) end) end
local rowOrd={}
local function nextOrd(page)
rowOrd[page]=(rowOrd[page] or 0)+1
return rowOrd[page]
end
local function row(page,h)
local f=Instance.new("Frame") f.Size=UDim2.new(1,0,0,h or 26) f.BackgroundTransparency=1 f.ZIndex=31 f.LayoutOrder=nextOrd(page) f.Parent=page
local l=Instance.new("UIListLayout") l.FillDirection=Enum.FillDirection.Horizontal l.Padding=UDim.new(0,4) l.SortOrder=Enum.SortOrder.LayoutOrder l.Parent=f
return f
end
local function B(p,frac,t,ts)
local b=Instance.new("TextButton") b.Size=UDim2.new(frac,-4,1,0) b.BackgroundColor3=C.btn b.Text=t b.TextColor3=C.txt
b.TextSize=ts or 11 b.Font=F.med b.BorderSizePixel=0 b.AutoButtonColor=false b.ZIndex=32 b.Parent=p
cor(b,5) stk(b,C.line) table.insert(UI.ctrls,b) return b
end
local function I(p,frac,d,ph)
local t=Instance.new("TextBox") t.Size=UDim2.new(frac,-4,1,0) t.BackgroundColor3=C.sur t.Text=d or "" t.PlaceholderText=ph or ""
t.TextColor3=C.txt t.PlaceholderColor3=C.mut t.TextSize=11 t.Font=F.mono t.ClearTextOnFocus=false t.BorderSizePixel=0 t.ZIndex=32 t.Parent=p
cor(t,5) stk(t,C.line) table.insert(UI.ctrls,t) return t
end
local function L(p,h)
local f=Instance.new("Frame") f.Size=UDim2.new(1,0,0,h or 16) f.BackgroundTransparency=1 f.ZIndex=31 f.LayoutOrder=nextOrd(p) f.Parent=p
local t=Instance.new("TextLabel") t.Size=UDim2.new(1,0,1,0) t.BackgroundTransparency=1 t.Text="" t.TextColor3=C.mut
t.TextSize=10 t.Font=F.mono t.TextXAlignment=Enum.TextXAlignment.Left t.TextWrapped=true t.ZIndex=32 t.Parent=f
return t
end
local function LB(p,frac,t)
local l=Instance.new("TextLabel") l.Size=UDim2.new(frac,-4,1,0) l.BackgroundTransparency=1 l.Text=t
l.TextColor3=C.mut l.TextSize=10 l.Font=F.mono l.TextXAlignment=Enum.TextXAlignment.Left l.ZIndex=32 l.Parent=p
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
dt=math.min(dt,0.1) held=held+dt
phase=phase+(1+7*math.min(held/1.2,1))*dt
while phase>=1 do phase=phase-1 apply(d) end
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
bindHold(minus,-1) bindHold(plus,1)
inp.FocusLost:Connect(function()
local n=tonumber(inp.Text)
if n then setv(math.clamp(math.floor(n),min,max)) dirty() end
refresh()
end)
return inp,refresh
end
local function updateSuggest(box,sug)
local q=(box.Text or ""):lower():match("^%s*(.-)%s*$")
if q=="" or not box:IsFocused() then sug.row.Visible=false return end
local r=croot()
if not r then sug.row.Visible=false return end
local matches={}
for _,co in ipairs(r:GetChildren()) do
local nm=co.Name
if nm:lower():sub(1,#q)==q then matches[#matches+1]=nm end
end
table.sort(matches,function(a,b) if #a~=#b then return #a<#b end return a<b end)
local any=false
for i=1,3 do
local b=sug.btns[i]
if matches[i] then b.Text=matches[i] b.Visible=true any=true else b.Visible=false end
end
sug.row.Visible=any
end
local function mkSuggest(page,box,applyFn)
local r=row(page,22)
r.Visible=false
local btns={}
for i=1,3 do
local b=B(r,1/3,"",9)
b.Visible=false
b.TextTruncate=Enum.TextTruncate.AtEnd
b.MouseButton1Click:Connect(function()
local nm=b.Text
if nm~="" then
box.Text=nm
applyFn(nm)
r.Visible=false
end
end)
btns[i]=b
end
local sug={row=r,btns=btns}
track(box:GetPropertyChangedSignal("Text"):Connect(function() updateSuggest(box,sug) end))
box.FocusLost:Connect(function()
task.delay(0.4,function()
if alive() and not box:IsFocused() then r.Visible=false end
end)
end)
return sug
end
local a1=row(UI.pages[1],26) UI.myIn=I(a1,0.52,S.myOverride,"моя страна") UI.autoB=B(a1,0.24,"УЗНАТЬ",10) UI.pickMyB=B(a1,0.24,"КАРТА",10)
mkSuggest(UI.pages[1],UI.myIn,function(nm)
local c=findCountry(nm)
if c then S.myOverride=c.Name dirty() refreshIndex() end
end)
UI.myInfo=L(UI.pages[1],16)
local a2=row(UI.pages[1],28) UI.farmB=B(a2,0.5,"ФАРМ: ВЫКЛ") UI.modeB=B(a2,0.5,(S.farmMode=="chaos") and "ХАОС" or "ТИХО",10)
local a3=row(UI.pages[1],26) LB(a3,0.22,"ЛИМИТ")
UI.limIn=mkStep(a3,0.56,1,50,function() return S.limit end,function(v) S.limit=v dmCfg("limit",v) end)
UI.maxB=B(a3,0.22,"MAX",10)
local a4=row(UI.pages[1],26) UI.defB=B(a4,0.5,"ЗАЩ: ВЫКЛ",10) LB(a4,0.2,"ДО")
mkStep(a4,0.3,0,20,function() return S.defMax end,function(v) S.defMax=v end)
UI.defInfo=L(UI.pages[1],16)
UI.farmInfo=L(UI.pages[1],30)
local b1=row(UI.pages[2],26) UI.friendIn=I(b1,0.72,S.friend,"страна друга") UI.pickFrB=B(b1,0.28,"КАРТА",10)
mkSuggest(UI.pages[2],UI.friendIn,function(nm) S.friend=nm dirty() end)
local b2=row(UI.pages[2],26) LB(b2,0.22,"ГОР")
mkStep(b2,0.56,1,500,function() return S.hlCnt end,function(v) S.hlCnt=v end)
UI.dirB=B(b2,0.22,(S.hlDir=="lt") and "<" or ">",14)
local b3=row(UI.pages[2],26) LB(b3,0.22,"ЗАВ")
mkStep(b3,0.56,0,60,function() return S.hlThr end,function(v) S.hlThr=v end)
local b4=row(UI.pages[2],28) UI.hlB=B(b4,0.28,"ПОДСВЕТ",10) UI.mineB=B(b4,0.22,"МОИ",10) UI.allB=B(b4,0.22,"ВСЁ",10) UI.clrB=B(b4,0.28,"СНЯТЬ",10)
local GIVE_TXT={"ОТДАТЬ: ВСЁ","ОТДАТЬ: ГОРОДА","ОТДАТЬ: СУША"}
local REQ_TXT={"РЕЖИМ: ГОРОДА","РЕЖИМ: СУША","РЕЖИМ: ВСЁ"}
local b5=row(UI.pages[2],26) UI.giveModeB=B(b5,0.4,GIVE_TXT[S.giveMode],10) UI.monIn=I(b5,0.6,S.money,"деньги (пусто=90%)")
local b6=row(UI.pages[2],28) UI.reqB=B(b6,0.5,"ЗАПРОС") UI.reqModeB=B(b6,0.5,REQ_TXT[REQ.mode],10)
local b6b=row(UI.pages[2],28) UI.notmaxB=B(b6b,0.5,"НЕ МАКС",10) UI.giveB=B(b6b,0.5,"ОТДАТЬ")
UI.trInfo=L(UI.pages[2],18)
local b7=row(UI.pages[2],26) UI.wlIn=I(b7,0.64,S.wl,"принятие от (,)") UI.accB=B(b7,0.36,"ПРИЁМ",10)
local d1=row(UI.pages[3],28) UI.drB=B(d1,0.62,"ДРОНЫ: ВЫКЛ") UI.drIn=I(d1,0.38,tostring(D.int),"скан,с")
local d2=row(UI.pages[3],26) UI.drModeB=B(d2,1,"РЕЖИМ: ДОБИВАТЬ",10)
local d3=row(UI.pages[3],26) UI.warB=B(d3,1,(D.war and "ТОЛЬКО ВОЙНА" or "ВСЕ ВРАГИ"),10)
local d4=row(UI.pages[3],26) LB(d4,0.26,"АГРЕС%")
mkStep(d4,0.74,0,100,function() return D.pct end,function(v) D.pct=v dmCfg("pct",v) end)
UI.drInfo=L(UI.pages[3],52)
local h1=row(UI.pages[4],28) UI.lhB=B(h1,0.56,"LOW HP: ВЫКЛ",10) UI.lhIn=I(h1,0.2,tostring(S.lhThr),"HP") UI.ownB=B(h1,0.24,"СВОИ",10)
local h2=row(UI.pages[4],26) UI.lhWarB=B(h2,1,(S.lhWar and "LOW HP: ТОЛЬКО ВОЙНА" or "LOW HP: ВСЕ ВРАГИ"),10)
UI.lhInfo=L(UI.pages[4],16)
local h3=row(UI.pages[4],28) UI.stopB=B(h3,1,"СТОП ВСЁ") set(UI.stopB,"TextColor3",C.red)
UI.dumpInfo=L(UI.pages[4],16)
setTab(1)
chip(UI.modeB,S.farmMode=="chaos",C.amber) chip(UI.warB,D.war,C.amber) chip(UI.lhWarB,S.lhWar,C.amber)
chip(UI.ownB,S.lhOwn) chip(UI.accB,S.accOn) chip(UI.giveModeB,S.giveMode~=1,C.amber) chip(UI.dirB,S.hlDir=="gt",C.amber)
chip(UI.reqModeB,REQ.mode~=1,C.amber)
local DRAG={obj=nil,input=nil,moved=false,start=nil,base=nil}
local function rect(p,o)
if not o or not o.Visible then return false end
local a,s=o.AbsolutePosition,o.AbsoluteSize
return p.X>=a.X and p.X<=a.X+s.X and p.Y>=a.Y and p.Y<=a.Y+s.Y
end
local cam=workspace.CurrentCamera
local vp=(cam and cam.ViewportSize) or Vector2.new(1280,720)
local function bindCam()
cam=workspace.CurrentCamera
if cam then
vp=cam.ViewportSize
track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function() vp=cam.ViewportSize end))
end
end
track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCam))
bindCam()
track(UIS.InputBegan:Connect(function(i)
local t=i.UserInputType
if t~=Enum.UserInputType.Touch and t~=Enum.UserInputType.MouseButton1 then return end
if DRAG.input then return end
local p=Vector2.new(i.Position.X,i.Position.Y)
if not UI.panel.Visible or not rect(p,UI.head) or rect(p,UI.hide) then return end
local ap=UI.panel.AbsolutePosition
set(UI.panel,"AnchorPoint",Vector2.new(0,0)) set(UI.panel,"Position",UDim2.fromOffset(ap.X,ap.Y))
DRAG.obj,DRAG.input,DRAG.moved=UI.panel,i,false
DRAG.start=p DRAG.base=ap
end))
track(UIS.InputChanged:Connect(function(i)
if not DRAG.obj or not DRAG.input then return end
local ok=(i==DRAG.input) or (DRAG.input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)
if not ok then return end
local d=Vector2.new(i.Position.X,i.Position.Y)-DRAG.start
if not DRAG.moved and d.Magnitude>3 then DRAG.moved=true end
if not DRAG.moved then return end
local s=DRAG.obj.AbsoluteSize
DRAG.obj.Position=UDim2.fromOffset(math.clamp(DRAG.base.X+d.X,2,math.max(2,vp.X-s.X-2)),math.clamp(DRAG.base.Y+d.Y,2,math.max(2,vp.Y-s.Y-2)))
end))
track(UIS.InputEnded:Connect(function(i)
if DRAG.input and (i==DRAG.input or i.UserInputType==Enum.UserInputType.MouseButton1) then DRAG.obj,DRAG.input=nil,nil end
end))
local function syncPill()
UI.pill.Text=(UI.panel.Visible and "×" or "HH")
UI.pill.TextColor3=(UI.panel.Visible and C.mut or C.amber)
end
UI.pill.MouseButton1Click:Connect(function() UI.panel.Visible=not UI.panel.Visible syncPill() end)
UI.hide.MouseButton1Click:Connect(function() UI.panel.Visible=false syncPill() end)
task.defer(function() UI.panel.Position=UDim2.fromOffset(math.max(8,vp.X-298),60) syncPill() end)
local function newMarker(tag,strokeCol)
local b=Instance.new("BillboardGui")
b.Name=tag or "HH_CITY"
b.AlwaysOnTop=true b.Active=false b.LightInfluence=0
b.StudsOffsetWorldSpace=Vector3.new(0,3,0) set(b,"ResetOnSpawn",false) b.Parent=sg
local f=Instance.new("Frame") f.Name="Bg" f.Size=UDim2.fromScale(1,1) f.BackgroundColor3=C.bg f.BackgroundTransparency=0.2 f.BorderSizePixel=0 f.Active=false f.Parent=b
cor(f,5) stk(f,strokeCol or C.amber)
local t=Instance.new("TextLabel") t.Name="V" t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.Text=""
t.TextColor3=C.txt t.TextSize=11 t.Font=F.mono t.Active=false t.Parent=f
regW(b) return b
end
local function marker(adornee,text,size,tag,strokeCol)
if not adornee or not adornee.Parent then return nil end
tag=tag or "HH_CITY"
local pool=S.pool[tag]
local b
if tag=="HH_CITY" and pool and #pool>0 then b=table.remove(pool) else b=newMarker(tag,strokeCol) end
b.Adornee=adornee b.Size=size or UDim2.fromOffset(66,24) b.Enabled=true
local f=b:FindFirstChild("Bg")
if f then
local s=f:FindFirstChildOfClass("UIStroke")
if s then s.Color=strokeCol or C.amber end
local v=f:FindFirstChild("V")
if v then v.Text=text end
end
return b
end
local function releaseMarker(b,tag)
if not b then return end
tag=tag or "HH_CITY"
if tag=="HH_CITY" then
b.Enabled=false b.Adornee=nil
S.pool[tag]=S.pool[tag] or {}
table.insert(S.pool[tag],b)
else
pcall(function() b:Destroy() end)
end
end
local function sweepSG(tag)
for _,ch in ipairs(sg:GetChildren()) do
if ch.Name==tag then pcall(function() ch:Destroy() end) end
end
S.pool[tag]=nil
end
local function clearMarks()
for _,m in ipairs(S.marks) do releaseMarker(m.gui,"HH_CITY") end
S.marks={} S.sel={}
end
local function markText(c)
local _,f,q=prog(c)
return ((q>0) and (f.."+"..q) or tostring(f)).."/"..cmax(c)
end
local function pushMark(t,c,col)
local g=marker(t,markText(c),nil,"HH_CITY",col)
if not g then return false end
S.marks[#S.marks+1]={gui=g,city=c,pos=t.Position,w=1,on=true,t=os.clock()}
return true
end
-- culling (Opus rings)
local CULL_B,CULL_BETA2,CULL_CD,CULL_M=128,0.82,0.3,80
local cullHist,cullIdx={},{}
for i=1,CULL_B do cullHist[i]=0 end
local function cullMarks(camPos)
local pts=S.marks
local n=#pts
if n==0 then return end
local now=os.clock()
local left=CULL_M
for b=1,CULL_B do cullHist[b]=0 end
for i=1,n do
local p=pts[i]
local g=p.gui
if not g or not g.Parent or not p.pos then
cullIdx[i]=0
else
local locked=p.t and (now-p.t<CULL_CD)
if locked then
cullIdx[i]=0
if p.on then left=left-1 end
else
local d=p.pos-camPos
local s=d:Dot(d)/((p.w or 1)^2)
if p.on then s=s*CULL_BETA2 end
local b=math.clamp(math.floor(math.log(s+1,2)*4)+1,1,CULL_B)
cullIdx[i]=b
cullHist[b]=cullHist[b]+1
end
end
end
if left<0 then left=0 end
local cut=1
while cut<=CULL_B and cullHist[cut]<=left do
left=left-cullHist[cut]
cut=cut+1
end
local keep=0
for i=1,n do
if cullIdx[i]==cut and pts[i].on then keep=keep+1 end
end
keep=math.min(keep,left)
local fresh=left-keep
for i=1,n do
local p=pts[i]
local b=cullIdx[i]
if b>0 then
local want=(b<cut)
if b==cut then
if p.on then
want=keep>0
keep=keep-1
else
want=fresh>0
fresh=fresh-1
end
end
if want~=p.on then
p.on=want p.t=now
p.gui.Enabled=want
end
end
end
end
local function friendCityList()
local f=findCountry(UI.friendIn.Text)
if not f then return nil,nil end
local fk=ckey(col(f))
local list={}
for _,c in ipairs(cityList(f)) do
if not isCap(c) then
local t=tileFor(c)
if t and t.Parent then
if not fk then
list[#list+1]={c=c,t=t,e=prog(c)}
elseif ckey(t.Color)==fk then
list[#list+1]={c=c,t=t,e=prog(c)}
end
end
end
end
return f,list
end
local function highlight()
local ok,err=pcall(function()
clearMarks()
local f,list=friendCityList()
if not f then setLabel(UI.trInfo,"нет страны друга") return end
local lt=(S.hlDir=="lt")
local cand={}
for _,r in ipairs(list) do
if (lt and r.e<S.hlThr) or (not lt and r.e>S.hlThr) then cand[#cand+1]=r end
end
local sign=(lt and "<" or ">")
if #cand==0 then
setLabel(UI.trInfo,("нет городов (зав %s%d) из %d"):format(sign,S.hlThr,#list))
return
end
table.sort(cand,function(a,b) if lt then return a.e<b.e else return a.e>b.e end end)
S.press=S.press+1
local n=math.min(S.hlCnt,#cand)
local drawn=0
local off=((S.press-1)*n)%#cand
for i=0,n-1 do
local r=cand[(off+i)%#cand+1]
if pushMark(r.t,r.c) then
S.sel[#S.sel+1]=r.c
drawn=drawn+1
end
end
setLabel(UI.trInfo,("подсвет %d/%d (зав %s%d) #%d"):format(drawn,#list,sign,S.hlThr,S.press))
end)
if not ok then setLabel(UI.trInfo,"ERR: "..tostring(err)) end
end
local function highlightMine()
local ok,err=pcall(function()
clearMarks()
local m=me()
if not m then setLabel(UI.trInfo,"нет моей страны") return end
local n=0
for _,c in ipairs(cityList(m)) do
local t=tileFor(c)
if t and t.Parent and pushMark(t,c,C.mint) then n=n+1 end
end
setLabel(UI.trInfo,("мои города: %d"):format(n))
end)
if not ok then setLabel(UI.trInfo,"ERR: "..tostring(err)) end
end
local function highlightAll()
local ok,err=pcall(function()
clearMarks()
local f,list=friendCityList()
if not f then setLabel(UI.trInfo,"нет страны друга") return end
table.sort(list,function(a,b) return a.e<b.e end)
local n=0
for _,r in ipairs(list) do
if n>=500 then break end
if pushMark(r.t,r.c) then
S.sel[#S.sel+1]=r.c
n=n+1
end
end
setLabel(UI.trInfo,("все города: %d/%d"):format(n,#list))
end)
if not ok then setLabel(UI.trInfo,"ERR: "..tostring(err)) end
end
local function highlightNotMax()
local ok,err=pcall(function()
clearMarks()
local f,list=friendCityList()
if not f then setLabel(UI.trInfo,"нет страны друга") return end
local n=0
for _,r in ipairs(list) do
if n>=500 then break end
if r.e<cmax(r.c) then
if pushMark(r.t,r.c,C.amber) then
S.sel[#S.sel+1]=r.c
n=n+1
end
end
end
setLabel(UI.trInfo,("не макс: %d (в запрос)"):format(n))
end)
if not ok then setLabel(UI.trInfo,"ERR: "..tostring(err)) end
end
local function countryOfTile(t)
if not t then return nil end
local k=ckey(t.Color)
if k and Cache.idx[k] then return Cache.idx[k] end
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
local resolvePick,syncPickBinding
local function pickRaycast(x,y)
if not cam then return end
local mp=map()
if not mp then return end
local ray=cam:ScreenPointToRay(x,y)
local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Include
params.FilterDescendantsInstances={mp}
params.IgnoreWater=true
local res=workspace:Raycast(ray.Origin,ray.Direction*4000,params)
if not res then return end
local inst=res.Instance
while inst and inst.Parent~=mp do inst=inst.Parent end
if inst and inst:IsA("BasePart") then resolvePick(inst.Name) end
end
local function pickAction(_,state,input)
local t=input.UserInputType
if t~=Enum.UserInputType.Touch and t~=Enum.UserInputType.MouseButton1 then
return Enum.ContextActionResult.Pass
end
local p=Vector2.new(input.Position.X,input.Position.Y)
if UI.panel.Visible and rect(p,UI.panel) then return Enum.ContextActionResult.Pass end
if rect(p,UI.pill) then return Enum.ContextActionResult.Pass end
if state==Enum.UserInputState.Begin then pickRaycast(p.X,p.Y) end
return Enum.ContextActionResult.Sink
end
syncPickBinding=function()
if S.pick then
CAS:BindAction("HH_PICK",pickAction,false,Enum.UserInputType.Touch,Enum.UserInputType.MouseButton1)
else
CAS:UnbindAction("HH_PICK")
end
end
local function armPick(which)
S.pick=(S.pick==which) and nil or which
chip(UI.pickMyB,S.pick=="my",C.amber) UI.pickMyB.Text=(S.pick=="my") and "ЖМИ ТАЙЛ" or "КАРТА"
chip(UI.pickFrB,S.pick=="friend",C.amber) UI.pickFrB.Text=(S.pick=="friend") and "ЖМИ ТАЙЛ" or "КАРТА"
if S.pick then
if which=="my" then setLabel(UI.myInfo,"тапни тайл своей страны") else setLabel(UI.trInfo,"тапни тайл страны друга") end
end
syncPickBinding()
end
resolvePick=function(tn)
local mp=map()
local t=mp and mp:FindFirstChild(tostring(tn))
local c=countryOfTile(t)
if not c then
if S.pick=="my" then setLabel(UI.myInfo,"тайл без владельца") else setLabel(UI.trInfo,"тайл без владельца") end
return
end
if S.pick=="my" then
S.myOverride=c.Name UI.myIn.Text=c.Name setLabel(UI.myInfo,"Я: "..c.Name)
else
S.friend=c.Name UI.friendIn.Text=c.Name setLabel(UI.trInfo,"друг: "..c.Name)
end
dirty()
S.pick=nil
chip(UI.pickMyB,false) UI.pickMyB.Text="КАРТА"
chip(UI.pickFrB,false) UI.pickFrB.Text="КАРТА"
refreshIndex()
syncPickBinding()
end
local function buyArgs(c,shape)
if shape==1 then return {c} end
if shape==2 then return {c.Name} end
local p=c.Parent and c.Parent.Parent
return {c.Name,(p and p.Name) or ""}
end
local function probeForm(c)
S.probeDead=S.probeDead or {}
if R.buyF:IsA("RemoteFunction") then
for shape=1,3 do
local b=addPending(c,1)
local ok,res,reason=callRemote(R.buyF,buyArgs(c,shape),4)
S.sent=S.sent+1
if ok and res and res[1]==true then
sentPending(b,1) S.form=shape S.formLocked=true S.lastReason="" S.grown=S.grown+1
return
end
cancelPending(b)
if ok and res and res[1]==false then
S.form=shape S.formLocked=true S.lastReason=reason or "отказ"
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
S.form=w.shape S.formLocked=true S.lastReason="" S.probeWatch=nil S.grown=S.grown+1
else
S.probeDead[w.shape]=true S.probeWatch=nil
if S.probeDead[1] and S.probeDead[2] and S.probeDead[3] then
S.form=1 S.formLocked=true S.lastReason="сервер молчит"
end
end
return
end
for shape=1,3 do
if not S.probeDead[shape] then
local b=addPending(c,1)
callRemote(R.buyF,buyArgs(c,shape),4)
S.sent=S.sent+1
sentPending(b,1)
S.probeWatch={c=c,shape=shape,base=prog(c),t=os.clock()}
return
end
end
end
local function farmTick()
local m=me()
if not m then setLabel(UI.farmInfo,"нет страны — авто/КАРТА") return false end
if not R.buyF then setLabel(UI.farmInfo,"нет remote заводов") return false end
local now=os.clock()
if S.formOpt and now-S.optT>2 then
if S.grown<=S.optBase then
S.optShape=S.optShape+1
if S.optShape<=3 then
S.form=S.optShape S.optT=now S.optBase=S.grown
else
S.formOpt=false S.formLocked=false S.optShape=1
end
else
S.formOpt=false
end
end
local lim=(S.limit=="max") and 999 or S.limit
local list,need={},0
for _,c in ipairs(cityList(m)) do
if not isCap(c) then
local eff=prog(c)
local want=math.min(lim,cmax(c))-eff-pendingOf(c,eff)
if want>0 then list[#list+1]={c=c,want=want} need=need+want end
end
end
if #list==0 then
setLabel(UI.farmInfo,("в лимите %s | отправ %d | рост %d"):format(tostring(S.limit),S.sent,S.grown))
return false
end
local price=tech(m,"factoryPrice",1000)
local mp=tech(m,"factoryManpowerPrice",100)
if attr(m,"money")<price then setLabel(UI.farmInfo,("мало денег: %d < %d"):format(math.floor(attr(m,"money")),price)) return false end
if attr(m,"manpower")<mp then setLabel(UI.farmInfo,("мало manpower: %d < %d"):format(math.floor(attr(m,"manpower")),mp)) return false end
if not S.formLocked then
if R.buyF:IsA("RemoteEvent") then
S.form=1 S.formLocked=true S.formOpt=true S.optT=now S.optBase=S.grown S.optShape=1
else
probeForm(list[1].c)
setLabel(UI.farmInfo,("калибр f%d | %s"):format(S.form,S.lastReason))
return true
end
end
local isRF=R.buyF:IsA("RemoteFunction")
S.stopAll=false
local function doCity(it,count)
local b=addPending(it.c,count)
local sentN=0
for _=1,count do
if S.stopAll or not alive() or not S.farmOn then break end
local ok,res,reason=callRemote(R.buyF,buyArgs(it.c,S.form),4)
S.sent=S.sent+1
if ok and (not isRF or (res and res[1]==true)) then
sentN=sentN+1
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
setLabel(UI.farmInfo,("осталось %d | отправ %d | рост %d | f%d %s%s"):format(need,S.sent,S.grown,S.form,isRF and "RF" or "RE",(S.lastReason~="") and (" | "..S.lastReason) or ""))
return true
end
local function farmKick()
if S.farmOn then task.spawn(function() pcall(farmTick) end) end
end
local function defEff(c)
local d=c:GetAttribute("defenses")
d=(type(d)=="number") and d or 0
local q=0
local hasQ=false
for _,k in ipairs({"defenseBuildQueue","defensesBuildQueue","defenseQueue"}) do
local v=c:GetAttribute(k)
if v~=nil then hasQ=true end
if type(v)=="number" then q=v break end
end
return d+q,hasQ
end
local function defPendLeft(c,hasQ)
local e=DefPend[c]
if not e then return 0 end
local ttl=hasQ and 3 or 10
if os.clock()-e.t>ttl then DefPend[c]=nil return 0 end
return e.n
end
local function defTick()
local m=me()
if not m then setLabel(UI.defInfo,"нет страны") return false end
if not R.defB then setLabel(UI.defInfo,"нет PurchaseDefense") return false end
local price=tech(m,"cityDefensesPrice",3000)
local money=attr(m,"money")
if money<price then setLabel(UI.defInfo,("мало денег %d<%d"):format(math.floor(money),price)) return false end
local budget=math.floor(money/price)
local list,sum={},0
for _,c in ipairs(cityList(m)) do
local eff,hasQ=defEff(c)
sum=sum+eff
local want=S.defMax-eff-defPendLeft(c,hasQ)
if want>0 then list[#list+1]={c=c,want=want} end
end
if #list==0 then
if S.defSent>0 and sum==S.defEffSum and os.clock()-S.defWatch>6 and S.defShape==1 then
S.defShape=2 S.defWatch=os.clock()
end
setLabel(UI.defInfo,("защита до %d готова | отправ %d"):format(S.defMax,S.defSent))
return false
end
local sent=0
for _,it in ipairs(list) do
local n=math.min(it.want,budget-sent)
if n<=0 then break end
local e=DefPend[it.c]
if e then e.n=e.n+n e.t=os.clock() else DefPend[it.c]={n=n,t=os.clock()} end
sent=sent+n
local city=it.c
local shape=S.defShape
task.spawn(function()
for _=1,n do
if not alive() or not S.defOn then break end
local ok
if shape==1 then ok=pcall(R.defB.FireServer,R.defB,city)
else ok=pcall(R.defB.FireServer,R.defB,city.Name) end
if not ok then break end
task.wait(0.01)
end
end)
end
if sent>0 then
S.defSent=S.defSent+sent
if S.defEffSum~=sum then S.defEffSum=sum S.defWatch=os.clock() end
end
setLabel(UI.defInfo,("защ: +%d за тик | городов %d | всего %d"):format(sent,#list,S.defSent))
return sent>0
end
local function friendMoney(f)
for _,k in ipairs({"money","Money","treasury","cash","balance"}) do
local v=f:GetAttribute(k)
if type(v)=="number" and v>0 then return v end
end
return 0
end
local function emptyTiles(co)
local out={}
local k=ckey(col(co))
if not k then return out end
local b=Buckets[k]
if not b then return out end
local ct={}
for _,c in ipairs(cityList(co)) do
local tn=c:GetAttribute("tileName")
if tn then ct[tostring(tn)]=true end
end
for t in pairs(b.set) do
if t.Parent and not ct[t.Name] and t.Name:sub(1,3)~="Sea" then out[#out+1]=t.Name end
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
local ok,res,reason=callRemote(R.sendT,{f,data},8)
if ok and res and res[1]==true then return true,nil end
if ok and res and res[1]==false then return false,(type(res[2])=="string" and res[2]) or reason or "отказ" end
return false,reason or "нет ответа"
end
local function reqItems(f)
local items={}
if REQ.mode~=2 then
if REQ.mode==1 and #S.sel>0 then
for _,c in ipairs(S.sel) do
local tn=c:GetAttribute("tileName")
if tn then items[#items+1]={id=tostring(tn),priority=2} end
end
else
for _,c in ipairs(cityList(f)) do
if not isCap(c) then
local tn=c:GetAttribute("tileName")
if tn then items[#items+1]={id=tostring(tn),priority=2} end
end
end
end
end
if REQ.mode~=1 then
for _,n in ipairs(emptyTiles(f)) do items[#items+1]={id=n,priority=1} end
end
return items
end
local function sendAllTiles(f,items,money)
local q={}
for i,v in ipairs(items) do q[i]=v end
local ord={}
for i,v in ipairs(q) do ord[v]=i end
table.sort(q,function(a,b)
if a.priority~=b.priority then return a.priority>b.priority end
return ord[a]<ord[b]
end)
local cache=REQ.cache
local endpointId=f.Name
local head,errors,iter=1,0,0
local first=true
local batchN=0
local total=#q
while head<=total and errors<=3 do
iter=iter+1
if iter>30 or not alive() then break end
local leftN=total-head+1
local batch,n=nextBatch(q,cache,endpointId)
if n>leftN then
n=leftN
batch={}
for i=1,n do batch[i]=q[head+i-1].id end
end
if n<1 then n=1 end
local mon=first and money or 0
batchN=batchN+1
setLabel(UI.trInfo,("запрос %d/%d (батч %d)"):format(head-1,total,n))
local ok,why=sendTreaty(f,{takeTiles=batch,giveTiles={},money=mon,treatyType="Demand",manpower=0,puppet=false})
DM.ev({ev="batch",ep=endpointId,b=batchN,n=n,ok=ok,why=why or "",prog=head-1,total=total})
if ok then
local st=cache[endpointId]
reportBatch(st,n,true)
head=head+n
errors=0
first=false
else
local lw=(why or ""):lower()
local hard=(lw:find("war") or lw:find("allian") or lw:find("cooldown") or lw:find("capital") or lw:find("own"))~=nil
local isLimit=(not hard) and (n>1 or (cache[endpointId] and cache[endpointId].lo==0))
if hard then
errors=errors+1
setLabel(UI.trInfo,"отказ: "..tostring(why))
elseif isLimit and n>1 then
reportBatch(cache[endpointId],n,false)
elseif isLimit and n==1 then
errors=99
setLabel(UI.trInfo,"отказ на 1 тайле: "..tostring(why))
end
end
if head<=total then task.wait(1) end
end
return head-1,total
end
local function request()
if S.busy then setLabel(UI.trInfo,"ждём") return end
local m=me()
local f=findCountry(UI.friendIn.Text)
if not m or not f or f==m then setLabel(UI.trInfo,"нет друга/страны") return end
local items=reqItems(f)
if #items==0 then setLabel(UI.trInfo,"нечего запрашивать") return end
local txt=(UI.monIn.Text or "")
local money=(txt:match("^%s*$")) and math.floor(friendMoney(f)*0.9) or parseNum(txt)
S.busy=true
task.spawn(function()
local ok,sent,total=pcall(sendAllTiles,f,items,money)
if ok then
setLabel(UI.trInfo,("запрошено %d/%d"):format(sent,total))
else
setLabel(UI.trInfo,"ERR запроса: "..tostring(sent))
end
S.busy=false
end)
end
local function give()
if S.busy then setLabel(UI.trInfo,"ждём") return end
local m=me()
local f=findCountry(UI.friendIn.Text)
if not m or not f or f==m then setLabel(UI.trInfo,"нет друга/страны") return end
local tiles={}
if S.giveMode~=3 then
for _,c in ipairs(cityList(m)) do
if not isCap(c) then
local tn=c:GetAttribute("tileName")
if tn then tiles[#tiles+1]=tostring(tn) end
end
end
end
if S.giveMode~=2 then
for _,n in ipairs(emptyTiles(m)) do tiles[#tiles+1]=n end
end
if #tiles==0 then setLabel(UI.trInfo,"нечего отдавать") return end
S.busy=true
task.spawn(function()
setLabel(UI.trInfo,"отдаю всё: "..#tiles)
local ok,why=sendTreaty(f,{takeTiles={},giveTiles=tiles,money=0,treatyType="Aid",manpower=0,puppet=false})
setLabel(UI.trInfo,ok and ("отдано всё: "..#tiles) or ("сервер не принял: "..tostring(why)))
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
setLabel(UI.trInfo,"принято: "..t.Name)
end
end
for k in pairs(S.accepted) do if not k.Parent then S.accepted[k]=nil end end
end
-- ===== bayes decide =====
local DR={}
local GL9X={-0.9681602395,-0.8360311073,-0.6133714327,-0.3242534234,0,0.3242534234,0.6133714327,0.8360311073,0.9681602395}
local GL9W={0.0812743884,0.1806481607,0.2606106964,0.3123470770,0.3302393550,0.3123470770,0.2606106964,0.1806481607,0.0812743884}
local GL5X={-0.9061798459,-0.5384693101,0,0.5384693101,0.9061798459}
local GL5W={0.2369268851,0.4786286705,0.5688888889,0.4786286705,0.2369268851}
local SQ3=math.sqrt(3)
local FX1,FX2,FX3=-SQ3,0,SQ3
local FW1,FW2,FW3=1/6,2/3,1/6
local D_MIN,D_MAX=8,14
local DSPAN=D_MAX-D_MIN
local STAND_MIN,STAND_MAX=3,12
local SN1,SW1=8.676,5/18
local SN2,SW2=11,8/18
local SN3,SW3=13.324,5/18
local TAU2,SIG2=0.04,0.0225
local LAMBDA=SIG2/TAU2
local ZMAX=3*math.sqrt(TAU2+SIG2)
local function Phi(x)
local ax=math.abs(x)
local t=1/(1+0.2316419*ax)
local p=t*(0.319381530+t*(-0.356563782+t*(1.781477937+t*(-1.821255978+t*1.330274429))))
local tail=0.3989422804*math.exp(-0.5*ax*ax)*p
if x>=0 then return 1-tail end
return tail
end
local function SdZero() return 0 end
local sdCache={}
local function sdStand(v)
local key=math.floor(v*10+0.5)
local f=sdCache[key]
if not f then
local vv=key/10
local hi=STAND_MAX*vv
local span=(STAND_MAX-STAND_MIN)*vv
f=function(x) return math.clamp((hi-x)/span,0,1) end
sdCache[key]=f
end
return f
end
local function typeFactor(ty)
local g=D.groups[ty]
if not g or g.n==0 then return D.factor,0 end
local mu=(g.sum-g.n*math.log(D.factor))/(g.n+LAMBDA)
return D.factor*math.exp(mu),SIG2/(g.n+LAMBDA)
end
local function cdfK(k,K,mu,sig) return Phi((math.log(math.min(k,K))-mu)/sig) end
local function stayProb(x,d1,s,mu,sig)
if x<=0 then return 1 end
return Phi((math.log(d1/(s*x))-mu)/sig)
end
local function hitProb(d1,d2,s,e,F,sigF,mu,sig,Sd,F2,nc)
F2=F2 or F
local K=(e>0) and (d1/(s*e)) or math.huge
local norm=Phi((math.log(K)-mu)/sig)
if norm<1e-9 then return 0,0 end
local p1,p2=0,0
local h=DSPAN/nc
for i=1,3 do
local x,w
if i==1 then x,w=FX1,FW1 elseif i==2 then x,w=FX2,FW2 else x,w=FX3,FW3 end
local t1=e+math.max(1.2,F*(1+x*sigF))
local t2=e+math.max(1.2,F2*(1+x*sigF))
p1=p1+w*cdfK(d1/(s*t1),K,mu,sig)
local high
if d2 then
high=cdfK((d1+d2)/(s*t2),K,mu,sig)
else
high=0
for j=0,nc-1 do
local lo=D_MIN+j*h
high=high+(Sd(lo)-Sd(lo+h))*cdfK((d1+lo+h*0.5)/(s*t2),K,mu,sig)
end
end
p2=p2+w*(high-cdfK(d1/(s*t2),K,mu,sig))
end
return p1/norm,p2/norm
end
local function posterior(d1,s,T1,mu,sig,g)
local sm=math.max(math.sqrt(2/3)*g/T1,0.05)
local v=1/(1/(sig*sig)+1/(sm*sm))
local m2=v*(mu/(sig*sig)+math.log(d1/(s*T1))/(sm*sm))
return m2,math.sqrt(v)
end
local function switchValue(d1,d2,s,T1,F,sigT,mu,sig,g,Sd,nc)
local m2,s2=posterior(d1,s,T1,mu,sig,g)
if d2 then
local a,b=hitProb(d2,nil,s,0,F,sigT,m2,s2,Sd,nil,nc)
return math.max(a,b)
end
local V=0
local a,b
a,b=hitProb(SN1,nil,s,0,F,sigT,m2,s2,Sd,nil,nc) V=V+SW1*math.max(a,b)
a,b=hitProb(SN2,nil,s,0,F,sigT,m2,s2,Sd,nil,nc) V=V+SW2*math.max(a,b)
a,b=hitProb(SN3,nil,s,0,F,sigT,m2,s2,Sd,nil,nc) V=V+SW3*math.max(a,b)
return V
end
local function waitForSwitch(d1,d2,s,e,F,sigT,mu,sig,g,Sd,fine)
local X,W,n,nc
if fine then X,W,n,nc=GL9X,GL9W,9,6 else X,W,n,nc=GL5X,GL5W,5,3 end
local zMax=4
if e>0 then zMax=math.min(4,(math.log(d1/(s*e))-mu)/sig) end
local c,hh=(zMax-4)/2,(zMax+4)/2
local V=0
for j=1,n do
local z=c+hh*X[j]
local w=W[j]*math.exp(-0.5*z*z)
local k=math.exp(mu+sig*z)
V=V+w*switchValue(d1,d2,s,d1/(s*k),F,sigT,mu,sig,g,Sd,nc)
end
return V
end
local function decideCore(d1,d2,s,e,F,sigF,mu,sig,Sd,dt,cLoss,g,F2,fine)
local nc=fine and 6 or 3
local s0=stayProb(e,d1,s,mu,sig)
if s0<1e-4 then return "wait",1,0,0,0,0,0 end
local sigT=math.sqrt(sigF*sigF+g*g/(3*F*F))
local p1,p2=hitProb(d1,d2,s,e,F,sigT,mu,sig,Sd,F2,nc)
local n1,n2=hitProb(d1,d2,s,e+dt,F,sigT,mu,sig,Sd,F2,nc)
local q=1-stayProb(e+dt,d1,s,mu,sig)/s0
local vFire=math.max(p1,p2)
local vSw=switchValue(d1,d2,s,e+dt*0.5,F,sigT,mu,sig,g,Sd,nc)
local vStep=(1-q)*math.max(n1,n2)+q*vSw-(d2 and 0 or cLoss*q)
local target=(p1>=p2) and 1 or 2
if vFire<vStep then
return "wait",target,p1,p2,vFire,vStep,0
end
local vObs=waitForSwitch(d1,d2,s,e,F,sigT,mu,sig,g,Sd,fine)
local act=(vFire>=math.max(vStep,vObs)) and "fire" or "wait"
return act,target,p1,p2,vFire,vStep,vObs
end
local function decide(d1,d2,s,e,F,sigF,mu,sig,Sd,dt,cLoss,g,F2)
local act,tg,p1,p2,vF,vS,vO=decideCore(d1,d2,s,e,F,sigF,mu,sig,Sd,dt,cLoss,g,F2,false)
local m1=vF-vS
local m2=vF-vO
if (m1>-0.05 and m1<0.05) or (vO>0 and m2>-0.05 and m2<0.05) then
act,tg,p1,p2,vF,vS,vO=decideCore(d1,d2,s,e,F,sigF,mu,sig,Sd,dt,cLoss,g,F2,true)
end
return act,tg,p1,p2,vF,vS,vO
end
-- ===== bayes attribution of results (Claude) =====
local AT_ST,AT_SP,AT_GATE,AT_W,AT_R,AT_PD,AT_TAU=0.3,10,11.3,10,50,0.95,0.8
local AT_VOL=math.pi*AT_R*AT_R
local function attribute(event,ownPending,foreignRecent)
local n,sum,best,bestW=0,0,nil,0
for _,f in ipairs(foreignRecent) do
local age=event.t-f.t
local d2=(f.to-event.pos)
if age>=0 and age<=AT_W and (d2.X*d2.X+d2.Z*d2.Z)<=AT_R*AT_R then n=n+1 end
end
local total=(n+0.5)/(AT_W*AT_VOL)
for i,y in ipairs(ownPending) do
local dt=event.t-y.tExp
local dpv=y.posExp-event.pos
local dp=math.sqrt(dpv.X*dpv.X+dpv.Z*dpv.Z)
local m2=(dt/AT_ST)^2+(dp/AT_SP)^2
if m2<=AT_GATE then
local w=AT_PD*math.exp(-m2/2)
total,sum=total+w,sum+w
if w>bestW then best,bestW=i,w end
end
end
if total<=0 then return "unknown",nil,0 end
local p,pOwn=bestW/total,sum/total
if p>=AT_TAU then return "own",best,p end
if pOwn>=AT_TAU then return "own_ambiguous",nil,pOwn end
if pOwn<=1-AT_TAU then return "foreign",nil,pOwn end
return "unknown",nil,pOwn
end
function DR.level(m)
if R.SC and R.SC.GetDroneLevel then
local ok,v=pcall(R.SC.GetDroneLevel,m)
if ok and type(v)=="number" then return v end
end
return 0
end
function DR.stock(m)
if R.SC and R.SC.GetDroneStock then
local ok,v=pcall(R.SC.GetDroneStock,m)
if ok and type(v)=="number" then return math.floor(v) end
end
local pi=m and m:FindFirstChild("ProductionItems")
local d=pi and pi:FindFirstChild("Drones")
local s=d and d:GetAttribute("stock")
return (type(s)=="number") and math.floor(s) or 0
end
function DR.valid(m,t)
if not t or not t.Parent then return false end
local e=Valid[t]
local now=os.clock()
if e and now-e.t<0.8 then return e.ok end
local ok=false
local ok1,sel=pcall(R.SC.CanSelectTile,m,t)
if ok1 and sel then
local ok2,reason=pcall(R.SC.GetDroneBlockReason,m,t)
if ok2 and reason==nil then ok=true end
end
Valid[t]={ok=ok,t=now}
return ok
end
function DR.myTiles(m)
local now=os.clock()
if now-D.myTilesAt>2 or #D.myTiles==0 then
D.myTiles=cityTiles(m)
D.myTilesAt=now
end
return D.myTiles
end
function DR.origin(m,tile)
local now=os.clock()
local e=D.originCache[tile]
if e and now-e.t<3 then return e.pos,e.conf end
local pos,conf=nil,0
local known=D.byTile[tile.Name]
if known then
pos,conf=known,2
else
local best,bd=nil,math.huge
for _,p in ipairs(D.pairsO) do
local d=dxz(p.tp,tile.Position)
if d<bd then bd=d best=p.op end
end
if best and bd<70 then
pos,conf=best,1
else
local b2,bd2=nil,math.huge
for _,ct in ipairs(DR.myTiles(m)) do
local d=dxz(ct.Position,tile.Position)
if d<bd2 then bd2=d b2=ct.Position end
end
if b2 then pos,conf=b2,0
elseif Cache.own[1] then pos,conf=Cache.own[1].Position,0
else pos,conf=Vector3.new(0,0,0),0 end
end
end
D.originCache[tile]={pos=pos,conf=conf,t=now}
return pos,conf
end
function DR.flight(m,tile)
local o,conf=DR.origin(m,tile)
local d=dxz(o,tile.Position)
local rel=(conf==2) and 0.06 or ((conf==1) and 0.15 or 0.35)
return math.max(D.minF,d/D.fly)+0.05,rel
end
function DR.path(t,u)
local cp=u:GetAttribute("currentPath") or t:GetAttribute("currentPath")
local dest=u:GetAttribute("targetTile") or t:GetAttribute("targetTile")
local sig=t.Name.."|"..tostring(dest).."|"..tostring(cp)
local c=D.pathCache[u]
if c and c.sig==sig then return c end
local mp=map()
local tiles={t}
local seen={[t]=true}
if mp then
if type(cp)=="string" and cp~="" then
local ok,arr=pcall(Http.JSONDecode,Http,cp)
if ok and type(arr)=="table" then
for _,nm in ipairs(arr) do
local nt=mp:FindFirstChild(tostring(nm))
if nt and nt:IsA("BasePart") and not seen[nt] then seen[nt]=true tiles[#tiles+1]=nt end
end
end
end
if type(dest)=="string" and dest~="" then
local nt=mp:FindFirstChild(dest)
if nt and nt:IsA("BasePart") and not seen[nt] then seen[nt]=true tiles[#tiles+1]=nt end
end
end
local cum={0}
for i=2,#tiles do cum[i]=cum[i-1]+dxz(tiles[i-1].Position,tiles[i].Position) end
c={sig=sig,tiles=tiles,D=cum,n=#tiles}
D.pathCache[u]=c
return c
end
function DR.track(u,tile,dt)
local now=os.clock()
local asp=attrSpeed(u)
local p=unitPart(u)
local h=D.hist[u]
if not h then
h={tile=tile,tileAt=now,lastSeen=now,gap=0,asp=asp,dwell=D.dwell,prev=tile.Position,
still=0,t=now,skipUntil=0,type=troopType(u),posHist={}}
D.hist[u]=h
return h
end
local g=now-h.lastSeen
if g>h.gap then h.gap=g end
h.lastSeen=now h.asp=asp
if p then
local st=updateState(h.posHist,{x=p.Position.X,z=p.Position.Z},dt)
if st=="still" then h.still=h.still+dt
elseif st=="moving" then h.still=0 end
dmUnitAttrs(u)
end
if tile~=h.tile then
local spent=now-h.tileAt
local acc=(h.gap<0.35 and spent>0.5 and spent<25)
DM.ev({ev="hop",uid=uidOf(u),type=h.type,from=h.tile.Name,to=tile.Name,
spent=math.floor(spent*100)/100,acc=acc})
if acc then
h.dwell=h.dwell*0.5+spent*0.5
D.dwell=D.dwell*0.7+spent*0.3
local dd=dxz(h.prev,tile.Position)
if dd>1 then
D.dMean=D.dMean*0.8+dd*0.2
local u2=dd/spent
local f=u2/asp
if f>0.4 and f<5 then
D.factor=D.factor*0.7+f*0.3
D.hops=D.hops+1
local y=math.log(u2/asp)
if math.abs(y-math.log(D.factor))<ZMAX then
local gr=D.groups[h.type]
if not gr then gr={n=0,sum=0} D.groups[h.type]=gr end
gr.n=gr.n+1
gr.sum=gr.sum+y
end
DD.grpHop=DD.grpHop+1
if DD.grpHop>=20 then
DD.grpHop=0
local gt={}
for k,v in pairs(D.groups) do gt[k]={n=v.n} end
DM.ev({ev="groups",k=D.factor,hops=D.hops,g=gt})
end
end
end
end
h.prev=h.tile.Position h.tile=tile h.tileAt=now h.gap=0 h.still=0 h.skipUntil=0
if h.posHist then table.clear(h.posHist) h.posHist.state=nil h.posHist.t=nil end
end
return h
end
local function cLossNow() return 0.5+(D.pct/100)*3 end
function DR.aim(m,u,t,h,now,gap,isDebt)
if D.mode=="finish" and not isDebt and not isRetreat(u) then return nil end
if h.skipUntil>now then return nil end
local p=DR.path(t,u)
local s=h.asp
local kf,gv=typeFactor(h.type)
local v=s*kf
local e=now-h.tileAt+gap*0.5
local mu=math.log(kf)
local base=math.max(0.10,0.35/math.sqrt(1+D.hops))
local sig=math.min(0.6,math.sqrt(base*base+gv))
local standing=h.still>0.4
local d1,Sd
if standing then
d1=math.max(2,v*9)
Sd=SdZero
else
d1=(p.n>1) and (p.D[2]-p.D[1]) or D.dMean
Sd=sdStand(v)
end
local F1,rel1=DR.flight(m,p.tiles[1])
local F2,rel2=F1,rel1
if p.n>1 then F2,rel2=DR.flight(m,p.tiles[2]) end
local sigF=math.max(rel1,rel2)
local act,idx,p1,p2,vF,vS,vO=decide(d1,nil,s,e,F1,sigF,mu,sig,Sd,0.05,cLossNow(),gap,F2)
if act~="fire" then
local margin=vS-vF
if margin>0.06 then
local L=3/math.max(0.5,h.dwell)
h.skipUntil=now+math.min(0.12,margin/L)
end
return nil
end
if idx>p.n then idx=p.n end
local tile=p.tiles[idx]
if not tile or not DR.valid(m,tile) then
local alt=(idx==1 and p.n>1) and p.tiles[2] or ((idx==2) and p.tiles[1] or nil)
if alt and DR.valid(m,alt) then
tile=alt idx=(alt==p.tiles[1]) and 1 or 2
else
return nil
end
end
local P=(idx==1) and p1 or p2
if P<0.12 then return nil end
local F=(idx==1) and F1 or F2
local tout
if standing then
tout=math.max(0.3,9-e)
elseif idx==1 then
tout=math.max(0.2,d1/v-e)
else
tout=math.max(0.5,d1/v-e+7.5)
end
return {tile=tile,idx=idx,F=F,p=P,unit=u,v=v,standing=standing,tout=tout,
vFire=vF,vStep=vS,vObs=vO,type=h.type,kf=kf,e=e,d1=d1,sig=sig,sigF=sigF,p1=p1,p2=p2}
end
local function candValue(u,t)
if D.capSet[t.Name] then return 10 end
local dest=u:GetAttribute("targetTile")
if type(dest)=="string" and D.capSet[dest] then return 8 end
return 1
end
function DR.sample()
local m=me()
if not m then D.best=nil setLabel(UI.drInfo,"нет страны") return end
if not R.strike or not R.SC then D.best=nil setLabel(UI.drInfo,"нет UseStrike/StrikesCommon") return end
if not Load.done then D.best=nil setLabel(UI.drInfo,("скан карты %d тайлов…"):format(Load.count)) return end
local lvl=DR.level(m)
local stock=DR.stock(m)
if lvl<1 then D.best=nil setLabel(UI.drInfo,"дроны не изучены (Drones I)") return end
if stock<1 then D.best=nil setLabel(UI.drInfo,("дронов 0 | ур %d | фабрики на Drones"):format(lvl)) return end
local tiles=enemyTiles(D.war)
local now=os.clock()
local found={}
if D.mode=="build" then
if #tiles==0 then D.best=nil setLabel(UI.drInfo,("дронов %d | нет войн"):format(stock)) return end
if (not D.byTileMap) or now-D.byTileAt>2 then
local map0={}
local r=croot()
if r then
for _,co in ipairs(r:GetChildren()) do
for _,c in ipairs(cityList(co)) do
local tn=c:GetAttribute("tileName")
if tn then map0[tostring(tn)]=c end
end
end
end
D.byTileMap=map0 D.byTileAt=now
end
local byTile=D.byTileMap
for _,t in ipairs(tiles) do
local c=byTile[t.Name]
if c then
local f=c:GetAttribute("factories")
f=(type(f)=="number") and f or 0
if f>0 then found[#found+1]={t=t,u=nil,hp=f,v=1} end
end
end
table.sort(found,function(a,b) return a.hp>b.hp end)
else
local fin=(D.mode=="finish")
for _,t in ipairs(tiles) do
if t.Parent then
for _,u in ipairs(t:GetChildren()) do
local ok
if fin then ok=isRetreat(u) else ok=(unitHP(u)~=nil) end
if ok then
local hp=unitHP(u)
if hp and hp>0 then found[#found+1]={t=t,u=u,hp=hp,v=candValue(u,t)} end
end
end
end
end
local seen={}
for _,c in ipairs(found) do seen[c.u]=true end
for u,db in pairs(D.debt) do
if db.until<=now or not u.Parent then
D.debt[u]=nil
elseif not seen[u] then
local t=u.Parent
if t:IsA("BasePart") then
local g=groupOfKey(TileKey[t] or -1)
local allowed=(g=="war") or ((not D.war) and g=="other")
local hp=unitHP(u)
if allowed and hp and hp>0 then
found[#found+1]={t=t,u=u,hp=hp,v=candValue(u,t)+4,debt=true}
end
end
end
end
table.sort(found,function(a,b)
if a.v~=b.v then return a.v>b.v end
return a.hp<b.hp
end)
end
D.cand=found
D.cands=#found
for k in pairs(D.hist) do if not k.Parent then D.hist[k]=nil D.pathCache[k]=nil end end
for k in pairs(D.pathCache) do if not k.Parent then D.pathCache[k]=nil end end
for k in pairs(UnitMeta) do if not k.Parent then UnitMeta[k]=nil end end
for k,v in pairs(D.originCache) do if not k.Parent or now-v.t>10 then D.originCache[k]=nil end end
for k,v in pairs(Valid) do if not k.Parent or now-v.t>4 then Valid[k]=nil end end
for k in pairs(DUID) do if not k.Parent then DUID[k]=nil end end
end
local function pickOpt(opts,now)
local P=SCHED.mu
local best,urgent,s1,s2,su=nil,nil,0,0,0
for _,c in ipairs(opts) do
local left=c.expires-now
if left>0 and c.fails<4 then
local n=c.fails*0.5^((now-c.lastFail)/6)
local s=c.p*c.v*3/(3+n)
if left<P then
if s>su then urgent,su=c,s end
elseif s>s1 then
best,s1,s2=c,s,s1
elseif s>s2 then
s2=s
end
end
end
if su>s2 then return urgent end
return best
end
function DR.tracker(dt)
local m=me()
if not m then D.best=nil return end
if #D.cand==0 then D.best=nil D.free=0 return end
local now=os.clock()
local gap=math.max(0.1,D.int)
local fin=(D.mode=="finish")
local ready=SCHED.next(now) or (now+0.3)
if now<ready-0.15 then
local locked={}
for _,sh in ipairs(D.shots) do if sh.u then locked[sh.u]=true end end
local free=0
for _,cd in ipairs(D.cand) do
local u,t=cd.u,cd.t
if u and u.Parent and t and t.Parent then
local db=D.debt[u]
local isDebt=(db and db.until>now) or cd.debt
if (not fin) or isRetreat(u) or isDebt then
DR.track(u,t,dt)
if not locked[u] then free=free+1 end
end
end
end
D.free=free
local b=D.best
if b then
if not b.tile or not b.tile.Parent then D.best=nil
elseif b.exp and now>b.exp then D.best=nil
elseif b.unit and (not b.unit.Parent or locked[b.unit]) then D.best=nil
elseif fin and b.unit and not isRetreat(b.unit) then
local db=D.debt[b.unit]
if not (db and db.until>now) then D.best=nil end
end
end
D.noWin=0
return
end
local best=nil
if D.mode=="build" then
for _,cd in ipairs(D.cand) do
if DR.valid(m,cd.t) then
local Fl=DR.flight(m,cd.t)
best={tile=cd.t,idx=1,p=1,F=Fl,unit=nil,v=0,standing=false,tout=99,vFire=1,vStep=0,vObs=0}
break
end
end
else
local locked={}
for _,sh in ipairs(D.shots) do if sh.u then locked[sh.u]=true end end
local free,checked=0,0
local opts={}
for _,cd in ipairs(D.cand) do
if checked>=8 then break end
local u,t=cd.u,cd.t
if u and u.Parent and t and t.Parent then
local db=D.debt[u]
local isDebt=(db and db.until>now) or cd.debt
if fin and not isRetreat(u) and not isDebt then continue end
local h=DR.track(u,t,dt)
if not locked[u] then
free=free+1
checked=checked+1
local a=DR.aim(m,u,t,h,now,gap,isDebt)
if a then
local exp
if isDebt and db then exp=math.min(db.until,now+a.tout)
else exp=now+a.tout end
opts[#opts+1]={aim=a,p=a.p,v=cd.v,expires=exp,
fails=(db and db.fails) or 0,lastFail=(db and db.lastFail) or now}
end
end
end
end
D.free=free
local chosen=pickOpt(opts,now)
if chosen then
best=chosen.aim
best.exp=chosen.expires
end
end
if best then D.best=best D.noWin=0
else D.best=nil D.noWin=D.noWin+dt end
end
function DR.label()
local best=D.best
local ready=SCHED.next(os.clock())
local cdLeft=ready and math.max(0,ready-os.clock()) or 0
local nd=0
for _ in pairs(D.debt) do nd=nd+1 end
if best then
setLabel(UI.drInfo,("целей %d своб %d долг %d | v=%.2f %s\nP=%.0f%% лёт %.2f → %s idx%d (%s)\nV: fire %.2f step %.2f obs %.2f\nпуск %d убил %d мимо %d | %s"):format(
D.cands,D.free,nd,best.v,best.standing and "СТОИТ" or "идёт",best.p*100,best.F,best.tile.Name,best.idx,
tostring(best.type or "-"),best.vFire,best.vStep,best.vObs,D.fired,D.kills,D.miss,D.msg))
elseif cdLeft>0 then
setLabel(UI.drInfo,("целей %d своб %d долг %d | кд %.2fс\nпериод %.2f | АГРЕС %d%% | k=%.2f\nпуск %d убил %d мимо %d | %s"):format(
D.cands,D.free,nd,cdLeft,SCHED.mu,D.pct,D.factor,D.fired,D.kills,D.miss,D.msg))
else
setLabel(UI.drInfo,("целей %d своб %d долг %d | ждём %.1fс\nАГРЕС %d%% | k=%.2f хопов %d | dср %.1f\nпуск %d убил %d мимо %d | %s"):format(
D.cands,D.free,nd,D.noWin,D.pct,D.factor,D.hops,D.dMean,D.fired,D.kills,D.miss,D.msg))
end
end
local function addDebt(u,now)
if not u or not u.Parent then return end
local d=D.debt[u]
if d then
d.until=now+8 d.fails=d.fails+1 d.lastFail=now
else
D.debt[u]={until=now+8,fails=1,lastFail=now}
end
DM.ev({ev="debt",uid=uidOf(u),fails=D.debt[u].fails})
end
function DR.fire()
local now=os.clock()
if D.best and D.mode=="finish" and D.best.unit and not isRetreat(D.best.unit) then
local db=D.debt[D.best.unit]
if not (db and db.until>now) then D.best=nil end
end
local ready=SCHED.next(now)
if not ready then
if now-SCHED.lastRef>0.6 then SCHED.reset() end
elseif D.best and now>=ready then
local b=D.best
local dup=false
if b.unit then
for _,sh in ipairs(D.shots) do if sh.u==b.unit then dup=true break end end
end
if not dup and b.tile and b.tile.Parent then
D.lastFire=os.clock() D.lastTile=b.tile
local hpBefore=b.unit and (unitHP(b.unit) or 0) or 0
local ok,res,reason=callRemote(R.strike,{b.tile,"drone"},5)
if ok and res and res[1]==true then
D.fired=D.fired+1
SCHED.ok(os.clock())
D.shots[#D.shots+1]={u=b.unit,hp=hpBefore,minHP=hpBefore,t=os.clock(),F=b.F,idx=b.idx,tile=b.tile,p=b.p}
D.idxN[b.idx]=(D.idxN[b.idx] or 0)+1
D.msg=("✓ idx%d P%.0f%%"):format(b.idx,b.p*100)
DM.ev({ev="shot",uid=b.unit and uidOf(b.unit) or nil,tile=b.tile.Name,idx=b.idx,P=b.p,F=b.F,
e=b.e,d1=b.d1,kf=b.kf,sig=b.sig,sigF=b.sigF,stand=b.standing,debt=(D.debt[b.unit]~=nil),
vF=b.vFire,vS=b.vStep,vO=b.vObs,p1=b.p1,p2=b.p2,ty=tostring(b.type or "-")})
D.best=nil
else
local lw=(reason or ""):lower()
if lw:find("ready") or lw:find("day") or lw:find("cooldown") then
SCHED.refuse(os.clock())
D.msg="кд"
DM.ev({ev="refuse",r=reason or "",mu=SCHED.mu,sig=SCHED.sig,eps=SCHED.eps,dl=SCHED.dl,n=SCHED.n})
else
D.miss=D.miss+1
D.msg="отказ: "..tostring(reason)
D.best=nil
end
D.lastTile=nil
end
else
D.best=nil
end
end
local n2=os.clock()
for i=#D.shots,1,-1 do
local sh=D.shots[i]
if sh.u and sh.u.Parent then
local hp=unitHP(sh.u)
if hp and hp<sh.minHP then sh.minHP=hp end
end
if n2>=sh.t+sh.F+0.6 then
if sh.u then
local aliveU=(sh.u.Parent~=nil)
local hp=aliveU and unitHP(sh.u) or nil
local dead=(not aliveU) or (hp~=nil and hp<=0)
local verdict,pOwn="none",0
if sh.tile and sh.tile.Parent then
verdict,_,pOwn=attribute({pos=sh.tile.Position,t=sh.t+sh.F},
{{tExp=sh.t+sh.F,posExp=sh.tile.Position}},D.foreign)
end
local foreignHit=(verdict=="foreign")
local res
if dead then
D.debt[sh.u]=nil
if foreignHit then
D.miss=D.miss+1 res="miss"
else
D.kills=D.kills+1
D.idxK[sh.idx]=(D.idxK[sh.idx] or 0)+1
res="kill"
end
elseif sh.minHP<sh.hp-3 then
D.noKill=D.noKill+1 res="noKill"
addDebt(sh.u,n2)
else
D.miss=D.miss+1 res="miss"
addDebt(sh.u,n2)
end
DM.ev({ev="outcome",uid=uidOf(sh.u),res=res,hp0=sh.hp,hpMin=sh.minHP,
att=verdict,pOwn=pOwn,idx=sh.idx,tile=sh.tile and sh.tile.Name or "-"})
end
table.remove(D.shots,i)
end
end
end
task.spawn(function()
while alive() do
task.wait(1)
if R.launched and not D.hooked then
D.hooked=true
track(R.launched.OnClientEvent:Connect(function(...)
local from,to,dur=nil,nil,nil
for _,a in ipairs({...}) do
local ty=typeof(a)
if ty=="Vector3" then
if not from then from=a elseif not to then to=a end
elseif ty=="number" then
if not dur and a>0 and a<60 then dur=a end
end
end
if not (from and to) then return end
local now=os.clock()
local mine=(D.lastTile and D.lastTile.Parent and (now-D.lastFire)<1.2 and dxz(to,D.lastTile.Position)<14)
if mine then
local d=dxz(from,to)
D.byTile[D.lastTile.Name]=from
D.originCache[D.lastTile]=nil
D.pairsO[#D.pairsO+1]={tp=D.lastTile.Position,op=from}
if #D.pairsO>60 then table.remove(D.pairsO,1) end
if dur then
if d>32 then
local sp=d/dur
if sp>10 and sp<60 then D.fly=D.fly*0.6+sp*0.4 end
elseif d<26 then
D.minF=updateBound(D.minFState,dur)
end
for _,sh in ipairs(D.shots) do
if sh.tile==D.lastTile then sh.F=dur end
end
end
DM.ev({ev="launch",mine=true,tile=D.lastTile.Name,fx=from.X,fz=from.Z,tx=to.X,tz=to.Z,dur=dur,d=math.floor(d*10)/10})
D.lastTile=nil
else
D.foreign[#D.foreign+1]={to=to,t=now,dur=dur or 2}
if #D.foreign>60 then table.remove(D.foreign,1) end
DM.ev({ev="launch",mine=false,tx=to.X,tz=to.Z,dur=dur,nFor=#D.foreign})
end
end))
end
end
end)
local function lhDrop(u)
local e=S.lh[u]
if not e then return end
pcall(function() if e.bb then e.bb:Destroy() end end)
pcall(function() if e.edge then e.edge:Destroy() end end)
S.lh[u]=nil
end
local function lhClear()
for u in pairs(S.lh) do lhDrop(u) end
sweepSG("HH_LHP")
end
local function lhEdge()
local f=Instance.new("Frame") f.Size=UDim2.fromOffset(40,40) f.AnchorPoint=Vector2.new(0.5,0.5) f.BackgroundColor3=C.bg f.BackgroundTransparency=0.2
f.BorderSizePixel=0 f.Visible=false f.Active=false f.ZIndex=20 f.Parent=sg
cor(f,20) stk(f,C.red)
local a=Instance.new("TextLabel") a.Name="A" a.Size=UDim2.new(1,0,0,18) a.Position=UDim2.fromOffset(0,2) a.BackgroundTransparency=1
a.Text="▲" a.TextColor3=C.red a.TextSize=14 a.Font=F.bold a.ZIndex=21 a.Parent=f
local h=Instance.new("TextLabel") h.Name="H" h.Size=UDim2.new(1,0,0,14) h.Position=UDim2.fromOffset(0,22) h.BackgroundTransparency=1
h.Text="0" h.TextColor3=C.txt h.TextSize=10 h.Font=F.mono h.ZIndex=21 h.Parent=f
return f
end
local function lhScan()
ensureLoad()
local tiles,merged
if S.lhOwn then
tiles=Cache.own
elseif S.lhWar and #Cache.war>0 then
tiles=Cache.war
else
merged=true
tiles=enemyTiles(false)
end
S.lhBig=(merged and #tiles>800) or false
local found={}
for _,t in ipairs(tiles) do
for _,u in ipairs(t:GetChildren()) do
local hp=unitHP(u)
if hp and hp>0 and hp<=S.lhThr then
local p=unitPart(u)
if p then found[#found+1]={u=u,h=hp,p=p} end
end
end
end
table.sort(found,function(a,b) return a.h<b.h end)
local keep={}
for i=1,math.min(#found,20) do
local it=found[i]
keep[it.u]=true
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
local n=0
for _ in pairs(S.lh) do n=n+1 end
setLabel(UI.lhInfo,n.." целей"..((merged and S.lhWar) and " (войн нет — все)" or ""))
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
e.bb.Enabled=true e.edge.Visible=false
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
UI.autoB.MouseButton1Click:Connect(function()
S.myOverride=""
local c=me()
if c then UI.myIn.Text=c.Name setLabel(UI.myInfo,"Я: "..c.Name.." · авто")
else UI.myIn.Text="" setLabel(UI.myInfo,"не найдено — впиши/КАРТА") end
dirty() refreshIndex()
end)
UI.pickMyB.MouseButton1Click:Connect(function() armPick("my") end)
UI.pickFrB.MouseButton1Click:Connect(function() armPick("friend") end)
UI.myIn.FocusLost:Connect(function()
local t=(UI.myIn.Text or ""):match("^%s*(.-)%s*$")
if t=="" then S.myOverride="" dirty() refreshIndex() return end
local c=findCountry(t)
if c then S.myOverride=c.Name UI.myIn.Text=c.Name dirty() refreshIndex() else setLabel(UI.myInfo,"нет страны: "..t) end
end)
UI.friendIn.FocusLost:Connect(function() S.friend=(UI.friendIn.Text or ""):match("^%s*(.-)%s*$") dirty() end)
UI.monIn.FocusLost:Connect(function() S.money=UI.monIn.Text or "" dirty() end)
UI.wlIn.FocusLost:Connect(function() S.wl=UI.wlIn.Text or "" dirty() end)
UI.farmB.MouseButton1Click:Connect(function()
S.farmOn=not S.farmOn
chip(UI.farmB,S.farmOn)
UI.farmB.Text=S.farmOn and "ФАРМ: ВКЛ" or "ФАРМ: ВЫКЛ"
dmCfg("farm",S.farmOn)
if S.farmOn then farmKick() end
end)
UI.modeB.MouseButton1Click:Connect(function()
S.farmMode=(S.farmMode=="chaos") and "calm" or "chaos"
chip(UI.modeB,S.farmMode=="chaos",C.amber)
UI.modeB.Text=(S.farmMode=="chaos") and "ХАОС" or "ТИХО"
dmCfg("farmMode",S.farmMode)
dirty()
farmKick()
end)
UI.maxB.MouseButton1Click:Connect(function()
if S.limit=="max" then S.limit=7 UI.limIn.Text="7" chip(UI.maxB,false,C.amber) UI.maxB.Text="MAX"
else S.limit="max" UI.limIn.Text="MAX" chip(UI.maxB,true,C.amber) UI.maxB.Text="MAX ✓" end
dmCfg("limit",tostring(S.limit))
dirty()
farmKick()
end)
UI.defB.MouseButton1Click:Connect(function()
S.defOn=not S.defOn
chip(UI.defB,S.defOn,C.amber)
UI.defB.Text=S.defOn and "ЗАЩ: ВКЛ" or "ЗАЩ: ВЫКЛ"
if S.defOn then task.spawn(function() pcall(defTick) end) end
end)
UI.dirB.MouseButton1Click:Connect(function()
S.hlDir=(S.hlDir=="lt") and "gt" or "lt"
UI.dirB.Text=(S.hlDir=="lt") and "<" or ">"
chip(UI.dirB,S.hlDir=="gt",C.amber)
dirty()
end)
UI.hlB.MouseButton1Click:Connect(highlight)
UI.mineB.MouseButton1Click:Connect(highlightMine)
UI.allB.MouseButton1Click:Connect(highlightAll)
UI.notmaxB.MouseButton1Click:Connect(highlightNotMax)
UI.clrB.MouseButton1Click:Connect(function() clearMarks() setLabel(UI.trInfo,"снято") end)
UI.giveModeB.MouseButton1Click:Connect(function()
S.giveMode=S.giveMode%3+1
UI.giveModeB.Text=GIVE_TXT[S.giveMode]
chip(UI.giveModeB,S.giveMode~=1,C.amber)
dirty()
end)
UI.reqModeB.MouseButton1Click:Connect(function()
REQ.mode=REQ.mode%3+1
UI.reqModeB.Text=REQ_TXT[REQ.mode]
chip(UI.reqModeB,REQ.mode~=1,C.amber)
dmCfg("reqMode",REQ.mode)
dirty()
end)
UI.reqB.MouseButton1Click:Connect(request)
UI.giveB.MouseButton1Click:Connect(give)
UI.accB.MouseButton1Click:Connect(function() S.accOn=not S.accOn chip(UI.accB,S.accOn) end)
UI.drB.MouseButton1Click:Connect(function()
D.on=not D.on
chip(UI.drB,D.on)
UI.drB.Text=D.on and "ДРОНЫ: ВКЛ" or "ДРОНЫ: ВЫКЛ"
dmCfg("drones",D.on)
if D.on then task.spawn(function() pcall(DR.sample) end) else D.best=nil end
end)
UI.drIn.FocusLost:Connect(function()
D.int=math.clamp(tonumber(UI.drIn.Text) or 0.25,0.15,5)
UI.drIn.Text=tostring(D.int) dmCfg("scan",D.int) dirty()
end)
UI.drModeB.MouseButton1Click:Connect(function()
if D.mode=="finish" then D.mode="units" elseif D.mode=="units" then D.mode="build" else D.mode="finish" end
UI.drModeB.Text=(D.mode=="finish" and "РЕЖИМ: ДОБИВАТЬ") or (D.mode=="units" and "РЕЖИМ: ЮНИТЫ") or "РЕЖИМ: ЗДАНИЯ"
dmCfg("drMode",D.mode)
dirty()
end)
UI.warB.MouseButton1Click:Connect(function()
D.war=not D.war
chip(UI.warB,D.war,C.amber)
UI.warB.Text=D.war and "ТОЛЬКО ВОЙНА" or "ВСЕ ВРАГИ"
D.capAt=0
dmCfg("war",D.war)
dirty()
end)
UI.lhB.MouseButton1Click:Connect(function()
S.lhOn=not S.lhOn
chip(UI.lhB,S.lhOn)
UI.lhB.Text=S.lhOn and "LOW HP: ВКЛ" or "LOW HP: ВЫКЛ"
if S.lhOn then ensureLoad() else lhClear() setLabel(UI.lhInfo,"выкл") end
end)
UI.lhIn.FocusLost:Connect(function()
S.lhThr=math.clamp(math.floor(tonumber(UI.lhIn.Text) or 35),1,100)
UI.lhIn.Text=tostring(S.lhThr) dirty()
end)
UI.ownB.MouseButton1Click:Connect(function() S.lhOwn=not S.lhOwn chip(UI.ownB,S.lhOwn) dirty() end)
UI.lhWarB.MouseButton1Click:Connect(function()
S.lhWar=not S.lhWar
chip(UI.lhWarB,S.lhWar,C.amber)
UI.lhWarB.Text=S.lhWar and "LOW HP: ТОЛЬКО ВОЙНА" or "LOW HP: ВСЕ ВРАГИ"
dirty()
end)
UI.stopB.MouseButton1Click:Connect(function()
S.farmOn,S.defOn,S.accOn=false,false,false
D.on=false S.lhOn=false
S.pick=nil S.stopAll=true D.best=nil
chip(UI.farmB,false) UI.farmB.Text="ФАРМ: ВЫКЛ"
chip(UI.drB,false) UI.drB.Text="ДРОНЫ: ВЫКЛ"
chip(UI.lhB,false) UI.lhB.Text="LOW HP: ВЫКЛ"
chip(UI.defB,false) UI.defB.Text="ЗАЩ: ВЫКЛ"
chip(UI.accB,false)
chip(UI.pickMyB,false) UI.pickMyB.Text="КАРТА"
chip(UI.pickFrB,false) UI.pickFrB.Text="КАРТА"
syncPickBinding()
lhClear() clearMarks()
setLabel(UI.trInfo,"стоп")
end)
local edgeAcc,drAcc,lblAcc,cullAcc=0,0,0,0
local fpsFrames,fpsT,fpsCur=0,os.clock(),0
track(RunS.Heartbeat:Connect(function(dt)
if not alive() then return end
fpsFrames=fpsFrames+1
edgeAcc=edgeAcc+dt
if edgeAcc>=1/15 then edgeAcc=0 updateEdges() end
cullAcc=cullAcc+dt
if cullAcc>=0.1 then
cullAcc=0
if cam and #S.marks>0 then cullMarks(cam.Position) end
end
if D.on then
drAcc=drAcc+dt
if drAcc>=0.1 then
local step=drAcc
drAcc=0
DR.tracker(step)
end
lblAcc=lblAcc+dt
if lblAcc>=0.25 then lblAcc=0 DR.label() end
end
end))
task.spawn(function()
while alive() do
local busy=false
if S.farmOn then
local ok,r=pcall(farmTick)
busy=(ok and r==true)
end
if S.farmMode=="calm" then task.wait(0.4)
else task.wait(busy and 0.05 or 0.15) end
end
end)
task.spawn(function()
while alive() do
local busy=false
if S.defOn then
local ok,r=pcall(defTick)
busy=(ok and r==true)
end
task.wait(busy and 0.12 or 0.4)
end
end)
task.spawn(function()
while alive() do
if D.on then pcall(DR.sample) end
local w=math.clamp(D.int,0.15,5)
if D.on and D.cands>0 then
local ready=SCHED.next(os.clock())
if ready and ready-os.clock()>0.3 then w=math.max(w,0.5) end
end
task.wait(w)
end
end)
task.spawn(function()
while alive() do
if D.on then pcall(DR.fire) end
task.wait(0.05)
end
end)
task.spawn(function()
while alive() do
if S.lhOn then pcall(lhScan) end
pcall(acceptScan)
task.wait(S.lhBig and 1 or 0.5)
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
task.wait(2)
pcall(ensureLoad)
end
end)
task.spawn(function()
while alive() do
task.wait(1)
pcall(refreshIndex)
pcall(function()
local m=me()
if m and S.myOverride=="" then
if UI.myIn.Text=="" then UI.myIn.Text=m.Name end
local tf,tq=0,0
for _,c in ipairs(cityList(m)) do
local _,f,q=prog(c)
tf=tf+f tq=tq+q
end
setLabel(UI.myInfo,("Я: %s · авто | заводы %d+%d | $%d"):format(m.Name,tf,tq,math.floor(attr(m,"money"))))
end
for _,rec in ipairs(S.marks) do
if rec.city and rec.city.Parent and rec.gui and rec.gui.Parent then
local b=rec.gui:FindFirstChild("Bg")
local v=b and b:FindFirstChild("V")
if v then v.Text=markText(rec.city) end
end
end
for c in pairs(Pend.objs) do if not c.Parent then Pend.objs[c]=nil end end
for c in pairs(DefPend) do if not c.Parent then DefPend[c]=nil end end
for c in pairs(CityCache) do if not c.Parent then CityCache[c]=nil end end
end)
pcall(function()
local nowF=os.clock()
if nowF-fpsT>=1 then
fpsCur=math.floor(fpsFrames/(nowF-fpsT))
fpsFrames=0 fpsT=nowF
end
local now=os.clock()
if DM.on then
if now-DD.snapAt>=5 then
DD.snapAt=now
local gt={}
for k,v in pairs(D.groups) do gt[k]={n=v.n} end
local nd=0
for _ in pairs(D.debt) do nd=nd+1 end
DM.ev({ev="snap",k=D.factor,hops=D.hops,dwell=math.floor(D.dwell*100)/100,
dMean=math.floor(D.dMean*10)/10,fly=math.floor(D.fly*10)/10,minF=math.floor(D.minF*1000)/1000,
mu=SCHED.mu,sig=SCHED.sig,eps=SCHED.eps,dl=SCHED.dl,okrun=SCHED.okrun,
fired=D.fired,kills=D.kills,miss=D.miss,noKill=D.noKill,debt=nd,
cands=D.cands,marks=#S.marks,fps=fpsCur,tiles=Load.count})
end
if now-DD.cityAt>=90 then
DD.cityAt=now
local m=me()
if m then dmMy(m) dmCities(m) end
end
DM.flush()
if UI.dumpInfo then
local p,b,l=DM.stat()
setLabel(UI.dumpInfo,("дамп: %s | p%d · %d КБ · %d строк"):format(DM.on and "вкл" or "нет файла",p,math.floor(b/1024),l))
end
end
end)
if S.dirty then S.dirty=false saveCfg() end
end
end)
refreshIndex()
ensureLoad()
pcall(function()
local m=me()
DM.ev({ev="head",my=m and m.Name or "-",cfg={my=S.myOverride,fr=S.friend,lim=tostring(S.limit),
mode=S.farmMode,drMode=D.mode,drInt=D.int,drWar=D.war,pct=D.pct,give=S.giveMode,
req=REQ.mode,defMax=S.defMax,lhThr=S.lhThr,lhOwn=S.lhOwn,lhWar=S.lhWar}})
if m then dmMy(m) dmCities(m) end
DD.cityAt=os.clock()
end)
print("HH DUMP: "..(DM.on and DM.file or "off"))
print("HH LITE OK")
end
local ok,err=pcall(main)
if not ok then warn("HH LITE ERR: "..tostring(err)) end
