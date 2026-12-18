-- Run only in lobby Edit after the global ranking reader is in place.
assert(game.PlaceId==85006610134536 and not game:GetService("RunService"):IsRunning())
local client=game.StarterPlayer.StarterPlayerScripts.Aurum_client
local original=client.Source
local src=original
if src:find("-- GlobalRankDisplayV1",1,true) then return end
local function replace(old,new)
 local i,j=src:find(old,1,true)
 assert(i,"Aurum_client missing "..old)
 assert(not src:find(old,j+1,true),"Aurum_client ambiguous "..old)
 src=src:sub(1,i-1)..new..src:sub(j+1)
end
local first=assert(src:find("local function scores(key)",1,true))
local last=assert(src:find("local accents=",first,true))
assert(src:sub(first,last-1):find("local function fill(list,rows)",1,true))
src=src:sub(1,first-1)..[==[-- GlobalRankDisplayV1. Retain the server's order even for values above 2^53.
local rankUnits={"","K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","Dc"}
local function rankValue(key,digits)
 local s=digits:gsub("^0+","")
 if s=="" then s="0" end
 if key=="Playtime" then
  -- Use long division so even an oversized duration never overflows a clock.
  local hours,sec="",0
  for i=1,#s do
   sec=sec*10+s:byte(i)-48
   local digit=math.floor(sec/3600)
   if hours~="" or digit>0 then hours..=digit end
   sec%=3600
  end
  return (hours=="" and "0" or hours)..string.format(":%02d:%02d",math.floor(sec/60),sec%60)
 end
 if key=="Support" and #s<=6 then
  return (#s>3 and s:sub(1,-4)..","..s:sub(-3) or s).." R$"
 end
 if (key=="Wealth" or key=="Support") and #s>3 then
  local unit=math.floor((#s-1)/3)
  local pos=#s-unit*3
  local decimals=s:sub(pos+1,pos+2):gsub("0+$","")
  return s:sub(1,pos)..(decimals=="" and "" or "."..decimals)
   ..(rankUnits[unit+1] or "e"..(unit*3))..(key=="Support" and " R$" or "")
 end
 return s
end
local function rankDecode(key,raw)
 if raw==nil or raw=="" then return {status="불러오는 중…"} end
 if type(raw)~="string" or not raw:match("^%s*%[") then return {status="순위 확인 중…"} end
 local http=game:GetService("HttpService")
 local ok,data=pcall(http.JSONDecode,http,raw)
 if not ok or type(data)~="table" then return {status="순위 확인 중…"} end
 local rows={}
 for j=1,30 do
  local row=data[j]
  if type(row)=="table" and type(row.id)=="number" and type(row.name)=="string"
   and row.name~="" and type(row.value)=="string" and row.value:match("^%d+$") then
   rows[j]={id=row.id,name=row.name,display=rankValue(key,row.value)}
  end
 end
 if not next(rows) then rows.status=next(data)==nil and "아직 기록 없음" or "순위 확인 중…" end
 return rows
end
local function scores(key)
 local folder=game:GetService("ReplicatedStorage"):FindFirstChild("GlobalRankings")
 local raw=folder and folder:GetAttribute(key)
 return rankDecode(key,raw)
end
local function fill(list,rows)
 for j,item in ipairs(list) do
  local r=rows[j]
  item[1].Text=r and r.name or (j==1 and rows.status or "—")
  item[1].TextColor3=r and (r.id==pl.UserId and hex("65eed8") or white) or light
  item[2].Text=r and r.display or ""
 end
end
]==]..src:sub(last)
replace("Wealth='보유 자산'","Wealth='누적 금액'")
replace('{"클리어","환생","자산","후원","시간"}','{"클리어","환생","누적 금액","후원","시간"}')
replace('row("현재 서버  ·  1–30위",345,light,14)','row("전체 서버  ·  1–30위",345,light,14)')
replace('Position=wall and dim(0,0) or dim(23,117),Size=wall and scale(1,1) or dim(390,220)',
 'Position=wall and dim(0,68) or dim(23,117),Size=wall and UDim2.new(1,0,1,-68) or dim(390,220)')
replace(' rankings(surface,key,true)',[==[ local header=panel(surface,dim(0,0),UDim2.new(1,0,0,68),dark)
 text(header,names[key].."   ·   TOP 30",scale(.02,.05),scale(.96,.9),38,hex(accents[key]))
 rankings(surface,key,true)]==])
replace('  amount.TextXAlignment=Enum.TextXAlignment.Right',[==[  amount.TextXAlignment=Enum.TextXAlignment.Right
  amount.TextTruncate=Enum.TextTruncate.None
  amount.TextScaled=true
  mk("UITextSizeConstraint",amount,{MinTextSize=8,MaxTextSize=wall and 43 or 17})]==])
if loadstring then local f,err=loadstring(src) assert(f,err) end
assert(client.Source==original,"Aurum_client changed while preparing installer")
client.Source=src
