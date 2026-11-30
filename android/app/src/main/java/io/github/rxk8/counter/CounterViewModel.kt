package io.github.rxk8.counter

import android.app.Application
import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.core.content.edit
import androidx.lifecycle.AndroidViewModel
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

data class Counter(
    val id: String = UUID.randomUUID().toString(),
    val name: String,
    val value: Int = 0,
    val step: Int = 1,
)

/** Holds all counters and persists them to SharedPreferences as JSON. */
class CounterViewModel(application: Application) : AndroidViewModel(application) {

    private val prefs = application.getSharedPreferences("counters", Context.MODE_PRIVATE)
    private val defaultName = application.getString(R.string.default_counter_name)

    var counters by mutableStateOf(load())
        private set

    init {
        if (counters.isEmpty()) {
            counters = listOf(Counter(name = defaultName))
            save()
        }
    }

    fun counter(id: String): Counter? = counters.firstOrNull { it.id == id }

    fun add(name: String): Counter {
        val counter = Counter(name = name.trim().ifEmpty { defaultName })
        counters = counters + counter
        save()
        return counter
    }

    fun delete(id: String) {
        counters = counters.filterNot { it.id == id }
        save()
    }

    fun increment(id: String) = update(id) { it.copy(value = it.value + it.step) }

    /** Decrements by the counter's step, never going below zero. */
    fun decrement(id: String) = update(id) { it.copy(value = maxOf(0, it.value - it.step)) }

    fun reset(id: String) = update(id) { it.copy(value = 0) }

    fun edit(id: String, name: String, step: Int) {
        val trimmed = name.trim()
        if (trimmed.isEmpty() || step <= 0) return
        update(id) { it.copy(name = trimmed, step = step) }
    }

    private fun update(id: String, change: (Counter) -> Counter) {
        counters = counters.map { if (it.id == id) change(it) else it }
        save()
    }

    private fun load(): List<Counter> {
        val json = prefs.getString(KEY, null) ?: return emptyList()
        return runCatching {
            val array = JSONArray(json)
            List(array.length()) { i ->
                val o = array.getJSONObject(i)
                Counter(
                    id = o.getString("id"),
                    name = o.getString("name"),
                    value = o.getInt("value"),
                    step = o.optInt("step", 1),
                )
            }
        }.getOrDefault(emptyList())
    }

    private fun save() {
        val array = JSONArray()
        counters.forEach {
            array.put(
                JSONObject()
                    .put("id", it.id)
                    .put("name", it.name)
                    .put("value", it.value)
                    .put("step", it.step)
            )
        }
        prefs.edit { putString(KEY, array.toString()) }
    }

    companion object {
        val AVAILABLE_STEPS = listOf(1, 5, 10)
        private const val KEY = "counters.v1"
    }
}
