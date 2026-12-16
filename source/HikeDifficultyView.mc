import Toybox.Activity;
import Toybox.FitContributor;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

class HikeDifficultyView extends WatchUi.SimpleDataField {

    private var hikeDifficultyField as FitContributor.Field?;
    private var hikeDifficultyTimeField as FitContributor.Field?;
    private var lastDifficulty as Float?;
    private var lastFitDifficultyKey as Long?;

    // Set the label of the data field here.
    function initialize() {
        SimpleDataField.initialize();

        resetCache();

        var units = WatchUi.loadResource(Rez.Strings.DifficultyUnits) as String;
        hikeDifficultyField = createDifficultyField(
            "hike_difficulty",
            0,
            FitContributor.MESG_TYPE_SESSION,
            units
        );
        hikeDifficultyTimeField = createDifficultyField(
            "hike_difficulty_time",
            1,
            FitContributor.MESG_TYPE_RECORD,
            units
        );

        initializeChartValue();

        label = (WatchUi.loadResource(Rez.Strings.DifficultyLabel) as String).toUpper();
    }

    private function createDifficultyField(
        name as String,
        fieldId as Number,
        mesgType as FitContributor.MessageType,
        units as String
    ) as FitContributor.Field? {
        try {
            return createField(
                name,
                fieldId,
                FitContributor.DATA_TYPE_FLOAT,
                {:mesgType => mesgType, :units => units}
            );
        } catch (ex) {
            return null;
        }
    }

    private function resetCache() as Void {
        lastDifficulty = null;
        lastFitDifficultyKey = null;
    }

    // Stage the starting score before the first FIT record can be written.
    private function initializeChartValue() as Void {
        var recordField = hikeDifficultyTimeField;
        if (recordField != null) {
            recordField.setData(0.0);
        }
    }

    function onTimerReset() as Void {
        resetCache();
        initializeChartValue();
    }

    function onTimerStop() as Void {
        var info = Activity.getActivityInfo();
        var difficulty = HikeDifficultyView.calculateFinalSessionUpdate(
            info.elapsedDistance,
            info.totalAscent,
            lastDifficulty
        );

        // Keep the last valid score if the stop-time reading is stale.
        var sessionField = hikeDifficultyField;
        if (difficulty != null && sessionField != null) {
            sessionField.setData(difficulty);
            lastDifficulty = difficulty;
        }
    }

    function compute(info as Activity.Info) as Numeric or Duration or String or Null {
        if (Activity has :TIMER_STATE_OFF && info has :timerState) {
            var timerState = info.timerState;
            if (timerState != null && timerState == Activity.TIMER_STATE_OFF) {
                resetCache();
                return HikeDifficultyView.displayDifficulty(null);
            }
        }

        var difficultyFloat = HikeDifficultyView.calculateActivityDifficulty(
            info.elapsedDistance,
            info.totalAscent
        );
        if (difficultyFloat == null) {
            return HikeDifficultyView.displayDifficulty(lastDifficulty);
        }

        // Update the Garmin Connect chart at 0.1-point thresholds.
        var fitDifficultyKey = HikeDifficultyView.getFitDifficultyKey(difficultyFloat);
        if (fitDifficultyKey != lastFitDifficultyKey) {
            lastFitDifficultyKey = fitDifficultyKey;

            var recordField = hikeDifficultyTimeField;
            if (recordField != null) {
                recordField.setData(difficultyFloat);
            }
        }

        // Preserve full precision for the final activity difficulty.
        if (difficultyFloat != lastDifficulty) {
            var sessionField = hikeDifficultyField;
            if (sessionField != null) {
                sessionField.setData(difficultyFloat);
            }
        }

        lastDifficulty = difficultyFloat;

        return HikeDifficultyView.displayDifficulty(difficultyFloat);
    }

    // Return an update only if the final reading improves the cached score.
    static function calculateFinalSessionUpdate(
        elapsedDistance as Float?,
        totalAscent as Numeric?,
        previousDifficulty as Float?
    ) as Float? {
        var difficulty = HikeDifficultyView.calculateActivityDifficulty(
            elapsedDistance,
            totalAscent
        );
        if (difficulty == null) {
            return null;
        }
        if (previousDifficulty != null && difficulty <= previousDifficulty) {
            return null;
        }

        return difficulty;
    }

    static function displayDifficulty(difficulty as Float?) as Number or String {
        if (difficulty == null) {
            return "--";
        }

        return Math.floor(difficulty).toNumber();
    }

    static function getFitDifficultyKey(difficulty as Float) as Long {
        return Math.floor(difficulty.toDouble() * 10.0d).toLong();
    }

    // Missing or invalid readings are different from a valid zero-difficulty activity.
    static function calculateActivityDifficulty(
        elapsedDistance as Float?,
        totalAscent as Numeric?
    ) as Float? {
        if (elapsedDistance == null || totalAscent == null) {
            return null;
        }

        var ascent = totalAscent.toFloat();
        var maxFloat = 3.4028235e38f;
        // Explicit self-comparison catches NaN, including values returned by Math.
        // Range checks reject negative values and positive infinity.
        if (elapsedDistance != elapsedDistance || ascent != ascent ||
            elapsedDistance < 0.0 || ascent < 0.0 ||
            elapsedDistance > maxFloat || ascent > maxFloat) {
            return null;
        }

        return HikeDifficultyView.calculateDifficulty(elapsedDistance, ascent);
    }

    static function calculateDifficulty(
        elapsedDistance as Float,
        totalAscent as Float
    ) as Float {
        if (!(elapsedDistance > 0.0) || !(totalAscent > 0.0)) {
            return 0.0;
        }

        //
        // Shenandoah's Hiking Difficulty is determined by a numerical rating
        // using the following formula:
        //
        // difficulty = sqrt(2 * e * d)
        //
        // where:
        //      e - elevation gain in feet
        //      d - distance in miles
        //
        // Because Garmin provides both distance and elevation gain in meters
        // (1 ft = 0.3048 m, 1 mi = 1609.344 m), the formula is refined as:
        //
        // difficulty = sqrt(2 * (e / 0.3048) * (d / 1609.344))
        //            = sqrt(e * d * 0.004077238794689)
        //
        var metersConversionFactor = 0.004077238794689d;
        var maxDifficulty = 2147483520.0d; // Largest exact Float below INT32_MAX

        var difficultySquared =
            elapsedDistance.toDouble() *
            totalAscent.toDouble() *
            metersConversionFactor;
        if (!(difficultySquared > 0.0d)) {
            return 0.0;
        }

        var difficulty = Math.sqrt(difficultySquared).toDouble();
        if (difficulty >= maxDifficulty) {
            return maxDifficulty.toFloat();
        }

        return difficulty.toFloat();
    }
}
