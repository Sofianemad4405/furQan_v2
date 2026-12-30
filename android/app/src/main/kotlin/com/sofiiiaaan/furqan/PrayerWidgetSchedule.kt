package com.sofiiiaaan.furqan

import org.json.JSONArray
import org.json.JSONObject

internal data class PrayerSelection(
    val today: JSONObject,
    val upcoming: JSONObject,
    val refill: Boolean,
    val nextUpdateAt: Long,
)

// The day row follows local midnight, while the countdown can already target tomorrow.
internal fun selectPrayer(raw: String?, now: Long): PrayerSelection? {
    val days = JSONArray(raw ?: return null)
    var today: JSONObject? = null
    var upcoming: JSONObject? = null
    var earliest = Long.MAX_VALUE
    var nextDay = Long.MAX_VALUE
    for (i in 0 until days.length()) {
        val day = days.getJSONObject(i)
        // Validate the entire snapshot before binding any fields to RemoteViews.
        if (day.opt("date") !is String || day.opt("city") !is String ||
            day.opt("arabic") !is Boolean
        ) return null
        val start = day.getLong("start")
        if (start <= now) {
            today = day
        } else {
            nextDay = minOf(nextDay, start)
        }
        val prayers = day.getJSONArray("prayers")
        if (prayers.length() != 5) return null
        for (j in 0 until prayers.length()) {
            val prayer = prayers.getJSONObject(j)
            if (prayer.opt("name") !is String || prayer.opt("time") !is String) return null
            val timestamp = prayer.getLong("timestamp")
            if (timestamp > now && timestamp < earliest) {
                earliest = timestamp
                upcoming = prayer
            }
        }
    }
    // Roll the date and row at midnight without waking up twice for one transition.
    return PrayerSelection(
        today ?: return null,
        upcoming ?: return null,
        refill = nextDay == Long.MAX_VALUE,
        nextUpdateAt = minOf(earliest, nextDay),
    )
}
