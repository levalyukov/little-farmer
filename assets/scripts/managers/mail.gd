extends Node

signal new_letter()

func add_letter(letter_id: int) -> void:
	if !Letters.letters.has(letter_id):
		printerr("There is no such ID (%d) in the letters container." % [letter_id])
		return

	PlayerControl.mailbox[letter_id] = {}
	PlayerControl.mailbox[letter_id].merge({"readed": false, "taked": false})
	new_letter.emit()


func add_letters(letters_id: Array[int]) -> void:
	if letters_id.is_empty():
		printerr("No letters.")
		return

	var successfully:int = 0
	for i in letters_id.size():
		var index:int = i+1
		if !Letters.letters.has(index):
			printerr("There is no such ID (%d) in the letters container." % [index])
			continue

		PlayerControl.mailbox[index] = {}
		PlayerControl.mailbox[index].merge({"readed": false, "taked": false})
		successfully+=1
	
	if successfully > 0:
		new_letter.emit()


func get_letter(letter_id: int) -> Dictionary:
	var data: Dictionary = {}

	if Letters.letters.has(letter_id):
		data.merge(Letters.letters[letter_id])

	return data


func remove_letter(letter_id: int) -> void:
	if !PlayerControl.mailbox.has(letter_id):
		printerr("There is no such ID (" + str(letter_id) + ") in the mailbox container.")
		return

	PlayerControl.mailbox.erase(letter_id)
