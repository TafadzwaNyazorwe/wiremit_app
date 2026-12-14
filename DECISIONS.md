- 2026-12-14: i decided to use

Green -	#17CF17 , l am going to use this on main buttons, switches
Navy Blue -	#022731 l am going to use this on main text, bank card, text on green buttons
Cream	#FAF8F5 l am going to use this on page background
Pale green	#EAF8EA l am going to use this on balance card, icon circles
- 2026-12-14: Dark green	#1B7430 l am going to use this on links and green icons

- 2026-12-14: I decided to test on android emulator only as l dont have a Macbook or a mac virtual machine.

- 2026-12-14: Kept the Google Wallet mark drawn in code as a stand-in. It must be replaced with Google's official button before release.

- 2026-12-14: Kept money as whole cents, because decimal numbers cause small errors.

- 2026-12-14: Kept sample data behind repository interfaces, so a real server can replace it without changing a screen.

- 2026-12-14: Kept saved settings in secure storage, to avoid one more package. Cost: slower reads, so they are read once at start.

- 2026-12-14: Kept Riverpod at 2.6, the version that resolved with this Flutter release.

- 2026-12-14: Kept payment rows that do not open. There is no payment details page yet.

- 2026-12-14: The wireframe says verify "to unlock your card", but the card is already active. Kept "raise your card limits" instead.

- 2026-12-14: If a refresh fails, the old figures stay with a warning.

- 2026-12-14: Private pages block screenshots. Cost: reviewers cannot capture them, so a debug switch allows it.

- 2026-12-14: Held permission handler at 12. Version 13 needs a newer Android build plugin than this Flutter creates.

- 2026-12-14: The terms link is its own button, so nobody ticks the box by mistake while trying to read them.


- 2026-12-14: Liveness passes by itself. There is no face detection, which the brief allows. A real detector replaces one function.

- 2026-12-14: Photos are encrypted, and deleted on submit, on leaving, and when the app next starts.


- 2026-12-14: The selfie check waits for a Start button, so the time limit does not run while people get ready.
- 2026-12-14: Submit stays grey until consent is ticked. The wireframe showed it active.
