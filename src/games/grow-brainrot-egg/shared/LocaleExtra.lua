--!strict
-- Additional 12-language localization entries (en es pt fr de it ru ja ko zh id tr) for LocalePack.

local LocaleEvents = if script then require(script.Parent.LocaleEvents) else require("./LocaleEvents")
local LocaleMastery = if script then require(script.Parent.LocaleMastery) else require("./LocaleMastery")
local LocaleV9 = if script then require(script.Parent.LocaleV9) else require("./LocaleV9")
local LocaleV10 = if script then require(script.Parent.LocaleV10) else require("./LocaleV10")

return [[
fuse|FUSE|FUSIÓN|FUNDIR|FUSION|FUSION|FUSIONE|СЛИЯНИЕ|合成|합성|融合|GABUNG|BİRLEŞTİR
fuse_hint|Collect 3 identical Brainrots to fuse!|¡Reúne 3 Brainrots iguales para fusionar!|Reúna 3 Brainrots iguais para fundir!|Collecte 3 Brainrots identiques pour fusionner !|Sammle 3 gleiche Brainrots zum Fusionieren!|Raccogli 3 Brainrot uguali per fonderli!|Собери 3 одинаковых Brainrot для слияния!|同じBrainrotを3体集めて合成しよう！|같은 Brainrot 3마리를 모아 합성하세요!|收集3只相同的Brainrot即可融合！|Kumpulkan 3 Brainrot sama untuk digabung!|Birleştirmek için 3 aynı Brainrot topla!
quests|DAILY QUESTS|MISIONES DIARIAS|MISSÕES DIÁRIAS|QUÊTES DU JOUR|TAGESQUESTS|MISSIONI GIORNALIERE|ЕЖЕДНЕВНЫЕ ЗАДАНИЯ|デイリークエスト|일일 퀘스트|每日任务|MISI HARIAN|GÜNLÜK GÖREVLER
quest_smash_20|Smash 20 Meteors|Rompe 20 Meteoritos|Quebre 20 Meteoros|Brise 20 Météores|Zerschlage 20 Meteore|Distruggi 20 Meteore|Разбей 20 метеоров|隕石を20個壊そう|운석 20개 부수기|击碎20颗陨石|Hancurkan 20 Meteor|20 Meteor Parçala
quest_hatch_5|Hatch 5 Eggs|Abre 5 Huevos|Choque 5 Ovos|Éclos 5 Œufs|Brüte 5 Eier aus|Schiudi 5 Uova|Выведи 5 яиц|タマゴを5個ふ化|알 5개 부화|孵化5颗蛋|Tetaskan 5 Telur|5 Yumurta Çatlat
quest_boss_10|Hit Boss 10x|Golpea al Jefe 10x|Acerte o Chefe 10x|Frappe le Boss 10x|Triff den Boss 10x|Colpisci il Boss 10x|Ударь Босса 10 раз|ボスを10回攻撃|보스 10회 타격|攻击首领10次|Pukul Bos 10x|Bossa 10x Vur
quest_fuse_1|Fuse 1 Brainrot|Fusiona 1 Brainrot|Funda 1 Brainrot|Fusionne 1 Brainrot|Fusioniere 1 Brainrot|Fondi 1 Brainrot|Слей 1 Brainrot|Brainrotを1回合成|Brainrot 1회 합성|融合1只Brainrot|Gabungkan 1 Brainrot|1 Brainrot Birleştir]] .. "\n" .. LocaleEvents .. "\n" .. LocaleMastery .. "\n" .. LocaleV9 .. "\n" .. LocaleV10
