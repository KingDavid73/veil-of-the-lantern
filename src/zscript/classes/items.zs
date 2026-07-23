class VOTLHubKey : Key
{
	Default
	{
		Radius 10;
		Height 14;
		Inventory.PickupMessage "$PICKUP_VOTL_HUBKEY";
		Inventory.PickupSound "votl/pickup";
		Inventory.Icon "VKEYA0";
		Scale 0.38;
		+NOTDMATCH
	}

	States
	{
	Spawn:
		VKEY A 8 Bright;
		Loop;
	}
}

class VOTLGateSignal : Key
{
	Default
	{
		Inventory.PickupMessage "$PICKUP_VOTL_GATESIGNAL";
		Inventory.PickupSound "votl/pickup";
		Inventory.Icon "VBTNA0";
		+INVENTORY.UNCLEARABLE
	}
}

class VOTLHubDoorSignal : Key
{
	Default
	{
		Inventory.PickupMessage "The hub's southern door stirs.";
		Inventory.PickupSound "votl/pickup";
		Inventory.Icon "VBTNB0";
		+INVENTORY.UNCLEARABLE
	}
}

class VOTLPortal : Actor
{
	Default
	{
		Health 1000000;
		Radius 48;
		Height 128;
		+NOGRAVITY
		+SHOOTABLE
		+NOBLOOD
	}

	virtual int GetTargetMap()
	{
		return 1;
	}

	virtual int GetTargetPosition()
	{
		return 0;
	}

	virtual class<Inventory> GetRequiredItem()
	{
		return null;
	}

	virtual String GetLockedMessage()
	{
		return "";
	}

	virtual String GetUnlockedMessage()
	{
		return "";
	}

	override bool Used(Actor user)
	{
		if (user == null || user.player == null)
		{
			return false;
		}

		class<Inventory> requiredItem = GetRequiredItem();
		if (requiredItem != null && user.FindInventory(requiredItem) == null)
		{
			Console.MidPrint(null, StringTable.Localize(GetLockedMessage()));
			return true;
		}

		String unlockedMessage = GetUnlockedMessage();
		if (unlockedMessage.Length() > 0)
		{
			Console.MidPrint(null, StringTable.Localize(unlockedMessage));
		}

		Level.ChangeLevel(String.Format("MAP%02d", GetTargetMap()), GetTargetPosition(), CHANGELEVEL_KEEPFACING | CHANGELEVEL_NOINTERMISSION);
		return true;
	}

	States
	{
	Spawn:
		TNT1 A -1;
		Loop;
	}
}

class VOTLPortalA : VOTLPortal
{
	override int GetTargetMap()
	{
		return 2;
	}

	override String GetUnlockedMessage()
	{
		return "The blue portal pulls you onward.";
	}
}

class VOTLHubNPC : Actor
{
	Default
	{
		Health 1000000;
		Radius 18;
		Height 56;
		+SOLID
		+USESPECIAL
	}

	override bool Used(Actor user)
	{
		if (user == null || user.player == null)
		{
			return false;
		}

		A_StartSound("votl/button", CHAN_BODY);
		user.SetInventory("VOTLDialogueState", 1);
		return true;
	}

	States
	{
	Spawn:
		VNPC A -1;
		Stop;
	}
}

class VOTLPortalB : VOTLPortal
{
	override int GetTargetMap()
	{
		return 3;
	}

	override class<Inventory> GetRequiredItem()
	{
		return "VOTLHubKey";
	}

	override String GetLockedMessage()
	{
		return "$TXT_NEED_VOTL_HUBKEY";
	}

	override String GetUnlockedMessage()
	{
		return "The hub key wakes the violet portal.";
	}
}

class VOTLPortalC : VOTLPortal
{
	override int GetTargetMap()
	{
		return 4;
	}

	override class<Inventory> GetRequiredItem()
	{
		return "VOTLGateSignal";
	}

	override String GetLockedMessage()
	{
		return "$TXT_NEED_VOTL_GATESIGNAL";
	}

	override String GetUnlockedMessage()
	{
		return "The third gate opens.";
	}
}

class VOTLReturnPortal2 : VOTLPortal
{
	override int GetTargetPosition()
	{
		return 2;
	}

	override String GetUnlockedMessage()
	{
		return "You return to the hub.";
	}
}

class VOTLReturnPortal3 : VOTLPortal
{
	override int GetTargetPosition()
	{
		return 3;
	}

	override String GetUnlockedMessage()
	{
		return "You return to the hub.";
	}
}

class VOTLReturnPortal4 : VOTLPortal
{
	override int GetTargetPosition()
	{
		return 4;
	}

	override String GetUnlockedMessage()
	{
		return "You return to the hub.";
	}
}

class VOTLGateButton : Actor
{
	bool bActivated;

	Default
	{
		Health 1000000;
		Radius 24;
		Height 96;
		+NOGRAVITY
		+SHOOTABLE
		+NOBLOOD
	}

	override bool Used(Actor user)
	{
		if (user == null || user.player == null)
		{
			return false;
		}

		if (user.FindInventory("VOTLGateSignal") == null)
		{
			A_StartSound("votl/button", CHAN_BODY);
			user.GiveInventoryType("VOTLGateSignal");
			bActivated = true;
			SetStateLabel("Active");
			Console.MidPrint(null, "You hear a third portal unlock in the hub.");
		}
		else
		{
			A_StartSound("votl/button", CHAN_BODY);
			bActivated = true;
			SetStateLabel("Active");
			Console.MidPrint(null, "The mechanism is already active.");
		}

		return true;
	}

	States
	{
	Spawn:
		TNT1 A -1;
		Stop;
	Active:
		TNT1 A -1;
		Stop;
	}
}

class VOTLHubDoorButton : VOTLGateButton
{
	override bool Used(Actor user)
	{
		if (user == null || user.player == null)
		{
			return false;
		}

		if (user.FindInventory("VOTLHubDoorSignal") == null)
		{
			A_StartSound("votl/button", CHAN_BODY);
			user.GiveInventoryType("VOTLHubDoorSignal");
			bActivated = true;
			SetStateLabel("Active");
			Console.MidPrint(null, "A heavy door opens somewhere in the hub.");
		}
		else
		{
			A_StartSound("votl/button", CHAN_BODY);
			bActivated = true;
			SetStateLabel("Active");
			Console.MidPrint(null, "The hub door mechanism is already active.");
		}

		return true;
	}
}

class VOTLHubDoor : Actor
{
	bool bOpened;

	Default
	{
		+NOGRAVITY
	}

	override void Tick()
	{
		Super.Tick();

		if (!bOpened && ShouldOpen())
		{
			bOpened = true;
			A_StartSound("votl/door", CHAN_BODY);
			Level.ExecuteSpecial(11, self, null, false, 700, 16, 0, 0, 0);
			Console.MidPrint(null, "The southern hub door rises.");
		}
	}

	bool ShouldOpen()
	{
		for (int i = 0; i < MAXPLAYERS; i++)
		{
			if (playeringame[i] && players[i].mo != null && players[i].mo.FindInventory("VOTLHubDoorSignal") != null)
			{
				return true;
			}
		}

		return false;
	}

	States
	{
	Spawn:
		TNT1 A -1;
		Loop;
	}
}

class VOTLEndSwitch : VOTLGateButton
{
	override bool Used(Actor user)
	{
		if (user == null || user.player == null)
		{
			return false;
		}

		Console.MidPrint(null, "The playground test ends.");
		A_StartSound("votl/button", CHAN_BODY);
		Level.ExitLevel(0, false);
		return true;
	}
}

class VOTLSecretSwitch : VOTLGateButton
{
	bool bUsed;

	override bool Used(Actor user)
	{
		if (user == null || user.player == null)
		{
			return false;
		}

		if (!bUsed)
		{
			bUsed = true;
			A_StartSound("votl/button", CHAN_BODY);
			A_StartSound("votl/door", CHAN_BODY);
			Level.ExecuteSpecial(11, self, null, false, 701, 16, 0, 0, 0);
			Console.MidPrint(null, "A hidden wall opens.");
		}
		else
		{
			Console.MidPrint(null, "The hidden wall is already open.");
		}

		return true;
	}
}

class VOTLSecretZone : Actor
{
	bool bFound;

	Default
	{
		Radius 48;
		Height 96;
		+NOGRAVITY
		+SPECIAL
	}

	override void Touch(Actor toucher)
	{
		if (!bFound && toucher != null && toucher.player != null)
		{
			bFound = true;
			toucher.GiveSecret(true, true);
			Destroy();
		}
	}

	States
	{
	Spawn:
		TNT1 A -1;
		Loop;
	}
}
