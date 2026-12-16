# Testing

## Automated checks

The Connect IQ workflow runs on pushes to `main`, pull requests and manual runs. It pins SDK 9.3.1, runs on Ubuntu 24.04 with WebKitGTK 4.1 simulator libraries, uses a disposable CI-only signing key, compiles representative older and newer data-field targets, and runs the Monkey C unit tests in the fēnix 7 simulator. The toolkit's device-definition snapshot predates some newer watch models, so the workflow does not claim to validate every manifest target. Before releasing, install current devices using Garmin SDK Manager and use **Monkey C: Export Project** in VS Code to build all supported targets. Add new manifest product IDs only after verifying them against installed SDK Manager device definitions and successfully exporting the project; an online device reference alone is not sufficient. Do not upload the production developer signing key to CI.

Locally, install Connect IQ SDK 9.3.1 and the desired simulator device, then use Garmin's [unit testing instructions](https://developer.garmin.com/connect-iq/core-topics/unit-testing/). The tests cover the formula, zero and negative inputs, non-numeric sensor readings, official Shenandoah benchmark, float overflow protection, floor display, 0.1-point chart thresholds, and final session updates with higher, equal, lower, missing or invalid readings.

## Manual activity lifecycle checks

Use the simulator's FIT Data playback or a watch with the field installed in a Hiking activity. Run this checklist before a release. Real hardware is especially important for the timer lifecycle and FIT recording behavior, which the pure calculation tests cannot verify.

| Scenario | Expected behavior |
| --- | --- |
| Activity not started | Field displays `--` on devices reporting timer state. |
| Start a flat hike | Valid zero elevation gain displays 0, not a placeholder. |
| Start with no available sensor data | `--` until the first valid sample; the chart has an initial 0.0 starting value. |
| Normal hiking | Score follows accumulated distance and ascent, rounded down on the watch. |
| Missing, negative or NaN reading after a valid score | Watch retains the previous score; neither FIT value is replaced with zero. |
| Pause/resume or Auto Pause | Retains the previous score; subsequent valid samples update it normally. |
| Stop and save an activity | A valid higher stop-time score refreshes the session field; missing, invalid, equal or lower readings preserve the last valid score. The chart is not updated by the stop callback. |
| Reset, discard or start a new activity | No cached difficulty state carries over; the chart starts at 0.0 and the first valid sample updates both fields. |
| FIT field creation unavailable | Watch still computes and displays difficulty. Test each field independently if possible. |
| Multiple samples in one 0.1-point bucket | Chart submission key remains unchanged but the session receives every changed valid Float value. |
| Crossing a 0.1-point threshold | Chart receives the original Float, not a rounded score. |

## FIT recording check

For one paused/resumed hike and one flat hike, export the original FIT file and check that the developer fields retain their original identities and Float type:

- Session: `hike_difficulty` (field 0).
- Record: `hike_difficulty_time` (field 1).

When the data field is loaded before starting, check that the first chart record contains 0.0 rather than an unset/NaN value; also verify that the previous activity's final values are unaffected after saving or resetting. Inspect the activity summary and chart in Garmin Connect. The session should preserve the latest valid difficulty with a final refresh on timer stop, independent of the chart's quantized update threshold. Compare the session score against the score calculated from the saved native distance and ascent; small differences can remain if Garmin finalizes its metrics later. Compare Smart Recording and Every Second Recording if assessing FIT file size: the 0.1-point threshold limits calls to `setData()`, not the firmware's actual recording rate.
