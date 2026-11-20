extends Node

signal start_text(text: String)           # event to start associated UIs to show text
signal end_text()                         # callback event when UIs are done showing text
signal start_dialogue(clip: AudioStream)  # event to start associated audio players to play dialogue
signal end_dialogue()                     # callback event when associated audio players are done play dialogue
