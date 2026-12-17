local M={Group=584250858,Days={{1000,0},{0,1},{3000,0},{0,2},{5000,0},{0,3},{0,5}},Club={10000,5}}
function M.total(n,club)
 local c,g=0,0
 for i,v in M.Days do
  local count=math.floor((n+7-i)/7)
  c+=count*v[1] g+=count*v[2]
 end
 return c+(club and M.Club[1] or 0),g+(club and M.Club[2] or 0)
end
function M.day() return math.floor((os.time()+32400)/86400) end
function M.advance(old,op,today)
 local d=table.clone(old or {days=0,last=-1,club=false})
 if op=="daily" and today>d.last then d.days+=1 d.last=today end
 if op=="club" then d.club=true d.worn=true end
 if op=="wear" and d.club then d.worn=true end
 if op=="remove" then d.worn=false end
 return d
end
return M
