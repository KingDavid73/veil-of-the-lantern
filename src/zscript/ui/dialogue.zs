class VOTLDialogueState : Inventory
{
	bool bInputArmed;

	Default
	{
		Inventory.Amount 1;
		Inventory.MaxAmount 3;
		+INVENTORY.UNCLEARABLE
		+INVENTORY.UNDROPPABLE
	}

	void HandlePlayerInput(Actor user)
	{
		if (user == null || user.player == null)
		{
			return;
		}

		uint buttons = user.player.cmd.buttons;
		uint dialogButtons = buttons & (BT_ATTACK | BT_ALTATTACK | BT_USE);

		if (dialogButtons == 0)
		{
			bInputArmed = true;
			return;
		}

		user.player.cmd.buttons &= ~(BT_ATTACK | BT_ALTATTACK | BT_USE);
		if (!bInputArmed)
		{
			return;
		}
		bInputArmed = false;

		if (Amount == 1)
		{
			if (dialogButtons & BT_ATTACK)
			{
				Amount = 2;
			}
			else if (dialogButtons & BT_ALTATTACK)
			{
				Amount = 3;
			}
			else
			{
				user.TakeInventory("VOTLDialogueState", 999, true);
			}
			return;
		}

		user.TakeInventory("VOTLDialogueState", 999, true);
	}
}
