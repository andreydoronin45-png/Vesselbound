CYAN SOUL LIBRARY 1.0.9 (Kristal v0.11.0-dev)

The library contains the cyan SOUL, spin, bullet break effect, sprites, and charge
sound. Copy the cyan_soul folder into your mod's libraries folder.

CONTROLS
- Arrow keys: move the heart.
- Movement speed relative to the red SOUL: 75% normally, 50% while Z is held,
  125% during the spin and its brief recovery frame.
- Hold Z, then release to spin. A tap below 25% charge does nothing.
- Every spin starts with the knife pointing down. Hold Left on release to spin
  clockwise (down, left, up, right), or Right to spin counterclockwise (down,
  right, up, left). Without either, it spins clockwise.
- The heart points down outside the spin; during the spin it rotates with
  the knife and leaves a short afterimage trail.
- Charge tiers: 25% = 90 degrees, 50% = 180 degrees,
  75% = 270 degrees, 100% = 360 degrees.

BULLET BREAK
- A spin destroys bullets it touches and releases three cyan TP pellets.
  They scatter, leave afterimages, then fly to the TP bar.
- While spinning, breakable bullets touching the SOUL's body are destroyed
  without dealing damage. Unbreakable bullets still hurt.
- Set bullet.cyan_knife_destroyable = false to prevent a bullet being cut.
- Set bullet.cyan_tp_pellets to a number to override the default of three.
- Events: onCyanSpin(soul, quarter_turns, spin_angle) and
  onCyanKnifeCutBullet(spin, bullet).
