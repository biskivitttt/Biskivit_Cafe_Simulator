# Biskivit Cafe Simulator

A lightweight 3D cafe-management prototype made with **Godot 4.8**.

## Current prototype
- First-person camera at player eye height
- Touch-screen look control: drag on the right side of the screen
- Touch movement buttons and an interaction button
- 3D cafe interior with counter, tables, chairs and windows
- Detailed espresso-machine prop with warm accent light
- Customer service loop: prepare coffee at the espresso machine, find a waiting customer and deliver the order
- Three waiting 3D customer characters with order bubbles; customers return to the queue after service
- Cash balance and rotating order names; each delivered order earns 25 TL
- Street, sidewalk, buildings, trees, parked cars and walking pedestrians

## Open the project
1. Download this repository as a ZIP from GitHub.
2. Extract it on a device with Godot 4.8.
3. In Godot, choose **Import** and select the extracted `project.godot`.
4. Open the project and press **Run**.

## Controls
- Desktop: WASD to move, mouse to look, E to interact, Escape to release the mouse.
- Android: on-screen direction buttons to move, drag the right side of the screen to look, and tap ETKİLEŞ to prepare coffee or serve a nearby waiting customer.

## Performance and status
The prototype uses primitive 3D meshes and the Compatibility renderer to stay relatively light on mobile hardware. This is an early prototype, not a finished Steam-scale game. The latest changes have been committed to GitHub but still need to be opened and tested in Godot on the target tablet.
