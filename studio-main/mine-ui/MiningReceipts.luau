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
 dock.AnchorPoint=Vector2.new(.5,0)
 local scale=obj("UIScale",dock,{Scale=1})
 local function resize()
  local size=ui.AbsoluteSize
  scale.Scale=math.clamp(math.min((size.X-24)/336,size.Y/600),.62,1.08)
  dock.Position=UDim2.fromScale(size.X>880 and .71 or .5,size.X>880 and .34 or .56)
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
  for i,r in rows do animate(r.frame,.19,{Position=off(0,(i-1)*82)}) end
 end
 local function remove(r)
  local i=table.find(rows,r)
  if not i then return end
  table.remove(rows,i)
  place()
  local f=r.frame
  animate(f,.23,{Position=f.Position+off(36,-6),GroupTransparency=1})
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
 local function make(kind,ore)
  local bag=kind=="bag" or kind=="stock"
  local sale=kind=="pad"
  local tint=bag and "66ECCA" or sale and "FFC970" or "9CBFFF"
  local f=rect(dock,18,0,336,76,nil,nil,nil,nil,"CanvasGroup")
  f.Name=bag and "OrePickup" or sale and "TerrainReceipt" or "OreSalePickup"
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
  local tag=label(chip,kind=="stock" and "시추기 보관" or kind=="rig" and "시추기 판매" or bag and "가방 획득" or sale and "판매 완료" or "자동 판매",3,0,76,22,13,tint)
  tag.TextXAlignment=Enum.TextXAlignment.Center
  local r={frame=f,title=title,kind=kind,qty=0,coins=0,gems=0,tag=tag}
  if bag then
   r.count=label(p,"",74,31,98,26,20,tint)
   r.space=label(p,"",173,31,148,26,14,"C0D9EA")
   r.space.TextXAlignment=Enum.TextXAlignment.Right
   local track=rect(p,74,59,247,5,"081729",3)
   r.fill=rect(track,0,0,0,5,tint,3)
  else
   r.coin=currency(p,73,sale and 249 or 111,false)
   if not sale then r.gem=currency(p,190,132,true) end
  end
  if #rows>=(ui.AbsoluteSize.Y<510 and 2 or 3) then remove(rows[1]) end
  f.Position=off(22,#rows*82)
  table.insert(rows,r)
  animate(f,.2,{GroupTransparency=0})
  place()
  return r
 end
 return function(kind,ore,n,coins,gems,used,limit,mixed)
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
  row.mixed=row.mixed or mixed
  local name=ore and (ore.label or ore.key) or "가방 · 시추기 정산"
  row.title.Text=name..(row.mixed and " 외" or "")..((kind=="ore" or kind=="rig") and row.qty>1 and " ×"..digits(row.qty) or "")
  if kind=="stock" then
   row.count.Text="+"..digits(row.qty).."개"
   row.space.Text="판매대에서 정산"
   row.fill.Parent.Visible=false
  elseif kind=="bag" then
   local full=used>=limit
   row.count.Text="+"..digits(row.qty).."개"
   row.space.Text=full and "가방 가득 참 · 판매 가능" or limit==math.huge and "가방 무제한" or "남은 공간  "..digits(limit-used).." / "..digits(limit)
   row.fill.BackgroundColor3=rgb(full and "FFAD67" or "66ECCA")
   animate(row.fill,.24,{Size=UDim2.new(math.clamp(used/math.max(limit,1),0,1),0,0,5)})
  else
   row.coins=cash.add(row.coins,coins)
   row.coin.Text="+"..cash.format(row.coins)
   row.gems+=gems or 0
   if row.gem then row.gem.Text=row.gems>0 and "+"..digits(row.gems) or "—" end
  end
  if row.timeout then task.cancel(row.timeout) end
  row.timeout=task.delay(kind=="bag" and 1.85 or 2.65,function()remove(row)end)
 end
end
