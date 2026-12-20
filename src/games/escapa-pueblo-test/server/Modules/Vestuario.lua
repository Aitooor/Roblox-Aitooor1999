local A=require(game:GetService("ServerScriptService"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest"):WaitForChild("Modules").Arte:Clone())
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local ink,gold,bone="180f27","ffc45c","fff0cd"
local colors={{"8e1032","f53640","ffb537"},{"472670","ab5cf6","8dfaff"},{"175469","58cee5","abfff0"},{"5c3225","fc7516","ffcc44"},{"101a41","4663bf","65ffeb"}}
return function(ch,id,preview)
 local old=ch:FindFirstChild("Disfraz") if old then old:Destroy() end
 local head=ch:FindFirstChild("Head") local body=ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
 if not head or not body then return end
 for _,item in ch:GetChildren() do
  if item:IsA("Accessory") and item:FindFirstChild("Handle") then
   local part=item.Handle
   local prev=part:GetAttribute("Antes")
   if id==0 and prev then part.Transparency=prev part:SetAttribute("Antes",nil)
   elseif id~=0 and (part.Position-head.Position).Magnitude<2.6 and not prev then part:SetAttribute("Antes",part.Transparency) part.Transparency=1 end
  end
 end
 if id==0 or not head or not body then return end
 local model=A.model(ch,"Disfraz")
 local coat,trim,jewel=table.unpack(colors[id])
 local function tailor(base,scale)
  local raw=A.kit(model,base.CFrame*C(0,0,0)*R(0,pi,0),scale)
  return function(...)
   local part=raw(...)
   if not preview then
    part.Anchored=false part.Massless=true
    local joint=Instance.new("WeldConstraint",part) joint.Part0=base joint.Part1=part
   end
   return part
  end
 end
 local headScale=math.clamp(math.max(head.Size.X*.56,head.Size.Y*.96),.95,1.32)
 local b=tailor(head,headScale)
 local q=tailor(body,math.clamp(math.max(body.Size.X*.53,body.Size.Z*.9),.94,1.35))
 local function gem(base,x,y,z,size,color)
  return base("Gema",x,y,z,size,size,.12,color,"Neon",R(0,0,pi/4))
 end
 local function orb(base,x,y,z,w,h,d,c,mat)
  return base("Óvalo",x,y,z,w,h,d,c,mat,nil,false,"Ball")
 end
 local function cap(y,r,h,c,x)
  return A.disc(b,"Sombrero",x or 0,y,0,r,h,c,"Fabric")
 end
 -- Pechera, cuello, hombreras, abrigo y puños articulados.
 q("Casaca",0,-.21,0,2.13,1.83,1.31,coat,"Fabric")
 q("Faja",0,-.91,0,2.17,.32,1.37,ink,"Fabric")
 q("Broche",0,-.92,.73,.51,.33,.13,gold,"Metal")
 q("Paño",0,.42,-.48,2.28,.71,.57,trim,"Fabric",R(-.39,0,0))
 for _,s in {-1,1} do
  q("Solapa",s*.41,.1,.72,.56,1.39,.13,trim,"Fabric",R(0,0,-s*.52))
  q("Bordado",s*.59,.07,.81,.072,1.42,.08,jewel,"Metal",R(0,0,-s*.52))
  q("Hombrera",s*1.19,.51,.03,.74,.45,1.28,coat,"Fabric",R(0,0,-s*.19))
  q("Charretera",s*1.24,.56,.63,.61,.15,.16,jewel,"Metal",R(0,0,-s*.19))
  local side=s>0 and "Left" or "Right"
  local arm=ch:FindFirstChild(side.."LowerArm") or ch:FindFirstChild(side.." Arm")
  if arm then
   local sleeve=tailor(arm,math.clamp(arm.Size.X,.69,1.13))
   sleeve("Brazal",0,-.13,0,1.05,.54,1.11,coat,"Fabric")
   sleeve("Ribete",0,-.37,0,1.1,.13,1.15,jewel,"Metal")
  end
 end
 for k=-2,2 do
  local h=2.47+math.abs(k)*.14
  local x=k*.51
  q("Faldón",x,-.83,-.89,.57,h,.19,k%2==0 and coat or trim,"Fabric",R(.18,0,.09*k))
  q("Banda",x+.057*k,-.81-h*.44,-1.13,.54,.13,.14,jewel,"Metal",R(.18,0,.09*k))
 end
 gem(q,0,.37,.89,.39,jewel)
 if id==1 then
  -- Antifaz de cuervo con pico de oro y galera.
  orb(b,0,.04,0,2.19,1.89,2.12,ink,"Fabric")
  cap(.72,1.54,.17,ink) cap(1.27,.95,1.02,coat) cap(1.81,1.03,.14,trim) cap(.98,.99,.28,trim)
  gem(b,0,.99,1.02,.29,gold)
  for _,s in {-1,1} do
   A.face(b,"Monóculo",s*.47,.19,.95,.415,.14,gold,"Metal")
   A.face(b,"Cristal",s*.47,.19,1.07,.336,.12,"53152c")
   orb(b,s*.47,.19,1.17,.12,.34,.09,"ff492f","Neon")
   b("Ceja",s*.52,.57,1.17,.91,.115,.17,gold,"Metal",R(0,0,s*.22))
   q("Cuello",s*.95,.94,-.49,.49,1.47,.32,coat,"Fabric",R(0,0,-s*.36))
  end
  for j=1,4 do
   b("Pico",0,-.038-.094*j,1.03+.14*j,.65-j*.117,.44-j*.057,.27,"ef9f43","Metal",R(.34,0,0))
   b("Pluma",-.71-j*.09,1.31+j*.15,.47,.19,.79,.16,j%2==0 and trim or "eeaf59","Fabric",R(0,0,.61))
  end
 elseif id==2 then
  -- Sombrero torcido con media luna, trenzas y frascos.
  orb(b,0,.06,0,2.21,1.82,2.09,"251938","Fabric")
  cap(.69,1.63,.15,coat) cap(.77,1.68,.06,trim)
  for k=0,5 do cap(.88+k*.224,1.03-k*.15,.29,coat,-.022*k*k) end
  cap(.99,1.04,.23,trim)
  A.face(b,"Luna",0,1.27,1.04,.34,.075,gold,"Neon")
  A.face(b,"Sombra",.13,1.36,1.086,.29,.07,coat)
  for _,s in {-1,1} do
   orb(b,.41*s,.11,.974,.26,.41,.14,jewel,"Neon")
   for k=1,4 do orb(b,s*(.91+.07*(k%2)),.55-k*.31,.54,.49,.51,.54,k%2==0 and "9459cf" or "613490","Fabric") end
   gem(b,s*.96,-.85,.59,.24,gold)
   orb(q,.77*s,-.76,.81,.31,.36,.29,jewel,"Neon")
   q("Tapón",.77*s,-.55,.81,.19,.13,.19,gold,"Wood")
  end
  b("Sonrisa",0,-.36,.996,.35,.049,.064,trim)
 elseif id==3 then
  -- Corona de hielo, máscara de calavera y bufanda.
  orb(b,0,.14,-.09,2.39,2.23,2.21,coat,"Fabric")
  orb(b,0,.04,.55,1.95,1.72,1.29,bone)
  for _,s in {-1,1} do
   orb(b,.408*s,.16,1.11,.64,.61,.22,ink)
   gem(b,s*.408,.155,1.25,.195,jewel)
   for k=1,3 do
    q("Cristal",s*(1.07+k*.159),.66+.12*k,-.41,.27,1.41,.35,k==2 and jewel or trim,"Glass",R(0,0,-s*(.14+.17*k)))
   end
  end
  for k=-2,2 do
   b("Corona",k*.41,1.12-.085*math.abs(k),.61,.28,.74,.29,trim,"Metal")
   gem(b,k*.41,1.53-.085*math.abs(k),.67,.24,jewel)
   b("Dientes",k*.201,-.51,1.08,.153,.34,.19,bone)
  end
  cap(.89,1.09,.25,gold) gem(b,0,1.09,1.14,.3,ink)
  A.disc(q,"Gola",0,.73,0,1.17,.28,trim,"Fabric")
 elseif id==5 then
  -- Ciervo de Medianoche. Cornamenta de hielo y máscara con filigrana dorada.
  orb(b,0,.09,0,2.21,2.02,2.05,coat,"Fabric")
  orb(b,0,-.27,.91,1.38,.96,.79,"d9eaff")
  orb(b,0,-.13,1.29,.48,.32,.23,"ff4a74","Neon")
  gem(b,0,.63,.99,.38,gold)
  for _,s in {-1,1} do
   b("Oreja",1.06*s,.57,0,.47,.98,.39,trim,"Fabric",R(0,0,-s*.96))
   b("Interior",1.06*s,.57,.2,.29,.64,.09,"dbcbff",nil,R(0,0,-s*.96))
   b("Órbita",.52*s,.19,.97,.68,.47,.16,gold,"Metal",R(0,0,s*.27))
   b("Máscara",.52*s,.19,1.09,.55,.38,.12,ink,nil,R(0,0,s*.27))
   b("Luz",.52*s,.2,1.17,.35,.13,.08,jewel,"Neon",R(0,0,s*.27))
   b("Asta",.92*s,1.31,-.09,.22,1.92,.26,"ceeaff","Metal",R(0,0,-s*.61))
   for j=1,3 do
    local x=s*(.61+.31*j) local y=1.31+.28*j
    b("Hielo",x,y,0,.16,.79,.21,"d7f5ff","Metal",R(0,0,.16*s))
    gem(b,x,y+.4,.1,.17,jewel)
   end
   for k=1,3 do orb(q,s*(.81+.29*k),.72-.07*k,.02,.64,.59,1.35,"d5ecff","Fabric") end
   orb(q,s*.81,-.74,.78,.27,.27,.27,gold,"Metal")
  end
  A.disc(q,"Bufanda",0,.73,0,1.21,.33,"de294c","Fabric")
 else
  -- Calabaza acanalada con sonrisa tallada y espigas.
  for j=1,10 do
   local a=j*pi/5
   orb(b,.69*math.cos(a),.08,.69*math.sin(a),1.01,2.09,1.01,j%2==0 and "df5314" or trim,"Fabric")
  end
  b("Tallo",.1,1.24,0,.34,.74,.37,"517136","Wood",R(0,0,-.32))
  orb(b,-.37,1.16,.1,.91,.25,.56,"84ad48","Grass")
  for _,s in {-1,1} do
   b("Ojo",s*.465,.24,1.13,.62,.34,.17,ink,nil,R(0,0,s*.33))
   b("Ascua",s*.465,.22,1.237,.43,.19,.075,jewel,"Neon",R(0,0,s*.33))
   for k=1,4 do q("Paja",s*(1.02+.141*k),.74+.058*k,-.24,.125,.97,.18,k%2==0 and "edbf63" or "c78938","Wood",R(0,0,-s*.19*k)) end
  end
  for j=-3,3 do
   b("Boca",j*.213,-.51+j*j*.029,1.13-j*j*.018,.236,j%2==0 and .19 or .29,.125,ink)
   if j%2==0 then b("Diente",j*.213,-.51+j*j*.029,1.22-j*j*.018,.115,.144,.076,jewel,"Neon") end
  end
  A.disc(q,"Bufanda",0,.7,0,1.12,.36,"557433","Fabric")
 end
 model.WorldPivot=body.CFrame
 return model
end