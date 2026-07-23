class VOTLPlayer : PlayerPawn
{
	Default
	{
		Speed 1.0;
		Health 100;
		Radius 16;
		Height 56;
		Mass 100;
		PainChance 255;
		PainSound "votl/hurt";
		DeathSound "votl/death";
		Player.DisplayName "Wayfarer";
		Player.StartItem "VOTLHand";
		Player.WeaponSlot 1, "VOTLHand";
		Player.WeaponSlot 2, "VOTLPistol";
		Player.ColorRange 112, 127;
	}

	override void Tick()
	{
		let dialog = VOTLDialogueState(FindInventory("VOTLDialogueState"));
		if (dialog != null)
		{
			dialog.HandlePlayerInput(self);
		}

		Super.Tick();
	}

	override void FireWeapon(State stat)
	{
		if (FindInventory("VOTLDialogueState") != null)
		{
			return;
		}

		Super.FireWeapon(stat);
	}

	override void FireWeaponAlt(State stat)
	{
		if (FindInventory("VOTLDialogueState") != null)
		{
			return;
		}

		Super.FireWeaponAlt(stat);
	}

	States
	{
	Spawn:
		TNT1 A -1;
		Loop;
	See:
		TNT1 A -1;
		Loop;
	Pain:
		TNT1 A 4;
		Goto Spawn;
	Death:
		TNT1 A -1;
		Stop;
	}
}
