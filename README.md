![](https://repository-images.githubusercontent.com/707907202/3d1ffff9-f435-42e9-b482-547cc5d9a848)

## Hiking Difficulty

[![Connect IQ](https://github.com/AlexBarinov/GarminHikeDifficulty/actions/workflows/connect-iq.yml/badge.svg?branch=main)](https://github.com/AlexBarinov/GarminHikeDifficulty/actions/workflows/connect-iq.yml)

This is a data field for Garmin watches that calculates your real time [Shenandoah's Hiking Difficulty](https://www.nps.gov/shen/planyourvisit/how-to-determine-hiking-difficulty.htm). The hike difficulty is based on current distance and elevation gained, and given as a score. 

Based on the score, hikes may be categorized as:
 - Easiest (0–49)
 - Moderate (50–99)
 - Moderately Strenuous (100–149)
 - Strenuous (150–199)
 - Very Strenuous (200–249)
 - Challenging (250–499)
 - Bomber (500+)

*Note: The official Shenandoah NPS scale defines the first five tiers (ending at Very Strenuous, 200+); Challenging and Bomber are extended tiers.*

The calculated difficulty is written into activity and viewable with Garmin Connect as a hike difficulty and as a chart. This metric is handy when you compare your two hikes, challenge yourself or track your progress.

[<img src="https://developer.garmin.com/static/available-badge-9e49ebfb7336ce47f8df66dfe45d28ae.svg" width="250">](https://apps.garmin.com/apps/97b297da-429d-4fee-abcd-9f86f8d840d4)

---

## How to Use

This app is a **data field** for Garmin devices. To see the hiking difficulty data in your Garmin Connect activities, you need to follow these steps:

1. **Install the data field** from the [Connect IQ Store](https://apps.garmin.com/apps/97b297da-429d-4fee-abcd-9f86f8d840d4) or through the Garmin Connect app
2. **Add the data field to your activity's data screen** - this is required to record the difficulty data during your activity
3. **Complete your activity** - the difficulty data will now be visible in Garmin Connect

**Important:** Simply installing the app is not enough. You must add the data field to your activity's data screen for live tracking. Only then will the final difficulty score and chart appear in Garmin Connect after completing your activity.

### Adding Data Fields to Your Activity

To add this data field to an activity (Hiking, Trail Running, Rucking, etc.):
- From your Garmin watch: Navigate to the activity settings and add the data field to one of your data screens
- For detailed instructions, see [Garmin's guide on enabling Connect IQ data fields](https://support.garmin.com/en-US/?faq=gyywAozBuAAGlvfzvR9VZ8)

---

## Development and testing

See [TESTING.md](TESTING.md) for the automated unit tests, Connect IQ build checks, and manual watch/FIT recording test checklist.

---

## Changelog

#### Unreleased

- Fixed: reject NaN distance and ascent readings in the Connect IQ runtime.
- Improved: refresh the session difficulty when the activity timer stops, preserving the previous score if the final reading is missing, invalid, equal or lower.
- Improved: display the Garmin Connect difficulty chart to one decimal place.

#### Version [1.10.1](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/1.10.1)

- Fixed: display `--` instead of a blank field before an activity starts or when no valid difficulty score is available.
- Fixed: initialize the FIT chart value to 0.0 before recording begins to avoid an unset (NaN) first chart sample.

#### Version [1.10.0](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/1.10.0)

- Added: support for Forerunner® 165, Forerunner® 165 Music, fēnix® 5X and fēnix® 5X Plus.
- Fixed: removed the redundant Enduro™ 2 target (already supported through the fēnix® 7X target).
- Fixed: missing or invalid distance/ascent readings no longer replace a valid difficulty score with zero; valid flat activities still have a difficulty of zero.
- Changed: the watch displays the difficulty rounded down to an integer and returns no value before an activity starts.
- Changed: the FIT session value retains full Float precision; chart values also remain Floats but are only submitted when the 0.1-point comparison key changes.
- Changed: improved calculation precision, guarding against invalid numerical inputs and overflow.
- Changed: FIT field creation failures no longer prevent the data field from calculating difficulty; enabled strict type checking.
- Added: automated calculation and sensor-input tests, build checks, and a manual lifecycle/FIT verification checklist.
- Changed: rebuilt with Connect IQ SDK 9.3.1.

#### Version [1.9.0](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/1.9.0)

- Added: support for Descent™ G2 and Venu® X1.
- Changed: rebuilt with Connect IQ SDK 9.2.

#### Version [1.8.1](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/1.8.1)

- Changed: Garmin connect also displays difficulty value as an integer.

#### Version [1.8.0](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/1.8.0)

- Fixed: the field on some watches will always display 0, even if correct data is written into FIT / Garmin Connect.
- Changed: the difficulty field is now stored as integer in FIT file, twice reducing the data size needed to store it.
- Changed: recompiling the data field with 8.4.1 Connect IQ SDK

#### Version [1.7.0](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/1.7.0)

- Added: support for fēnix® 8 Pro, Instinct® Crossover AMOLED and Venu® 4.

#### Version [1.6.0](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/1.6.0)

- Added: support for Forerunner® 570 and Forerunner® 970.

#### Version [1.5.0](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/1.5.0)

- Changed: difficulty is stored and displayed in Garmin Connect as a float number. The realtime data field still shows difficulty as an integer for simplicity.

#### Version [1.2.0](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/1.2.0)

- Added: storing current difficulty once per second making a chart possible
- Changed: field name was shortened from "Hiking Difficulty" to "Difficulty" to better fit multifields data screen

#### Version [1.1.0](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/1.1.0)

- Added: support for Descent™ MK3, Enduro™ 3, fēnix® 7 Pro, fēnix® 8, fēnix® E, Instinct® 3, Instinct® E
- Fixed: compilation fixes for newer Connect IQ SDK

#### Version [1.0.0](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/1.0.0)

- Added: release for all current devices with barometer to measure elevation gain during the hike
- Changed: Moving strings into resources

#### Version [0.2.0](https://github.com/AlexBarinov/GarminHikeDifficulty/releases/tag/0.2.0)

- Beta release for epix 2 / epix 2 Pro models only
