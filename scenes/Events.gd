extends Node

@warning_ignore_start("unused_signal")

signal start_text(text: String, duration: float)  # event to start associated UIs to show text
signal skip_text()                       # skip to the end of a line of text
signal end_text()                        # callback event when UIs are done showing text
signal start_audio(clip: AudioStream)    # event to start music
signal end_audio()                       # force audio players to stop playing music
signal play_sfx(clip: AudioStream)       # play SFX clip
signal next_room()                       # event to trigger room transition
signal start_room_change(dest_scene_id: int) # emit when room transition animation begins
signal mid_room_change()                 # emit when screen is covered
signal end_room_change()                 # emit when screen is uncovered
signal bad_input()                       # emit on invalid key or mouse button
signal game_over()                       # fail end state
signal victory()                         # successful end state
signal start_game()                      # main menu sends to start game
signal return_main_menu()                # game sends to return to main menu
signal toggle_easy_mode()
signal set_font(scene_id: int)           # sent to change caption font per room
