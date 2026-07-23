class VOTLMeleeEnemy : Actor
{
	Default
	{
		Health 3;
		PainChance 180;
		Speed 8;
		Radius 18;
		Height 48;
		Mass 120;
		PainSound "votl/hit";
		DeathSound "votl/death";
		ActiveSound "votl/hurt";
		Monster;
		Tag "Melee Placeholder";
	}

	States
	{
	Spawn:
		VMLY AB 10 A_Look;
		Loop;
	See:
		VMLY AABBCCDD 3 A_Chase;
		Loop;
	Melee:
		VMLY E 6 A_FaceTarget;
		VMLY F 6 A_CustomMeleeAttack(8);
		Goto See;
	Pain:
		VMLY G 4;
		VMLY G 4 A_Pain;
		Goto See;
	Death:
		VMLY H 6;
		VMLY I 6 A_Scream;
		VMLY J 6 A_NoBlocking;
		VMLY K -1;
		Stop;
	}
}

class VOTLTestProjectile : Actor
{
	Default
	{
		Radius 6;
		Height 8;
		Speed 10;
		Damage 2;
		Projectile;
		RenderStyle "Add";
		Alpha 0.9;
	}

	States
	{
	Spawn:
		VORB AB 4 Bright;
		Loop;
	Death:
		VORB CDE 4 Bright;
		Stop;
	}
}

class VOTLRangedEnemy : Actor
{
	Default
	{
		Health 3;
		PainChance 200;
		Speed 5;
		Radius 18;
		Height 48;
		Mass 100;
		PainSound "votl/hit";
		DeathSound "votl/death";
		ActiveSound "votl/hurt";
		MinMissileChance 80;
		MissileChanceMult 2.0;
		Monster;
		Tag "Ranged Placeholder";
	}

	States
	{
	Spawn:
		VRNG AB 10 A_Look;
		Loop;
	See:
		VRNG AABBCCDD 4 A_Chase;
		Loop;
	Missile:
		VRNG E 8 A_FaceTarget;
		VRNG F 6 Bright A_SpawnProjectile("VOTLTestProjectile", 32);
		VRNG E 8;
		Goto See;
	Pain:
		VRNG G 4;
		VRNG G 4 A_Pain;
		Goto See;
	Death:
		VRNG H 6;
		VRNG I 6 A_Scream;
		VRNG J 6 A_NoBlocking;
		VRNG K -1;
		Stop;
	}
}
