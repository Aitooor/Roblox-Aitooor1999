--!strict
-- Types for abstract character attributes and derived combat/vital stats.

export type StatKey = "STR" | "AGI" | "VIT" | "INT" | "DEX" | "LUK"

export type Bonus = {
    Stat: string,
    Amount: number,
}

export type Sheet = {
    Base: number,
    Job: number,
    Points: number,
    Attr: { number },
    Weapon: string?,
}

export type PassiveMod = {
    StatBonuses: { [string]: number }?,
    Hp: number?,
    Sp: number?,
    Def: number?,
    Atk: number?,
    Crit: number?,
    CritCap: number?,
    Delay: number?,
    DelayFloor: number?,
    Fire: number?,
    SpRegen: number?,
    HpRegen: number?,
    RestSp: number?,
}

export type Derived = {
    STR: number,
    AGI: number,
    VIT: number,
    INT: number,
    DEX: number,
    LUK: number,
    ATK: number,
    MATK: number,
    DEF: number,
    hp: number,
    sp: number,
    weapon: string,
    range: number,
    delay: number,
    crit: number,
    fire: number?,
    regen: number,
    hpRegen: number,
    restSP: number,
    restHP: number,
}

return {}
