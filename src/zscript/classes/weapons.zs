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
		Tag "Open Hand";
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
		VFST C 4 A_Punch;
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
		Inventory.PickupMessage "You got the test pistol.";
		Inventory.PickupSound "votl/pickup";
		Tag "Test Pistol";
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
		VPIS B 6 Bright A_FirePistol;
		VPIS A 4;
		VPIS B 5 A_ReFire;
		Goto Ready;
	}
}

class VOTLFocus : VOTLHand
{
}
