pragma Singleton
import QtQuick
import Quickshell

// Weather from open-meteo.com, for the place typed in Settings, Widgets. Without a place nothing is asked.
Singleton {
    id: root
    readonly property var place: { try { return JSON.parse(Cfg.s.weatherPlace); } catch (e) { return null; } }
    readonly property bool wanted: !!place && !!Cfg.widget("weather")
    property var now: null       // { temp, icon, word }
    property var days: []        // { name, icon, high, low }
    property var found: []       // places for the name that was typed
    property string note: ""
    readonly property string query: wanted ? "latitude=" + place.lat + "&longitude=" + place.lon + (Cfg.s.weatherF ? "&temperature_unit=fahrenheit" : "") : ""
    onQueryChanged: { now = null; days = []; look(); }
    Timer { running: root.wanted; repeat: true; interval: 1800000; onTriggered: root.look() }
    Timer { id: again; interval: 60000; onTriggered: root.look() }   // no network yet, right after login

    function kind(code, day) {
        if (code <= 1) return [day ? "sun" : "night", "Clear"];
        if (code <= 3) return ["cloud", code === 2 ? "Some clouds" : "Cloudy"];
        if (code <= 48) return ["fog", "Fog"];
        if (code >= 95) return ["storm", "Thunderstorm"];
        if (code >= 71 && code <= 77 || code === 85 || code === 86) return ["snow", "Snow"];
        return ["rain", code <= 57 ? "Drizzle" : "Rain"];
    }
    function get(url, done, fail) {
        const r = new XMLHttpRequest();
        r.onreadystatechange = () => { if (r.readyState === XMLHttpRequest.DONE) { if (r.status === 200) done(JSON.parse(r.responseText)); else fail(); } };
        r.open("GET", url); r.send();
    }
    function look() {
        if (!query) return;
        const q = query;
        get("https://api.open-meteo.com/v1/forecast?" + q + "&current=temperature_2m,weather_code,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min&forecast_days=4&timezone=auto", d => {
            if (q !== query) return;
            const k = kind(d.current.weather_code, d.current.is_day);
            now = { temp: Math.round(d.current.temperature_2m), icon: k[0], word: k[1] };
            days = d.daily.time.map((t, i) => ({ name: i ? Qt.locale("en_GB").toString(new Date(t + "T12:00"), "ddd") : "Today", icon: kind(d.daily.weather_code[i], 1)[0], high: Math.round(d.daily.temperature_2m_max[i]), low: Math.round(d.daily.temperature_2m_min[i]) }));
        }, () => again.restart());
    }
    function search(name) {
        found = []; note = "Looking";
        if (!name.trim()) { note = ""; return; }
        get("https://geocoding-api.open-meteo.com/v1/search?count=4&name=" + encodeURIComponent(name.trim()), d => {
            found = (d.results ?? []).map(p => ({ name: p.name, more: [p.admin1, p.country].filter(x => x && x !== p.name).join(", "), lat: Math.round(p.latitude * 100) / 100, lon: Math.round(p.longitude * 100) / 100 }));
            note = found.length ? "" : "No place with that name";
        }, () => note = "No connection");
    }
    function choose(p) { Cfg.set("weatherPlace", p ? JSON.stringify({ name: p.name, lat: p.lat, lon: p.lon }) : ""); found = []; }
}
