-- Offline capture only: execute the real addon against its existing mock client.
package.path = "./tests/?.lua;" .. package.path
local M = require("mock_wow")
M.install()
local addon, class, slash, key = "ShadowCount", "WARLOCK", "/shc", "SC"
M.class, M.className = class, class
C_Secrets = { HasSecretRestrictions = function() return false end, GetSpellAuraSecrecy = function() return 0 end }
local records, roots = {}, {}
local function track(obj, kind, parent, font, template)
  local d = { obj=obj, kind=kind, parent=parent, font=font, template=template, anchors={}, children={}, shown=true, alpha=1 }
  records[obj] = d
  if parent and records[parent] then table.insert(records[parent].children,d) else roots[#roots+1]=d end
  local function wrap(method, callback, skip)
    local orig = obj[method]
    obj[method] = function(self,...)
      callback(...)
      if not skip then return orig(self,...) end
    end
  end
  wrap("SetPoint",function(...) d.anchors[#d.anchors+1]={...} end)
  wrap("ClearAllPoints",function() d.anchors={}; d.all=nil end)
  wrap("SetAllPoints",function(ref) d.all=ref or parent end)
  wrap("SetSize",function(w,h) d.w,d.h=w,h end)
  wrap("SetWidth",function(w) d.w=w end)
  wrap("SetHeight",function(h) d.h=h end)
  wrap("SetText",function(s) d.text=tostring(s or "") end)
  local origText = obj.SetText
  obj.SetFormattedText=function(self,fmt,...) local s=string.format(fmt,...); origText(self,s) end
  wrap("SetTextColor",function(...) d.color={...} end)
  wrap("SetColorTexture",function(...) d.color={...}; d.solid=true end)
  wrap("SetTexture",function(s) d.texture=s; d.solid=false end)
  wrap("SetNormalTexture",function(s) d.texture=s end)
  wrap("SetBackdrop",function() d.backdrop=true end)
  wrap("SetBackdropColor",function(...) d.bg={...} end)
  wrap("SetBackdropBorderColor",function(...) d.border={...} end)
  wrap("SetStatusBarColor",function(...) d.barcolor={...} end)
  wrap("SetMinMaxValues",function(lo,hi) d.lo,d.hi=lo,hi end)
  wrap("SetValue",function(v) d.value=v end)
  wrap("SetAlpha",function(a) d.alpha=a end)
  wrap("Show",function() d.shown=true end)
  wrap("Hide",function() d.shown=false end)
  wrap("SetShown",function(v) d.shown=not not v end)
  wrap("SetJustifyH",function(v) d.align=v end)
  wrap("SetJustifyV",function(v) d.valign=v end)
  wrap("SetSpacing",function(v) d.spacing=v end)
  local fs,tx = obj.CreateFontString,obj.CreateTexture
  obj.CreateFontString=function(self,name,layer,f) return track(fs(self,name,layer,f),"text",obj,f) end
  obj.CreateTexture=function(self,name,layer,...) local o=tx(self,name,layer,...); track(o,"texture",obj); records[o].layer=layer; return o end
  return obj
end
local create=CreateFrame
CreateFrame=function(kind,name,parent,template,...)
  return track(create(kind,name,parent,template,...),kind,parent,nil,template)
end
local ns=M.loadAddon(".",addon)
local A=ns[key]
local UI=ns.UI
M.fire("PLAYER_LOGIN")
assert(UI.Frame(), "addon UI did not build")
A.Settings().fade=false
A.Settings().sound="off"
if key=="RC" then M.slash(slash,"mode both") end
local function fight(n,total,damage)
  M.fire("PLAYER_REGEN_DISABLED"); M.combat=true
  for i=1,n do
    local id=addon.."-"..M.clock.."-"..i
    if key=="RC" then
      A.OnSpellcast("player",id,20424)
      M.auras[1326084]={applications=math.min(i,4)}
      A.UpdateCharges()
    elseif key=="GC" then A.OnProc(i%3==0 and 10610 or 16361)
    else
      A.OnTranceGain()
      A.OnSpellcast("player",id,11661)
    end
    M.advance(1)
  end
  if key=="RC" then M.auras[1326084]=nil; A.UpdateCharges() end
  M.combat=false
  local spell=key=="RC" and 20424 or key=="GC" and 16361 or 11661
  M.meter={total=total,rows={{spell,damage},{6603,total-damage}}}
  M.fire("PLAYER_REGEN_ENABLED"); M.advance(1)
end
for i=1,5 do fight(i+1,9000+i*1000,900+i*550); M.advance(9); M.now=M.now+120 end
-- Capture geometry using recorded SetPoint anchors. Text metrics are approximations, not WoW fonts.
local function strip(s) return (s:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")) end
local function fontsize(d)
  local f=d.font or ""
  if f:find("Huge") then return 20 elseif f:find("Large") then return 14 elseif f:find("Small") then return 10 end
  return 12
end
local function frac(p,axis)
  if axis=="x" then
    if p:find("LEFT") then return 0 elseif p:find("RIGHT") then return 1 end
  else
    if p:find("TOP") then return 0 elseif p:find("BOTTOM") then return 1 end
  end
  return .5
end
local function metrics(d)
  local s=strip(d.text or "")
  local longest,n=0,0
  for line in (s.."\n"):gmatch("(.-)\n") do longest=math.max(longest,#line); n=n+1 end
  local f=fontsize(d)
  return math.max(1,longest*f*.53), math.max(1,n*(f+2)+(n-1)*(d.spacing or 0))
end
local function solve(d,root,cache,active)
  if cache[d] then return cache[d] end
  if active[d] then return {0,0,0,0} end
  active[d]=true
  if d==root then
    local b={0,0,assert(d.w,"root width"),assert(d.h,"root height")}
    cache[d]=b;active[d]=nil;return b
  end
  local parent=records[d.parent] or root
  local pr=solve(parent,root,cache,active)
  if d.all and records[d.all] then local b=solve(records[d.all],root,cache,active);cache[d]=b;active[d]=nil;return b end
  local xp,yp={},{}
  for _,a in ipairs(d.anchors) do
    local pt,rel,rpt,x,y=a[1],a[2],a[3],a[4],a[5]
    if type(rel)=="number" then x,y,rpt,rel=rel,rpt,pt,d.parent
    elseif rel==nil then rel,rpt,x,y=d.parent,pt,0,0
    elseif type(rel)=="string" then rel=d.parent end
    local b=records[rel] and solve(records[rel],root,cache,active) or pr
    rpt=type(rpt)=="string" and rpt or pt
    xp[#xp+1]={frac(pt,"x"),b[1]+frac(rpt,"x")*b[3]+(tonumber(x) or 0)}
    yp[#yp+1]={frac(pt,"y"),b[2]+frac(rpt,"y")*b[4]-(tonumber(y) or 0)}
  end
  local mw,mh=metrics(d)
  local function axis(a,default,size)
    local lo,hi,center
    for _,v in ipairs(a) do if v[1]==0 then lo=v[2] elseif v[1]==1 then hi=v[2] else center=v[2] end end
    if lo and hi then return lo,math.max(0,hi-lo) end
    if lo then return lo,size end
    if hi then return hi-size,size end
    if center then return center-size/2,size end
    return default,size
  end
  local x,w=axis(xp,pr[1],d.w or (d.kind=="text" and mw or 0))
  local y,h=axis(yp,pr[2],d.h or (d.kind=="text" and mh or 0))
  local b={x,y,w,h};cache[d]=b;active[d]=nil;return b
end
local function color(c,fallback,alpha)
  c=c or fallback or {1,1,1,1}
  return ("%0.3f,%0.3f,%0.3f,%0.3f"):format(c[1] or 1,c[2] or 1,c[3] or 1,(c[4] or 1)*(alpha or 1))
end
local function clean(s) return tostring(s or ""):gsub("\t"," "):gsub("\n","~NL~") end
local function dump(name,obj)
  local root=assert(records[obj],"missing tracked root")
  local cache,active={},{}
  local function emit(kind,b,c,t,style,align)
    io.write("PV\t",name,"\t",kind,"\t",("%.2f,%.2f,%.2f,%.2f"):format(unpack(b)),"\t",c or "","\t",clean(t),"\t",style or "","\t",align or "","\n")
  end
  local function walk(d,opacity)
    if not d.shown then return end
    local a=opacity*d.alpha;if a<=.01 then return end
    local b=solve(d,root,cache,active)
    if d.backdrop then emit("rect",b,color(d.bg,{0,0,0,1},a),"",color(d.border,{.5,.5,.5,1},a)) end
    if d.kind=="texture" then
      if d.solid then emit("rect",b,color(d.color,nil,a)) elseif d.texture then emit("texture",b,color(d.color,nil,a),d.texture) end
    elseif d.kind=="text" and d.text and d.text~="" then
      local f=d.font or ""
      local default=f:find("Disable") and {.6,.6,.6,1} or f:find("Normal") and {1,.82,0,1} or {1,1,1,1}
      emit("text",b,color(d.color,default,a),d.text,tostring(fontsize(d)),(d.align or "LEFT")..":"..(d.valign or "MIDDLE"))
    elseif d.kind=="Button" then
      if d.template=="UIPanelButtonTemplate" then emit("button",b,color(nil,nil,a),d.text)
      elseif d.texture then emit("texture",b,color(nil,nil,a),d.texture) end
    end
    if d.kind=="StatusBar" then
      emit("rect",b,color({0,0,0,.65},nil,a))
      local v,lo,hi=d.value,d.lo or 0,d.hi or 1
      if type(v)=="number" and hi>lo then local f=math.max(0,math.min(1,(v-lo)/(hi-lo)));emit("rect",{b[1],b[2],b[3]*f,b[4]},color(d.barcolor,nil,a)) end
      for _,c in ipairs(d.children) do if c.layer~="BACKGROUND" then walk(c,a) end end
    else
      for _,c in ipairs(d.children) do if c.layer=="BACKGROUND" then walk(c,a) end end
      for _,c in ipairs(d.children) do if c.layer~="BACKGROUND" then walk(c,a) end end
    end
  end
  walk(root,1)
  io.write("PVEND\t",name,"\n")
end
UI.Refresh()
dump(addon.."-full",UI.Frame())
M.slash(slash,"compact")
if key=="RC" then
  M.fire("PLAYER_REGEN_DISABLED"); M.combat=true
  M.auras[1326084]={applications=4}; A.UpdateCharges()
  UI.Refresh()
else M.slash(slash,"test") end
dump(addon.."-compact",UI.Frame())
if M.combat then M.combat=false;M.fire("PLAYER_REGEN_ENABLED");M.advance(1) end
M.slash(slash,"historyui")
assert(UI.HistoryFrame() and UI.HistoryFrame():IsShown(),"history failed to open")
dump(addon.."-history",UI.HistoryFrame())
