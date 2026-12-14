package ru.familyrecipes.app.ui

import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.util.Locale

object Fmt {
    private val ru = Locale("ru", "RU")
    private val iso = DateTimeFormatter.ISO_LOCAL_DATE
    private val dayMonth = DateTimeFormatter.ofPattern("d MMMM", ru)
    private val short = DateTimeFormatter.ofPattern("dd.MM", ru)
    private val weekdayFmt = DateTimeFormatter.ofPattern("EEEE", ru)

    fun qty(value: Double?): String {
        if (value == null) return "—"
        val asLong = value.toLong()
        return if (value == asLong.toDouble()) asLong.toString() else String.format(ru, "%.1f", value)
    }

    fun qty(value: Double?, unit: String?): String = listOfNotNull(qty(value).takeIf { it != "—" }, unit?.takeIf { it.isNotBlank() }).joinToString(" ")

    fun rubles(value: Double?): String = value?.let { String.format(ru, "%.0f ₽", it) } ?: "—"
    fun kcal(value: Double?): String = value?.let { "${it.toInt()} ккал" } ?: "Нет данных"
    fun grams(value: Double?): String = value?.let { "${qty(it)} г" } ?: "—"

    fun date(isoDate: String): String = runCatching { LocalDate.parse(isoDate.take(10), iso).format(dayMonth) }.getOrDefault(isoDate)
    fun shortDate(isoDate: String): String = runCatching { LocalDate.parse(isoDate.take(10), iso).format(short) }.getOrDefault(isoDate)
    fun weekday(isoDate: String): String = runCatching { LocalDate.parse(isoDate.take(10), iso).format(weekdayFmt).replaceFirstChar { c -> c.titlecase(ru) } }.getOrDefault("")
    fun range(start: String, end: String): String = if (start == end) date(start) else "${date(start)} – ${date(end)}"
    fun shortRange(start: String, end: String): String = "${shortDate(start)}–${shortDate(end)}"

    fun parseDecimal(text: String): Double? = text.trim().replace(" ", "").replace(",", ".").toDoubleOrNull()
}
