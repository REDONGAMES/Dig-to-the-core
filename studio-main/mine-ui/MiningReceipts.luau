local tween=game:GetService("TweenService")
local cash=require(game.ReplicatedStorage.ToolCatalog).cash
local rgb=Color3.fromHex
local off=UDim2.fromOffset
local function animate(o,t,props)
 tween:Create(o,TweenInfo.new(t,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props):Play()
end
local function digits(n)
 return tostring(n):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
end
return function(ui,rect,text,obj,icon,images)
 local rows={}
 local dock=rect(ui,0,0,336,0)
 dock.Name="MiningReceipts"
 dock.ZIndex=80
 dock.AnchorPoint=Vector2.new(1,0)
 local scale=obj("UIScale",dock,{Scale=1})
 local function resize()
  local size=ui.AbsoluteSize
  scale.Scale=math.clamp(math.min((size.X-24)/336,size.Y/600),.62,1.08)
  dock.Position=UDim2.new(1,-12,0,12)
 end
 resize()
 ui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
 local function label(p,s,x,y,w,h,n,c)
  local t=text(p,s,x,y,w,h,n,c)
  t.TextScaled=true
  t.TextXAlignment=Enum.TextXAlignment.Left
  obj("UITextSizeConstraint",t,{MaxTextSize=n})
  return t
 end
 local function edge(p,c,opacity)
  return obj("UIStroke",p,{Thickness=1.2,Color=rgb(c),Transparency=opacity})
 end
 local function place()
  local y=0
  for _,r in rows do
   animate(r.frame,.19,{Position=off(336-r.frame.Size.X.Offset,y)})
   y+=r.frame.Size.Y.Offset+6
  end
 end
 local function remove(r)
  local i=table.find(rows,r)
  if not i then return end
  table.remove(rows,i)
  place()
  local f=r.frame
  animate(f,.23,{Position=f.Position+off(-14,-6),GroupTransparency=1})
  game.Debris:AddItem(f,.25)
 end
 local function currency(p,x,w,gem)
  local c=gem and "C6ACFF" or "FFDA78"
  local tile=rect(p,x,35,w,31,gem and "302950" or "3B3328",9)
  edge(tile,c,.74)
  obj("ImageLabel",tile,{BackgroundTransparency=1,Position=off(4,3),Size=off(25,25),Image=gem and images.SharedGem or images.Coin,ScaleType=Enum.ScaleType.Fit})
  local col=gem and 56 or 32
  label(tile,gem and "공동 보석" or "코인",32,0,col,31,13,c)
  local value=label(tile,"",32+col,0,w-col-39,31,17,"FFFFFF")
  value.TextXAlignment=Enum.TextXAlignment.Right
  return value
 end
 local function insert(r)
  if #rows>=(ui.AbsoluteSize.Y<510 and 2 or 3) then remove(rows[1]) end
  local y=0
  for _,v in rows do y+=v.frame.Size.Y.Offset+6 end
  r.frame.Position=off(336-r.frame.Size.X.Offset-14,y)
  table.insert(rows,r)
  animate(r.frame,.2,{GroupTransparency=0})
  place()
  return r
 end
 local function make(kind,ore)
  if kind=="bag" or kind=="stock" then
   local f=rect(dock,0,0,150,48,nil,nil,nil,nil,"CanvasGroup")
   f.Name="OrePickup"
   f.BackgroundTransparency=1
   f.GroupTransparency=1
   local image=icon(f,ore)
   image.Position=off(1,1)
   image.Size=off(46,46)
   local count=label(f,"",50,2,98,44,24,"FFFFFF")
   count.Name="Quantity"
   edge(count,"101A28",.1)
   return insert({frame=f,kind=kind,qty=0,count=count})
  end
  if kind=="ore" or kind=="rig" then
   local f=rect(dock,0,0,282,54,nil,nil,nil,nil,"CanvasGroup")
   f.Name="OreSalePickup"
   f.BackgroundTransparency=1
   f.GroupTransparency=1
   local image=icon(f,ore)
   image.Position=off(1,2)
   image.Size=off(50,50)
   local name=label(f,ore and (ore.label or ore.key) or "",56,0,222,25,19,"FFFFFF")
   name.Name="OreName"
   edge(name,"0A101E",.04).Thickness=1.8
   local function amount(x,id,c)
    local mark=obj("ImageLabel",f,{BackgroundTransparency=1,Position=off(x,26),Size=off(26,26),Image=id,ScaleType=Enum.ScaleType.Fit})
    local value=label(f,"",x+29,25,83,28,20,c)
    local stroke=edge(value,"0A101E",.04)
    stroke.Thickness=1.8
    return value,mark
   end
   local coin,coinMark=amount(56,images.Coin,"FFDA78")
   local gem,gemMark=amount(168,images.SharedGem,"E2C3FF")
   return insert({frame=f,kind=kind,qty=0,coins=0,gems=0,coin=coin,gem=gem,coinMark=coinMark,gemMark=gemMark})
  end
  local tint="FFC970"
  local f=rect(dock,18,0,336,76,nil,nil,nil,nil,"CanvasGroup")
  f.Name="TerrainReceipt"
  f.GroupTransparency=1
  local p=rect(f,2,2,332,72,"FFFFFF",16)
  obj("UIGradient",p,{Color=ColorSequence.new(rgb("213D57"),rgb("0D182F")),Rotation=25})
  edge(p,tint,.32)
  local plate=rect(p,9,9,54,54,"0A172B",13)
  edge(plate,tint,.5)
  local image
  if ore then
   image=icon(plate,ore)
  else
   image=obj("ImageLabel",plate,{BackgroundTransparency=1,Image=images.Coin,ScaleType=Enum.ScaleType.Fit})
  end
  image.Position=off(4,4)
  image.Size=off(46,46)
  rect(plate,42,2,8,8,tint,2,45)
  rect(plate,48,12,4,4,"FFFFFF",1,45)
  local title=label(p,"",73,4,162,28,19,"F4FAFF")
  local chip=rect(p,240,7,82,22,tint,7,0,.85)
  local tag=label(chip,"판매 완료",3,0,76,22,13,tint)
  tag.TextXAlignment=Enum.TextXAlignment.Center
  local r={frame=f,title=title,kind=kind,qty=0,coins=0,gems=0,tag=tag}
  r.coin=currency(p,73,249,false)
  return insert(r)
 end
 return function(kind,ore,n,coins,gems,_used,_limit,mixed)
  local now=os.clock()
  local row
  for _,v in rows do
   if v.kind==kind and v.key==(ore and ore.key) and now-v.start<1.1 then row=v break end
  end
  if not row then
   row=make(kind,ore)
   row.key=ore and ore.key
   row.start=now
  end
  row.qty+=n or 0
  if kind=="bag" or kind=="stock" then
   row.count.Text=(kind=="stock" and "+" or "")..digits(row.qty)
  elseif row.title then
   row.mixed=row.mixed or mixed
   local name=ore and (ore.label or ore.key) or "가방 · 시추기 정산"
   row.title.Text=name..(row.mixed and " 외" or "")..((kind=="ore" or kind=="rig") and row.qty>1 and " ×"..digits(row.qty) or "")
  end
  if kind~="bag" and kind~="stock" then
   row.coins=cash.add(row.coins,coins)
   row.coin.Text="+"..cash.format(row.coins)
   row.gems+=gems or 0
   if row.gem then
    local paid=row.coins~=0 and row.coins~="0"
    row.coin.Visible=paid
    row.coinMark.Visible=paid
    row.gem.Visible=row.gems>0
    row.gemMark.Visible=row.gems>0
    local x=paid and 168 or 56
    row.gemMark.Position=off(x,26)
    row.gem.Position=off(x+29,25)
    row.gem.Text="+"..digits(row.gems)
   end
  end
  if row.timeout then task.cancel(row.timeout) end
  row.timeout=task.delay(kind=="bag" and 1.85 or 2.65,function()remove(row)end)
 end
end