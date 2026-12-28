class VOTLAmmo : Ammo
{
	Default
	{
		Inventory.Amount 10;
		Inventory.MaxAmount 120;
		Ammo.BackpackAmount 10;
		Ammo.BackpackMaxAmount 240;
		Inventory.Icon "VAMOA0";
		Inventory.PickupSound "votl/pickup";
		Tag "focus rounds";
	}
}

class VOTLHand : Weapon
{
	Default
	{
		Weapon.SelectionOrder 1000;
		Weapon.Kickback 30;
		Weapon.SlotNumber 1;
		Weapon.BobSpeed 0;
		Weapon.BobRangeX 0;
		Weapon.BobRangeY 0;
		Weapon.WeaponScaleX 1.0;
		Weapon.WeaponScaleY 1.0;
		AttackSound "votl/punch";
		Inventory.PickupMessage "$PICKUP_VOTL_FOCUS";
		Inventory.PickupSound "votl/pickup";
		Tag "Warden's Gauntlet";
		+WEAPON.WIMPY_WEAPON
		+WEAPON.MELEEWEAPON
	}

	States
	{
	Ready:
		VFST A 1 A_WeaponReady;
		Loop;
	Deselect:
		VFST A 1 A_Lower;
		Loop;
	Select:
		VFST A 1 A_Raise;
		Loop;
	Fire:
		VFST B 4;
		VFST C 0 A_StartSound("votl/punch", CHAN_WEAPON);
		VFST C 4
		{
			if (level.MapName.Left(3) == "CMP")
				A_CustomPunch(15, true, CPF_NOTURN, "BulletPuff", 80, 0, 0, "ArmorBonus", "votl/hit");
			else A_Punch();
		}
		VFST B 5 A_ReFire;
		Goto Ready;
	}
}

class VOTLPistol : Weapon
{
	Default
	{
		Weapon.SelectionOrder 900;
		Weapon.Kickback 70;
		Weapon.SlotNumber 2;
		Weapon.AmmoType "VOTLAmmo";
		Weapon.AmmoUse 1;
		Weapon.AmmoGive 10;
		Weapon.BobSpeed 0;
		Weapon.BobRangeX 0;
		Weapon.BobRangeY 0;
		Weapon.WeaponScaleX 1.0;
		Weapon.WeaponScaleY 1.0;
		AttackSound "votl/pistol";
		Inventory.PickupMessage "Rune caster attuned.";
		Inventory.PickupSound "votl/pickup";
		Tag "Rune Caster";
	}

	States
	{
	Spawn:
		VPGN A -1;
		Stop;
	Ready:
		VPIS A 1 A_WeaponReady;
		Loop;
	Deselect:
		VPIS A 1 A_Lower;
		Loop;
	Select:
		VPIS A 1 A_Raise;
		Loop;
	Fire:
		VPIS A 4;
		VPIS B 6 Bright
		{
			if (level.MapName.Left(3) == "CMP")
				A_FireBullets(0, 0, 1, 15, "BulletPuff", FBF_USEAMMO | FBF_NORANDOM);
			else A_FirePistol();
		}
		VPIS A 4;
		VPIS A 5 A_ReFire;
		Goto Ready;
	}
}

class VOTLFocus : VOTLHand
{
}

class ForgeMaul : VOTLHand
{
    Default
    {
        Weapon.SlotNumber 5;
        Weapon.SelectionOrder 950;
        -WEAPON.WIMPY_WEAPON
        Inventory.PickupMessage "Forge maul | heavy melee";
        Tag "Forge Maul";
    }
    States
    {
    Spawn: VHMP A -1 Bright; Stop;
    Ready: VHMM A 1 A_WeaponReady; Loop;
    Select: VHMM A 1 A_Raise; Loop;
    Deselect: VHMM A 1 A_Lower; Loop;
    Fire:
        VHMM B 8 A_StartSound("votl/punch",CHAN_WEAPON);
        VHMM C 7 Bright A_CustomPunch(52,true,CPF_NOTURN,"BulletPuff",104,0,0,"ArmorBonus","watch/lock");
        VHMM A 11;
        VHMM A 2 A_ReFire;
        Goto Ready;
    }
}

class AmethystBolt : Actor
{
    Default { Projectile; Speed 26; Radius 6; Height 6; Damage 0; }
    States
    {
    Spawn: VSPH A 1 Bright; Loop;
    Death:
        VSPH A 1 Bright
        {
            scale=(2,2);
            A_StartSound("port/low",CHAN_BODY);
            A_Explode(88,144,0);
        }
        VSPH A 2 Bright { scale=(4,4); }
        VORB CDE 3 Bright;
        Stop;
    }
}

class RiftScepter : Weapon
{
    Default
    {
        Weapon.SlotNumber 6;
        Weapon.SelectionOrder 875;
        Weapon.AmmoType "VOTLAmmo";
        Weapon.AmmoGive 12;
        Weapon.AmmoUse 4;
        Weapon.BobRangeX 0;
        Weapon.BobRangeY 0;
        Inventory.PickupSound "votl/pickup";
        Inventory.PickupMessage "Rift scepter | 4 charges per shot";
        Tag "Rift Scepter";
    }
    States
    {
    Spawn: VSCP A -1 Bright; Stop;
    Ready: VSCR A 1 A_WeaponReady; Loop;
    Select: VSCR A 1 A_Raise; Loop;
    Deselect: VSCR A 1 A_Lower; Loop;
    Fire:
        VSCR B 5 Bright A_StartSound("port/high",CHAN_WEAPON);
        VSCR B 6 Bright A_FireProjectile("AmethystBolt");
        VSCR A 19;
        VSCR A 2 A_ReFire;
        Goto Ready;
    }
}

class BrassScatter : Weapon
{
    Default
    {
        Weapon.SlotNumber 3;
        Weapon.SelectionOrder 850;
        Weapon.AmmoType "VOTLAmmo";
        Weapon.AmmoGive 6;
        Weapon.AmmoUse 3;
        Weapon.BobRangeX 0;
        Weapon.BobRangeY 0;
        AttackSound "votl/pistol";
        Inventory.PickupSound "votl/pickup";
        Inventory.PickupMessage "Brass scattergun | 3 charges";
        Tag "Brass Scattergun";
    }
    States
    {
    Spawn: VSGP A -1 Bright; Stop;
    Ready: VSGN A 1 A_WeaponReady; Loop;
    Select: VSGN A 1 A_Raise; Loop;
    Deselect: VSGN A 1 A_Lower; Loop;
    Fire:
        VSGN B 5 Bright A_FireBullets(9,5,9,8,"BulletPuff",FBF_USEAMMO|FBF_NORANDOM,512);
        VSGN B 4;
        VSGN A 15 A_StartSound("watch/lock",CHAN_WEAPON);
        VSGN A 4 A_ReFire;
        Goto Ready;
    }
}

class RimeBow : Weapon
{
    Default
    {
        Weapon.SlotNumber 4;
        Weapon.SelectionOrder 860;
        Weapon.AmmoType "VOTLAmmo";
        Weapon.AmmoGive 4;
        Weapon.AmmoUse 2;
        Weapon.BobRangeX 0;
        Weapon.BobRangeY 0;
        AttackSound "watch/string";
        Inventory.PickupSound "votl/pickup";
        Inventory.PickupMessage "Rime crossbow | 2 charges";
        Tag "Rime Crossbow";
    }
    States
    {
    Spawn: VXBP A -1 Bright; Stop;
    Ready: VXBW A 1 A_WeaponReady; Loop;
    Select: VXBW A 1 A_Raise; Loop;
    Deselect: VXBW A 1 A_Lower; Loop;
    Fire:
        VXBW B 5 Bright A_FireBullets(0,0,1,38,"BulletPuff",FBF_USEAMMO|FBF_NORANDOM);
        VXBW A 24 A_StartSound("port/high",CHAN_BODY);
        VXBW A 3 A_ReFire;
        Goto Ready;
    }
}
