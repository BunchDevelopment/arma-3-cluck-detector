# Cluck Detector

Source: https://github.com/BunchDevelopment/arma-3-cluck-detector

An Arma 3 addon that **adds** a mine detector. The vanilla one stays where it is.

The new one sits in the **pistol slot**. In your hands it is a chicken on a stick. It does not paint markers, icons, or lights. It clucks, faster as the chicken gets closer to a mine, out to about 3.5 meters.

## ACE

If [ACE](https://github.com/acemod/ACE3) is loaded, the chicken registers as an ACE detector, same as the VMM3 and VMH3:

- It finds the same mines and charges ACE already marks as detectable, including ACE explosives.
- Drawing it turns it on. The ACE equipment menu can turn it off, or route the cluck through headphones so only you hear it.
- ACE's own detectors are untouched.

Without ACE, drawing the sidearm is the power switch. Holster it and it goes quiet. Vanilla mines, charges, and claymores are what it listens for.

## Workshop

Publish the `@CluckDetector` folder, not the whole git repo.

1. Build the PBO (already built in this repo; rebuild after source changes):

   ```
   python tools/pack_pbo.py
   ```

2. Open the Arma 3 Launcher, Mods tab. Add `@CluckDetector` if it is not listed.
3. Open that mod's menu and choose **Publish**.
4. Use `preview.jpg` inside the folder as the workshop image.
5. Suggested tags: Weapon, Singleplayer, Multiplayer.
6. After the first upload, the launcher writes `meta.cpp` into the folder. Keep it. The next publish from this same folder updates the same workshop item.

The mod does not include a signature key. Singleplayer and workshop servers that do not require signatures will load it. Signing needs Arma 3 Tools.

## Layout

- `addons/cluck_detector` is the addon source.
- `@CluckDetector` is the folder the game and the workshop uploader use.
- Hand position of the stick and the chicken is `cluck_detector_stickOffset` and `cluck_detector_chickenOffset` in `addons/cluck_detector/scripts/fn_postInit.sqf`.
