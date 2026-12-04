# Plug, Snap, Done: A Self-Adjusting Mac Desk Setup

Use **BetterDisplay** to put your screens back where they belong and **Rectangle Pro** to put your windows back where you left them.

| Tool | What it restores |
|---|---|
| BetterDisplay | Monitor positions and main display |
| Rectangle Pro | App window positions and sizes |

## Requirements

- A Mac laptop (MacBook) with at least one external monitor
- **macOS 13.5 or later**, to run both apps
  - BetterDisplay 5 needs macOS 26.3 or later. On macOS 13.5 up to that, use BetterDisplay 4.
  - Rectangle Pro needs macOS 13.5 or later.
- **BetterDisplay Pro** (Layout Protection is a paid feature; a 14-day trial is available)
- **Rectangle Pro** (paid, with a 10-day trial)

Requirements and pricing can change, so check each developer's site before buying.

Download only from the official sites: [betterdisplay.pro](https://betterdisplay.pro) and [rectangleapp.com/pro](https://rectangleapp.com/pro).

### Which setup is this?

The main steps are for a **docked laptop with the lid closed and two or more external monitors**. Closed-lid use generally needs power, an external keyboard and a mouse or trackpad.

- **Lid open at your desk?** Add the built-in display as a group member in step 1.2, and give it its own position rule.
- **Only one external monitor, lid closed?** There is nothing to arrange, so skip to Part 2.

## Part 1: Lock in your screen arrangement (BetterDisplay)

Connect all your monitors and keep BetterDisplay running.

### 1.1 Create a group

Go to **Settings > Groups > Overview > Create New Display Group…** and name it `Desk-Layout`.

### 1.2 Choose its members

1. Turn **off** *Treat all currently connected displays as group members*.
2. Under **Member displays**, turn on each monitor that belongs to your desk.

### 1.3 Check activation

1. Click **Configure Activation Rules…** and choose **All configured group member displays are connected**.
2. If a screen outside the group may also be connected, turn **off** *Only group members can be present*.
3. Confirm the page says **Display group is currently active**.

![Group settings with two member displays selected and the group active](images/1-group.png)

*Monitor names are blacked out. This was captured before the main display was chosen, so **Protect main display status** still reads Unspecified. You'll set it in step 1.4.*

### 1.4 Protect the layout

1. Turn on **Enable layout protection**.
2. Choose **Add New Protection…** and pick a monitor to position. For example, call your monitors **A** (reference) and **B**, and pick B.
3. Set **Arrange B next to** to A.
4. Set **Position of B** to match your physical desk, such as *Right of A*.
5. Optional: turn on **Adjust anchor point offsets** to line up screens of different heights.
6. With three or more monitors, add a rule for each additional one.
7. Go back, and set **Protect main display status** to your preferred main monitor.
8. Click **Apply All Protections**.

![Position rule placing one monitor to the right of another](images/2-position-rule.png)

### 1.5 Make it automatic

Go to **Settings > Groups > Overview > Advanced…** and turn on:

- **Apply Automatically**
- **Apply all layout protections on startup** (optional)

![Advanced dialog with Apply Automatically turned on](images/3-apply-automatically.png)

> **Tip:** Leave BetterDisplay's option to automatically disconnect the built-in display turned off if the built-in display is a member of your group.

## Part 2: Restore your windows (Rectangle Pro)

### 2.1 Install

1. Open Rectangle Pro.
2. Allow it under **System Settings > Privacy & Security > Accessibility**.
3. If you also run the free Rectangle app, quit it to avoid shortcut clashes.

### 2.2 Save your desk layout

1. With all monitors connected, arrange your windows.
2. Open **Rectangle Pro Settings > Layouts**.
3. Click **+** and create a layout from **all displays**. Name it `Desk`.
4. Check that windows from **every monitor** appear in the list. A negative `x` value usually means a window is on a screen to the left of the main display.

### 2.3 Set the trigger

Open the **⋯** menu beside your layout:

| Option | Setting |
|---|---|
| **Display is connected** | On, then select one of your external monitors |
| **Launch closed/minimized apps** | On if you want missing or minimized apps brought back; off if you only want open windows moved |
| **Hide apps not in this layout** | Off to start with |

Click **Done**.

![Rectangle Pro layout list and its options menu](images/4-rectangle-layout.png)

*Your apps and window positions will differ. The blacked-out menu is where you select the monitor.*

## Part 3: Test it

1. Drag a few windows out of place and click **▶** beside your layout. They should snap back.
2. Unplug your monitors and open the laptop lid.
3. Wait a few seconds, then plug everything back in and close the lid.
4. Check that your screens, main display and windows have all returned.

## Optional: A laptop-only window layout

A single screen needs no BetterDisplay arrangement, but Rectangle Pro can still organize your windows.

1. Unplug your monitors and arrange windows on the laptop screen.
2. Create a new layout and name it `Laptop`.
3. In its **⋯** menu, turn on **Display is disconnected** and select the same monitor you used in step 2.3.
4. Unplug and reconnect to test both layouts.

## Troubleshooting

| Problem | Try this |
|---|---|
| Group is inactive at your desk | Check that every member is connected and review the activation rules |
| Screens are in the wrong places | Click **Apply All Protections** |
| A window is missing from the layout | Recreate the layout from **all displays** |
| **▶** works, but reconnecting doesn't | The screens may still be settling; click **▶** again |
| Windows have slightly wrong sizes | Uncheck **Save as presets where possible instead of absolute dimensions**, then save the layout again |
| A window in another Space doesn't move | Bring it into the visible Space; Rectangle Pro may not reach hidden Spaces |
| A window is off-screen | Select the app, then try **Window > Fill** or **Center** in the menu bar (available options vary) |

**Changed your desk?** Update your BetterDisplay rules and save your Rectangle Pro layout again.


## Bonus
Sometimes our layouts don't always end up the right way when moving our laptops around and it helps to have a backup. This ![Tutorial](./BONUS.md) here explains how to setup an executable which allows us the fire our layouts directly from bash. 
