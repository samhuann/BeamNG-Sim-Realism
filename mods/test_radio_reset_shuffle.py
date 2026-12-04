"""Test the installed Roadwave transport with a simulated audio device and music library."""
import os
import unittest
from pathlib import Path
from zipfile import ZipFile

from lupa.luajit21 import LuaRuntime

HERE = Path(__file__).resolve().parent
ADDON = HERE / "radio_reset_shuffle/lua/ge/extensions/radioResetShuffle.lua"
ROADWAVE = Path(os.environ.get(
    "ROADWAVE_ZIP",
    Path(os.environ.get("LOCALAPPDATA", "")) / "BeamNG/BeamNG.drive/current/mods/roadwave_music_player.zip",
))

SCENE = """
player = 24
be = {getPlayerVehicleID = function() return player end}
log = function() end
sizes = {A = 7, B = 3, One = 1, Two = 2}
FS = {
  findFiles = function(_, root, pattern)
    local files = {}
    for pack in pairs(sizes) do
      if pattern == "pack.json" then files[#files + 1] = root .. pack .. "/pack.json" end
    end
    if jingles and pattern == "*.ogg" then files[#files + 1] = root .. "A/_jingles/ID.ogg" end
    return files
  end,
  fileExists = function(_, path) return path:match("%.ogg$") ~= nil end
}
function jsonReadFile(path)
  local pack = path:match("([^/]+)/pack%.json$")
  if not pack then return end
  local tracks = {}
  for i = 1, sizes[pack] do tracks[i] = {file = i .. ".ogg", duration = 180} end
  return {id = pack, name = pack, tracks = tracks}
end
writes = 0
jsonWriteFile = function() writes = writes + 1; return true end
clock = 10000
os.time = function() return clock end
math.randomseed(912)
sink = {time = 0, playing = false, userPaused = false, duration = 180, volume = 0.64}
calls = 0
extensions = {isExtensionLoaded = function(name) return name == "rw_radio" and radio ~= nil end}
extensions.rw_audio = {
  getStatus = function() return sink end,
  play = function(path, volume, offset)
    calls = calls + 1
    sink.path, sink.time, sink.playing, sink.userPaused = path, offset, true, false
    return true
  end,
  stop = function() calls = calls + 1; sink.playing = false end,
  seek = function(t) calls = calls + 1; sink.time = t end,
  pause = function() calls = calls + 1; sink.userPaused = true end,
  resume = function() calls = calls + 1; sink.userPaused = false end,
  setVolume = function(v) calls = calls + 1; sink.volume = v end
}
extensions.rw_stream = {
  getStatus = function() return {online = online, station = station} end,
  retuneLast = function() return false end,
  stop = function() calls = calls + 1; station = nil end,
  setVolume = function() calls = calls + 1 end
}
-- Observe the native index without pressing Next or touching the playback clock.
function field(fn, wanted)
  for i = 1, 64 do
    local name, value = debug.getupvalue(fn, i)
    if name == wanted then return value end
    if not name then break end
  end
  error("missing Roadwave field " .. wanted)
end
function nextPath()
  local queue = field(radio.currentPath, "queue")
  local i = field(radio.currentPath, "queueIndex") % #queue + 1
  return queue[i].pack.dir .. "/" .. queue[i].track.file
end
function reset()
  local path, time, playing, paused, before = sink.path, sink.time, sink.playing, sink.userPaused, calls
  addon.onVehicleResetted(player)
  assert(calls == before and sink.path == path and sink.time == time and sink.playing == playing and sink.userPaused == paused)
end
"""


@unittest.skipUnless(ROADWAVE.is_file(), "Set ROADWAVE_ZIP to an installed Roadwave archive")
class RadioResetShuffle(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with ZipFile(ROADWAVE) as z:
            cls.radio_source = z.read("lua/ge/extensions/rw/radio.lua").decode("utf-8-sig")
            cls.audio_source = z.read("lua/ge/extensions/rw/audio.lua").decode("utf-8-sig")

    def setUp(self):
        self.vm = LuaRuntime(unpack_returned_tuples=True)
        self.lua = self.vm.execute
        self.lua(SCENE)
        self.vm.globals().radio = self.lua(self.radio_source)
        self.vm.globals().addon = self.lua(ADDON.read_text(encoding="utf-8"))
        self.lua("extensions.rw_radio = radio")

    def test_real_audio_bridge_receives_no_command_during_reset(self):
        self.vm.globals().audio = self.lua(self.audio_source)
        self.lua("""
          extensions.rw_audio = audio
          local commands = 0
          be.queueJS = function() commands = commands + 1 end
          radio.playTrack("A", 3); audio.onState(81.25, 179)
          local prev, oldNext = commands, nextPath()
          addon.onVehicleResetted(player)
          local s = radio.getState()
          assert(prev == commands and s.time == 81.25 and s.trackIndex == 3 and s.playing and not s.paused)
          assert(nextPath() ~= oldNext)
          audio.pause(); prev = commands; addon.onVehicleResetted(player)
          assert(commands == prev and radio.getState().paused and radio.getState().time == 81.25)
          local expected = nextPath(); audio.resume(); audio.onEnded(); assert(radio.currentPath() == expected)
        """)

    def test_reset_on_last_song_starts_a_complete_shuffled_cycle(self):
        self.lua("""
          radio.playTrack("A", 7); radio.seek(74); radio.onExit()
          local writesBefore = writes
          for i = 1, 12 do
            local oldNext = nextPath()
            reset()
            assert(nextPath() ~= oldNext and radio.getState().trackIndex == 7)
          end
          radio.onExit(); assert(writes == writesBefore and not radio.getState().shuffle)
          local seen = {[7] = true}
          for i = 1, 6 do
            local expected = nextPath()
            radio.onTrackEnded()
            local state = radio.getState()
            assert(sink.path == expected and state.packId == "A" and not seen[state.trackIndex])
            seen[state.trackIndex] = true
          end
          radio.onTrackEnded(); assert(radio.getState().packId == "B")
        """)

    def test_only_player_resets_shuffle_and_pause_is_preserved(self):
        self.lua("""
          radio.playTrack("A", 3); radio.setShuffle(true); radio.setRepeat(2)
          radio.setVolume(0.37); radio.seek(37.5); radio.togglePlay()
          assert(sink.userPaused)
          local old, count = nextPath(), calls
          for _, id in ipairs({-1, 7, player + 1}) do addon.onVehicleResetted(id) end
          assert(nextPath() == old and calls == count)
          reset()
          local s = radio.getState()
          assert(nextPath() ~= old and s.time == 37.5 and s.paused and s.volume == 0.37 and s.shuffle and s.repeatMode == 2)
          radio.togglePlay(); radio.onTrackEnded(); assert(radio.getState().trackIndex == 3)
          local expected = nextPath(); radio.next(); assert(sink.path == expected)
        """)

    def test_whole_library_short_queues_and_stopped_stream(self):
        self.lua("""
          addon.onVehicleResetted(nil); reset()
          radio.play(); reset(); assert(not radio.getState().filter)
          local seen = {[sink.path] = true}
          for i = 2, 13 do radio.next(); assert(not seen[sink.path]); seen[sink.path] = true end
          radio.playTrack("One", 1); reset(); assert(nextPath() == sink.path)
          radio.playTrack("Two", 2); reset(); radio.onTrackEnded(); assert(radio.getState().packId == "Two" and radio.getState().trackIndex == 1)
          radio.stop(); station = "Internet station"; reset(); assert(station == "Internet station" and not sink.playing)
          extensions.rw_radio = nil; radio = nil; reset()
        """)

    def test_live_retune_preserves_shuffled_schedule_and_native_shuffle_switch(self):
        self.lua("""
          online = true; radio.playTrack("A", 4); radio.seek(32)
          local at = radio.liveState("A").anchor.at
          local old = nextPath(); reset()
          assert(nextPath() ~= old and radio.liveState("A").anchor.at == at)
          local nextSong = nextPath(); radio.onTrackEnded(); assert(sink.path == nextSong)
          local after = nextPath()
          radio.play("B"); clock = clock + 12; radio.tunePack("A")
          assert(sink.path == nextSong and sink.time == 12 and nextPath() == after)
          radio.setShuffle(true); radio.setShuffle(false)
          radio.playTrack("A", 4); assert(nextPath() == "/rw_music/A/5.ogg")
          addon.onExtensionUnloaded()
        """)

    def test_a_playing_jingle_finishes_before_the_new_next_song(self):
        self.lua("""
          online, jingles = true, true
          radio.playTrack("A", 7)
          local random = math.random; math.random = function() return 1 end
          radio.onTrackEnded(); math.random = random
          assert(radio.getState().jingle and sink.path:find("/_jingles/"))
          sink.time = 1.8; local old = nextPath(); reset(); local expected = nextPath()
          assert(expected ~= old and radio.getState().jingle)
          radio.onTrackEnded(); assert(sink.path == expected and not radio.getState().jingle)
        """)


if __name__ == "__main__":
    unittest.main()
