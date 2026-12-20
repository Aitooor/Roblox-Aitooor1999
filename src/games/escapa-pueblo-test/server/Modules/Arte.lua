local A={}
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local function col(c) return typeof(c)=="Color3" and c or Color3.fromHex(c) end
local function model(parent,name)
 local m=Instance.new("Model") m.Name=name m.Parent=parent return m
end
-- Las fachadas y figuras miran hacia +Z local.
local function kit(parent,origin,scale)
 local s=scale or 1
 return function(n,x,y,z,w,h,d,color,mat,rot,solid,shape)
  local p=Instance.new("Part")
  p.Name=n p.Anchored=true p.CanCollide=solid==true p.CanTouch=false p.CanQuery=p.CanCollide
  p.Size=V(w,h,d)*s p.Color=col(color) p.Material=Enum.Material[mat or "SmoothPlastic"]
  if shape then p.Shape=Enum.PartType[shape] end
  p.TopSurface=Enum.SurfaceType.Smooth p.BottomSurface=Enum.SurfaceType.Smooth
  p.CFrame=origin*C(x*s,y*s,z*s)*(rot or C()) p.Parent=parent return p
 end
end
local function light(p,c,range,b)
 local l=Instance.new("PointLight") l.Range=range l.Color=col(c) l.Brightness=b l.Parent=p return l
end
local function sign(p,txt,color,size)
 local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Back g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
 g.PixelsPerStud=32 g.LightInfluence=0.12 g.Parent=p
 local t=Instance.new("TextLabel") t.Text=txt t.TextColor3=col(color or "fff1bc")
 t.Size=UDim2.fromScale(.95,.92) t.Position=UDim2.fromScale(.025,.04)
 t.TextScaled=true t.Font=Enum.Font.GothamBlack t.BackgroundTransparency=1 t.Parent=g
 return t
end
local function disc(b,n,x,y,z,r,h,c,mat,solid)
 return b(n,x,y,z,h,r*2,r*2,c,mat,R(0,0,pi/2),solid,"Cylinder")
end
local function face(b,n,x,y,z,r,h,c,mat)
 return b(n,x,y,z,h,r*2,r*2,c,mat,R(0,pi/2,0),false,"Cylinder")
end
local ink="20182a"
local gold="ffbc36"
function A.figura(parent,origin,s,red,variant)
 local m=model(parent,red and "El Señor Rojo" or "Espantapájaros")
 local b=kit(m,origin,s)
 local coat=red and "ce1025" or (variant==2 and "43305a" or variant==3 and "245453" or "763d2c")
 local hat=red and "bf1021" or "382033"
 local skin=red and "c2ccdb" or "db893d"
 local cloth=red and "SmoothPlastic" or "Fabric"
 for _,i in {-1,1} do
  b("Pantalón",.51*i,red and 1.08 or 1.52,0,.98,red and 1.88 or 1.1,.98,red and "eb1824" or "312338",cloth)
  if not red then b("Canilla",.51*i,.63,0,.91,.94,.94,"37223b",cloth) end
  b("Bota",.51*i,.17,.12,1,.34,1.24,ink)
  if red then b("Manga",1.52*i,2.92,0,.97,2.02,1,coat,cloth,R(0,0,i*.06))
  else
   b("Manga",1.52*i,3.43,0,1.01,1.12,1.07,coat,cloth)
   b("Antebrazo",1.54*i,2.48,0,.96,1.1,.99,coat,cloth)
  end
  b("Puño",1.57*i,2.05,0,.99,.16,1.02,red and "801627" or ink)
  b("Mano",1.57*i,1.83,0,.87,.38,.87,skin,cloth)
  if not red then
   for j=-1,1 do b("Paja",1.57*i+.21*j,1.4,0,.1,.71,.12,"f4bb64","Wood",R(0,0,.17*j)) end
  end
 end
 b("Traje",0,3,0,2,2,1,coat,cloth)
 b("Cinturón",0,2.08,0,2.03,.12,1.03,red and "831329" or ink)
 b("Camisa",0,3.52,.51,.7,.96,.045,red and "fff6e0" or "bd2432",cloth)
 for _,i in {-1,1} do
  b("Solapa",.37*i,3.32,.56,.31,1.32,.08,red and "94162b" or "522536",cloth,R(0,0,-.41*i))
  b("Ribete",.48*i,3.31,.61,.053,1.41,.06,ink,nil,R(0,0,-.41*i))
 end
 if red then
  b("Corbata",0,3.46,.61,.17,.91,.08,"9e1125")
  b("Nudo",0,3.85,.63,.22,.22,.08,"7e0f1c",nil,R(0,0,.785))
  b("Pañuelo",.78,3.49,.58,.37,.13,.08,"fff1cb")
  for j=1,2 do face(b,"Botón",0,2.14+j*.21,.53,.06,.08,gold,"Metal") end
 else
  b("Parche",-.64,2.69,.53,.47,.45,.04,"a3a24f","Fabric",R(0,0,-.21))
  for j=1,4 do b("Cuadros",0,3+j*.21,.55,.71,.05,.03,ink) end
 end
 disc(b,"Cuello",0,4.04,0,.42,.22,skin,cloth)
 if red then disc(b,"Cabeza",0,4.75,0,.84,1.32,skin) else b("Saco",0,4.76,0,1.72,1.45,1.36,skin,"Fabric") end
 for _,i in {-1,1} do
  local x=.37*i
  face(b,"Ojo",x,4.93,.79,red and .327 or .20,.113,ink)
  if red then
   face(b,"Cristal",x,4.93,.862,.276,.054,"ffcf50","Neon")
   b("Reflejo",x,4.93,.894,.046,.47,.02,"fffadc","Neon",R(0,0,.4))
   b("Patilla",.72*i,4.95,.4,.045,.052,.82,ink)
  else
   face(b,"Ascua",x,4.93,.858,.06,.02,"ff651c","Neon")
   for k=-2,2 do b("Costura",x+.095*k,5.11-.022*k*k,.8,.03,.19,.04,ink,nil,R(0,0,-k*.49)) end
  end
 end
 if red then
  b("Puente",0,4.95,.84,.17,.055,.05,ink)
  face(b,"Boca",0,4.37,.85,.085,.045,ink)
 else
  for j=-6,6 do
   local y=4.28+.006*j*j
   b("Sonrisa",j*.115,y,.703,.156,.055,.04,ink,nil,R(0,0,.093*j))
   b("Hilo",j*.115,y,.732,.031,.17,.034,"371d28",nil,R(0,0,.35*(-1)^j))
  end
 end
 disc(b,"Ala",0,5.42,0,red and 1.29 or 1.54,.12,hat,cloth)
 disc(b,"Sombrero",0,5.79,0,.92,.72,hat,cloth)
 disc(b,"Cinta",0,5.58,0,.934,.18,ink)
 if not red then b("Remiendo",.29,5.87,.9,.34,.33,.025,"94a755","Fabric",R(0,0,.18)) end
 m.WorldPivot=origin
 return m
end
A.kit=kit A.model=model A.disc=disc A.sign=sign A.light=light A.face=face
return A