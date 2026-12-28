class VOTLPlayer : PlayerPawn
{
	bool useInReach;
	int finalTicks;

	// Match Use's horizontal reach. Check below eye height for low handles.
	bool FacingUsable(double zOffset)
	{
		FLineTraceData trace;
		LineTrace(angle, 64, 0, TRF_ALLACTORS | TRF_BLOCKUSE, zOffset, 0, 0, trace);
		return trace.HitActor != null && trace.HitActor.bUseSpecial;
	}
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
		Player.WeaponSlot 3, "BrassScatter";
		Player.WeaponSlot 4, "RimeBow";
		Player.WeaponSlot 5, "ForgeMaul";
		Player.WeaponSlot 6, "RiftScepter";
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
		if (player && health > 0 && level.MapName.Left(3) == "CMP")
			useInReach = FacingUsable(0) || FacingUsable(-18);
	}

	override void FireWeapon(State stat)
	{
		if (finalTicks > 0 || FindInventory("VOTLDialogueState") != null)
		{
			return;
		}

		Super.FireWeapon(stat);
	}

	override void FireWeaponAlt(State stat)
	{
		if (finalTicks > 0 || FindInventory("VOTLDialogueState") != null)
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
