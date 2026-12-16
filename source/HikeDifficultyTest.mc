import Toybox.Lang;
import Toybox.Math;
import Toybox.Test;

(:test)
function testCalculateDifficultyZeroAndNegative(logger as Test.Logger) as Boolean {
    Test.assertEqual(0.0, HikeDifficultyView.calculateDifficulty(0.0, 0.0));
    Test.assertEqual(0.0, HikeDifficultyView.calculateDifficulty(0.0, 500.0));
    Test.assertEqual(0.0, HikeDifficultyView.calculateDifficulty(5000.0, 0.0));
    Test.assertEqual(0.0, HikeDifficultyView.calculateDifficulty(-100.0, 500.0));
    Test.assertEqual(0.0, HikeDifficultyView.calculateDifficulty(5000.0, -50.0));
    Test.assertEqual(0.0, HikeDifficultyView.calculateDifficulty(-100.0, -50.0));
    return true;
}

(:test)
function testCalculateDifficultyBenchmarks(logger as Test.Logger) as Boolean {
    var d1 = HikeDifficultyView.calculateDifficulty(1609.344, 304.8);
    Test.assert(d1 > 44.71 && d1 < 44.73);
    Test.assertEqual(44, HikeDifficultyView.displayDifficulty(d1));

    var d2 = HikeDifficultyView.calculateDifficulty(8046.72, 304.8);
    Test.assert(d2 > 99.99 && d2 < 100.01);
    Test.assertEqual(100, HikeDifficultyView.displayDifficulty(d2));

    var d3 = HikeDifficultyView.calculateDifficulty(16093.44, 609.6);
    Test.assert(d3 > 199.99 && d3 < 200.01);
    Test.assertEqual(200, HikeDifficultyView.displayDifficulty(d3));
    return true;
}

(:test)
function testCalculateDifficultyClampsMaxFloat(logger as Test.Logger) as Boolean {
    var dMax = HikeDifficultyView.calculateDifficulty(1000000000000.0, 1000000000000.0);
    Test.assertEqual(2147483520.0, dMax);
    Test.assertEqual(2147483520, HikeDifficultyView.displayDifficulty(dMax));
    Test.assertEqual(21474835200l, HikeDifficultyView.getFitDifficultyKey(dMax));
    return true;
}

(:test)
function testDisplayDifficultyPlaceholderAndFloor(logger as Test.Logger) as Boolean {
    Test.assertEqual("--", HikeDifficultyView.displayDifficulty(null));
    Test.assertEqual(0, HikeDifficultyView.displayDifficulty(0.0));
    Test.assertEqual(49, HikeDifficultyView.displayDifficulty(49.99));
    Test.assertEqual(50, HikeDifficultyView.displayDifficulty(50.0));
    Test.assertEqual(99, HikeDifficultyView.displayDifficulty(99.99));
    Test.assertEqual(100, HikeDifficultyView.displayDifficulty(100.0));
    Test.assertEqual(199, HikeDifficultyView.displayDifficulty(199.99));
    Test.assertEqual(200, HikeDifficultyView.displayDifficulty(200.0));
    return true;
}

(:test)
function testFitDifficultyKeyThresholds(logger as Test.Logger) as Boolean {
    var key = HikeDifficultyView.getFitDifficultyKey(123.01);
    Test.assertEqual(1230l, key);
    Test.assertEqual(key, HikeDifficultyView.getFitDifficultyKey(123.05));
    Test.assertEqual(key, HikeDifficultyView.getFitDifficultyKey(123.09));
    Test.assertEqual(1231l, HikeDifficultyView.getFitDifficultyKey(123.12));
    Test.assertEqual(1231l, HikeDifficultyView.getFitDifficultyKey(123.19));
    Test.assertEqual(1232l, HikeDifficultyView.getFitDifficultyKey(123.21));

    // Check a precisely representable 0.1-point boundary.
    Test.assertEqual(1234l, HikeDifficultyView.getFitDifficultyKey(123.499));
    Test.assertEqual(1235l, HikeDifficultyView.getFitDifficultyKey(123.5));
    Test.assertEqual(0l, HikeDifficultyView.getFitDifficultyKey(0.0));
    return true;
}

(:test)
function testCalculateActivityDifficultyRejectsInvalidInputs(logger as Test.Logger) as Boolean {
    Test.assert(HikeDifficultyView.calculateActivityDifficulty(null, null) == null);
    Test.assert(HikeDifficultyView.calculateActivityDifficulty(null, 500) == null);
    Test.assert(HikeDifficultyView.calculateActivityDifficulty(5000.0, null) == null);
    Test.assert(HikeDifficultyView.calculateActivityDifficulty(-100.0, 500) == null);
    Test.assert(HikeDifficultyView.calculateActivityDifficulty(5000.0, -50) == null);

    var invalidReading = Math.sqrt(-1.0).toFloat();
    Test.assert(invalidReading != invalidReading);
    Test.assert(HikeDifficultyView.calculateActivityDifficulty(invalidReading, 500) == null);
    Test.assert(HikeDifficultyView.calculateActivityDifficulty(5000.0, invalidReading) == null);
    return true;
}

(:test)
function testCalculateActivityDifficultyAcceptsZeroAndValidInputs(logger as Test.Logger) as Boolean {
    Test.assertEqual(0.0, HikeDifficultyView.calculateActivityDifficulty(0.0, 0));
    Test.assertEqual(0.0, HikeDifficultyView.calculateActivityDifficulty(0.0, 500));
    Test.assertEqual(0.0, HikeDifficultyView.calculateActivityDifficulty(5000.0, 0));

    var difficulty = HikeDifficultyView.calculateActivityDifficulty(5000.0, 500);
    if (difficulty == null) {
        return false;
    }
    Test.assertEqual(HikeDifficultyView.calculateDifficulty(5000.0, 500.0), difficulty);
    return true;
}

(:test)
function testCalculateDifficultyOfficialShenandoahExample(logger as Test.Logger) as Boolean {
    var difficulty = HikeDifficultyView.calculateDifficulty(16093.44, 670.56);
    Test.assert(difficulty > 209.75 && difficulty < 209.77);
    Test.assertEqual(209, HikeDifficultyView.displayDifficulty(difficulty));
    return true;
}

(:test)
function testFinalSessionUpdateUsesHigherStopReading(logger as Test.Logger) as Boolean {
    // Regression case: the final native distance is about two meters higher.
    var previous = HikeDifficultyView.calculateActivityDifficulty(2585.69, 95);
    var updated = HikeDifficultyView.calculateFinalSessionUpdate(2587.64, 95, previous);

    if (previous == null || updated == null) {
        return false;
    }
    Test.assert(previous > 31.646 && previous < 31.648);
    Test.assert(updated > 31.658 && updated < 31.660);
    Test.assert(updated > previous);
    Test.assertEqual(HikeDifficultyView.getFitDifficultyKey(previous),
        HikeDifficultyView.getFitDifficultyKey(updated));
    return true;
}

(:test)
function testFinalSessionUpdatePreservesPreviousScore(logger as Test.Logger) as Boolean {
    var previous = HikeDifficultyView.calculateActivityDifficulty(2587.64, 95);
    if (previous == null) {
        return false;
    }

    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(2587.64, 95, previous) == null);
    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(2500.0, 95, previous) == null);
    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(2587.64, 94, previous) == null);
    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(0.0, 0, previous) == null);
    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(null, 95, previous) == null);
    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(2587.64, null, previous) == null);
    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(-1.0, 95, previous) == null);
    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(2587.64, -1, previous) == null);

    var invalidReading = Math.sqrt(-1.0).toFloat();
    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(invalidReading, 95, previous) == null);
    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(2587.64, invalidReading, previous) == null);
    return true;
}

(:test)
function testFinalSessionUpdateWithoutPreviousScore(logger as Test.Logger) as Boolean {
    Test.assertEqual(0.0, HikeDifficultyView.calculateFinalSessionUpdate(100.0, 0, null));
    Test.assertEqual(HikeDifficultyView.calculateActivityDifficulty(2587.64, 95),
        HikeDifficultyView.calculateFinalSessionUpdate(2587.64, 95, null));
    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(null, 95, null) == null);
    Test.assert(HikeDifficultyView.calculateFinalSessionUpdate(100.0, null, null) == null);
    return true;
}
