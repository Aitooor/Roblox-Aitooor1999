local A=require(game:GetService("ServerScriptService"):WaitForChild("Games"):WaitForChild("EscapaPuebloTest"):WaitForChild("Modules").Arte:Clone())
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local gold,dark,wood,pale,ink="de9f55","291929","703333","f1dfb8","130e20"
local function dress(m,cf,style,rng,id,variation)
 local object=A.model(m,style)
 object:SetAttribute("Sala",id)
 local b=A.kit(object,cf)
 local function plank(x,y,z,w,h,d,c,solid,rot)
  return b("Madera",x,y,z,w,h,d,c or wood,"Wood",rot,solid)
 end
 local function candle(x,y,z)
  A.disc(b,"Vela",x,y+.53,z,.22,1.06,pale)
  local flame=b("Llama",x,y+1.3,z,.3,.64,.3,"ffb248","Neon",nil,false,"Ball")
  A.light(flame,"ff933a",10,1.4)
 end
 local function painting(x,y,z,scale)
  local q=A.kit(object,cf*C(x,y,z)*R(0,0,rng:NextNumber(-.08,.08)),scale)
  q("Marco",0,0,0,6.4,7,.4,"5e3226","Wood")
  q("Oro",0,0,.19,5.94,6.58,.14,"d49a4a","Metal")
  q("Lienzo",0,0,.31,5.62,6.26,.13,({"1c1c35","471d30","143040"})[id%3+1],"Fabric")
  if variation==1 then
   A.face(q,"Iris",0,0,.5,2.32,.19,"eeb576")
   A.face(q,"Pupila",0,0,.66,1.49,.18,"942d50")
   q("Fisura",0,0,.81,.52,3.64,.18,ink)
   A.face(q,"Destello",.57,.79,.96,.26,.12,"fff1bd","Neon")
   for _,s in {-1,1} do for k=-2,2 do q("Pestaña",k*.87,s*(2.68-.21*k*k),.56,.15,.71,.13,ink,nil,R(0,0,-k*.31*s)) end end
   return
  elseif variation==2 then
   A.face(q,"Eclipse",.68,1.25,.52,1.53,.15,"ff9030","Neon")
   for i=-3,3 do
    local h=2.1+(i+4)%3*.93
    q("Torre",i*.76,-2.95+h/2,.65,.72,h,.13,ink)
    for j=1,2 do q("Luz",i*.76,-2.9+j*.79,.79,.2,.37,.09,"f99447","Neon") end
   end
   return
  elseif variation==3 then
   for j=-1,1 do
    local x=j*1.63 local y=j==0 and .78 or -.3
    A.face(q,"Velo",x,y,.49,.8,.13,"dedbeb")
    q("Sombra",x,y-1,.51,1.58,2.08,.14,"dedbeb")
    for _,s in {-1,1} do A.face(q,"Vacío",x+.31*s,y,.65,.18,.1,ink) end
    q("Boca",x,y-.75,.69,.26,.63,.13,ink)
   end
   return
  elseif variation==4 then
   A.face(q,"Reloj",0,0,.48,2.58,.13,"daa45e")
   A.face(q,"Esfera",0,0,.61,2.31,.12,"211426")
   for k=1,12 do local t=k*pi/6 q("Hora",1.95*math.sin(t),1.95*math.cos(t),.76,.12,.43,.11,"ffdd92",nil,R(0,0,-t)) end
   q("Minutos",-.08,.85,.87,.14,2.1,.1,"ff3945","Neon",R(0,0,.11))
   q("Horas",.45,.45,.94,.17,1.48,.1,"ffefd7",nil,R(0,0,-.78))
   return
  end
  A.face(q,"Luna",1.21,1.49,.42,.93,.07,"df9355","Neon")
  q("Traje",-.21,-2.14,.48,3.43,1.77,.11,id%3==1 and "981a31" or ink,"Fabric")
  q("Cabeza",-.21,-.23,.53,2.76,2.6,.13,id%3==0 and "c38b58" or "13101f","Fabric")
  q("Sombrero",-.21,1.08,.62,4.66,.28,.22,ink)
  q("Copa",-.21,1.77,.56,2.93,1.29,.18,ink)
  q("Cinta",-.21,1.38,.7,2.91,.28,.05,"a82136")
  for _,s in {-1,1} do
   A.face(q,"Órbita",-.21+s*.63,.03,.67,.31,.12,"0e0911")
   A.face(q,"Pupila",-.21+s*.63,.03,.78,.125,.1,"ff582e","Neon")
  end
  q("Risa",-.21,-.93,.67,1.84,.087,.14,"c94a3b")
  for i=-2,2 do q("Puntada",-.21+.35*i,-.93,.74,.054,.33,.06,"f2b975",nil,R(0,0,.22)) end
 end
 local interact,hide,stash
 if style=="Cómoda" then
  plank(0,2.04,2.02,8.4,4.03,3.12,dark,true)
  plank(0,4.14,2.16,8.98,.32,3.62,wood)
  for j=1,3 do
   local q=plank(0,.24+1.21*(j-.5),3.69,7.96,1.07,.28,j==3 and "ae5c39" or "874035")
   if j==3 then q.Name="Cajón" interact=q end
   for _,s in {-1,1} do
    local pull=A.face(b,"Tirador",2.45*s,q.Position.Y-cf.Y,3.91,.18,.22,gold,"Metal")
    if j==3 then pull.Name="Mover" end
   end
  end
  painting(0,9.34,.83,1.11) candle(-3,4.3,2.28)
  for j=1,3 do plank(2.5,4.2+j*.31,2.1,2.04,.29,1.44,j%2==0 and "37616e" or "9c3131",false,R(0,.14*j,0)) end
  stash=cf*C(0,3.82,4.74)
 elseif style=="Armario" then
  plank(0,5.42,2.51,8.04,10.7,4,dark,true)
  for _,s in {-1,1} do
   local leaf=plank(s*1.93,5.38,4.53,3.69,10.02,.3,"71372b") leaf.Name=s==1 and "Derecha" or "Izquierda"
   plank(s*1.93,5.36,4.73,3.08,8.96,.19,"502634")
   for j=1,4 do plank(s*1.93,6.15+j*.46,4.89,2.36,.19,.18,ink) end
   A.face(b,"Pomo",s*.51,4.95,4.95,.2,.26,gold,"Metal")
  end
  plank(0,10.92,2.55,8.88,.51,4.88,wood)
  plank(0,11.36,2.55,8.32,.35,4.48,gold)
  plank(0,.31,2.55,8.52,.52,4.62,wood)
  interact=plank(-1.87,4.49,4.97,.14,.14,.11,gold)
  hide=cf*C(0,3.22,2.8) stash=cf*C(-1.91,5,5.2)
 elseif style=="Cama" then
  local blanket=variation==1 and "8f263e" or "275260"
  plank(0,3.01,4.68,7.6,.58,8.1,wood,true)
  plank(0,3.61,.94,7.7,6.55,.58,dark,true)
  b("Colchón",0,3.71,4.68,7.43,.89,7.92,pale,"Fabric",nil,true)
  b("Manta",0,4.19,5.84,7.47,.36,5.64,blanket,"Fabric")
  for _,side in {-1,1} do
   for _,z in {1.03,8.52} do
    plank(3.62*side,2.44,z,.45,5.02,.45,wood,true)
    b("Remate",3.62*side,5.01,z,.65,.65,.65,gold,"Metal",nil,false,"Ball")
   end
   b("Almohada",side*1.76,4.34,2.26,3.28,.65,1.51,"f6e4c3","Fabric",R(.14,0,side*.04))
   b("Borde",side*3.67,3.89,5.84,.25,1.03,5.7,blanket,"Fabric")
  end
  b("Dobladillo",0,4.4,3.48,7.5,.16,.47,gold,"Fabric")
  painting(0,10.7,.84,.91)
  for _,item in object:GetChildren() do
   if item:IsA("BasePart") and item.Name~="Lienzo" then
    local off=cf:PointToObjectSpace(item.Position)
    if off.Z>.99 and off.Y<6.7 then
     item.CFrame-=cf.ZVector*((off.Z-.94)*.245)
     if item.Size.Z>3.4 then item.Size=V(item.Size.X,item.Size.Y,item.Size.Z*.755) end
    end
   end
  end
  hide=cf*C(0,1.29,4.88)
 elseif style=="Biblioteca" then
  plank(0,5,1.74,10.9,10,2.31,dark,true)
  for j=0,4 do
   plank(0,.39+j*2.36,2.11,11.21,.23,2.67,wood)
   if j<4 then for k=-5,5 do
    local h=rng:NextNumber(1.26,2.1)
    b("Libro",k*.89,.52+j*2.36+h/2,3.02,.78,h,.59,({"bd6037","376763","853250","dab054","354259"})[rng:NextInteger(1,5)],"Fabric")
   end end
  end
 elseif style=="Ventana" then
  plank(0,8.35,.73,9.5,10,.33,dark)
  b("Niebla",0,8.35,.98,8.79,9.32,.17,"417993","Neon")
  A.face(b,"Luna",2.16,11.39,1.13,.88,.13,"eafaff","Neon")
  if id%2==1 then
   b("Sombra",-.86,6.43,1.13,3.64,5.45,.1,ink)
   b("Sombrero",-.86,8.99,1.17,4.92,.36,.1,ink)
   for _,s in {-1,1} do A.face(b,"Ojos",-.85+.64*s,7.63,1.24,.13,.1,"ff4f36","Neon") end
  end
  for k=-1,1 do plank(2.27*k,8.35,1.39,.16,9.61,.22,dark) end
  plank(0,8.35,1.39,9.15,.19,.22,dark)
  plank(0,3.38,1.27,10,.42,1.34,wood)
  for _,s in {-1,1} do for j=1,4 do
   b("Cortina",s*(3.86+j*.45),7.12,1.36+.27*(j%2),.69,12.7,.42,j%2==0 and "701e45" or "451936","Fabric",R(0,0,.044*s))
  end end
  A.light(plank(0,12.94,1.83,12,.28,.2,gold),"7bcaff",18,1.03)
  if id%3~=0 then
   for i=-1,1 do
    local y=8.75+i*2.27
    b("Tabla rota",-.28,y,1.94,8.14,.98,.25,i==0 and "564033" or "704f3d","Wood",R(0,0,(-1)^i*.18))
    for _,s in {-1,1} do A.face(b,"Clavo",s*3-.28,y+s*.54*(-1)^i,2.09,.09,.07,"2c2028") end
   end
  end
 elseif style=="Reloj" then
  plank(0,6,2,4.89,12,2.55,dark,true)
  for _,y in {.6,7.3,12} do plank(0,y,2,5.36,.45,3.05,wood) end
  A.face(b,"Esfera",0,9.58,3.44,2.12,.3,gold)
  A.face(b,"Reloj",0,9.58,3.67,1.84,.2,pale)
  for h=1,12 do plank(1.53*math.sin(h*pi/6),9.58+1.53*math.cos(h*pi/6),3.84,.12,.32,.08,ink,false,R(0,0,-h*pi/6)) end
  plank(0,10.21,3.88,.14,1.36,.12,ink)
  plank(.47,9.52,3.89,.95,.15,.11,ink)
  plank(0,4.78,3.35,.18,4.57,.15,gold)
  A.face(b,"Péndulo",0,2.65,3.45,1,.21,gold,"Metal")
 elseif style=="Barriles" then
  for k=-1,1 do
   for j=1,(k==0 and 2 or 1) do
    local x,y=k*4.22,j*4.95-2.48
    A.disc(b,"Barril",x,y,2.84,1.97,4.94,"794530","WoodPlanks",true)
    for _,s in {-1,1} do A.disc(b,"Hierro",x,y+s*1.65,2.84,2.01,.32,"343244","Metal") end
   end
  end
  candle(-4.22,4.95,2.83)
 else
  painting(0,8,.75,1.38)
  for _,s in {-1,1} do plank(5.39*s,5.14,1.31,.83,.26,1.63,gold) candle(5.39*s,5.27,1.56) end
 end
 object.WorldPivot=cf
 return {model=object,search=interact,hide=hide,loot=stash,cf=cf,id=id,style=style}
end
return dress