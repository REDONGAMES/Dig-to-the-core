local S={}
local C=Color3.fromHex
local TS=game:GetService("TweenService")
function S.edge(a,c,k,t)
 local o=Instance.new("UIStroke")
 o.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 o.Color=C(c) o.Thickness=k or 1 o.Transparency=t or 0
 o.Parent=a
 return o
end
function S.fade(a,c,d,angle)
 local g=Instance.new("UIGradient")
 g.Color=ColorSequence.new(C(c),C(d))
 g.Rotation=angle or 90
 g.Parent=a
 return g
end
local function mark(p,x,w,h,c,r,rot,alpha)
 local q=Instance.new("Frame")
 q.Name="Inlay" q.BorderSizePixel=0 q.BackgroundColor3=C(c)
 q.BackgroundTransparency=alpha or 0 q.Rotation=rot or 0
 q.Position=x q.Size=UDim2.fromOffset(w,h)
 if r then Instance.new("UICorner",q).CornerRadius=UDim.new(0,r) end
 q.Parent=p
 return q
end
function S.plate(a,c,lit)
 a.BackgroundColor3=Color3.new(1,1,1)
 local g=S.fade(a,lit and "206459" or "223957",lit and "0C343C" or "091324",66)
 local edge=S.edge(a,c,lit and 2 or 1.2,lit and 0 or .44)
 local glint=mark(a,UDim2.fromOffset(11,1),1,1,c,1,0,.42)
 glint.Size=UDim2.new(1,-22,0,1)
 local shadow=mark(a,UDim2.new(0,9,1,-3),1,2,"03091A",1,0,.57)
 shadow.Size=UDim2.new(1,-18,0,2)
 return edge,g
end
function S.hover(b,a,c)
 local e=a:FindFirstChildOfClass("UIStroke")
 local t=e and e.Transparency
 local function change(on)
  if e then TS:Create(e,TweenInfo.new(.14),{Transparency=on and 0 or t}):Play() end
  TS:Create(a,TweenInfo.new(.14),{BackgroundColor3=on and C(c):Lerp(Color3.new(1,1,1),.55) or Color3.new(1,1,1)}):Play()
 end
 b.MouseEnter:Connect(function()change(true)end)
 b.MouseLeave:Connect(function()change(false)end)
end
function S.header(a,c)
 a.BackgroundColor3=C("FFFFFF")
 S.fade(a,"0C182D","224565",12)
 local band=mark(a,UDim2.new(0,0,1,-3),1,3,c,1)
 band.Size=UDim2.new(1,0,0,3)
 S.fade(band,"FFFFFF","6C87A3",0)
 for i=0,3 do
  mark(a,UDim2.new(1,-88-i*13,1,-21),7,14,c,2,29,.48+.11*i)
 end
end
function S.key(b,c)
 S.edge(b,c,1.2,.28)
 local g=S.fade(b,"FFFFFF","C8D9F3",85)
 b.MouseEnter:Connect(function()TS:Create(g,TweenInfo.new(.12),{Offset=Vector2.new(0,.7)}):Play()end)
 b.MouseLeave:Connect(function()TS:Create(g,TweenInfo.new(.12),{Offset=Vector2.zero}):Play()end)
end
-- Shared geometry for workshop panels and the upgrade map.
function S.hex(p,x,y,d,edge,fill)
 local group=mark(p,UDim2.fromOffset(x-d/2,y-d/2),d,d,edge)
 group.BackgroundTransparency=1
 group.Name="HexCell"
 for _,layer in {{d,edge},{d-5,fill}} do
  local w=layer[1]
  for _,angle in {0,60,120} do
   mark(group,UDim2.fromOffset(d/2,d/2),w,w*.578,layer[2],math.min(5,w*.09),angle).AnchorPoint=Vector2.one*.5
  end
 end
 return group
end
function S.link(p,x,y,xx,yy,c)
 local w=math.sqrt((xx-x)^2+(yy-y)^2)
 local ang=math.deg(math.atan2(yy-y,xx-x))
 for _,v in {{8,"0B192B"},{3,c}} do
  mark(p,UDim2.fromOffset((x+xx)/2,(y+yy)/2),w,v[1],v[2],2,ang).AnchorPoint=Vector2.one*.5
 end
 mark(p,UDim2.fromOffset((x+xx)/2,(y+yy)/2),9,9,c,2,45).AnchorPoint=Vector2.one*.5
end
function S.tab(b,w,h,active)
 local face=mark(b,UDim2.fromOffset(1,1),w-2,h-4,active and "D5F3EC" or "E8EEF4",7)
 S.fade(face,"FFFFFF","CAD9EB",82)
 S.edge(face,active and "5BCAB4" or "BECDDD",1,.18)
 if active then mark(b,UDim2.fromOffset(2,h-5),w-4,3,"149E8D",1) end
 local function shade(on)
  TS:Create(face,TweenInfo.new(.12),{BackgroundColor3=C(on and "B9F6EB" or active and "D5F3EC" or "E8EEF4")}):Play()
 end
 b.MouseEnter:Connect(function() shade(true) end)
 b.MouseLeave:Connect(function() shade(false) end)
end
function S.sheet(p,w,h,titleHeight,c)
 local bg=mark(p,UDim2.fromOffset(0,0),w,h,"F5F8FB",14)
 S.edge(bg,c,1.5,.2)
 S.header(mark(p,UDim2.fromOffset(0,0),w,titleHeight,"FFFFFF",14),c)
end
return S
