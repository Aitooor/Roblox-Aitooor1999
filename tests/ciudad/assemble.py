"""Build a separate Studio copy from the original Ceredy v6 export."""
from pathlib import Path
import hashlib
import sys
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[2] / "src/games/escapa-pueblo-test"
source, output = map(Path, sys.argv[1:])
data = source.read_bytes()
if hashlib.sha256(data).hexdigest() != "e4480080b48ca3dc75c0bb68ff433faf5f9de86129a19174a79da8c4cc4d1801":
    raise ValueError("This adapter targets Aldo's exact v6 export only.")


def module(name, file, children=""):
    text = (root / file).read_text(encoding="utf-8")
    if "]]>" in text:
        raise ValueError(file)
    return (f'<Item class="ModuleScript" referent="RBXCity{name}"><Properties>'
            f'<string name="Name">{name}</string>'
            f'<ProtectedString name="Source"><![CDATA[{text}]]></ProtectedString>'
            f'</Properties>{children}</Item>')


def insert(anchor, extra):
    global data
    key = f'<string name="Name">{anchor}</string>'.encode()
    if data.count(key) != 1:
        raise ValueError(anchor)
    i = data.rindex(b'<Item class="ModuleScript"', 0, data.index(key))
    data = data[:i] + extra.encode() + data[i:]


def extend(marker, code):
    global data
    key = marker.encode()
    if data.count(key) != 1:
        raise ValueError(marker)
    data = data.replace(key, key + b"\n" + code.encode())


base = "server/Modules/Ciudad/"
children = module("Grid", base + "Grid.lua") + module("City", base + "City.lua")
insert("CeredyMatch", module("Ciudad", base + "init.lua", children))
client = module("Ciudad", "client/Ciudad.client.lua").replace('class="ModuleScript"', 'class="LocalScript"', 1)
insert("Interface", client.replace('referent="RBXCityCiudad"', 'referent="RBXCityClient"', 1))
insert("Suspenso",module("Vigia","shared/Vigia.lua"))
insert("Reservation",module("SecondChance","../../framework/capabilities/ReceiptLedger/shared/SecondChance.lua"))
insert("Interface",module("CiudadArcade","client/CiudadArcade.lua"))
def replace_module(name,file):
    global data
    anchor=f'<string name="Name">{name}</string>'.encode()
    assert data.count(anchor)==1
    start=data.rindex(b'<Item class="ModuleScript"',0,data.index(anchor))
    marker=b'<ProtectedString name="Source"><![CDATA['
    i=data.index(marker,start)+len(marker)
    j=data.index(b"]]>"+b"</ProtectedString>",i)
    assert j<data.index(b"</Item>",start)
    data=data[:i]+(root/file).read_bytes()+data[j:]
replace_module("Tienda","server/Modules/Tienda.lua")
replace_module("Suspenso","shared/Suspenso.lua")
extend("join.OnServerEvent:Connect(function(p)", ' if p:GetAttribute("EnCiudad") then return end')
extend("state.Parent=RS", """task.spawn(function()
 require(script.Parent.Modules.Ciudad)(town,function(p)
  local d=players[p]
  if phase~="Plaza" or not d or d.out or d.lock or d.hidden or d.queued then return nil end
  players[p]=nil
  return d
 end,function(p,d)
  if phase=="Plaza" or phase=="Grupo" then players[p]=d
  else
   waiting[p]=d
   p:SetAttribute("EnEspera",true)
  end
  place(p,d)
 end)
end)""")
tree = ET.fromstring(data)
refs = [v.attrib["referent"] for v in tree.iter("Item") if "referent" in v.attrib]
if len(refs) != len(set(refs)):
    raise ValueError("Duplicate referents")
with output.open("xb") as file:
    file.write(data)
print(len(data), hashlib.sha256(data).hexdigest())

