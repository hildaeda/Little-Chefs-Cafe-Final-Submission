Little Chef’s Café  /  Level 1  /  Strawberry Morning
Frank   •   UI and environment

Use mockups/01_main_menu.png for the selected menu and mockups/03_gameplay.png for the round. All eight mockups are 1280 × 720. The guide uses English text throughout.

Menu
The menu keeps the chef’s smile and the burger’s two bun ears. The burger and the eight ingredients have no facial features. The bear-shaped burger decorates the menu only. The sole order is a Double Cheese Burger.
The menu illustration in the PDF is the visual reference. For the exact static artwork, use mockups/01_main_menu.png with the four hit regions in handoff/layout.json. The PDF maps Exit to the screen index. In the game, bind Exit to the intended exit action.
For dynamic labels, use layout/01_main_menu.svg, the clean café background, the board and the two blank buttons in menu/. This rebuild uses the existing separate chef and food sprites. The pose, icon details and lettering differ slightly from the illustration. See proofs/layered_main_menu.png. The menu_counter_lip layer goes in front of the chef.

Ingredient tray
Place environment/ingredient_tray.png at (351, 446) at its native size of 586 × 242. The eight transparent ingredients are in ingredients/. Each PNG is 256 × 256. Use handoff/slots.csv for the display size, the top-left position of each sprite and the original hit rectangles. Coordinates are in pixels from the top left of the 1280 × 720 view. Keep the ingredient images and contact shadows separate from the click regions. Slot 8 is a blue soft serve and is a distractor.
The visual guide is proofs/tray_full.png. The editable tray with embedded images is proofs/tray.svg. The larger empty version is proofs/tray_empty_large.png. Use the standard-size empty tray when implementing the original coordinates. The tutorial and both gameplay variants use the same ingredients.

Files
• environment/ contains the six independent environment images.
• ui/ contains the logo, panel textures and four basic button states. extras/ contains the accent skins, icons and shadow. Only enable the two optional/ patience textures if the team confirms them.
• chibi/ contains two chef poses, two burger sprites and the moon reward. reference/bear.png is temporary customer art.
• layout/ includes eight SVG layouts. The text uses Arial Rounded MT Bold and Cooper Black. Images are embedded. Fonts are not bundled.
• handoff/layout.json lists the layers from back to front, including opacity, anchor and mirroring where relevant. See assets.csv for dimensions and test_plan.csv for pending engine checks.

Godot integration
Start with one guest, 20 seconds, three lives and zero points. A correct order awards 100 points. Show the completed burger, then use Continue to reach the results screen. Each incorrect order or timeout costs one life. Show the reward only on success. The team still needs to confirm the recipe quantities.
Hilda can replace the chef, finished burger and moon artwork with the corresponding 3D models in gameplay, food completion and successful results. Frank will provide moon_bear.glb separately. No GLB models are bundled. The guide previews navigation. In-engine tests remain pending.

Audio and artwork
The audio/ folder contains the earlier cue list and preparation helper. The seven generated audio files could not be downloaded and are not in this package. If the original WAV files become available, place them in audio/input/ and follow the helper instructions for conversion. Check playback and looping before submission.
The artwork uses OpenAI image generation and references supplied by the team. The original Blender models remain unchanged.

