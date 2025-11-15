# TODO: Fix Note Update Issue

## Steps to Complete
- [x] Edit lib/screens/edit_screen.dart: Update _saveNote to create new Note objects, check DB operation results, and pop with the Note only on success.
- [x] Edit lib/screens/home_screen.dart: Update the .then callbacks for edit navigations to update the specific note in _notes if a Note is returned.
- [ ] Test the changes by editing a note and verifying the list updates immediately on save.
