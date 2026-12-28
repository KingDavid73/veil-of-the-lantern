class CinderHound : VOTLMeleeEnemy
{
    Default
    { Scale 0.23;
        Health 28;
        Radius 20;
        Height 38;
        Speed 13;
        PainChance 80;
        Tag "Cinder Hound";
    }
    States
    {
    Spawn: HUSK A 6 A_Look; Loop;
    See: HUSK ABAC 3 A_Chase; Loop;
    Melee:
        HUSK D 8 A_FaceTarget;
        HUSK E 6 A_CustomMeleeAttack(6,"votl/hit");
        HUSK B 9;
        Goto See;
    Pain: HUSK F 4 A_Pain; Goto See;
    Death:
        HUSK F 3 A_Scream;
        HUSK G 3 A_NoBlocking;
        HUSK HI 3;
        HUSK J -1;
        Stop;
    }
}

class PyreShot : ThornShot
{
    Default { Speed 15; }
    States
    {
    Spawn: VAMB A 2 Bright; Loop;
    Death: VAMB A 3 Bright; Stop;
    }
}

class PyreAcolyte : VOTLRangedEnemy
{
    Default
    { Scale 0.37;
        Health 56;
        Height 76;
        Speed 6;
        PainChance 90;
        Tag "Pyre Acolyte";
    }
    States
    {
    Spawn: PYRE A 6 A_Look; Loop;
    See: PYRE ABAC 4 A_Chase; Loop;
    Missile:
        PYRE D 22 Bright A_FaceTarget;
        PYRE E 6 Bright A_SpawnProjectile("PyreShot",48,0,-10);
        PYRE E 6 Bright A_SpawnProjectile("PyreShot",48);
        PYRE E 6 Bright A_SpawnProjectile("PyreShot",48,0,10);
        PYRE A 30;
        Goto See;
    Pain: PYRE F 5 A_Pain; Goto See;
    Death:
        PYRE F 3 A_Scream;
        PYRE G 3 A_NoBlocking;
        PYRE HI 5;
        PYRE J -1;
        Stop;
    }
}

class BladeMantle : VOTLMeleeEnemy
{
    Default
    { Scale 0.39;
        Health 96;
        Speed 9;
        Mass 350;
        Height 82;
        Radius 24;
        PainChance 28;
        Tag "Blade Mantle";
    }
    States
    {
    Spawn: MANT A 6 A_Look; Loop;
    See: MANT ABAC 4 A_Chase; Loop;
    Melee:
        MANT D 14 Bright A_FaceTarget;
        MANT E 6 A_CustomMeleeAttack(10,"votl/hit");
        MANT D 6 A_FaceTarget;
        MANT E 6 A_CustomMeleeAttack(10,"votl/hit");
        MANT A 20;
        Goto See;
    Pain: MANT F 4 A_Pain; Goto See;
    Death:
        MANT F 3 A_Scream;
        MANT G 4 A_NoBlocking;
        MANT HI 5;
        MANT J -1;
        Stop;
    }
}
