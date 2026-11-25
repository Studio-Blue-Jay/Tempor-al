extends Node

@warning_ignore_start("unused_signal")

signal start_text(text: String, duration: float)  # event to start associated UIs to show text
signal end_text()                         # callback event when UIs are done showing text
signal start_audio(clip: AudioStream)    # event to start associated audio players to play dialogue
signal end_audio()                       # callback event when associated audio players are done play dialogue
signal next_room()                       # event to trigger room transition
signal start_room_change_anim()          # event to trigger room transition animation
signal end_room_change_anim()            # event to trigger room transition animation
