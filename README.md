# Tap Throttle

Experimental VISE Luau mod for keyboard driving. Hold W normally or tap quickly and hold the last press to request partial throttle. No custom VODKA executable required.

| W presses | Requested throttle |
|---|---|
| 1 | Normal game input |
| 2 | 25% |
| 3 | 50% |
| 4 or more | 75% |

Keep consecutive presses within 250 ms of each other. Release W for more than 250 ms to start over. The first tap passes through normally and can cause a small surge. A press or release shorter than one game tick can be missed.

## Install

1. Install [VISE](https://github.com/letilav0/VISE/releases) with the vise-luau plugin. The target setup is Windows, stock VODKA 0.9.1, VISE 0.9.8 and game profile 1.0.2.1.
2. With the game closed, put [TapThrottle.luau](https://github.com/HiiJustin/TapThrottle/releases/download/v0.1.0-preview/TapThrottle.luau) in the VISE scripts directory, normally scripts beside vodka.exe.
3. Enable the script in VISE and launch normally. Remove or disable the script to uninstall. Avoid running other throttle mods at the same time.

## Preview status

The script passed strict VISE profile validation and 58 simulated sequences over 9,724 ticks. The tests use fake game calls to verify requested values, timing, release, driver checks and vehicle changes. Actual vehicle response and input priority remain unconfirmed. A throttle percentage does not imply the same percentage of top speed.

## Repeatable driving check

Set local diagnostics to true near the top of the script. Use the same car on a level straight, start at rest each time, and hold the final press for five seconds. Try 2, 3, 4 and 1 presses in that order. Repeat three times. Search vise.log for TapThrottle. Compare speed_mps at equal hold times. The priorSet field reports the previous setter result, and generic and car report control readings before the next request. Neither proves engine torque. Turn diagnostics off after testing.

## Run the offline checks

With the Luau CLI on PATH, run in PowerShell from the repository root.

~~~powershell
Get-Content tests/harness.luau,TapThrottle.luau,tests/checks.luau | Set-Content -Encoding ascii run.luau
luau run.luau
~~~
