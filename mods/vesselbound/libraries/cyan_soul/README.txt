CYAN SOUL — VESSELBOUND VERSION

This is the cyan SOUL library used in Vesselbound, modified from the original cyan SOUL 1.0.9 library. The controls and spin behavior here are different from the original version.

CONTROLS
- Arrow keys: Move.
- Normal movement: 80% of the standard SOUL speed.
- Hold Z: Activate the Patience barrier. Nearby bullets move at 35% speed inside it, and the SOUL moves at 70% speed while holding Z.
- The barrier grows to 2.5x size.
- Release Z: Spin immediately. Spin strength depends on how far the barrier grew, from a 90-degree swipe up to 720 degrees (two full turns). No separate charge-up.
- Normal grazing works without the barrier. Grazing is disabled during the spin and its recovery.

KNIFE AND BULLETS
- The SOUL itself is invincible during the spin and recovery but does not destroy bullets on contact.
- Only the knife's rotating hitbox can cut breakable bullets while actively spinning.
- Cutting an Explosion Star produces one TP pellet worth 1 TP.
- Explosion Stars cannot be cut inside 20 pixels of their spawn point or in the first 0.18 seconds.
- Bullets can use cyan_knife_destroyable = false to prevent knife cutting and cyan_tp_pellets to control the pellet count.

Spin timing, cutting, and Patience behavior are implemented in this project's cyan SOUL and bullet-hook scripts.
